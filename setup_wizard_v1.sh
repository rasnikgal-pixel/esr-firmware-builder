#!/data/data/com.termux/files/usr/bin/bash
G="\033[0;32m"; R="\033[0;31m"; Y="\033[1;33m"; C="\033[0;36m"; B="\033[1m"; N="\033[0m"
BASE="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58"
CFG="$BASE/config.h"; MK="$BASE/Makefile"
[[ -f "$CFG" ]] || { echo "config.h не найден: $CFG"; exit 1; }

on()  { sed -i -E "s@^//[[:space:]]*#define[[:space:]]+$1([^A-Za-z0-9_].*)?@#define $1\1@" "$CFG"; }
off() { sed -i -E "s@^#define[[:space:]]+$1([^A-Za-z0-9_].*)?@//#define $1\1@" "$CFG"; }
setv() { sed -i "s/^$1[[:space:]]*=[[:space:]]*.*/$1 = $2/" "$MK"; }

step() { clear; echo -e "${C}${B}=================================================${N}"; echo -e "${C}${B}  МАСТЕР НАСТРОЙКИ ПРОШИВКИ ESR T4${N}"; echo -e "${C}${B}=================================================${N}"; echo -e "${Y}Шаг: $1${N}"; echo; }

pause() { echo; read -p "Нажмите Enter для продолжения..."; }

# --- 1. MCU ---
step "1/16 — Выбор процессора"
cat <<TXT
ATmega328P — стандартный, 32KB флеш, максимум 8/16 МГц. Рекомендуется для T4.
ATmega644/1284 — если нужны дополнительные функции (частотомер, большой буфер АЦП).
ATmega2560 — для максимального набора функций.
Внимание: неверный MCU -> прошивка не встанет по размеру или не запустится.
TXT
echo "1) ATmega328/328P  2) ATmega324P  3) ATmega644  4) ATmega1284"
echo "5) ATmega640       6) ATmega1280  7) ATmega2560"
echo -n "Выбор [1]: "; read -r c
case "$c" in
  2) setv MCU atmega324p; setv PARTNO m324p ;;
  3) setv MCU atmega644;  setv PARTNO m644p ;;
  4) setv MCU atmega1284; setv PARTNO m1284p ;;
  5) setv MCU atmega640;  setv PARTNO m640 ;;
  6) setv MCU atmega1280; setv PARTNO m1280 ;;
  7) setv MCU atmega2560; setv PARTNO m2560 ;;
  *) setv MCU atmega328;  setv PARTNO m328p ;;
esac
pause

# --- 2. Частота ---
step "2/16 — Тактовая частота"
cat <<TXT
8 МГц — стандарт, стабильно, совместимо со всеми дисплеями и fuse.
16 МГц — быстрее, но нужен внешний кварц и правильные fuse.
20 МГц — для ATmega1284/2560 и дисплеев, где важна скорость.
ВАЖНО: частота должна совпадать с кварцем и fuse, иначе плата не стартует.
После смены частоты перепрошейте fuse (раздел Fuse Settings).
TXT
echo "1) 8 МГц   2) 16 МГц   3) 20 МГц"
echo -n "Выбор [1]: "; read -r c
case "$c" in 2) setv FREQ 16 ;; 3) setv FREQ 20 ;; *) setv FREQ 8 ;; esac
pause

# --- 3. Дисплей ---
step "3/16 — Дисплей"
cat <<TXT
ST7565R 128x64 — штатный LCD, самый распространённый.
ST7735/ILI — цветные TFT, требуют больше пинов и скорости.
HD44780 — текстовый 16x2, минимум функций, но прост.
Неверный дисплей -> пустой экран. Пины задаются в config_328.h.
TXT
echo "1) ST7565R (128x64)  2) ST7735 (TFT)  3) HD44780 (16x2)"
echo -n "Выбор [1]: "; read -r c
# дисплей в config_328.h — только подсказка, без правки пинов
echo "Пины дисплея при необходимости правьте в меню «Дисплей»."
pause

# --- 4. Язык ---
step "4/16 — Язык интерфейса"
cat <<TXT
Русский / English и др. Язык влияет только на тексты меню, не на измерения.
Убедитесь, что выбран ровно один UI_* — иначе текст будет путаться.
TXT
echo "1) Русский  2) English"
echo -n "Выбор [1]: "; read -r c
for l in UI_ENGLISH UI_RUSSIAN UI_RUSSIAN_2 UI_GERMAN UI_FRENCH UI_SPANISH UI_ITALIAN; do off "$l"; done
case "$c" in 2) on UI_ENGLISH ;; *) on UI_RUSSIAN ;; esac
pause

# --- 5. ESR ---
step "5/16 — Метод измерения ESR"
cat <<TXT
SW_ESR — новый метод (от 10 нФ), точнее на малых ёмкостях.
SW_ESR_TOOL — расширенный инструмент ESR (режим измерения).
SW_OLD_ESR — старый метод, иногда нужен для больших ёмкостей.
Обычно: SW_ESR + SW_ESR_TOOL. Не включайте одновременно SW_ESR и SW_OLD_ESR.
TXT
echo "1) SW_ESR + SW_ESR_TOOL (рекоменд.)  2) SW_OLD_ESR  3) Выкл"
echo -n "Выбор [1]: "; read -r c
off SW_ESR; off SW_ESR_TOOL; off SW_OLD_ESR
case "$c" in 2) on SW_OLD_ESR ;; 3) : ;; *) on SW_ESR; on SW_ESR_TOOL ;; esac
pause

# --- 6. Транзисторы ---
step "6/16 — Проверка транзисторов"
cat <<TXT
SW_UJT — однопереходные транзисторы (UJT).
SW_SCHOTTKY_BJT — диоды Шоттки и биполярные переходы.
SW_C_BE — ёмкость база-эмиттер (нужна для подбора замены).
Все три независимы; включайте нужные. Требуют калибровки.
TXT
echo "1) Включить все  2) Выбрать вручную  3) Выключить"
echo -n "Выбор [1]: "; read -r c
if [[ "$c" == 2 ]]; then
  for o in SW_UJT SW_SCHOTTKY_BJT SW_C_BE; do
    echo -n "Включить $o? (y/N): "; read -r a; [[ "$a" == y* ]] && on "$o" || off "$o"
  done
elif [[ "$c" == 3 ]]; then off SW_UJT; off SW_SCHOTTKY_BJT; off SW_C_BE
else on SW_UJT; on SW_SCHOTTKY_BJT; on SW_C_BE; fi
pause

# --- 7. Конденсаторы ---
step "7/16 — Конденсаторы"
cat <<TXT
SW_CAP_LEAKAGE — измерение тока утечки (важно для электролитов).
SW_C_BE — ёмкость перехода (общий с транзисторами).
SW_CAP_LEAKAGE требует калибровки нуля.
TXT
echo "1) Включить утечку  2) Выключить"
echo -n "Выбор [1]: "; read -r c
[[ "$c" == 2 ]] && off SW_CAP_LEAKAGE || on SW_CAP_LEAKAGE
pause

# --- 8. Резисторы ---
step "8/16 — Резисторы"
cat <<TXT
SW_R_E24_5_T — подсказки номиналов E24 (5% допуск) в текстовом виде.
Полезно для быстрой оценки «какой резистор в схеме».
TXT
echo "1) Включить  2) Выключить"
echo -n "Выбор [1]: "; read -r c
[[ "$c" == 2 ]] && off SW_R_E24_5_T || on SW_R_E24_5_T
pause

# --- 9. Индуктивность / LC ---
step "9/16 — Индуктивность и LC-метр"
cat <<TXT
HW_LC_METER — режим измерения индуктивности/ёмкости.
LC_METER_C_REF — опорный конденсатор (по умолчанию 10000 пФ).
SW_INDUCTOR — отдельный режим индуктивности (проще).
Включайте один из режимов; HW_LC_METER требует точной калибровки.
TXT
echo "1) HW_LC_METER  2) SW_INDUCTOR  3) Выкл"
echo -n "Выбор [3]: "; read -r c
off HW_LC_METER; off SW_INDUCTOR
case "$c" in 1) on HW_LC_METER ;; 2) on SW_INDUCTOR ;; esac
pause

# --- 10. Вольтметр ---
step "10/16 — Вольтметр"
cat <<TXT
SW_METER_5VDC — режим вольтметра (порог по умолчанию 2.5 В = 25 в 100 мВ).
Требует делитель напряжения (BAT_R1/BAT_R2) и калибровку UREF.
Не включайте одновременно с батарейным делителем без пересчёта.
TXT
echo "1) Включить  2) Выключить"
echo -n "Выбор [2]: "; read -r c
[[ "$c" == 1 ]] && on SW_METER_5VDC || off SW_METER_5VDC
pause

# --- 11. Частотомер ---
step "11/16 — Частотомер"
cat <<TXT
HW_FREQ_COUNTER_BASIC — простой частотомер.
HW_FREQ_COUNTER_EXT — расширенный (больше диапазон/точность).
FREQ_COUNTER_PRESCALER — делитель (16:1 или 32:1).
Внешний частотомер требует отдельного пина.
TXT
echo "1) BASIC  2) EXT  3) Выкл"
echo -n "Выбор [2]: "; read -r c
off HW_FREQ_COUNTER_BASIC; off HW_FREQ_COUNTER_EXT
case "$c" in 1) on HW_FREQ_COUNTER_BASIC ;; 2) on HW_FREQ_COUNTER_EXT ;; esac
pause

# --- 12. ШИМ-генератор ---
step "12/16 — ШИМ-генератор"
cat <<TXT
SW_PWM_SIMPLE — простой ШИМ (частота/скважность).
SW_PWM_PLUS — расширенный с удобным интерфейсом.
PWM_SHOW_DURATION — показывать длительность импульса.
Включайте один из режимов, не оба сразу.
TXT
echo "1) SIMPLE  2) PLUS  3) Выкл"
echo -n "Выбор [3]: "; read -r c
off SW_PWM_SIMPLE; off SW_PWM_PLUS
case "$c" in 1) on SW_PWM_SIMPLE ;; 2) on SW_PWM_PLUS ;; esac
pause

# --- 13. Звук / прозвонка / лог.пробник ---
step "13/16 — Звук, прозвонка, логический пробник"
cat <<TXT
HW_BUZZER — звуковой сигнал (BUZZER_ACTIVE для активного).
SW_CONTINUITY_CHECK — прозвонка цепей.
HW_LOGIC_PROBE — логический пробник (R1/R2 делитель).
Прозвонка и пробник требуют свободных пинов, проверьте config_328.h.
TXT
for o in HW_BUZZER SW_CONTINUITY_CHECK HW_LOGIC_PROBE; do
  echo -n "Включить $o? (y/N): "; read -r a; [[ "$a" == y* ]] && on "$o" || off "$o"
done
pause

# --- 14. ИК и оптопары/диоды ---
step "14/16 — ИК-приёмник, оптопары, диоды"
cat <<TXT
HW_IR_RECEIVER / SW_IR_RECEIVER — ИК-приёмник (пульты).
SW_OPTO_COUPLER — проверка оптопар.
SW_PHOTODIODE — фотодиоды.
SW_DIODE_LED — светодиоды и диоды.
Включайте только то, что реально есть на плате.
TXT
for o in SW_IR_RECEIVER HW_IR_RECEIVER SW_OPTO_COUPLER SW_PHOTODIODE SW_DIODE_LED; do
  echo -n "Включить $o? (y/N): "; read -r a; [[ "$a" == y* ]] && on "$o" || off "$o"
done
pause

# --- 15. Калибровка / самотест ---
step "15/16 — Калибровка и самотест"
cat <<TXT
SW_SELFTEST — включить режим калибровки/самотеста.
После включения обязательно выполните калибровку (меню Калибровка).
Без калибровки показания ESR/ёмкости будут неточными.
TXT
echo "1) Включить  2) Выключить"
echo -n "Выбор [1]: "; read -r c
[[ "$c" == 2 ]] && off SW_SELFTEST || on SW_SELFTEST
pause

# --- 16. Батарея / энергосбережение ---
step "16/16 — Батарея и энергосбережение"
cat <<TXT
BAT_DIVIDER — контроль батареи (делитель BAT_R1/BAT_R2).
SAVE_POWER — энергосбережение (снижает потребление).
UI_BATTERY — индикатор заряда на экране.
Если батарея не контролируется — выключите BAT_DIVIDER, чтобы не было ложных срабатываний.
TXT
for o in BAT_DIVIDER SAVE_POWER UI_BATTERY; do
  echo -n "Включить $o? (y/N): "; read -r a; [[ "$a" == y* ]] && on "$o" || off "$o"
done
pause

clear
echo -e "${G}${B}Мастер завершён. Настройки применены к config.h и Makefile.${N}"
echo "Далее: Соберите прошивку (меню 28) и выполните калибровку при необходимости."
read -p "Нажмите Enter..."
