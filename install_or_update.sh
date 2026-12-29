#!/data/data/com.termux/files/usr/bin/bash
# Универсальный установщик/обновлятор ESR Firmware Builder
# Использование:
#   bash install_or_update.sh            — проверит и установит/обновит
#   bash install_or_update.sh --force    — принудительно переустановить

GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"
FORCE=0
[ "$1" == "--force" ] && FORCE=1

echo -e "${CYAN}=== ESR Firmware Builder: установка / обновление ===${NC}"
echo ""

# Доступ к Download нужен для чтения архива — проверяем ДО любых действий.
if ! command -v termux-setup-storage >/dev/null 2>&1; then
    echo "✘ Не найдена команда termux-setup-storage. Установите актуальный Termux."
    exit 1
fi
termux-setup-storage
echo "Разрешите Termux доступ к файлам в окне Android."
storage_ok=0
for attempt in $(seq 1 30); do
    if [ -d "$HOME/storage/shared" ] && [ -r "/storage/emulated/0/Download" ]; then
        storage_ok=1
        break
    fi
    sleep 1
done
if [ "$storage_ok" -ne 1 ]; then
    echo "✘ Нет доступа к Download. Разрешите доступ Termux в настройках Android и повторите."
    exit 1
fi
echo "✔ Доступ к Download есть."

# 1) Проверяем, есть ли уже установка
if [ -d "$HOME/esr_project" ] && [ -f "$HOME/esr_project/menu.sh" ]; then
    OLD_VER=$(cat "$HOME/esr_project/version.txt" 2>/dev/null || echo "неизвестно")
    echo -e "${YELLOW}Найдена установка: версия $OLD_VER${NC}"
    if [ $FORCE -eq 0 ]; then
        read -p "Обновить? (y/n): " ans
        [ "$ans" != "y" ] && { echo "Отмена."; exit 0; }
    fi
    # Бэкап текущих настроек
    BK="$HOME/esr_project/backups/pre_update_$(date +%Y%m%d_%H%M%S)"
    mkdir -p "$BK"
    cp -r "$HOME/esr_project"/*.sh "$BK/" 2>/dev/null
    cp "$HOME/esr_project/version.txt" "$BK/" 2>/dev/null
    echo -e "${GREEN}✔ Бэкап текущих скриптов: $BK${NC}"
else
    echo -e "${YELLOW}Установка не найдена — будет выполнена первичная установка.${NC}"
fi

# 2) Проверяем архив
ARCHIVE="/storage/emulated/0/Download/esr_full_backup.tar.gz"
if [ ! -f "$ARCHIVE" ]; then
    echo -e "${RED}✘ Архив не найден: $ARCHIVE${NC}"
    echo "Сначала создайте архив (make_backup.sh) или положите файл в Download."
    exit 1
fi

# 3) Распаковка
echo -e "${YELLOW}Распаковка архива...${NC}"
cd "$HOME"
tar -xzf "$ARCHIVE" || { echo -e "${RED}✘ Ошибка распаковки${NC}"; exit 1; }

# 4) Проверяем, что появилось
if [ -d "$HOME/esr_project" ]; then
    echo -e "${GREEN}✔ Файлы установлены в $HOME/esr_project${NC}"
else
    echo -e "${RED}✘ После распаковки нет $HOME/esr_project${NC}"
    exit 1
fi

chmod +x "$HOME/esr_project"/*.sh 2>/dev/null

# 5) Автозапуск в .bashrc
if ! grep -q "esr_project/menu.sh" "$HOME/.bashrc" 2>/dev/null; then
    echo '~/esr_project/menu.sh' >> "$HOME/.bashrc"
    echo -e "${GREEN}✔ Автозапуск меню добавлен в ~/.bashrc${NC}"
fi

NEW_VER=$(cat "$HOME/esr_project/version.txt" 2>/dev/null || echo "?")
echo ""
echo -e "${GREEN}=== Готово! Версия: $NEW_VER ===${NC}"
echo "Закройте и откройте Termux — меню запустится автоматически."
echo "Или запустите вручную: ~/esr_project/menu.sh"
