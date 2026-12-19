#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; YELLOW="\033[1;33m"; RED="\033[0;31m"; CYAN="\033[0;36m"; NC="\033[0m"
DL_DIR="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58"

make_bar() {
    local pct="$1"; local width=25
    local filled=$((pct * width / 100))
    local empty=$((width - filled))
    local bar=""
    for i in $(seq 1 $filled); do bar="${bar}█"; done
    for i in $(seq 1 $empty); do bar="${bar}░"; done
    echo -n "$bar"
}

check_size() {
    local hex="$DL_DIR/ComponentTester.hex"
    if [ ! -f "$hex" ]; then
        echo -e "${RED}✘ ComponentTester.hex не найден. Сначала собери прошивку.${NC}"
        return 1
    fi

    local mcu=$(grep "^MCU[[:space:]]*=" "$DL_DIR/Makefile" | head -n 1 | sed 's/.*=[[:space:]]*//' | tr -d '\r')
    local flash_limit=32768; local ram_limit=2048; local eeprom_limit=1024
    case "$mcu" in
        atmega328|atmega328p) flash_limit=32768; ram_limit=2048; eeprom_limit=1024 ;;
        atmega324p) flash_limit=32768; ram_limit=2048; eeprom_limit=1024 ;;
        atmega644|atmega644p) flash_limit=65536; ram_limit=4096; eeprom_limit=2048 ;;
        atmega1284|atmega1284p) flash_limit=131072; ram_limit=16384; eeprom_limit=4096 ;;
        atmega640) flash_limit=65536; ram_limit=8192; eeprom_limit=4096 ;;
        atmega1280) flash_limit=131072; ram_limit=8192; eeprom_limit=4096 ;;
        atmega2560) flash_limit=262144; ram_limit=8192; eeprom_limit=4096 ;;
    esac

    local size_out=$(proot-distro login debian -- bash -c "cd '$DL_DIR' && avr-size --format=avr --mcu=$mcu ComponentTester 2>/dev/null" | grep -E "Program:|Data:|EEPROM:")

    if [ -z "$size_out" ]; then
        echo -e "${RED}✘ Не удалось получить размер.${NC}"
        return 1
    fi

    echo -e "${CYAN}=== Размер прошивки ($mcu) ===${NC}"
    echo ""

    local prog=$(echo "$size_out" | grep "Program:" | sed 's/.*Program:[[:space:]]*//' | sed 's/ bytes.*//')
    if [ -n "$prog" ]; then
        local pct=$((prog * 100 / flash_limit))
        local free=$((flash_limit - prog))
        local color=$GREEN
        [ $pct -ge 80 ] && color=$YELLOW
        [ $pct -ge 95 ] && color=$RED
        printf "  Flash:  ${color}"; make_bar $pct; printf " %3d%%${NC}  %6d / %6d байт  свободно: %6d\n" $pct $prog $flash_limit $free
    fi

    local data=$(echo "$size_out" | grep "Data:" | sed 's/.*Data:[[:space:]]*//' | sed 's/ bytes.*//')
    if [ -n "$data" ]; then
        local pct=$((data * 100 / ram_limit))
        local free=$((ram_limit - data))
        local color=$GREEN
        [ $pct -ge 80 ] && color=$YELLOW
        [ $pct -ge 95 ] && color=$RED
        printf "  RAM:    ${color}"; make_bar $pct; printf " %3d%%${NC}  %6d / %6d байт  свободно: %6d\n" $pct $data $ram_limit $free
    fi

    local eep=$(echo "$size_out" | grep "EEPROM:" | sed 's/.*EEPROM:[[:space:]]*//' | sed 's/ bytes.*//')
    if [ -n "$eep" ]; then
        local pct=$((eep * 100 / eeprom_limit))
        local free=$((eeprom_limit - eep))
        local color=$GREEN
        [ $pct -ge 80 ] && color=$YELLOW
        [ $pct -ge 95 ] && color=$RED
        printf "  EEPROM: ${color}"; make_bar $pct; printf " %3d%%${NC}  %6d / %6d байт  свободно: %6d\n" $pct $eep $eeprom_limit $free
    fi

    echo ""
    if [ -n "$prog" ]; then
        local pct=$((prog * 100 / flash_limit))
        if [ $pct -ge 95 ]; then
            echo -e "${RED}⚠ Flash заполнен на ${pct}%. Для доработок почти нет места.${NC}"
            echo -e "${YELLOW}Рекомендуется отключить второстепенные опции.${NC}"
        elif [ $pct -ge 85 ]; then
            echo -e "${YELLOW}⚠ Flash заполнен на ${pct}%. Осталось ${free} байт — может не хватить для крупных доработок.${NC}"
        else
            echo -e "${GREEN}✔ Достаточно свободного места для доработок.${NC}"
        fi
    fi
}

check_size
