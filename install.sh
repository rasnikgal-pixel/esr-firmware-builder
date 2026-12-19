#!/data/data/com.termux/files/usr/bin/bash
set -e

REPO="https://github.com/rasnikgal-pixel/esr-firmware-builder.git"
INSTALL_DIR="$HOME/esr_project"
SRC_DIR="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58"

GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"

echo -e "${CYAN}=== ESR Firmware Builder: автоустановка ===${NC}"
echo ""

# 1) proot-distro
if ! command -v proot-distro &>/dev/null; then
    echo -e "${YELLOW}Установка proot-distro...${NC}"
    pkg install -y proot-distro
fi

# 2) Debian (проверяем через login, а не list)
if ! proot-distro login debian -- true 2>/dev/null; then
    echo -e "${YELLOW}Установка Debian...${NC}"
    proot-distro install debian
else
    echo -e "${GREEN}✔ Debian уже установлен${NC}"
fi

# 3) Инструменты в Debian
echo -e "${YELLOW}Установка avrdude, make, gcc-avr, avr-libc...${NC}"
proot-distro login debian -- bash -c "apt update && apt install -y avrdude make gcc-avr avr-libc"

# 4) Клонирование репозитория
if [ -d "$INSTALL_DIR/.git" ]; then
    echo -e "${YELLOW}Обновление репозитория...${NC}"
    cd "$INSTALL_DIR" && git pull
else
    echo -e "${YELLOW}Клонирование репозитория...${NC}"
    git clone "$REPO" "$INSTALL_DIR"
fi

# 5) Копирование исходников (только корневые .c/.h/Makefile, без дубликатов)
echo -e "${YELLOW}Копирование исходников...${NC}"
mkdir -p "$SRC_DIR"
cp "$INSTALL_DIR"/sources/ComponentTester-1.58/*.c "$SRC_DIR"/ 2>/dev/null
cp "$INSTALL_DIR"/sources/ComponentTester-1.58/*.h "$SRC_DIR"/ 2>/dev/null
cp "$INSTALL_DIR"/sources/ComponentTester-1.58/Makefile "$SRC_DIR"/ 2>/dev/null
cp "$INSTALL_DIR"/sources/ComponentTester-1.58/*.S "$SRC_DIR"/ 2>/dev/null
cp -r "$INSTALL_DIR"/sources/ComponentTester-1.58/bitmaps "$SRC_DIR"/ 2>/dev/null
cp -r "$INSTALL_DIR"/sources/ComponentTester-1.58/dep "$SRC_DIR"/ 2>/dev/null

# 6) Права и автозапуск
echo -e "${YELLOW}Настройка прав и автозапуска...${NC}"
chmod +x "$INSTALL_DIR"/*.sh 2>/dev/null
grep -q "esr_project/menu.sh" "$HOME/.bashrc" 2>/dev/null || echo '~/esr_project/menu.sh' >> "$HOME/.bashrc"

# 7) Запуск
echo ""
echo -e "${GREEN}✔ Установка завершена. Запуск меню...${NC}"
sleep 1
bash "$INSTALL_DIR/menu.sh"
