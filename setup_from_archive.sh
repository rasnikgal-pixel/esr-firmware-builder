#!/data/data/com.termux/files/usr/bin/bash
set -e
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"
echo -e "${CYAN}=== УСТАНОВКА ESR FIRMWARE BUILDER ===${NC}"

echo -e "${YELLOW}[1/7] Обновление Termux...${NC}"
pkg update -y && pkg upgrade -y

echo -e "${YELLOW}[2/7] Восстановление пакетов из списка...${NC}"
if [ -f "$HOME/esr_project/packages.txt" ]; then
    xargs -0 apt install -y < <(tr "\n" "\0" < "$HOME/esr_project/packages.txt")
else
    echo -e "${RED}✘ packages.txt не найден, пропускаем.${NC}"
fi

echo -e "${YELLOW}[3/7] Запрос доступа к памяти...${NC}"
termux-setup-storage
sleep 2

echo -e "${YELLOW}[4/7] Установка Debian...${NC}"
if ! proot-distro list 2>/dev/null | grep -q debian; then
    proot-distro install debian
fi

echo -e "${YELLOW}[5/7] Установка gcc-avr, make...${NC}"
proot-distro login debian -- bash -c "apt update && apt install -y gcc-avr binutils-avr avr-libc make git"

echo -e "${YELLOW}[6/7] Распаковка архива...${NC}"
ARCHIVE="/storage/emulated/0/Download/esr_project.tar.gz"
if [ -f "$ARCHIVE" ]; then
    tar -xzf "$ARCHIVE" -C ~/
else
    echo -e "${RED}✘ Архив не найден: $ARCHIVE${NC}"
    exit 1
fi

echo -e "${YELLOW}[7/7] Права и автозапуск...${NC}"
chmod +x ~/esr_project/*.sh 2>/dev/null || true
if ! grep -q "esr_project/menu.sh" ~/.bashrc 2>/dev/null; then
    echo "~/esr_project/menu.sh" >> ~/.bashrc
fi

echo -e "${GREEN}=== ГОТОВО! Установка завершена. ===${NC}"
echo "Закройте и откройте Termux — меню запустится автоматически."
