#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; NC="\033[0m"
PKG_FILE="$HOME/esr_project/packages.txt"

if [ ! -f "$PKG_FILE" ]; then
    echo -e "${RED}✘ Файл packages.txt не найден!${NC}"
    exit 1
fi

echo -e "${YELLOW}Восстановление пакетов Termux...${NC}"
echo "Всего пакетов: $(wc -l < "$PKG_FILE")"

# Устанавливаем все пакеты из списка
xargs -0 apt install -y < <(tr "\n" "\0" < "$PKG_FILE")

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✔ Все пакеты установлены.${NC}"
else
    echo -e "${RED}✘ Некоторые пакеты не установились (возможно, устарели).${NC}"
fi
