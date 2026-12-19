#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"
BASE_DIR="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58"
EXPORT_DIR="/storage/emulated/0/Download/ESR_Exports"
mkdir -p "$EXPORT_DIR"

export_settings() {
    local name="$1"
    local archive="$EXPORT_DIR/${name}.tar.gz"
    tar -czf "$archive" -C "$BASE_DIR" config.h config_328.h config_644.h config_1280.h config_support.h colors.h Makefile 2>/dev/null
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✔ Экспорт: $archive${NC}"
        echo "  Размер: $(du -h "$archive" | cut -f1)"
    else
        echo -e "${RED}✘ Ошибка экспорта${NC}"
    fi
}

import_settings() {
    local file="$1"
    if [ ! -f "$file" ]; then
        echo -e "${RED}✘ Файл не найден: $file${NC}"
        return 1
    fi
    # Бэкап текущих
    local backup="$BASE_DIR/config_backup_$(date +%Y%m%d_%H%M%S).tar.gz"
    tar -czf "$backup" -C "$BASE_DIR" config.h config_328.h config_644.h config_1280.h config_support.h colors.h Makefile 2>/dev/null
    echo -e "${YELLOW}Бэкап текущих: $backup${NC}"
    tar -xzf "$file" -C "$BASE_DIR" 2>/dev/null
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✔ Импорт: $file${NC}"
    else
        echo -e "${RED}✘ Ошибка импорта${NC}"
    fi
}

while true; do
    clear
    echo -e "${YELLOW}=== ЭКСПОРТ / ИМПОРТ НАСТРОЕК ===${NC}"
    echo ""
    echo "Экспортированные архивы в $EXPORT_DIR:"
    ls -1 "$EXPORT_DIR"/*.tar.gz 2>/dev/null | sed 's|.*/||' | sed 's/^/  - /' || echo "  (нет)"
    echo ""
    echo "1) Экспортировать текущие настройки"
    echo "2) Импортировать настройки из архива"
    echo "0) Назад"
    echo -n "Выберите действие: "
    read c
    case $c in
        1)
            echo -n "Имя архива (без .tar.gz, например, my_t4): "; read name
            if [ -n "$name" ]; then export_settings "$name"; fi
            read -p "Enter..." ;;
        2)
            echo -n "Имя архива (без .tar.gz): "; read name
            if [ -n "$name" ]; then
                if [ -f "$EXPORT_DIR/${name}.tar.gz" ]; then
                    import_settings "$EXPORT_DIR/${name}.tar.gz"
                else
                    echo -e "${RED}✘ Архив $EXPORT_DIR/${name}.tar.gz не найден${NC}"
                fi
            fi
            read -p "Enter..." ;;
        0) break ;;
        *) sleep 1 ;;
    esac
done
