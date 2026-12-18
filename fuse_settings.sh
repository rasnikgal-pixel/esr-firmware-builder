#!/data/data/com.termux/files/usr/bin/bash
source ~/esr_project/log.sh
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"

if ! command -v avrdude &> /dev/null; then
    echo -e "${RED}avrdude не установлен!${NC}"; read -p "Enter..."; exit 1
fi

show_fuse_help() {
    clear
    echo -e "${YELLOW}=== РАСШИФРОВКА ФЬЮЗ-БИТОВ ATmega328P ===${NC}"
    echo ""
    echo -e "${CYAN}LOW FUSE (lfuse):${NC}"
    echo "  Bit 7: CKDIV8   — 0: делить тактовую на 8, 1: не делить"
    echo "  Bit 6: CKOUT    — 0: выход тактовой на CLKO, 1: обычный I/O"
    echo "  Bit 5: SUT1     — старт-ап таймер (бит 1)"
    echo "  Bit 4: SUT0     — старт-ап таймер (бит 0)"
    echo "  Bit 3: CKSEL3   — выбор источника тактовой (бит 3)"
    echo "  Bit 2: CKSEL2   — выбор источника тактовой (бит 2)"
    echo "  Bit 1: CKSEL1   — выбор источника тактовой (бит 1)"
    echo "  Bit 0: CKSEL0   — выбор источника тактовой (бит 0)"
    echo ""
    echo -e "${CYAN}HIGH FUSE (hfuse):${NC}"
    echo "  Bit 7: RSTDISBL — 0: отключить Reset (КИРПИЧ без HV-программатора!), 1: Reset включён"
    echo "  Bit 6: DWEN     — 0: debugWIRE включён, 1: выключен"
    echo "  Bit 5: SPIEN    — 0: SPI-программирование включено (обычно 0), 1: выключено"
    echo "  Bit 4: WDTON    — 0: Watchdog всегда включён, 1: управляется программой"
    echo "  Bit 3: EESAVE   — 0: EEPROM сохраняется при стирании, 1: стирается"
    echo "  Bit 2: BODLEVEL2 — BOD уровень (бит 2)"
    echo "  Bit 1: BODLEVEL1 — BOD уровень (бит 1)"
    echo "  Bit 0: BODLEVEL0 — BOD уровень (бит 0)"
    echo ""
    echo -e "${CYAN}EXTENDED FUSE (efuse):${NC}"
    echo "  Bit 7-3: — (не используются)"
    echo "  Bit 2: BODLEVEL (для 328P) — уровень сброса по питанию"
    echo "  Bit 1: — (не используется)"
    echo "  Bit 0: — (не используется)"
    echo ""
    echo -e "${CYAN}Стандартные комбинации для T4:${NC}"
    echo "  8MHz кварц:   lfuse=F7, hfuse=D9, efuse=FC"
    echo "  8MHz RC:      lfuse=E2, hfuse=D9, efuse=FF"
    echo "  16MHz кварц:  lfuse=F7, hfuse=D9, efuse=FF"
    echo "  20MHz кварц:  lfuse=F7, hfuse=D9, efuse=FF"
    echo "  Заводские:    lfuse=62, hfuse=D9, efuse=FF"
    echo ""
    echo -e "${RED}⚠ ВНИМАНИЕ:${NC}"
    echo "  - RSTDISBL (hfuse бит 7 = 0) — отключает Reset. Вернуть можно только"
    echo "    HV-программатором (дорогим). НЕ трогай без необходимости!"
    echo "  - Неверная частота (lfuse) = неверные показания тестера!"
    echo "  - BODLEVEL (efuse) — уровень сброса по питанию. Стандарт FC = 4.3V"
    echo "    (для 328P: FC = 4.3V, FD = 2.7V, FE = 1.8V, FF = выключен)"
    echo ""
    read -p "Нажмите Enter..."
}

set_fuse_confirm() {
    local desc="$1"; local lf="$2"; local hf="$3"; local ef="$4"
    echo ""
    echo -e "${YELLOW}Выбрано: $desc${NC}"
    echo "  lfuse = 0x$lf, hfuse = 0x$hf, efuse = 0x$ef"
    echo ""
    read -p "Подтвердить? (y/n): " confirm
    if [ "$confirm" == "y" ]; then
        avrdude -c usbasp -p m328p -U lfuse:w:0x${lf}:m -U hfuse:w:0x${hf}:m -U efuse:w:0x${ef}:m 2>&1
        echo ""
        echo -e "${GREEN}✔ Фьюзы записаны.${NC}"
    else
        echo "Отмена."
    fi
    read -p "Enter..."
}

while true; do
    clear
    echo -e "${YELLOW}=== НАСТРОЙКА ФЬЮЗ-БИТОВ (ATmega328P) ===${NC}"
    echo ""
    echo "1) Проверить чип (определить MCU)"
    echo "2) Показать текущие фьюзы"
    echo "3) Справка по битам и предупреждения"
    echo "4) 8MHz кварц (F7 D9 FC) — стандарт T4"
    echo "5) 8MHz RC (E2 D9 FF)"
    echo "6) 16MHz кварц (F7 D9 FF)"
    echo "7) 20MHz кварц (F7 D9 FF)"
    echo "8) Заводские (62 D9 FF)"
    echo "9) Только BOD = 2.7V (efuse FD, остальное не менять)"
    echo "0) Назад"
    echo -n "Выберите действие: "
    read c
    case $c in
        1)
            echo ""
            avrdude -c usbasp -p m328p 2>&1 | grep -E "Device signature|Device ID|Found"
            read -p "Enter..."
            ;;
        2)
            echo ""
            echo -e "${CYAN}Текущие фьюзы:${NC}"
            avrdude -c usbasp -p m328p -U lfuse:r:-:h -U hfuse:r:-:h -U efuse:r:-:h 2>&1 | grep -E "^0x|lfuse|hfuse|efuse"
            read -p "Enter..."
            ;;
        3) show_fuse_help ;;
        4) set_fuse_confirm "8MHz кварц (стандарт T4)" "F7" "D9" "FC" ;;
        5) set_fuse_confirm "8MHz RC" "E2" "D9" "FF" ;;
        6) set_fuse_confirm "16MHz кварц" "F7" "D9" "FF" ;;
        7) set_fuse_confirm "20MHz кварц" "F7" "D9" "FF" ;;
        8) set_fuse_confirm "Заводские" "62" "D9" "FF" ;;
        9) set_fuse_confirm "BOD 2.7V (efuse FD)" "F7" "D9" "FD" ;;
        0) break ;;
        *) sleep 1 ;;
    esac
done
