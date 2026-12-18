#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"
ARCHIVE="/storage/emulated/0/Download/esr_full_backup.tar.gz"

echo -e "${CYAN}=== Создание полного бэкапа ESR Firmware Builder ===${NC}"

if [ ! -d "$HOME/esr_project" ]; then
    echo -e "${RED}✘ $HOME/esr_project не найден${NC}"; exit 1
fi

# Создаём временную папку для архива
TMP=$(mktemp -d)
mkdir -p "$TMP/esr_project"
cp -r "$HOME/esr_project"/* "$TMP/esr_project/" 2>/dev/null
# Убираем backups и мусор из архива
rm -rf "$TMP/esr_project/backups"/* 2>/dev/null
rm -rf "$TMP/esr_project/tmp_config"*.h "$TMP/esr_project/temp_config"*.h 2>/dev/null

# Упаковываем
tar -czf "$ARCHIVE" -C "$TMP" esr_project
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✔ Архив создан: $ARCHIVE${NC}"
    echo "  Размер: $(du -h "$ARCHIVE" | cut -f1)"
else
    echo -e "${RED}✘ Ошибка создания архива${NC}"
fi

rm -rf "$TMP"
read -p "Enter..."
