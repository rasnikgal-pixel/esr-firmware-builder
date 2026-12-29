#!/data/data/com.termux/files/usr/bin/bash
# Расширенный мастер fuse для AVR. Запись по умолчанию запрещена без явного подтверждения.
source "$HOME/esr_project/project_context.sh" 2>/dev/null || true
source "$HOME/esr_project/log.sh" 2>/dev/null || true
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"

BASE_DIR=$(esr_project_dir 2>/dev/null || true)
MAKEFILE="$BASE_DIR/Makefile"
[ -f "$MAKEFILE" ] || { echo -e "${RED}Не найден Makefile активного проекта: $MAKEFILE${NC}"; read -r -p "Enter..."; exit 1; }
AVR_PART=$(sed -n 's/^[[:space:]]*PARTNO[[:space:]]*=[[:space:]]*//p' "$MAKEFILE" | head -n1 | tr -d '\r')
MCU_NAME=$(sed -n 's/^[[:space:]]*MCU[[:space:]]*=[[:space:]]*//p' "$MAKEFILE" | head -n1 | tr -d '\r')
[ -n "$AVR_PART" ] || { echo -e "${RED}PARTNO не задан. Работа с fuse запрещена.${NC}"; read -r -p "Enter..."; exit 1; }

# Текущая база USBasp из остальных инструментов проекта.
run_avrdude() {
    if ! command -v termux-usb >/dev/null 2>&1 || [ ! -x "$HOME/.local/bin/avrdude-termux" ]; then
        echo -e "${RED}Не найден Termux USB transport/avrdude-termux. Прямой запуск avrdude отключён для единообразия с прошивальщиком.${NC}"
        return 1
    fi
    local dev args output rc
    dev=$(termux-usb -l 2>/dev/null | grep -m1 -oE '/dev/bus/usb/[0-9]+/[0-9]+' || true)
    [ -n "$dev" ] || { echo -e "${RED}USBasp не найден. Подключите программатор через OTG.${NC}"; return 1; }
    args="$*"
    output=$(AVRDUDE_ARGS="-c usbasp -p $AVR_PART $args" termux-usb -e "$HOME/.local/bin/avrdude-termux" "$dev" 2>&1)
    rc=$?
    if [ "$rc" -ne 0 ] && echo "$output" | grep -Eqi 'permission|access denied|not permitted|no permission'; then
        echo "Запрашиваю разрешение Android для USBasp..."
        termux-usb -r "$dev" >/dev/null 2>&1 || true
        output=$(AVRDUDE_ARGS="-c usbasp -p $AVR_PART $args" termux-usb -e "$HOME/.local/bin/avrdude-termux" "$dev" 2>&1)
        rc=$?
    fi
    printf '%s\n' "$output"
    return "$rc"
}

pause() { read -r -p "Enter — вернуться в меню..."; }
is_328p() {
    # Fuse presets are verified for ATmega328P only.
    case "$AVR_PART:$MCU_NAME" in
      m328p:atmega328) return 0 ;;
      *) return 1 ;;
    esac
}
read_fuses() {
    local output rc
    output=$(run_avrdude -U lfuse:r:-:h -U hfuse:r:-:h -U efuse:r:-:h 2>&1); rc=$?
    printf '%s\n' "$output"
    [ "$rc" -eq 0 ] || return "$rc"
    local lf hf ef
    lf=$(printf '%s\n' "$output" | sed -nE 's/.*lfuse.*0x([0-9A-Fa-f]{2}).*/\1/p' | tail -n1)
    hf=$(printf '%s\n' "$output" | sed -nE 's/.*hfuse.*0x([0-9A-Fa-f]{2}).*/\1/p' | tail -n1)
    ef=$(printf '%s\n' "$output" | sed -nE 's/.*efuse.*0x([0-9A-Fa-f]{2}).*/\1/p' | tail -n1)
    if [[ "$lf$hf$ef" =~ ^[0-9A-Fa-f]{6}$ ]]; then
        mkdir -p "$HOME/esr_project/backups/fuses"
        printf 'Date: %s\nMCU: %s (%s)\nLFUSE=%s\nHFUSE=%s\nEFUSE=%s\n' "$(date -Is)" "$MCU_NAME" "$AVR_PART" "$lf" "$hf" "$ef" > "$HOME/esr_project/backups/fuses/fuses_$(date +%Y%m%d_%H%M%S).txt"
    fi
}
show_help() {
    clear
    echo -e "${CYAN}=== ФЬЮЗЫ ATmega328P: ПОДРОБНОЕ ОБЪЯСНЕНИЕ ===${NC}"
    echo "Фьюзы — энергонезависимые настройки микроконтроллера. Это НЕ обычные настройки прошивки."
    echo "Запись неверных значений может остановить запуск, сменить источник тактирования"
    echo "или лишить доступа через обычный ISP-программатор."
    echo
    echo -e "${YELLOW}LOW FUSE (lfuse)${NC}"
    echo "CKDIV8 (bit 7): 0 — делитель /8 включён; 1 — выключен. Ошибка даёт неверную частоту."
    echo "CKOUT  (bit 6): 0 — тактовый сигнал выведен на CLKO; 1 — обычный вывод."
    echo "SUT1:0 (bits 5:4): время запуска после подачи питания/сброса."
    echo "CKSEL3:0 (bits 3:0): источник и диапазон частоты. Нельзя выбирать наугад."
    echo
    echo -e "${YELLOW}HIGH FUSE (hfuse)${NC}"
    echo "RSTDISBL (bit 7): 0 отключает RESET — обычный ISP может стать недоступен."
    echo "DWEN (bit 6): 0 включает debugWIRE; для возврата может потребоваться отключить debugWIRE."
    echo "SPIEN (bit 5): 0 разрешает ISP; 1 отключает ISP — крайне опасно."
    echo "WDTON (bit 4): 0 включает watchdog постоянно."
    echo "EESAVE (bit 3): 0 сохраняет EEPROM при Chip Erase; 1 разрешает её стирание."
    echo "BOOTSZ1:0 (bits 2:1): размер boot-секции."
    echo "BOOTRST (bit 0): выбор точки старта — reset vector или boot-секция."
    echo
    echo -e "${YELLOW}EXTENDED FUSE (efuse)${NC}"
    echo "BODLEVEL2:0 (bits 2:0): порог Brown-out Detection; для ATmega328P:"
    echo "  111 = выключен; 110 = около 1.8 В; 101 = около 2.7 В; 100 = около 4.3 В."
    echo "Неиспользуемые старшие биты обычно читаются как 1."
    echo
    echo -e "${RED}ОПАСНЫЕ БИТЫ — мастер блокирует их изменение через предустановки:${NC}"
    echo "RSTDISBL, DWEN, SPIEN, BOOTRST/BOOTSZ, WDTON и lock bits."
    echo "Для изменения таких битов нужен отдельный инженерный сценарий с проверкой схемы."
    echo "Никогда не записывайте случайные значения из интернета: они зависят от MCU и платы."
    pause
}
preset_info() {
    case "$1" in
      1) echo "8 МГц, внешний кварц/резонатор. T4-подобный профиль: LF=F7 HF=D9 EF=FC."
         echo "Требуется физический кварц/резонатор 8 МГц. BOD около 4.3 В." ;;
      2) echo "16 МГц, внешний кварц/резонатор. LF=F7 HF=D9 EF=FF."
         echo "Требуется внешний источник 16 МГц. BOD выключен." ;;
      3) echo "20 МГц, внешний кварц/резонатор. LF=F7 HF=D9 EF=FF."
         echo "Требуется внешний источник 20 МГц и допустимое питание/частота по datasheet." ;;
      4) echo "Внутренний RC 8 МГц без делителя. LF=E2 HF=D9 EF=FF."
         echo "Использовать только если плата действительно рассчитана на внутренний RC." ;;
      5) echo "Заводской внутренний RC 8 МГц с делителем /8 (системная частота около 1 МГц)."
         echo "LF=62 HF=D9 EF=FF. Может сделать прошивку непригодной без пересборки под 1 МГц." ;;
      6) echo "Только BOD около 2.7 В; остальные фьюзы сохраняются из текущего чтения."
         echo "EF=FD для ATmega328P. Применять, только если питание платы это допускает." ;;
    esac
}
write_preset() {
    local choice="$1" lf hf ef desc
    is_328p || { echo -e "${RED}Предустановки пока доступны только для ATmega328P (PARTNO m328p). Для $MCU_NAME/$AVR_PART запись отключена.${NC}"; pause; return; }
    case "$choice" in
      1) lf=F7; hf=D9; ef=FC; desc="8 МГц внешний кварц, BOD 4.3 В" ;;
      2) lf=F7; hf=D9; ef=FF; desc="16 МГц внешний кварц, BOD выключен" ;;
      3) lf=F7; hf=D9; ef=FF; desc="20 МГц внешний кварц, BOD выключен" ;;
      4) lf=E2; hf=D9; ef=FF; desc="внутренний RC 8 МГц" ;;
      5) lf=62; hf=D9; ef=FF; desc="заводской RC 1 МГц (8 МГц / 8)" ;;
      6)
        local out
        out=$(run_avrdude -U lfuse:r:-:h -U hfuse:r:-:h -U efuse:r:-:h 2>&1) || { echo "$out"; pause; return; }
        lf=$(printf '%s\n' "$out" | sed -nE 's/.*lfuse.*0x([0-9A-Fa-f]{2}).*/\1/p' | tail -n1)
        hf=$(printf '%s\n' "$out" | sed -nE 's/.*hfuse.*0x([0-9A-Fa-f]{2}).*/\1/p' | tail -n1)
        ef=FD; desc="только BOD 2.7 В; LF/HF сохраняются"
        [[ "$lf$hf" =~ ^[0-9A-Fa-f]{4}$ ]] || { echo -e "${RED}Не удалось безопасно прочитать LF/HF. Запись отменена.${NC}"; pause; return; }
        ;;
      *) return ;;
    esac
    echo
    echo -e "${YELLOW}ПРЕДУПРЕЖДЕНИЕ: будет изменена энергонезависимая конфигурация MCU.${NC}"
    echo "Предустановка: $desc"
    preset_info "$choice"
    echo "MCU: $MCU_NAME / avrdude part: $AVR_PART"
    echo "Будет записано: LF=$lf HF=$hf EF=$ef"
    echo "Эти значения сохраняют RESET и SPI-ISP включёнными (без блокировки обычного ISP)."
    echo "Перед записью убедитесь, что установлен правильный кварц и напряжение питания."
    echo
    read -r -p "Для продолжения введите ровно WRITE-$AVR_PART: " confirm
    [ "$confirm" = "WRITE-$AVR_PART" ] || { echo "Отменено."; pause; return; }
    local backup_dir="$HOME/esr_project/backups/fuses"
    mkdir -p "$backup_dir" || { echo "Не удалось создать резервную папку."; return; }
    local before
    before=$(mktemp "$backup_dir/before_write_$(date +%Y%m%d_%H%M%S)_XXXXXX.txt") || { echo "Не удалось создать уникальную резервную копию."; pause; return; }
    local readout
    readout=$(run_avrdude -U lfuse:r:-:h -U hfuse:r:-:h -U efuse:r:-:h 2>&1) || { echo "$readout"; echo "Чтение не удалось — запись отменена."; pause; return; }
    printf '%s\n' "$readout" > "$before"
    local writeout readback rlf rhf ref
    writeout=$(run_avrdude -U "lfuse:w:0x$lf:m" -U "hfuse:w:0x$hf:m" -U "efuse:w:0x$ef:m" 2>&1)
    local write_rc=$?
    printf '%s\\n' "$writeout"
    if [ "$write_rc" -eq 0 ]; then
        echo -e "${GREEN}Команда записи завершилась. Проверяю фактические значения повторным чтением:${NC}"
        readback=$(run_avrdude -U lfuse:r:-:h -U hfuse:r:-:h -U efuse:r:-:h 2>&1)
        local read_rc=$?
        printf '%s\\n' "$readback"
        rlf=$(printf '%s\\n' "$readback" | sed -nE 's/.*lfuse.*0x([0-9A-Fa-f]{2}).*/\\1/p' | tail -n1)
        rhf=$(printf '%s\\n' "$readback" | sed -nE 's/.*hfuse.*0x([0-9A-Fa-f]{2}).*/\\1/p' | tail -n1)
        ref=$(printf '%s\\n' "$readback" | sed -nE 's/.*efuse.*0x([0-9A-Fa-f]{2}).*/\\1/p' | tail -n1)
        if [ "$read_rc" -eq 0 ] && [[ "${rlf,,}" == "${lf,,}" && "${rhf,,}" == "${hf,,}" && "${ref,,}" == "${ef,,}" ]]; then
            echo -e "${GREEN}Проверка успешна: все три fuse совпадают с заданными значениями.${NC}"
        else
            echo -e "${RED}ОШИБКА ПРОВЕРКИ: считанные значения не совпадают с заданными или чтение не удалось. Не считайте настройку подтверждённой.${NC}"
            echo "Ожидалось: LF=$lf HF=$hf EF=$ef; прочитано: LF=${rlf:-?} HF=${rhf:-?} EF=${ref:-?}"
        fi
        echo "Снимок до записи: $before"
    else
        echo -e "${RED}Ошибка команды записи. Не отключайте питание, пока операция не завершилась.${NC}"
    fi
    pause
}

while true; do
    clear
    echo -e "${YELLOW}=== РАСШИРЕННЫЕ FUSE — МАСТЕР ДЛЯ НОВИЧКОВ ===${NC}"
    echo "Проект: $BASE_DIR"
    echo "MCU: ${MCU_NAME:-не задан}; avrdude PARTNO: $AVR_PART"
    echo
    echo "1) Прочитать текущие фьюзы (только чтение)"
    echo "2) Подробная справка: каждый бит, последствия и опасности"
    echo "3) Предустановка: ATmega328P, внешний кварц 8 МГц (T4)"
    echo "4) Предустановка: ATmega328P, внешний кварц 16 МГц"
    echo "5) Предустановка: ATmega328P, внешний кварц 20 МГц"
    echo "6) Предустановка: ATmega328P, внутренний RC 8 МГц"
    echo "7) Предустановка: ATmega328P, заводской RC 1 МГц"
    echo "8) Изменить только BOD на 2.7 В (прочие значения сохраняются)"
    echo "0) Назад"
    echo
    echo "Подсказка: если не знаете тип генератора на плате — ничего не записывайте."
    read -r -p "Ваш выбор: " c
    case "$c" in
      1) read_fuses; pause ;;
      2) show_help ;;
      3) write_preset 1 ;;
      4) write_preset 2 ;;
      5) write_preset 3 ;;
      6) write_preset 4 ;;
      7) write_preset 5 ;;
      8) write_preset 6 ;;
      0) break ;;
      *) echo "Нет такого пункта."; sleep 1 ;;
    esac
done
