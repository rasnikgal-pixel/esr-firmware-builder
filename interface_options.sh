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
source ~/esr_project/help_interface.sh
while true; do
    clear
    echo -e "${YELLOW}=========================================${NC}"
    echo -e "${YELLOW}   НАСТРОЙКИ ИНТЕРФЕЙСА                 ${NC}"
    echo -e "${YELLOW}=========================================${NC}"
    echo "1) Подсказки клавиш (UI_KEY_HINTS) $(get_status UI_KEY_HINTS)"
    echo "2) Иконка батареи (UI_BATTERY) $(get_status UI_BATTERY)"
    echo "3) Батарея в последней строке (UI_BATTERY_LASTLINE) $(get_status UI_BATTERY_LASTLINE)"
    echo "4) Выравнивание по центру (UI_CENTER_ALIGN) $(get_status UI_CENTER_ALIGN)"
    echo "5) Постраничный тест (UI_TEST_PAGEMODE) $(get_status UI_TEST_PAGEMODE)"
    echo "6) Альт. вывод пинов (UI_PINOUT_ALT) $(get_status UI_PINOUT_ALT)"
    echo "7) Без текстовых пинов (UI_NO_TEXTPINOUT) $(get_status UI_NO_TEXTPINOUT)"
    echo "8) Без вывода диода тела (UI_NO_BODYDIODE_TEXTPINOUT) $(get_status UI_NO_BODYDIODE_TEXTPINOUT)"
    echo "9) Инверт. номера щупов (UI_PROBE_REVERSED) $(get_status UI_PROBE_REVERSED)"
    echo "10) Знак вопроса при ошибке (UI_QUESTION_MARK) $(get_status UI_QUESTION_MARK)"
    echo "11) Символ стабилитрона (UI_ZENER_DIODE) $(get_status UI_ZENER_DIODE)"
    echo "12) Символ кварца (UI_QUARTZ_CRYSTAL) $(get_status UI_QUARTZ_CRYSTAL)"
    echo "13) Символ OneWire (UI_ONEWIRE) $(get_status UI_ONEWIRE)"
    echo "14) Меню страницами (UI_MENU_PAGEMODE) $(get_status UI_MENU_PAGEMODE)"
    echo "15) Цветные заголовки (UI_COLORED_TITLES) $(get_status UI_COLORED_TITLES)"
    echo "16) Цветные значения (UI_COLORED_VALUES) $(get_status UI_COLORED_VALUES)"
    echo "17) Цветной курсор (UI_COLORED_CURSOR) $(get_status UI_COLORED_CURSOR)"
    echo "18) Инверт цветов LCD (UI_INVERT) $(get_status UI_INVERT)"
    echo "19) Заставка 4PDA (UI_SPLASH_4PDA) $(get_status UI_SPLASH_4PDA)"
    echo "20) Центрирование (UI_CENTER_ALIGN) $(get_status UI_CENTER_ALIGN)"
    echo "0) Назад"
    echo -n "Выберите действие: "
    read choice
    if [[ "$choice" =~ ^([0-9]+)\?$ ]]; then show_interface_help "${BASH_REMATCH[1]}"; continue; fi
    case $choice in
        1) toggle_define "UI_KEY_HINTS" "Подсказки"; sleep 1 ;;
        2) toggle_define "UI_BATTERY" "Иконка батареи"; sleep 1 ;;
        3) toggle_define "UI_BATTERY_LASTLINE" "Батарея в строке"; sleep 1 ;;
        4) toggle_define "UI_CENTER_ALIGN" "Центрирование"; sleep 1 ;;
        5) toggle_define "UI_TEST_PAGEMODE" "Постраничный тест"; sleep 1 ;;
        6) toggle_define "UI_PINOUT_ALT" "Альт. пины"; sleep 1 ;;
        7) toggle_define "UI_NO_TEXTPINOUT" "Без текста пинов"; sleep 1 ;;
        8) toggle_define "UI_NO_BODYDIODE_TEXTPINOUT" "Без диода тела"; sleep 1 ;;
        9) toggle_define "UI_PROBE_REVERSED" "Инверт. щупы"; sleep 1 ;;
        10) toggle_define "UI_QUESTION_MARK" "Знак вопроса"; sleep 1 ;;
        11) toggle_define "UI_ZENER_DIODE" "Символ стабилитрона"; sleep 1 ;;
        12) toggle_define "UI_QUARTZ_CRYSTAL" "Символ кварца"; sleep 1 ;;
        13) toggle_define "UI_ONEWIRE" "Символ OneWire"; sleep 1 ;;
        14) toggle_define "UI_MENU_PAGEMODE" "Меню страницами"; sleep 1 ;;
        15) toggle_define "UI_COLORED_TITLES" "Цветные заголовки"; sleep 1 ;;
        16) toggle_define "UI_COLORED_VALUES" "Цветные значения"; sleep 1 ;;
        17) toggle_define "UI_COLORED_CURSOR" "Цветной курсор"; sleep 1 ;;
        18) toggle_define "UI_INVERT" "Инверт цветов LCD"; sleep 1 ;;
        19) toggle_define "UI_SPLASH_4PDA" "Заставка 4PDA"; sleep 1 ;;
        20) toggle_define "UI_CENTER_ALIGN" "Центрирование"; sleep 1 ;;
        0) break ;;
        *) sleep 1 ;;
    esac
done
