#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"
CONFIG_FILE="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/config.h"
TMP_FILE="$HOME/esr_project/temp_config.h"
prepare_file() { cp "$CONFIG_FILE" "$TMP_FILE" 2>/dev/null; sed -i "s/\r$//" "$TMP_FILE" 2>/dev/null; }
save_file() { cp "$TMP_FILE" "$CONFIG_FILE" 2>/dev/null; }
get_status() {
    prepare_file
    local define_name="$1"
    if grep -q "^#define[[:space:]]*$define_name" "$TMP_FILE"; then echo -e "${GREEN}[ВКЛ]${NC}"
    elif grep -q "^//#define[[:space:]]*$define_name" "$TMP_FILE"; then echo -e "${RED}[ВЫКЛ]${NC}"
    else echo -e "${YELLOW}[НЕТ]${NC}"; fi
}
toggle_define() {
    local define_name="$1"; local description="$2"; prepare_file
    if grep -q "^#define[[:space:]]*$define_name" "$TMP_FILE"; then
        sed -i "s/^#define[[:space:]]*$define_name/\/\/#define $define_name/" "$TMP_FILE"
        save_file; echo -e "${RED}✔ $description: ВЫКЛЮЧЕНО${NC}"
    elif grep -q "^//#define[[:space:]]*$define_name" "$TMP_FILE"; then
        sed -i "s/^\/\/#define[[:space:]]*$define_name/#define $define_name/" "$TMP_FILE"
        save_file; echo -e "${GREEN}✔ $description: ВКЛЮЧЕНО${NC}"
    else echo -e "${RED}✘ $description: строка не найдена${NC}"; fi
}
source ~/esr_project/help_extra.sh
while true; do
    clear
    echo -e "${YELLOW}=========================================${NC}"
    echo -e "${YELLOW}   ДОПОЛНИТЕЛЬНЫЕ ФУНКЦИИ                 ${NC}"
    echo -e "${YELLOW}=========================================${NC}"
    echo "1) Генератор прямоуг. импульсов (SW_SQUAREWAVE) $(get_status SW_SQUAREWAVE)"
    echo "2) Инструмент ESR (SW_ESR_TOOL) $(get_status SW_ESR_TOOL)"
    echo "3) Авто-удержание (UI_AUTOHOLD) $(get_status UI_AUTOHOLD)"
    echo "4) Проверка целостности (SW_CONTINUITY_CHECK) $(get_status SW_CONTINUITY_CHECK)"
    echo "5) Утечка конденсаторов (SW_CAP_LEAKAGE) $(get_status SW_CAP_LEAKAGE)"
    echo "6) Проверка фотодиодов (SW_PHOTODIODE) $(get_status SW_PHOTODIODE)"
    echo "7) Проверка светодиодов (SW_DIODE_LED) $(get_status SW_DIODE_LED)"
    echo "8) Самотест (SW_SELFTEST) $(get_status SW_SELFTEST)"
    echo "9) Проверка DS18B20 (SW_DS18B20) $(get_status SW_DS18B20)"
    echo "10) Проверка DS18S20 (SW_DS18S20) $(get_status SW_DS18S20)"
    echo "11) Сканер OneWire (SW_ONEWIRE_SCAN) $(get_status SW_ONEWIRE_SCAN)"
    echo "12) Проверка DHT11/22 (SW_DHTXX) $(get_status SW_DHTXX)"
    echo "13) Проверка E24 (SW_R_E24_5_T) $(get_status SW_R_E24_5_T)"
    echo "14) Меню страницами (UI_MENU_PAGEMODE) $(get_status UI_MENU_PAGEMODE)"
    echo "0) Назад"
    echo -n "Выберите действие: "
    read choice
    if [[ "$choice" =~ ^([0-9]+)\?$ ]]; then show_extra_help "${BASH_REMATCH[1]}"; continue; fi
    case $choice in
        1) toggle_define "SW_SQUAREWAVE" "Прямоугольные импульсы"; sleep 1 ;;
        2) toggle_define "SW_ESR_TOOL" "Инструмент ESR"; sleep 1 ;;
        3) toggle_define "UI_AUTOHOLD" "Авто-удержание"; sleep 1 ;;
        4) toggle_define "SW_CONTINUITY_CHECK" "Проверка целостности"; sleep 1 ;;
        5) toggle_define "SW_CAP_LEAKAGE" "Утечка конденсаторов"; sleep 1 ;;
        6) toggle_define "SW_PHOTODIODE" "Фотодиоды"; sleep 1 ;;
        7) toggle_define "SW_DIODE_LED" "Светодиоды"; sleep 1 ;;
        8) toggle_define "SW_SELFTEST" "Самотест"; sleep 1 ;;
        9) toggle_define "SW_DS18B20" "DS18B20"; sleep 1 ;;
        10) toggle_define "SW_DS18S20" "DS18S20"; sleep 1 ;;
        11) toggle_define "SW_ONEWIRE_SCAN" "Сканер OneWire"; sleep 1 ;;
        12) toggle_define "SW_DHTXX" "DHT11/22"; sleep 1 ;;
        13) toggle_define "SW_R_E24_5_T" "E24 5%"; sleep 1 ;;
        14) toggle_define "UI_MENU_PAGEMODE" "Меню страницами"; sleep 1 ;;
        0) break ;;
        *) sleep 1 ;;
    esac
done
