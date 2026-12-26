#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; NC="\033[0m"
BASE="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58"
CFG="$BASE/config.h"; MK="$BASE/Makefile"
[[ -f "$CFG" ]] || { echo "config.h не найден: $CFG"; exit 1; }

on()  { sed -i -E "s@^//[[:space:]]*#define[[:space:]]+$1([^A-Za-z0-9_].*)?@#define $1\1@" "$CFG"; }
off() { sed -i -E "s@^#define[[:space:]]+$1([^A-Za-z0-9_].*)?@//#define $1\1@" "$CFG"; }

ALL_OPTS="SW_ESR SW_ESR_TOOL SW_OLD_ESR SW_UJT SW_SCHOTTKY_BJT SW_C_BE SW_CAP_LEAKAGE SW_R_E24_5_T SW_INDUCTOR SW_CONTINUITY_CHECK SW_SELFTEST SW_SYMBOLS SW_METER_5VDC HW_LC_METER HW_FREQ_COUNTER_BASIC HW_FREQ_COUNTER_EXT HW_RING_TESTER HW_IR_RECEIVER HW_LOGIC_PROBE HW_BUZZER SW_PWM_SIMPLE SW_PWM_PLUS SW_IR_RECEIVER SW_OPTO_COUPLER SW_PHOTODIODE SW_DIODE_LED"

cat1="SW_UJT SW_SCHOTTKY_BJT SW_C_BE"                       # транзисторы
cat2="SW_C_BE SW_CAP_LEAKAGE"                               # конденсаторы
cat3="SW_R_E24_5_T"                                         # резисторы
cat4="SW_ESR SW_ESR_TOOL"                                   # ESR
cat5="SW_INDUCTOR HW_LC_METER"                              # индуктивность/LC
cat6="SW_METER_5VDC"                                        # вольтметр
cat7="HW_FREQ_COUNTER_EXT"                                  # частотомер
cat8="SW_PWM_SIMPLE SW_PWM_PLUS"                            # ШИМ-генератор
cat9="HW_RING_TESTER"                                       # геркон/звонок
cat10="SW_CONTINUITY_CHECK HW_LOGIC_PROBE"                  # прозвонка/лог.пробник
cat11="SW_OPTO_COUPLER SW_PHOTODIODE SW_DIODE_LED"          # оптопары/диоды

echo -e "${YELLOW}=== ГОТОВЫЕ ПРОФИЛИ (выбор через пробел: 1 3 8) ===${NC}"
echo "1) Транзисторы"
echo "2) Конденсаторы"
echo "3) Резисторы"
echo "4) ESR"
echo "5) Индуктивность/LC"
echo "6) Вольтметр"
echo "7) Частотомер"
echo "8) ШИМ-генератор"
echo "9) Геркон/звонок (RING_TESTER)"
echo "10) Прозвонка + лог.пробник"
echo "11) Оптопары/диоды"
echo "0) Всё выключено"
echo "q) Назад"
echo -n "Выбор: "; read -r sel
[[ "$sel" == "q" || -z "$sel" ]] && exit 0

chosen=""
for n in $sel; do
  case $n in
    1) chosen="$chosen $cat1" ;; 2) chosen="$chosen $cat2" ;; 3) chosen="$chosen $cat3" ;;
    4) chosen="$chosen $cat4" ;; 5) chosen="$chosen $cat5" ;; 6) chosen="$chosen $cat6" ;;
    7) chosen="$chosen $cat7" ;; 8) chosen="$chosen $cat8" ;; 9) chosen="$chosen $cat9" ;;
    10) chosen="$chosen $cat10" ;; 11) chosen="$chosen $cat11" ;;
    0) chosen="" ;; *) echo -e "${RED}Неизвестный пункт: $n${NC}" ;;
  esac
done

keep=" $chosen "
for o in $ALL_OPTS; do
  if [[ "$keep" == *" $o "* ]]; then on "$o"; else off "$o"; fi
done
echo -e "${GREEN}✔ Применено: $sel${NC}"
read -p "Нажмите Enter..."
