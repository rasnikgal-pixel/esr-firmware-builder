#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"
DL_DIR="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58"
ARCHIVE="/storage/emulated/0/Download/esr_full_backup.tar.gz"

ISSUES=0

echo -e "${CYAN}=== Проверка окружения ===${NC}"
echo ""

# 1) Исходники
if [ -f "$DL_DIR/config.h" ] && [ -f "$DL_DIR/Makefile" ]; then
    echo -e "${GREEN}✔ Исходники ComponentTester-1.58 на месте${NC}"
else
    echo -e "${RED}✘ Исходники не найдены в $DL_DIR${NC}"
    ISSUES=$((ISSUES+1))
    read -p "Восстановить из архива? (y/n): " ans
    if [ "$ans" == "y" ] && [ -f "$ARCHIVE" ]; then
        mkdir -p "$DL_DIR"
        tar -xzf "$ARCHIVE" -C "$DL_DIR" 2>/dev/null
        echo -e "${GREEN}✔ Восстановлено${NC}"
    fi
fi

# 2) Debian + avr-gcc
if proot-distro login debian -- bash -c "which avr-gcc" 2>/dev/null | grep -q avr-gcc; then
    echo -e "${GREEN}✔ Debian + avr-gcc${NC}"
else
    echo -e "${RED}✘ avr-gcc не найден${NC}"
    ISSUES=$((ISSUES+1))
    read -p "Установить gcc-avr в Debian? (y/n): " ans
    if [ "$ans" == "y" ]; then
        proot-distro login debian -- bash -c "apt update && apt install -y gcc-avr binutils-avr avr-libc make" 2>&1 | tail -n 10
    fi
fi

# 3) Архив
if [ -f "$ARCHIVE" ]; then
    echo -e "${GREEN}✔ Архив esr_full_backup.tar.gz${NC}"
else
    echo -e "${YELLOW}⚠ Архив не найден (можно создать через пункт 17)${NC}"
fi

# 4) Программатор
if command -v avrdude &>/dev/null; then
    echo -e "${GREEN}✔ avrdude${NC}"
else
    echo -e "${RED}✘ avrdude не найден${NC}"
    ISSUES=$((ISSUES+1))
    read -p "Установить avrdude? (y/n): " ans
    if [ "$ans" == "y" ]; then
        pkg install -y avrdude 2>&1 | tail -n 5
    fi
fi

# 5) Скрипты
if [ -f "$HOME/esr_project/menu.sh" ]; then
    echo -e "${GREEN}✔ Скрипты на месте${NC}"
else
    echo -e "${RED}✘ menu.sh не найден${NC}"
    ISSUES=$((ISSUES+1))
fi

echo ""
if [ $ISSUES -eq 0 ]; then
    echo -e "${GREEN}✔ Всё готово к работе${NC}"
else
    echo -e "${YELLOW}⚠ Проблем: $ISSUES. Исправь перед сборкой.${NC}"
fi
echo ""
read -p "Нажмите Enter..."
