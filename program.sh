#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"
OUT_DIR="/storage/emulated/0/Download"
LOG_FILE="$HOME/esr_project/logs/programmer.log"
mkdir -p "$HOME/esr_project/logs"
log() { echo "$(date '+%Y-%m-%d %H:%M:%S') | $1" >> "$LOG_FILE"; }
load_programmer() {
    [ -f "$HOME/esr_project/programmer.txt" ] && cat "$HOME/esr_project/programmer.txt"
}
resolve_programmer() {
    local saved; saved=$(load_programmer)
    case "$saved" in
        usbasp|avrispmkII|usbtiny|stk500v2|avr109|arduino|serialupdi) echo "$saved"; return 0 ;;
        clear|"") : ;;
        *) echo "Сохранённый программатор '$saved' не из списка, сброс" >&2; rm -f "$HOME/esr_project/programmer.txt" ;;
    esac
    local P="" n=""
    echo "Выберите программатор:"
    echo "  1) usbasp"
    echo "  2) avrispmkII"
    echo "  3) usbtiny"
    echo "  4) stk500v2"
    echo "  5) avr109"
    echo "  6) arduino"
    echo "  7) serialupdi"
    read -p "Номер (0=отмена): " n
    case "$n" in
        1) P="usbasp" ;; 2) P="avrispmkII" ;; 3) P="usbtiny" ;;
        4) P="stk500v2" ;; 5) P="avr109" ;; 6) P="arduino" ;;
        7) P="serialupdi" ;;
        0|"") echo "Отмена"; read -p "Enter..."; return 1 ;;
        *) echo -e "${RED}Неверный номер${NC}"; read -p "Enter..."; return 1 ;;
    esac
    echo "$P" > "$HOME/esr_project/programmer.txt"
    echo "Сохранён программатор: $P" >&2
    echo "$P"
}
detect_programmer() {
    local candidates=("usbasp" "avrispmkII" "stk500v2" "arduino" "usbtiny")
    for c in "${candidates[@]}"; do
        if command -v avrdude &>/dev/null; then
            local out=$(avrdude -c "$c" -p m328p 2>&1)
            if echo "$out" | grep -qi "Device signature"; then
                echo "$c"; return 0
            fi
        fi
    done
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

SAVED_P=$(resolve_programmer) || { read -p "Enter..."; exit 1; }
echo -e "${GREEN}✔ Программатор: $SAVED_P${NC}"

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
    2|3)
        echo -e "${CYAN}Выберите .eep:${NC}"
        if ! select_file "eep"; then read -p "Enter..."; exit 1; fi
        EEP_FILE="$SELECTED_FILE"
        echo -e "${GREEN}✔ Выбран: $(basename "$EEP_FILE")${NC}"
        ;;
esac
[ -z "$HEX_FILE" ] && [ -z "$EEP_FILE" ] && { echo "Отмена"; read -p "Enter..."; exit 0; }

# 3) Только теперь проверка программатора
echo ""
p=$(detect_programmer)
[ -n "$SAVED_P" ] && p="$SAVED_P"
if [ "$p" == "не найден" ]; then
    echo -e "${RED}✘ Программатор не найден. Проверь USBasp/кабель.${NC}"
    read -p "Enter..."
    exit 1
fi
echo -e "${GREEN}✔ Программатор: $p${NC}"
echo ""

# 4) Прошивка
echo -e "${YELLOW}Прошивка...${NC}"
if [ -n "$HEX_FILE" ] && [ -n "$EEP_FILE" ]; then
    avrdude -c "$p" -p m328p -U flash:w:"$HEX_FILE":a -U eeprom:w:"$EEP_FILE":a
    log "program_both $HEX_FILE $EEP_FILE via $p"
elif [ -n "$HEX_FILE" ]; then
    avrdude -c "$p" -p m328p -U flash:w:"$HEX_FILE":a
    log "program_flash $HEX_FILE via $p"
else
    avrdude -c "$p" -p m328p -U eeprom:w:"$EEP_FILE":a
    log "program_eeprom $EEP_FILE via $p"
fi

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✔ Прошивка успешна!${NC}"
else
    echo -e "${RED}✘ Ошибка прошивки!${NC}"
fi
read -p "Enter..."
