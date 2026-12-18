#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"
echo -e "${CYAN}=== ВОССТАНОВЛЕНИЕ ESR FIRMWARE BUILDER ===${NC}"

echo -e "${YELLOW}[1/6] Обновление Termux...${NC}"
pkg update -y && pkg upgrade -y

echo -e "${YELLOW}[2/6] Восстановление пакетов...${NC}"
if [ -f "packages.txt" ]; then
    xargs -0 apt install -y < <(tr "\n" "\0" < packages.txt) || true
fi

echo -e "${YELLOW}[3/6] Доступ к памяти...${NC}"
echo "y" | termux-setup-storage || true
sleep 2

echo -e "${YELLOW}[4/6] Проверка Debian...${NC}"
if [ -f "$HOME/esr_backup/.debian_installed" ]; then
    echo -e "${GREEN}✔ Debian уже установлен (маркер).${NC}"
elif proot-distro login debian -- echo "ok" 2>/dev/null | grep -q "ok"; then
    echo -e "${GREEN}✔ Debian уже установлен (проверка).${NC}"
    touch "$HOME/esr_backup/.debian_installed"
else
    echo "Установка Debian..."
    proot-distro install debian || true
    touch "$HOME/esr_backup/.debian_installed"
fi

echo -e "${YELLOW}[5/6] Установка gcc-avr...${NC}"
proot-distro login debian -- bash -c "apt update && apt install -y gcc-avr binutils-avr avr-libc make git"

echo -e "${YELLOW}[6/6] Восстановление скриптов...${NC}"
mkdir -p ~/esr_project
cp -r *.sh ~/esr_project/ 2>/dev/null || true
cp -r backups ~/esr_project/ 2>/dev/null || true
cp -r profiles ~/esr_project/ 2>/dev/null || true
cp version.txt ~/esr_project/ 2>/dev/null || true
cp log.txt ~/esr_project/ 2>/dev/null || true
chmod +x ~/esr_project/*.sh 2>/dev/null || true

if ! grep -q "esr_project/menu.sh" ~/.bashrc 2>/dev/null; then
    echo "~/esr_project/menu.sh" >> ~/.bashrc
fi

echo -e "${GREEN}=== ГОТОВО! ===${NC}"
echo "Закройте и откройте Termux — меню запустится автоматически."
