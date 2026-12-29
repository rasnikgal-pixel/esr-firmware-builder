#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"

source "$HOME/esr_project/project_context.sh"
DST=$(esr_project_dir) || exit 1
BACKUP_DIR="$HOME/esr_project/backups/sources_$(date +%Y%m%d_%H%M%S)"

# Возможные источники свежих исходников (проверяются по порядку)
CANDIDATES=(
    "/storage/emulated/0/Download/ESR_Project/esr_full_backup/esr_project/sources/ComponentTester-1.58"
    "/storage/emulated/0/Download/esr_full_backup/esr_project/sources/ComponentTester-1.58"
    "/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/Component_Tester_New"
    "/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/1"
)

echo -e "${CYAN}=== Обновление исходников прошивки ===${NC}"
echo ""

# 1) Найти источник
SRC=""
for c in "${CANDIDATES[@]}"; do
    if [ -f "$c/config.h" ] && [ -f "$c/Makefile" ]; then
        SRC="$c"
        break
    fi
done

if [ -z "$SRC" ]; then
    echo -e "${RED}✘ Не найден источник с config.h и Makefile${NC}"
    echo "Проверенные пути:"
    for c in "${CANDIDATES[@]}"; do echo "  - $c"; done
    read -p "Enter..."
    exit 1
fi

echo -e "${GREEN}Источник: $SRC${NC}"
echo -e "Цель:     $DST"
echo ""

# 2) Бэкап текущих исходников
if [ -d "$DST" ]; then
    mkdir -p "$BACKUP_DIR"
    cp -r "$DST"/* "$BACKUP_DIR"/ 2>/dev/null
    echo -e "${YELLOW}Бэкап текущих: $BACKUP_DIR${NC}"
fi

# 3) Очистить цель (кроме вложенных папок-архивов, если они есть)
echo -e "${YELLOW}Очистка целевой папки...${NC}"
find "$DST" -maxdepth 1 -type f \( -name "*.c" -o -name "*.h" -o -name "*.S" -o -name "Makefile*" -o -name "*.o" -o -name "*.hex" -o -name "*.eep" -o -name "*.map" -o -name "*.lss" \) -delete 2>/dev/null
rm -rf "$DST/dep" 2>/dev/null

# 4) Копировать свежие исходники
echo -e "${YELLOW}Копирование исходников...${NC}"
cp -r "$SRC"/* "$DST"/ 2>/dev/null

# 5) Проверка
if [ -f "$DST/config.h" ] && [ -f "$DST/Makefile" ]; then
    echo -e "${GREEN}✔ Исходники обновлены${NC}"
    echo "  config.h:  $(ls -la "$DST/config.h" | awk '{print $5" байт"}')"
    echo "  Makefile:  $(ls -la "$DST/Makefile" | awk '{print $5" байт"}')"
    echo "  config_328.h: $(ls -la "$DST/config_328.h" 2>/dev/null | awk '{print $5" байт"}' || echo "нет")"
else
    echo -e "${RED}✘ После копирования не найдены config.h или Makefile${NC}"
fi

echo ""
read -p "Enter..."
