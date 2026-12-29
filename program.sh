#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"
OUT_DIR="/storage/emulated/0/Download"
source "$HOME/esr_project/project_context.sh" || exit 1
ACTIVE_PROJECT=$(esr_project_dir) || exit 1
AVR_PART=$(sed -n 's/^[[:space:]]*PARTNO[[:space:]]*=[[:space:]]*//p' "$ACTIVE_PROJECT/Makefile" | head -n1 | tr -d '\r')
if [ -z "$AVR_PART" ]; then
    echo -e "${RED}✘ Не удалось определить PARTNO из $ACTIVE_PROJECT/Makefile. Прошивка запрещена.${NC}"
    exit 1
fi
echo -e "${CYAN}Целевой AVR из активного проекта: $AVR_PART${NC}"
LOG_FILE="$HOME/esr_project/logs/programmer.log"
# Медленный ISP SCK для надёжной связи с MCU на низкой тактовой частоте.
ISP_BITCLOCK="-B 125kHz"
mkdir -p "$HOME/esr_project/logs"
log() { echo "$(date '+%Y-%m-%d %H:%M:%S') | $1" >> "$LOG_FILE"; }
# --- Автопроверка USBasp при запуске ---
AUTO_PROG=""
export USB_DEV=""
USB_DEV=$(termux-usb -l 2>/dev/null | grep -oE '/dev/bus/usb/[0-9]+/[0-9]+' | head -1)
export USB_DEV
if [ -z "$USB_DEV" ]; then
    echo -e "${YELLOW}⚠ USBasp не обнаружен. Подключите программатор через OTG.${NC}"
    sleep 2
else
    _test_fd() {
        AVRDUDE_ARGS="-c usbasp -p $AVR_PART $ISP_BITCLOCK -v" termux-usb -e "$HOME/.local/bin/avrdude-termux" "$USB_DEV" 2>&1
    }
    _out=$(_test_fd)
    if echo "$_out" | grep -qi "Device signature"; then
        AUTO_PROG="usbasp"
        echo -e "${GREEN}✔ USBasp готов: $USB_DEV${NC}"
        sleep 1
    else
        echo -e "${YELLOW}⚠ USBasp доступен, но MCU пока не ответил. Повторяю проверку после запроса разрешения Android.${NC}"
        termux-usb -r "$USB_DEV" >/dev/null 2>&1
        sleep 3
        for _try in 1 2 3; do
            _out=$(_test_fd)
            if echo "$_out" | grep -qi "Device signature"; then
                AUTO_PROG="usbasp"
                break
            fi
            sleep 1
        done
        if [ -n "$AUTO_PROG" ]; then
            echo -e "${GREEN}✔ USBasp готов: $USB_DEV${NC}"
            sleep 1
        else
            echo -e "${RED}✘ Не удалось прочитать сигнатуру MCU. Проверьте питание, ISP-подключение и RESET.${NC}"
            sleep 3
        fi
    fi
fi
echo ""

load_programmer() {
    [ -f "$HOME/esr_project/programmer.txt" ] && cat "$HOME/esr_project/programmer.txt"
}
resolve_programmer() {
    echo "usbasp"
    return 0
}
detect_programmer() {
    # This tool currently supports USBasp only. Never probe with an empty USB device.
    [ -n "$USB_DEV" ] || { echo "не найден"; return 1; }
    local out
    out=$(AVRDUDE_ARGS="-c usbasp -p $AVR_PART $ISP_BITCLOCK -v" termux-usb -e "$HOME/.local/bin/avrdude-termux" "$USB_DEV" 2>&1)
    if echo "$out" | grep -qi "Device signature"; then
        echo "usbasp"
        return 0
    fi
    echo "не найден"
    return 1
}

# Пронумерованный выбор файла
select_file() {
    local ext="$1"
    local files=()
    while IFS= read -r f; do
        files+=("$f")
    done < <(ls -1t "$OUT_DIR"/*."$ext" 2>/dev/null)

    if [ ${#files[@]} -eq 0 ]; then
        echo -e "${RED}✘ Файлы *.$ext не найдены в $OUT_DIR${NC}"
        SELECTED_FILE=""
        return 1
    fi

    echo -e "${CYAN}Файлы *.$ext в $OUT_DIR:${NC}"
    local i=1
    for f in "${files[@]}"; do
        printf "  %2d) %s\n" "$i" "$(basename "$f")"
        i=$((i+1))
    done
    echo ""
    echo -n "Выберите номер (0 = отмена): "
    read num

    if [ "$num" == "0" ] || [ -z "$num" ]; then
        SELECTED_FILE=""
        return 1
    fi

    if ! [[ "$num" =~ ^[0-9]+$ ]] || [ "$num" -lt 1 ] || [ "$num" -gt ${#files[@]} ]; then
        echo -e "${RED}✘ Неверный номер${NC}"
        SELECTED_FILE=""
        return 1
    fi

    SELECTED_FILE="${files[$((num-1))]}"
    return 0
}

echo -e "${CYAN}=== Прошивка тестера (USBasp) ===${NC}"
echo ""

echo -e "${CYAN}Программатор будет проверен перед прошивкой.${NC}"

echo -e "${CYAN}Что прошивать?${NC}"
echo "  1) Только Flash (.hex)"
echo "  2) Только EEPROM (.eep)"
echo "  3) Оба (Flash + EEPROM)"
read -p "Выбор: " what
HEX_FILE=""; EEP_FILE=""
case "$what" in
    1|3)
        echo -e "${CYAN}Выберите .hex:${NC}"
        if ! select_file "hex"; then read -p "Enter..."; exit 1; fi
        HEX_FILE="$SELECTED_FILE"
        echo -e "${GREEN}✔ Выбран: $(basename "$HEX_FILE")${NC}"
        ;;
esac
case "$what" in
    2)
        echo -e "${CYAN}Выберите .eep:${NC}"
        if ! select_file "eep"; then read -p "Enter..."; exit 1; fi
        EEP_FILE="$SELECTED_FILE"
        echo -e "${GREEN}✔ Выбран: $(basename "$EEP_FILE")${NC}"
        ;;
    3)
        EEP_FILE="${HEX_FILE%.hex}.eep"
        if [ ! -s "$EEP_FILE" ]; then
            echo -e "${RED}✘ Для $(basename "$HEX_FILE") нет одноимённого EEP. Выбор другой пары отменён.${NC}"
            read -p "Enter..."; exit 1
        fi
        echo -e "${GREEN}✔ Найдена связанная пара: $(basename "$HEX_FILE") + $(basename "$EEP_FILE")${NC}"
        ;;
esac
[ -z "$HEX_FILE" ] && [ -z "$EEP_FILE" ] && { echo "Отмена"; read -p "Enter..."; exit 0; }

# 3) Только теперь проверка программатора
echo ""
p=$(detect_programmer)
if [ "$p" == "не найден" ]; then
    echo -e "${RED}✘ Программатор не найден. Проверь USBasp/кабель.${NC}"
    read -p "Enter..."
    exit 1
fi
echo -e "${GREEN}✔ Программатор: $p${NC}"
echo ""

# 4) Защита и подтверждение записи
[ "$p" = "usbasp" ] && [ -n "$USB_DEV" ] || { echo -e "${RED}✘ Запись заблокирована: требуется USBasp с USB-разрешением.${NC}"; exit 1; }
[ -z "$HEX_FILE" ] || [ -s "$HEX_FILE" ] || { echo -e "${RED}✘ HEX отсутствует или пуст.${NC}"; exit 1; }
[ -z "$EEP_FILE" ] || [ -s "$EEP_FILE" ] || { echo -e "${RED}✘ EEP отсутствует или пуст.${NC}"; exit 1; }
echo -n "Для подтверждения записи в микроконтроллер введите WRITE: "
read -r confirm
[ "$confirm" = "WRITE" ] || { echo "Запись отменена."; exit 1; }

# 4) Прошивка
echo -e "${YELLOW}Прошивка...${NC}"
if [ -n "$HEX_FILE" ] && [ -n "$EEP_FILE" ]; then
    AVRDUDE_ARGS="-c $p -p $AVR_PART $ISP_BITCLOCK -U flash:w:$HEX_FILE:a -U eeprom:w:$EEP_FILE:a" termux-usb -e "$HOME/.local/bin/avrdude-termux" "$USB_DEV"
    log "program_both $HEX_FILE $EEP_FILE via $p"
elif [ -n "$HEX_FILE" ]; then
    AVRDUDE_ARGS="-c $p -p $AVR_PART $ISP_BITCLOCK -U flash:w:$HEX_FILE:a" termux-usb -e "$HOME/.local/bin/avrdude-termux" "$USB_DEV"
    log "program_flash $HEX_FILE via $p"
else
    AVRDUDE_ARGS="-c $p -p $AVR_PART $ISP_BITCLOCK -U eeprom:w:$EEP_FILE:a" termux-usb -e "$HOME/.local/bin/avrdude-termux" "$USB_DEV"
    log "program_eeprom $EEP_FILE via $p"
fi

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✔ Прошивка успешна!${NC}"
else
    echo -e "${RED}✘ Ошибка прошивки!${NC}"
fi
read -p "Enter..."
