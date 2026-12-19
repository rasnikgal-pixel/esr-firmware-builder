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
source ~/esr_project/help_hardware.sh
while true; do
    clear
    echo -e "${YELLOW}=========================================${NC}"
    echo -e "${YELLOW}   АППАРАТНЫЕ ОПЦИИ                     ${NC}"
    echo -e "${YELLOW}=========================================${NC}"
    echo "1) Кнопки больше/меньше (HW_INCDEC_KEYS) $(get_status HW_INCDEC_KEYS)"
    echo "2) Внешняя опора 2.5В (HW_REF25) $(get_status HW_REF25)"
    echo "3) Реле разряда (HW_DISCHARGE_RELAY) $(get_status HW_DISCHARGE_RELAY)"
    echo "4) Фикс. конденсатор калибровки (HW_ADJUST_CAP) $(get_status HW_ADJUST_CAP)"
    echo "5) LC-метр (HW_LC_METER) $(get_status HW_LC_METER)"
    echo "6) Звон-тестер (HW_RING_TESTER) $(get_status HW_RING_TESTER)"
    echo "7) Счётчик событий (HW_EVENT_COUNTER) $(get_status HW_EVENT_COUNTER)"
    echo "8) Триггер счётчика (EVENT_COUNTER_TRIGGER_OUT) $(get_status EVENT_COUNTER_TRIGGER_OUT)"
    echo "9) Фикс. ИК-приёмник (HW_IR_RECEIVER) $(get_status HW_IR_RECEIVER)"
    echo "10) ИК-передатчик (SW_IR_TRANSMITTER) $(get_status SW_IR_TRANSMITTER)"
    echo "11) Доп. протоколы ИК (SW_IR_RX_EXTRA) $(get_status SW_IR_RX_EXTRA)"
    echo "12) Альт. задержка ИК (SW_IR_TX_ALTDELAY) $(get_status SW_IR_TX_ALTDELAY)"
    echo "0) Назад"
    echo -n "Выберите действие: "
    read choice
    if [[ "$choice" =~ ^([0-9]+)\?$ ]]; then show_hardware_help "${BASH_REMATCH[1]}"; continue; fi
    case $choice in
        1) toggle_define "HW_INCDEC_KEYS" "Кнопки"; sleep 1 ;;
        2) toggle_define "HW_REF25" "Опора 2.5В"; sleep 1 ;;
        3) toggle_define "HW_DISCHARGE_RELAY" "Реле разряда"; sleep 1 ;;
        4) toggle_define "HW_ADJUST_CAP" "Конденсатор калибровки"; sleep 1 ;;
        5) toggle_define "HW_LC_METER" "LC-метр"; sleep 1 ;;
        6) toggle_define "HW_RING_TESTER" "Звон-тестер"; sleep 1 ;;
        7) toggle_define "HW_EVENT_COUNTER" "Счётчик событий"; sleep 1 ;;
        8) toggle_define "EVENT_COUNTER_TRIGGER_OUT" "Триггер"; sleep 1 ;;
        9) toggle_define "HW_IR_RECEIVER" "ИК-приёмник"; sleep 1 ;;
        10) toggle_define "SW_IR_TRANSMITTER" "ИК-передатчик"; sleep 1 ;;
        11) toggle_define "SW_IR_RX_EXTRA" "Доп. протоколы ИК"; sleep 1 ;;
        12) toggle_define "SW_IR_TX_ALTDELAY" "Альт. задержка ИК"; sleep 1 ;;
        0) break ;;
        *) sleep 1 ;;
    esac
done
