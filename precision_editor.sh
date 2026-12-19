#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"
CONFIG_FILE="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/config.h"
TMP_FILE="$HOME/esr_project/temp_config.h"

prepare_file() { cp "$CONFIG_FILE" "$TMP_FILE" 2>/dev/null; sed -i "s/\r$//" "$TMP_FILE" 2>/dev/null; }
save_file() { cp "$TMP_FILE" "$CONFIG_FILE" 2>/dev/null; }

get_val() {
    prepare_file
    local var="$1"
    grep "^#define[[:space:]]*$var[[:space:]]" "$TMP_FILE" | head -n 1 | sed "s/.*[[:space:]]//" | sed "s/\/\*.*//" | tr -d ' '
}

set_val() {
    local var="$1"; local val="$2"; local desc="$3"
    prepare_file
    if grep -q "^#define[[:space:]]*$var[[:space:]]" "$TMP_FILE"; then
        sed -i "s|^#define[[:space:]]*$var[[:space:]].*|#define $var $val|" "$TMP_FILE"
        save_file
        echo -e "${GREEN}✔ $desc: $val${NC}"
    else
        echo -e "${RED}✘ $var не найден${NC}"
    fi
}

show_precision_help() {
    clear
    echo -e "${YELLOW}=========================================${NC}"
    echo -e "${CYAN}Справка по параметрам точности${NC}"
    echo -e "${YELLOW}=========================================${NC}"
    echo ""
    echo -e "${CYAN}ADC_SAMPLES${NC}"
    echo "  Число выборок АЦП на каждое измерение (1-255)."
    echo "  Больше = точнее, но медленнее. 25 — стандарт."
    echo "  Рекомендация: 50-100 для максимальной точности."
    echo ""
    echo -e "${CYAN}UREF_VCC${NC}"
    echo "  Напряжение Vcc в мВ. Измерь точным мультиметром"
    echo "  и впиши. Стандарт: 5001."
    echo ""
    echo -e "${CYAN}UREF_OFFSET${NC}"
    echo "  Смещение bandgap в мВ (-100..100)."
    echo "  Обычно 0. Подбирается после калибровки."
    echo ""
    echo -e "${CYAN}R_LOW / R_HIGH${NC}"
    echo "  Точные значения Rl (680 Ом) и Rh (470 кОм)."
    echo "  Измерь мультиметром и впиши."
    echo ""
    echo -e "${CYAN}RH_OFFSET${NC}"
    echo "  Смещение для Rh (350 Ом)."
    echo "  Если резисторы > 20 кОм врут — подбери."
    echo ""
    echo -e "${CYAN}R_ZERO${NC}"
    echo "  Сопротивление щупов (20 = 0.2 Ом)."
    echo "  Обновляется при самотесте."
    echo ""
    echo -e "${CYAN}C_ZERO${NC}"
    echo "  Ёмкость щупов (43 пФ)."
    echo "  Обновляется при самотесте."
    echo ""
    echo -e "${CYAN}CAP_FACTOR_SMALL / MID / LARGE${NC}"
    echo "  Поправки для конденсаторов (в 0.1%)."
    echo "  SMALL < 4.7 мкФ, MID 4.7-47 мкФ, LARGE > 47 мкФ."
    echo ""
    echo -e "${CYAN}CAP_DISCHARGED${NC}"
    echo "  Порог разряда конденсатора (мВ)."
    echo "  Стандарт: 2."
    echo ""
    echo -e "${CYAN}CYCLE_DELAY / CYCLE_MAX${NC}"
    echo "  Пауза между циклами (мс) и число циклов."
    echo ""
    read -p "Нажмите Enter..."
}

while true; do
    clear
    echo -e "${YELLOW}=========================================${NC}"
    echo -e "${YELLOW}   НАСТРОЙКА ТОЧНОСТИ ИЗМЕРЕНИЙ        ${NC}"
    echo -e "${YELLOW}=========================================${NC}"
    echo -e "  ADC_SAMPLES:     ${CYAN}$(get_val ADC_SAMPLES)${NC}"
    echo -e "  UREF_VCC:        ${CYAN}$(get_val UREF_VCC)${NC} мВ"
    echo -e "  UREF_OFFSET:     ${CYAN}$(get_val UREF_OFFSET)${NC} мВ"
    echo -e "  R_LOW:           ${CYAN}$(get_val R_LOW)${NC} Ом"
    echo -e "  R_HIGH:          ${CYAN}$(get_val R_HIGH)${NC} Ом"
    echo -e "  RH_OFFSET:       ${CYAN}$(get_val RH_OFFSET)${NC} Ом"
    echo -e "  R_ZERO:          ${CYAN}$(get_val R_ZERO)${NC} (×0.01 Ом)"
    echo -e "  C_ZERO:          ${CYAN}$(get_val C_ZERO)${NC} пФ"
    echo -e "  CAP_FACTOR_SMALL: ${CYAN}$(get_val CAP_FACTOR_SMALL)${NC}"
    echo -e "  CAP_FACTOR_MID:   ${CYAN}$(get_val CAP_FACTOR_MID)${NC}"
    echo -e "  CAP_FACTOR_LARGE: ${CYAN}$(get_val CAP_FACTOR_LARGE)${NC}"
    echo -e "  CAP_DISCHARGED:   ${CYAN}$(get_val CAP_DISCHARGED)${NC} мВ"
    echo -e "  CYCLE_DELAY:      ${CYAN}$(get_val CYCLE_DELAY)${NC} мс"
    echo -e "  CYCLE_MAX:        ${CYAN}$(get_val CYCLE_MAX)${NC}"
    echo "========================================="
    echo "1) ADC_SAMPLES (точность/скорость)"
    echo "2) UREF_VCC (напряжение Vcc)"
    echo "3) UREF_OFFSET (смещение bandgap)"
    echo "4) R_LOW (Rl, 680 Ом)"
    echo "5) R_HIGH (Rh, 470 кОм)"
    echo "6) RH_OFFSET (смещение Rh)"
    echo "7) R_ZERO (сопротивление щупов)"
    echo "8) C_ZERO (ёмкость щупов)"
    echo "9) CAP_FACTOR_SMALL / MID / LARGE"
    echo "10) CAP_DISCHARGED"
    echo "11) CYCLE_DELAY / CYCLE_MAX"
    echo "12) Справка по параметрам"
    echo "13) Профили точности (сохранить/загрузить)"
    echo "0) Назад"
    echo -n "Выберите действие: "
    read choice
    case $choice in
        1)
            clear; echo -n "ADC_SAMPLES (1-255, стандарт 25): "; read v
            if [[ "$v" =~ ^[0-9]+$ ]] && [ "$v" -ge 1 ] && [ "$v" -le 255 ]; then set_val "ADC_SAMPLES" "$v" "ADC_SAMPLES"; else echo -e "${RED}Неверно.${NC}"; fi; sleep 1 ;;
        2)
            clear; echo -n "UREF_VCC (мВ, стандарт 5001): "; read v
            if [[ "$v" =~ ^[0-9]+$ ]]; then set_val "UREF_VCC" "$v" "UREF_VCC"; else echo -e "${RED}Неверно.${NC}"; fi; sleep 1 ;;
        3)
            clear; echo -n "UREF_OFFSET (-100..100, стандарт 0): "; read v
            if [[ "$v" =~ ^-?[0-9]+$ ]]; then set_val "UREF_OFFSET" "$v" "UREF_OFFSET"; else echo -e "${RED}Неверно.${NC}"; fi; sleep 1 ;;
        4)
            clear; echo -n "R_LOW (Ом, стандарт 680): "; read v
            if [[ "$v" =~ ^[0-9]+$ ]]; then set_val "R_LOW" "$v" "R_LOW"; else echo -e "${RED}Неверно.${NC}"; fi; sleep 1 ;;
        5)
            clear; echo -n "R_HIGH (Ом, стандарт 470000): "; read v
            if [[ "$v" =~ ^[0-9]+$ ]]; then set_val "R_HIGH" "$v" "R_HIGH"; else echo -e "${RED}Неверно.${NC}"; fi; sleep 1 ;;
        6)
            clear; echo -n "RH_OFFSET (Ом, стандарт 350): "; read v
            if [[ "$v" =~ ^[0-9]+$ ]]; then set_val "RH_OFFSET" "$v" "RH_OFFSET"; else echo -e "${RED}Неверно.${NC}"; fi; sleep 1 ;;
        7)
            clear; echo -n "R_ZERO (×0.01 Ом, стандарт 20): "; read v
            if [[ "$v" =~ ^[0-9]+$ ]]; then set_val "R_ZERO" "$v" "R_ZERO"; else echo -e "${RED}Неверно.${NC}"; fi; sleep 1 ;;
        8)
            clear; echo -n "C_ZERO (пФ, стандарт 43): "; read v
            if [[ "$v" =~ ^[0-9]+$ ]]; then set_val "C_ZERO" "$v" "C_ZERO"; else echo -e "${RED}Неверно.${NC}"; fi; sleep 1 ;;
        9)
            clear
            echo -n "CAP_FACTOR_SMALL (0.1%, стандарт 0): "; read v1
            echo -n "CAP_FACTOR_MID (-40 = -4.0%, стандарт -40): "; read v2
            echo -n "CAP_FACTOR_LARGE (-90 = -9.0%, стандарт -90): "; read v3
            if [[ "$v1" =~ ^-?[0-9]+$ ]]; then set_val "CAP_FACTOR_SMALL" "$v1" "CAP_FACTOR_SMALL"; fi
            if [[ "$v2" =~ ^-?[0-9]+$ ]]; then set_val "CAP_FACTOR_MID" "$v2" "CAP_FACTOR_MID"; fi
            if [[ "$v3" =~ ^-?[0-9]+$ ]]; then set_val "CAP_FACTOR_LARGE" "$v3" "CAP_FACTOR_LARGE"; fi
            sleep 1 ;;
        10)
            clear; echo -n "CAP_DISCHARGED (мВ, стандарт 2): "; read v
            if [[ "$v" =~ ^[0-9]+$ ]]; then set_val "CAP_DISCHARGED" "$v" "CAP_DISCHARGED"; else echo -e "${RED}Неверно.${NC}"; fi; sleep 1 ;;
        11)
            clear; echo -n "CYCLE_DELAY (мс, стандарт 3000): "; read v1
            echo -n "CYCLE_MAX (стандарт 5): "; read v2
            if [[ "$v1" =~ ^[0-9]+$ ]]; then set_val "CYCLE_DELAY" "$v1" "CYCLE_DELAY"; fi
            if [[ "$v2" =~ ^[0-9]+$ ]]; then set_val "CYCLE_MAX" "$v2" "CYCLE_MAX"; fi
            sleep 1 ;;
        12) ~/esr_project/help_precision.sh ;;
        13) ~/esr_project/precision_profiles.sh ;;
        0) break ;;
        *) sleep 1 ;;
    esac
done
