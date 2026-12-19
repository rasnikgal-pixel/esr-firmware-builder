#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"

REPO_URL="https://github.com/rasnikgal-pixel/esr-firmware-builder.git"
REMOTE_VERSION_URL="https://raw.githubusercontent.com/rasnikgal-pixel/esr-firmware-builder/main/version.txt"
LOCAL_VERSION_FILE="$HOME/esr_project/version.txt"
INSTALL_DIR="$HOME/esr_project"

# 1) Локальная версия
LOCAL_VER=$(cat "$LOCAL_VERSION_FILE" 2>/dev/null || echo "0")
[ -z "$LOCAL_VER" ] && LOCAL_VER="0"

# 2) Удалённая версия (с таймаутом 5 сек, без вывода ошибок)
REMOTE_VER=$(curl -s --max-time 5 -L "$REMOTE_VERSION_URL" 2>/dev/null | head -1 | tr -d '\r\n ')
[ -z "$REMOTE_VER" ] && REMOTE_VER=""

# 3) Если не удалось получить — пропускаем
if [ -z "$REMOTE_VER" ]; then
    echo -e "${YELLOW}⚠ Не удалось проверить обновления (нет интернета или GitHub недоступен)${NC}"
    sleep 1
    return 0 2>/dev/null || exit 0
fi

# 4) Сравнение версий (числовое, с точкой)
if [ "$REMOTE_VER" == "$LOCAL_VER" ] || \
   [ "$(printf '%s\n' "$LOCAL_VER" "$REMOTE_VER" | sort -V | tail -1)" == "$LOCAL_VER" ]; then
    # Версия не новее — ничего не делаем
    return 0 2>/dev/null || exit 0
fi

# 5) Есть новая версия
echo -e "${CYAN}=========================================${NC}"
echo -e "${CYAN}   ДОСТУПНО ОБНОВЛЕНИЕ${NC}"
echo -e "${CYAN}=========================================${NC}"
echo -e "  Локальная версия: ${YELLOW}$LOCAL_VER${NC}"
echo -e "  Новая версия:     ${GREEN}$REMOTE_VER${NC}"
echo ""
read -p "Обновить сейчас? (y/n): " ans
[ "$ans" != "y" ] && return 0 2>/dev/null || exit 0

# 6) Обновление
echo -e "${YELLOW}Обновление...${NC}"
if [ -d "$INSTALL_DIR/.git" ]; then
    cd "$INSTALL_DIR" && git pull --rebase --autostash 2>&1 | tail -n 10
else
    echo -e "${RED}✘ $INSTALL_DIR не git-репозиторий — обновление невозможно${NC}"
    read -p "Enter..."
    return 0 2>/dev/null || exit 0
fi

echo ""
echo -e "${GREEN}✔ Файлы обновлены. Перезапуск Termux через 3 секунды...${NC}"
sleep 3

# 7) Перезапуск Termux
# Вариант 1: через am (Android)
am start -n com.termux/.app.TermuxActivity 2>/dev/null || \
am start -n com.termux/.TermuxActivity 2>/dev/null || \
# Вариант 2: убить процесс Termux — Android сам перезапустит
pkill -f com.termux 2>/dev/null

# 8) Если am не сработал — просто выйти (пользователь перезапустит вручную)
exit 0
