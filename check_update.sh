#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"

REPO_URL="https://github.com/rasnikgal-pixel/esr-firmware-builder.git"
API_VERSION_URL="https://api.github.com/repos/rasnikgal-pixel/esr-firmware-builder/contents/version.txt?ref=main"
LOCAL_VERSION_FILE="$HOME/esr_project/version.txt"
INSTALL_DIR="$HOME/esr-firmware-builder"

LOCAL_VER=$(cat "$LOCAL_VERSION_FILE" 2>/dev/null | head -1 | tr -d '\r\n ')
[ -z "$LOCAL_VER" ] && exit 0

# Читаем version.txt через GitHub API (без кэша)
REMOTE_VER=$(curl -s --max-time 5 -H "Accept: application/vnd.github.v3.raw" "$API_VERSION_URL" 2>/dev/null | head -1 | tr -d '\r\n ')
[ -z "$REMOTE_VER" ] && exit 0

# Сравнение версий: если локальная не меньше — выходим
if [ "$(printf '%s\n' "$LOCAL_VER" "$REMOTE_VER" | sort -V | tail -1)" == "$LOCAL_VER" ]; then
    echo -e "${GREEN}✔ Вы используете актуальную версию ($LOCAL_VER)${NC}"
    : # read removed (blocking on startup)
    exit 0
fi

echo -e "${CYAN}=========================================${NC}"
echo -e "${CYAN}   ДОСТУПНО ОБНОВЛЕНИЕ${NC}"
echo -e "${CYAN}=========================================${NC}"
echo -e "  Локальная версия: ${YELLOW}$LOCAL_VER${NC}"
echo -e "  Новая версия:     ${GREEN}$REMOTE_VER${NC}"
echo ""

echo -e "${YELLOW}Обновление...${NC}"
cd "$INSTALL_DIR" || exit 0
git pull --rebase --autostash 2>&1 | tail -n 10
cp -f "$INSTALL_DIR"/*.sh "$HOME/esr_project/" 2>/dev/null; chmod +x "$HOME/esr_project/"*.sh 2>/dev/null; cp -f "$INSTALL_DIR"/version.txt "$HOME/esr_project/version.txt" 2>/dev/null

echo ""
echo -e "${GREEN}✔ Файлы обновлены. Перезапуск Termux через 3 секунды...${NC}"
sleep 3

am start -n com.termux/.app.TermuxActivity 2>/dev/null || \
am start -n com.termux/.TermuxActivity 2>/dev/null || \
pkill -f com.termux 2>/dev/null

exit 0