#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"

REMOTE_VERSION_URL="https://raw.githubusercontent.com/rasnikgal-pixel/esr-firmware-builder/main/version.txt"
LOCAL_VERSION_FILE="$HOME/esr_project/version.txt"
INSTALL_DIR="$HOME/esr-firmware-builder"

LOCAL_VER=$(head -n 1 "$LOCAL_VERSION_FILE" 2>/dev/null | tr -d '\r\n ')
[[ "$LOCAL_VER" =~ ^[0-9]+([.][0-9]+)*$ ]] || exit 0

REMOTE_RESPONSE=$(curl -fsSL --connect-timeout 3 --max-time 5 "$REMOTE_VERSION_URL" 2>/dev/null) || {
    echo -e "$YELLOW⚠ Не удалось проверить обновления (сеть/GitHub). Работа продолжается без обновления.$NC"
    exit 0
}
REMOTE_VER=$(printf '%s\n' "$REMOTE_RESPONSE" | head -n 1 | tr -d '\r\n ')
[[ "$REMOTE_VER" =~ ^[0-9]+([.][0-9]+)*$ ]] || {
    echo -e "$YELLOW⚠ GitHub вернул некорректный номер версии. Автообновление пропущено.$NC"
    exit 0
}

if [ "$(printf '%s\n' "$LOCAL_VER" "$REMOTE_VER" | sort -V | tail -n 1)" = "$LOCAL_VER" ]; then
    echo -e "$GREEN✔ Вы используете актуальную версию ($LOCAL_VER)$NC"
    exit 0
fi

echo -e "$CYAN=========================================$NC"
echo -e "$CYAN   ДОСТУПНО ОБНОВЛЕНИЕ$NC"
echo -e "$CYAN=========================================$NC"
echo -e "  Локальная версия: $YELLOW$LOCAL_VER$NC"
echo -e "  Новая версия:     $GREEN$REMOTE_VER$NC"
echo ""

if [ ! -d "$INSTALL_DIR/.git" ]; then
    echo -e "$YELLOW⚠ Репозиторий не найден; автоматическое обновление пропущено.$NC"
    exit 0
fi

echo -e "$YELLOWОбновление... $NC"
cd "$INSTALL_DIR" || exit 0
if ! git pull --ff-only 2>&1; then
    echo -e "$YELLOW⚠ Обновление не выполнено. Главное меню останется доступным.$NC"
    exit 0
fi
cp -f "$INSTALL_DIR"/*.sh "$HOME/esr_project/" 2>/dev/null || true
chmod +x "$HOME/esr_project/"*.sh 2>/dev/null || true
[ -f "$INSTALL_DIR/version.txt" ] && cp -f "$INSTALL_DIR/version.txt" "$HOME/esr_project/version.txt"

echo ""
echo -e "$GREEN✔ Файлы обновлены. Перезапуск Termux через 3 секунды... $NC"
sleep 3
am start -n com.termux/.app.TermuxActivity 2>/dev/null || am start -n com.termux/.TermuxActivity 2>/dev/null
exit 42
