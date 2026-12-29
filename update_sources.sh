#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"

source "$HOME/esr_project/project_context.sh"
DST=$(esr_project_dir) || exit 1
BACKUP_ROOT="$HOME/esr_project/backups"
STAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="$BACKUP_ROOT/sources_$STAMP"
PARENT=$(dirname "$DST")
STAGE="$PARENT/.esr_sources_stage_$STAMP"
OLD="$PARENT/.esr_sources_old_$STAMP"
cleanup() {
    [ ! -d "$STAGE" ] || rm -rf "$STAGE"
    if [ -d "$OLD" ] && [ ! -d "$DST" ]; then mv "$OLD" "$DST"; fi
}
trap cleanup EXIT

CANDIDATES=(
    "/storage/emulated/0/Download/ESR_Project/esr_full_backup/esr_project/sources/ComponentTester-1.58"
    "/storage/emulated/0/Download/esr_full_backup/esr_project/sources/ComponentTester-1.58"
    "/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/Component_Tester_New"
    "/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/1"
)
SRC=""
for c in "${CANDIDATES[@]}"; do
    if [ -f "$c/config.h" ] && [ -f "$c/Makefile" ] && [ -f "$c/config_328.h" ] && [ -f "$c/config_644.h" ] && [ -f "$c/config_1280.h" ]; then
        SRC="$c"; break
    fi
done
if [ -z "$SRC" ]; then
    echo -e "${RED}✘ Не найден полный источник (нужны config.h, Makefile и три MCU-конфига). Цель не изменена.${NC}"
    exit 1
fi

echo -e "${CYAN}Источник: $SRC${NC}"
echo -e "Цель: $DST"
mkdir -p "$PARENT" "$BACKUP_ROOT"
mkdir -p "$STAGE"
cp -a "$SRC"/. "$STAGE"/
for f in config.h Makefile config_328.h config_644.h config_1280.h; do
    [ -s "$STAGE/$f" ] || { echo -e "${RED}✘ Проверка $f не пройдена. Цель не изменена.${NC}"; exit 1; }
done

mkdir -p "$BACKUP_DIR"
cp -a "$DST"/. "$BACKUP_DIR"/
echo -e "${YELLOW}Резервная копия: $BACKUP_DIR${NC}"

# Swap only after staging and validation. Roll back automatically if final move fails.
mv "$DST" "$OLD"
if mv "$STAGE" "$DST"; then
    rm -rf "$OLD"
    echo -e "${GREEN}✔ Исходники обновлены безопасной заменой.${NC}"
    echo "  config.h: $(wc -c < "$DST/config.h") байт"
    echo "  Makefile: $(wc -c < "$DST/Makefile") байт"
    echo "  Конфиги MCU: config_328.h, config_644.h, config_1280.h"
else
    mv "$OLD" "$DST"
    echo -e "${RED}✘ Не удалось установить подготовленные исходники. Старая папка восстановлена.${NC}"
    exit 1
fi
trap - EXIT
