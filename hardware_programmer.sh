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
        AVRDUDE_ARGS="-c usbasp -p $AVR_PART -v" termux-usb -e "$HOME/.local/bin/avrdude-termux" "$USB_DEV" 2>&1
    }
    _out=$(_test_fd)
    if echo "$_out" | grep -qi "Device signature"; then
        AUTO_PROG="usbasp"
        echo -e "${GREEN}✔ USBasp готов: $USB_DEV${NC}"
        sleep 1
    else
        echo -e "${YELLOW}⚠ USBasp найден ($USB_DEV), но нет доступа.${NC}"
        echo -e "${YELLOW}  Сейчас появится окно Android — нажмите «Разрешить».${NC}"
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
            echo -e "${RED}✘ Разрешение не выдано. Выполните вручную: termux-usb -r $USB_DEV${NC}"
            sleep 3
        fi
    fi
fi
echo ""


detect_programmer() {
    if [ -n "$AUTO_PROG" ]; then
        echo "$AUTO_PROG"
        return 0
    fi
    if [ -n "$USB_DEV" ]; then
        local out
        out=$(AVRDUDE_ARGS="-c usbasp -p $AVR_PART -v" termux-usb -e "$HOME/.local/bin/avrdude-termux" "$USB_DEV" 2>&1)
        if echo "$out" | grep -qi "Device signature"; then
            echo "usbasp"
            return 0
        fi
    fi
    echo "не найден"
    return 1
}

# Пронумерованный выбор файла. Возвращает имя файла в глобальную переменную SELECTED_FILE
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

check_chip() {
    local prog="$1"
    echo -e "${YELLOW}Проверка чипа ($prog)...${NC}"
    local out
    out=$(AVRDUDE_ARGS="-c $prog -p $AVR_PART -v" termux-usb -e "$HOME/.local/bin/avrdude-termux" "$USB_DEV" 2>&1)
    echo "$out" | grep -E "Device signature|Device ID|Found|error" | head -n 5
    if ! echo "$out" | grep -qi "Device signature"; then
        echo -e "${RED}✘ Не удалось прочитать сигнатуру. Проверьте USBasp/кабель/разрешение.${NC}"
    fi
}

program_flash() {
    local prog="$1"; local file="$2"
    [ -n "$USB_DEV" ] && [ "$prog" = "usbasp" ] && [ -s "$file" ] || { echo "Запись заблокирована: нужен USBasp с разрешением и существующий файл."; return 1; }
    echo -n "Для подтверждения записи введите WRITE: "
    local confirm; read -r confirm
    [ "$confirm" = "WRITE" ] || { echo "Запись отменена."; return 1; }
    echo -e "${YELLOW}Прошивка Flash: $(basename "$file")${NC}"
    AVRDUDE_ARGS="-c $prog -p $AVR_PART -U flash:w:$file:a" termux-usb -e "$HOME/.local/bin/avrdude-termux" "$USB_DEV"
    local rc=$?
    log "program_flash $file via $prog (exit $rc)"
    if [ "$rc" -eq 0 ]; then echo -e "${GREEN}✔ Flash записан${NC}"; else echo -e "${RED}✘ Ошибка записи Flash (код $rc)${NC}"; fi
    return "$rc"
}

program_eeprom() {
    local prog="$1"; local file="$2"
    [ -n "$USB_DEV" ] && [ "$prog" = "usbasp" ] && [ -s "$file" ] || { echo "Запись заблокирована: нужен USBasp с разрешением и существующий файл."; return 1; }
    echo -n "Для подтверждения записи введите WRITE: "
    local confirm; read -r confirm
    [ "$confirm" = "WRITE" ] || { echo "Запись отменена."; return 1; }
    echo -e "${YELLOW}Прошивка EEPROM: $(basename "$file")${NC}"
    AVRDUDE_ARGS="-c $prog -p $AVR_PART -U eeprom:w:$file:a" termux-usb -e "$HOME/.local/bin/avrdude-termux" "$USB_DEV"
    local rc=$?
    log "program_eeprom $file via $prog (exit $rc)"
    if [ "$rc" -eq 0 ]; then echo -e "${GREEN}✔ EEPROM записана${NC}"; else echo -e "${RED}✘ Ошибка записи EEPROM (код $rc)${NC}"; fi
    return "$rc"
}

program_both() {
    local prog="$1"; local hex="$2"; local eep="$3"
    [ -n "$USB_DEV" ] && [ "$prog" = "usbasp" ] && [ -s "$hex" ] && [ -s "$eep" ] || { echo "Запись заблокирована: нужен USBasp с разрешением и существующая пара HEX/EEP."; return 1; }
    echo -n "Для подтверждения записи Flash + EEPROM введите WRITE: "
    local confirm; read -r confirm
    [ "$confirm" = "WRITE" ] || { echo "Запись отменена."; return 1; }
    echo -e "${YELLOW}Прошивка Flash + EEPROM${NC}"
    AVRDUDE_ARGS="-c $prog -p $AVR_PART -U flash:w:$hex:a -U eeprom:w:$eep:a" termux-usb -e "$HOME/.local/bin/avrdude-termux" "$USB_DEV"
    local rc=$?
    log "program_both $hex $eep via $prog (exit $rc)"
    if [ "$rc" -eq 0 ]; then echo -e "${GREEN}✔ Flash + EEPROM записаны${NC}"; else echo -e "${RED}✘ Ошибка записи Flash/EEPROM (код $rc)${NC}"; fi
    return "$rc"
}

read_flash() {
    local prog="$1"; local out="$2"
    [ -n "$USB_DEV" ] && [ "$prog" = "usbasp" ] || { echo "Чтение заблокировано: USBasp не доступен."; return 1; }
    [[ "$(dirname -- "$out")" = "$OUT_DIR" && "$(basename -- "$out")" == *.hex ]] || { echo "Резервная копия должна быть файлом .hex непосредственно в Download."; return 1; }
    [ ! -e "$out" ] || { echo "Запись заблокирована: файл резервной копии уже существует."; return 1; }
    echo -e "${YELLOW}Чтение Flash → $(basename "$out")${NC}"
    AVRDUDE_ARGS="-c $prog -p $AVR_PART -U flash:r:$out:i" termux-usb -e "$HOME/.local/bin/avrdude-termux" "$USB_DEV"
    local rc=$?
    log "read_flash $out via $prog (exit $rc)"
    if [ "$rc" -eq 0 ]; then echo -e "${GREEN}✔ Flash прочитана${NC}"; else echo -e "${RED}✘ Ошибка чтения Flash (код $rc)${NC}"; fi
    return "$rc"
}

check_fuses() {
    local prog="$1"
    echo -e "${YELLOW}Fuse-биты (текущие):${NC}"
    AVRDUDE_ARGS="-c $prog -p $AVR_PART -U lfuse:r:-:h -U hfuse:r:-:h -U efuse:r:-:h" termux-usb -e "$HOME/.local/bin/avrdude-termux" "$USB_DEV" 2>&1 | grep -E "^0x|lfuse|hfuse|efuse"
}

while true; do
    clear
    echo -e "${YELLOW}=========================================${NC}"
    echo -e "${YELLOW}   ПРОГРАММАТОР И ЖЕЛЕЗО                 ${NC}"
    echo -e "${YELLOW}=========================================${NC}"
    echo "1) Автоопределить программатор"
    echo "2) Проверить чип (сигнатура)"
    echo "3) Прошить Flash (.hex)"
    echo "4) Прошить EEPROM (.eep)"
    echo "5) Прошить Flash + EEPROM"
    echo "6) Прочитать Flash (сохранить в Download)"
    echo "7) Показать текущие fuse-биты"
    echo "8) Показать список hex/eep в Download"
    echo "9) Лог операций"
    echo "10) Выбрать/изменить программатор"
    echo "0) Назад"
    echo -n "Выберите действие: "
    read c
    case $c in
        0) break ;;
        1)
            echo ""
            p=$(detect_programmer)
            if [ "$p" != "не найден" ]; then
                echo -e "${GREEN}✔ Найден программатор: $p${NC}"
            else
                echo -e "${RED}✘ Программатор не найден. Проверь USBasp/кабель.${NC}"
            fi
            read -p "Enter..." ;;
        2)
            echo ""
            p=$(detect_programmer)
            if [ "$p" == "не найден" ]; then echo -e "${RED}✘ Программатор не найден${NC}"; read -p "Enter..."; continue; fi
            check_chip "$p"
            read -p "Enter..." ;;
        3)
            echo ""
            if select_file "hex"; then
                p=$(detect_programmer)
                if [ "$p" == "не найден" ]; then echo -e "${RED}✘ Программатор не найден${NC}"; read -p "Enter..."; continue; fi
                program_flash "$p" "$SELECTED_FILE"
            fi
            read -p "Enter..." ;;
        4)
            echo ""
            if select_file "eep"; then
                p=$(detect_programmer)
                if [ "$p" == "не найден" ]; then echo -e "${RED}✘ Программатор не найден${NC}"; read -p "Enter..."; continue; fi
                program_eeprom "$p" "$SELECTED_FILE"
            fi
            read -p "Enter..." ;;
        5)
            echo ""
            echo -e "${CYAN}Выбор .hex:${NC}"
            if ! select_file "hex"; then read -p "Enter..."; continue; fi
            HEX_FILE="$SELECTED_FILE"
            EEP_FILE="${HEX_FILE%.hex}.eep"
            if [ ! -s "$EEP_FILE" ]; then
                echo -e "${RED}✘ Для $(basename "$HEX_FILE") нет одноимённого EEP. Прошивка отменена.${NC}"
                read -p "Enter..."; continue
            fi
            echo -e "${GREEN}✔ Связанная пара: $(basename "$HEX_FILE") + $(basename "$EEP_FILE")${NC}"
            p=$(detect_programmer)
            if [ "$p" == "не найден" ]; then echo -e "${RED}✘ Программатор не найден${NC}"; read -p "Enter..."; continue; fi
            program_both "$p" "$HEX_FILE" "$EEP_FILE"
            read -p "Enter..." ;;
        6)
            echo ""
            p=$(detect_programmer)
            if [ "$p" == "не найден" ]; then echo -e "${RED}✘ Программатор не найден${NC}"; read -p "Enter..."; continue; fi
            echo -n "Имя для сохранения (Enter = backup_$(date +%H%M%S).hex): "
            read f
            [ -z "$f" ] && f="backup_$(date +%H%M%S).hex"
            if [[ "$f" != "$(basename -- "$f")" || "$f" == "." || "$f" == ".." ]]; then
                echo -e "${RED}✘ Допустимо только имя файла без путей и каталогов.${NC}"
                read -p "Enter..."; continue
            fi
            read_flash "$p" "$OUT_DIR/$f"
            read -p "Enter..." ;;
        7)
            echo ""
            p=$(detect_programmer)
            if [ "$p" == "не найден" ]; then echo -e "${RED}✘ Программатор не найден${NC}"; read -p "Enter..."; continue; fi
            check_fuses "$p"
            read -p "Enter..." ;;
        8)
            echo ""
            echo -e "${CYAN}Файлы в $OUT_DIR:${NC}"
            ls -1t "$OUT_DIR"/*.hex 2>/dev/null | head -n 20 | sed 's|.*/||; s/^/  - /'
            echo "  ---"
            ls -1t "$OUT_DIR"/*.eep 2>/dev/null | head -n 20 | sed 's|.*/||; s/^/  - /'
            read -p "Enter..." ;;
        9)
            clear
            echo -e "${CYAN}=== Лог операций ===${NC}"
            tail -n 30 "$LOG_FILE" 2>/dev/null || echo "Лог пуст"
            read -p "Enter..." ;;
        10)
            echo ""
            echo -e "${CYAN}Текущий программатор: ${NC}$(cat "$HOME/esr_project/programmer.txt" 2>/dev/null || echo "не выбран (автодетект)")"
echo "Поддерживается только USBasp через Termux USB."
echo "Другие протоколы отключены и не могут быть выбраны."
read -p "Введите 1 для USBasp (0=отмена): " n
case "$n" in
    1) P="usbasp" ;;
    0|"") echo "Отмена"; read -p "Enter..."; continue ;;
    *) echo "Неверный выбор; доступен только USBasp."; read -p "Enter..."; continue ;;
esac
            echo "$P" > "$HOME/esr_project/programmer.txt"
            echo -e "${GREEN}✔ Сохранён программатор: $P${NC}"
            read -p "Enter..." ;;
        *) sleep 1 ;;
    esac
done
