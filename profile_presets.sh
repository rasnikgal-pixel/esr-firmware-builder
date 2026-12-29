#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; NC="\033[0m"
source "$HOME/esr_project/project_context.sh"
BASE=$(esr_project_dir) || exit 1
CFG="$BASE/config.h"
[[ -f "$CFG" ]] || { echo "config.h не найден: $CFG"; exit 1; }

on()  { sed -i -E "s@^//[[:space:]]*#define[[:space:]]+$1([^A-Za-z0-9_].*)?@#define $1\\1@" "$CFG"; }
off() { sed -i -E "s@^#define[[:space:]]+$1([^A-Za-z0-9_].*)?@//#define $1\\1@" "$CFG"; }
ALL_OPTS="SW_ESR SW_ESR_TOOL SW_OLD_ESR SW_UJT SW_SCHOTTKY_BJT SW_C_BE SW_CAP_LEAKAGE SW_R_E24_5_T SW_INDUCTOR SW_CONTINUITY_CHECK SW_SELFTEST SW_SYMBOLS SW_METER_5VDC HW_LC_METER HW_FREQ_COUNTER_BASIC HW_FREQ_COUNTER_EXT HW_RING_TESTER HW_IR_RECEIVER HW_LOGIC_PROBE HW_BUZZER SW_PWM_SIMPLE SW_PWM_PLUS SW_OPTO_COUPLER SW_PHOTODIODE SW_DIODE_LED"
cat1="SW_UJT SW_SCHOTTKY_BJT SW_C_BE"; cat2="SW_C_BE SW_CAP_LEAKAGE"; cat3="SW_R_E24_5_T"
cat4="SW_ESR SW_ESR_TOOL"; cat5="SW_INDUCTOR HW_LC_METER"; cat6="SW_METER_5VDC"
cat7="HW_FREQ_COUNTER_EXT"; cat8="SW_PWM_SIMPLE SW_PWM_PLUS"; cat9="HW_RING_TESTER"
cat10="SW_CONTINUITY_CHECK HW_LOGIC_PROBE"; cat11="SW_OPTO_COUPLER SW_PHOTODIODE SW_DIODE_LED"
echo -e "${YELLOW}=== ГОТОВЫЕ ПРОФИЛИ ===${NC}"
echo "1) Транзисторы"; echo "2) Конденсаторы"; echo "3) Резисторы"; echo "4) ESR"
echo "5) Индуктивность/LC"; echo "6) Вольтметр"; echo "7) Частотомер"; echo "8) ШИМ"
echo "9) Геркон/звонок"; echo "10) Прозвонка + логический пробник"; echo "11) Оптопары/диоды"
echo "0) Всё выключено"; echo "q) Назад"
read -r -p "Выбор (можно несколько через пробел): " sel
[[ "$sel" == q || -z "$sel" ]] && exit 0
chosen=""
for n in $sel; do
 case $n in
  1) chosen="$chosen $cat1";; 2) chosen="$chosen $cat2";; 3) chosen="$chosen $cat3";;
  4) chosen="$chosen $cat4";; 5) chosen="$chosen $cat5";; 6) chosen="$chosen $cat6";;
  7) chosen="$chosen $cat7";; 8) chosen="$chosen $cat8";; 9) chosen="$chosen $cat9";;
  10) chosen="$chosen $cat10";; 11) chosen="$chosen $cat11";; 0) chosen="";;
  *) echo -e "${RED}Неизвестный пункт: $n${NC}"; exit 1;;
 esac
done
keep=" $chosen "
for o in $ALL_OPTS; do [[ "$keep" == *" $o "* ]] && on "$o" || off "$o"; done
echo -e "${GREEN}✔ Применено к $BASE: $sel${NC}"
read -p "Нажмите Enter..."
