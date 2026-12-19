#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"
CONFIG_FILE="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/config.h"
PROF_DIR="$HOME/esr_project/profiles/precision"

mkdir -p "$PROF_DIR"

get_val() {
    grep "^#define[[:space:]]*$1[[:space:]]" "$CONFIG_FILE" | head -n 1 | sed "s/.*[[:space:]]//" | sed "s/\/\*.*//" | tr -d ' '
}

save_profile() {
    local name="$1"
    local f="$PROF_DIR/${name}.conf"
    > "$f"
    for var in ADC_SAMPLES UREF_VCC UREF_OFFSET R_LOW R_HIGH RH_OFFSET R_ZERO C_ZERO CAP_FACTOR_SMALL CAP_FACTOR_MID CAP_FACTOR_LARGE CAP_DISCHARGED CYCLE_DELAY CYCLE_MAX; do
        echo "$var=$(get_val $var)" >> "$f"
    done
    echo -e "${GREEN}✔ Профиль '$name' сохранён в $f${NC}"
}

load_profile() {
    local name="$1"
    local f="$PROF_DIR/${name}.conf"
    if [ ! -f "$f" ]; then
        echo -e "${RED}✘ Профиль '$name' не найден${NC}"
        return 1
    fi
    while IFS='=' read -r var val; do
        if [ -n "$var" ] && [ -n "$val" ]; then
            sed -i "s|^#define[[:space:]]*$var[[:space:]].*|#define $var $val|" "$CONFIG_FILE"
        fi
    done < "$f"
    echo -e "${GREEN}✔ Профиль '$name' загружен${NC}"
}

while true; do
    clear
    echo -e "${YELLOW}=== ПРОФИЛИ ТОЧНОСТИ ===${NC}"
    echo ""
    echo "Доступные профили:"
    ls "$PROF_DIR"/*.conf 2>/dev/null | sed 's|.*/||;s|\.conf||' | sed 's/^/  - /'
    echo ""
    echo "1) Сохранить текущие настройки как профиль"
    echo "2) Загрузить профиль"
    echo "3) Удалить профиль"
    echo "0) Назад"
    echo -n "Выберите действие: "
    read c
    case $c in
        1)
            echo -n "Имя профиля (например, max_precision): "; read name
            if [ -n "$name" ]; then save_profile "$name"; fi
            sleep 2 ;;
        2)
            echo -n "Имя профиля: "; read name
            if [ -n "$name" ]; then load_profile "$name"; fi
            sleep 2 ;;
        3)
            echo -n "Имя профиля для удаления: "; read name
            if [ -f "$PROF_DIR/${name}.conf" ]; then
                rm "$PROF_DIR/${name}.conf"
                echo -e "${RED}✔ Профиль '$name' удалён${NC}"
            else
                echo -e "${RED}✘ Профиль не найден${NC}"
            fi
            sleep 2 ;;
        0) break ;;
        *) sleep 1 ;;
    esac
done
