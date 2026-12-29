#!/data/data/com.termux/files/usr/bin/bash
G="\033[0;32m"; R="\033[0;31m"; Y="\033[1;33m"; C="\033[0;36m"; B="\033[1m"; N="\033[0m"
source "$HOME/esr_project/project_context.sh"
BASE=$(esr_project_dir) || exit 1
CFG="$BASE/config.h"; MK="$BASE/Makefile"
[[ -f "$CFG" ]] || { echo "config.h не найден: $CFG"; exit 1; }

on()  { sed -i -E "s@^//[[:space:]]*#define[[:space:]]+$1([^A-Za-z0-9_].*)?@#define $1\1@" "$CFG"; }
off() { sed -i -E "s@^#define[[:space:]]+$1([^A-Za-z0-9_].*)?@//#define $1\1@" "$CFG"; }
setv() { sed -i "s/^$1[[:space:]]*=[[:space:]]*.*/$1 = $2/" "$MK"; }
hdr() { clear; echo -e "${C}${B}=================================================${N}"; echo -e "${C}${B}  МАСТЕР НАСТРОЙКИ ПРОШИВКИ ESR T4${N}"; echo -e "${C}${B}=================================================${N}"; }
step() { hdr; echo -e "${Y}Шаг: $1${N}"; echo; }
wait_enter() { echo; read -p "Нажмите Enter для продолжения..."; }

# Один экран = одна опция: описание, вкл/выкл, затем экран подтверждения
ask_opt() { # $1 номер, $2 опция, $3 заголовок, $4 описание
  step "$1 — $3"
  printf "%b\n" "$4"
  echo
  echo "1) Включить   2) Выключить"
  echo -n "Выбор: "; read -r c
  if [[ "$c" == 1 ]]; then on "$2"; st="${G}✔ $2: ВКЛЮЧЕНО${N}"; else off "$2"; st="${R}✔ $2: ВЫКЛЮЧЕНО${N}"; fi
  clear; hdr
  echo -e "${B}$3${N}"; echo
  echo -e "$st"
  echo -e "Опция $2 сохранена в config.h."
  wait_enter
}

# 0 Отмена — выход в главное меню
clear; hdr
echo -e "${Y}Шаг: 0 — Старт мастера${N}"
echo
echo "0) Отмена — выйти в главное меню"
echo
read -p "Нажмите Enter, чтобы начать, или введите 0 для отмены: " ans
[[ "$ans" == "0" ]] && { echo "Выход в главное меню..."; exit 0; }

# 1 Board / MCU
step "1 — Выбор платы и процессора"
cat <<TXT
Сначала выберите MCU, установленный на вашей физической плате.\nATmega328P — стандартный вариант для LCR-T4; не выбирайте другой чип «для расширения функций».
ATmega644/1284 — дополнительные функции (большой буфер АЦП).
ATmega2560 — максимум функций.
Неверный MCU -> прошивка не встанет по размеру или не запустится.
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
clear; hdr; echo -e "${G}✔ Процессор выбран и записан в Makefile.${N}"; wait_enter

# 2 Частота
step "2 — Тактовая частота"
cat <<TXT
8 МГц — стандарт, стабильно, совместимо со всеми дисплеями и fuse.
16 МГц — быстрее, нужен внешний кварц и правильные fuse.
20 МГц — для ATmega1284/2560 и быстрых дисплеев.
ВАЖНО: частота должна совпадать с кварцем и fuse, иначе плата не стартует.
После смены частоты перепрошейте fuse (раздел Fuse Settings).
TXT
echo "1) 8 МГц   2) 16 МГц   3) 20 МГц"
echo -n "Выбор [1]: "; read -r c
case "$c" in 2) setv FREQ 16 ;; 3) setv FREQ 20 ;; *) setv FREQ 8 ;; esac
clear; hdr; echo -e "${G}✔ Частота записана в Makefile.${N}"; wait_enter

# 3 Дисплей (описание + подсказка)
step "3 — Дисплей"
cat <<TXT
ST7565R 128x64 — штатный LCD, самый распространённый.
ST7735/ILI — цветные TFT, требуют больше пинов и скорости.
HD44780 — текстовый 16x2, минимум функций, но прост.
Выберите дисплей, установленный физически. Конфигурации находятся в MCU-файлах: config_328.h, config_644.h или config_1280.h.\nЭтот шаг пока информационный: он не переключает LCD-макросы автоматически. Для изменения используйте меню «Дисплей» и проверьте распиновку.
TXT
echo "1) ST7565R (128x64)  2) ST7735 (TFT)  3) HD44780 (16x2)"
echo -n "Выбор [1]: "; read -r c
clear; hdr; case "$c" in 1) disp="ST7565R" ;; 2) disp="ST7735" ;; 3) disp="HD44780" ;; *) disp="ST7565R (по умолчанию)" ;; esac
clear; hdr; echo -e "${Y}Выбранный тип дисплея: $disp${N}"; echo "Это отметка мастера, конфигурация LCD не менялась."; echo "Откройте меню «Дисплей» для экспорта/импорта конфигурации."; wait_enter

# 4 Язык
step "4 — Язык интерфейса"
cat <<TXT
Русский / English и др. Язык влияет только на тексты меню.
Убедитесь, что выбран ровно один UI_* — иначе текст будет путаться.
TXT
echo "1) Русский  2) English"
echo -n "Выбор [1]: "; read -r c
for l in UI_ENGLISH UI_RUSSIAN UI_RUSSIAN_2 UI_GERMAN UI_FRENCH UI_SPANISH UI_ITALIAN; do off "$l"; done
if [[ "$c" == 2 ]]; then on UI_ENGLISH; st="English"; else on UI_RUSSIAN; st="Русский"; fi
clear; hdr; echo -e "${G}✔ Язык: $st${N}"; wait_enter

# Далее по одной опции на экран
ask_opt 5 SW_ESR "Метод ESR (SW_ESR)" "SW_ESR — новый метод (от 10 нФ), точнее на малых ёмкостях.
SW_ESR_TOOL — расширенный инструмент ESR (режим измерения).
SW_OLD_ESR — старый метод для больших ёмкостей.
Обычно: SW_ESR + SW_ESR_TOOL. Не включайте одновременно SW_ESR и SW_OLD_ESR."
ask_opt 6 SW_ESR_TOOL "Инструмент ESR (SW_ESR_TOOL)" "SW_ESR_TOOL добавляет расширенный режим измерения ESR.
Работает вместе с SW_ESR. Требует калибровки нуля."
ask_opt 7 SW_OLD_ESR "Старый метод ESR (SW_OLD_ESR)" "SW_OLD_ESR — старый метод, иногда нужен для больших ёмкостей.
Не включайте вместе с SW_ESR — возможны конфликты."
ask_opt 8 SW_UJT "Транзисторы UJT (SW_UJT)" "SW_UJT — проверка однопереходных транзисторов.
Требует калибровки. Включайте, если тестируете UJT."
ask_opt 9 SW_SCHOTTKY_BJT "Диоды Шоттки и БТ (SW_SCHOTTKY_BJT)" "SW_SCHOTTKY_BJT — диоды Шоттки и биполярные переходы.
Помогает оценить прямое падение и переходы."
ask_opt 10 SW_C_BE "Ёмкость Б-Э (SW_C_BE)" "SW_C_BE — ёмкость база-эмиттер, нужна для подбора замены.
Общая с разделом конденсаторов."
ask_opt 11 SW_CAP_LEAKAGE "Утечка конденсаторов (SW_CAP_LEAKAGE)" "SW_CAP_LEAKAGE — измерение тока утечки (важно для электролитов).
Требует калибровки нуля."
ask_opt 12 SW_R_E24_5_T "Резисторы E24 (SW_R_E24_5_T)" "SW_R_E24_5_T — подсказки номиналов E24 (5% допуск) текстом.
Полезно для быстрой оценки резистора в схеме."
ask_opt 13 HW_LC_METER "LC-метр (HW_LC_METER)" "HW_LC_METER — измерение индуктивности/ёмкости.
LC_METER_C_REF — опорный конденсатор (по умолчанию 10000 пФ).
Требует точной калибровки."
ask_opt 14 SW_INDUCTOR "Индуктивность (SW_INDUCTOR)" "SW_INDUCTOR — отдельный простой режим индуктивности.
Включайте один из режимов (LC или индуктивность)."
ask_opt 15 SW_METER_5VDC "Вольтметр (SW_METER_5VDC)" "SW_METER_5VDC — режим вольтметра (порог 2.5 В = 25 в 100 мВ).
Требует делитель (BAT_R1/BAT_R2) и калибровку UREF.
Не включайте одновременно с батарейным делителем без пересчёта."
ask_opt 16 HW_FREQ_COUNTER_BASIC "Частотомер BASIC (HW_FREQ_COUNTER_BASIC)" "Простой частотомер. Больше диапазон/точность — EXT.
FREQ_COUNTER_PRESCALER — делитель (16:1 или 32:1)."
ask_opt 17 HW_FREQ_COUNTER_EXT "Частотомер EXT (HW_FREQ_COUNTER_EXT)" "Расширенный частотомер (больше диапазон/точность).
Требует отдельного пина. Включайте один из режимов."
ask_opt 18 SW_PWM_SIMPLE "ШИМ-генератор SIMPLE (SW_PWM_SIMPLE)" "SW_PWM_SIMPLE — простой ШИМ (частота/скважность).
PWM_SHOW_DURATION — показывать длительность импульса."
ask_opt 19 SW_PWM_PLUS "ШИМ-генератор PLUS (SW_PWM_PLUS)" "SW_PWM_PLUS — расширенный с удобным интерфейсом.
Включайте один из режимов, не оба сразу."
ask_opt 20 HW_BUZZER "Звук (HW_BUZZER)" "HW_BUZZER — звуковой сигнал (BUZZER_ACTIVE для активного).
Требует свободный пин в config_328.h."
ask_opt 21 SW_CONTINUITY_CHECK "Прозвонка (SW_CONTINUITY_CHECK)" "SW_CONTINUITY_CHECK — прозвонка цепей.
Требует свободный пин и калибровку."
ask_opt 22 HW_LOGIC_PROBE "Логический пробник (HW_LOGIC_PROBE)" "HW_LOGIC_PROBE — логический пробник (R1/R2 делитель).
Требует свободный пин в config_328.h."
ask_opt 23 HW_RING_TESTER "Звонок/геркон (HW_RING_TESTER)" "HW_RING_TESTER — режим проверки звонка/геркона.
RING_TESTER_PIN — выделенный пин."
ask_opt 24 HW_IR_RECEIVER "ИК-приёмник (HW_IR_RECEIVER)" "HW_IR_RECEIVER — аппаратный ИК-приёмник (пульты).
Требует отдельного пина."
ask_opt 25 SW_OPTO_COUPLER "Оптопары (SW_OPTO_COUPLER)" "SW_OPTO_COUPLER — проверка оптопар.
Включайте, если есть оптопары на плате."
ask_opt 26 SW_PHOTODIODE "Фотодиоды (SW_PHOTODIODE)" "SW_PHOTODIODE — проверка фотодиодов.
Требует освещения и калибровки."
ask_opt 27 SW_DIODE_LED "Диоды/светодиоды (SW_DIODE_LED)" "SW_DIODE_LED — проверка светодиодов и диодов.
Полезно для оценки прямого падения."
ask_opt 28 SW_SELFTEST "Калибровка/самотест (SW_SELFTEST)" "SW_SELFTEST — режим калибровки/самотеста.
После включения обязательно выполните калибровку (меню Калибровка).
Без калибровки показания ESR/ёмкости будут неточными."
ask_opt 29 BAT_DIVIDER "Контроль батареи (BAT_DIVIDER)" "BAT_DIVIDER — контроль батареи (делитель BAT_R1/BAT_R2).
Если батарея не контролируется — выключите, чтобы не было ложных срабатываний."
ask_opt 30 SAVE_POWER "Энергосбережение (SAVE_POWER)" "SAVE_POWER — снижает потребление, но может замедлить отклик."
ask_opt 31 UI_BATTERY "Индикатор батареи (UI_BATTERY)" "UI_BATTERY — индикатор заряда на экране.
Работает вместе с BAT_DIVIDER."

clear; hdr
echo -e "${G}${B}Мастер завершён. Опции применены к config.h и MCU/частота — к Makefile. Выбор дисплея сохранён только как подсказка; LCD-макросы не менялись.${N}"
echo
echo "Что сделать далее?"
echo "1) Сохранить настройки как профиль"
echo "2) Ввести имя файла прошивки"
echo -n "Выбор: "; read -r fin
case "$fin" in
  1)
    read -p "Имя профиля: " pname
    if [ -n "$pname" ]; then
      if [[ "$pname" =~ ^[A-Za-z0-9_-]{1,48}$ ]]; then
        PROF_DIR="$HOME/esr_project/profiles"; mkdir -p "$PROF_DIR"
        tmp=$(mktemp -d)
        cp "$BASE"/Makefile "$BASE"/config*.h "$BASE"/colors.h "$tmp/" 2>/dev/null || true
        if [ -f "$tmp/config.h" ] && [ -f "$tmp/Makefile" ]; then
          printf 'profile=%s\\nsource_dir=%s\\nsaved_at=%s\\n' "$pname" "$BASE" "$(date -Iseconds 2>/dev/null || date)" > "$tmp/profile.meta"
          tar -czf "$PROF_DIR/$pname.tar.gz" -C "$tmp" .
          echo -e "${G}✔ Профиль '$pname' сохранён как полный архив${N}"
        else echo -e "${R}Не удалось собрать полный профиль.${N}"; fi
        rm -rf "$tmp"
      else echo -e "${R}Допустимы латинские буквы, цифры, _ и - (до 48 символов).${N}"; fi
    else
      echo -e "${R}Имя не задано — профиль не сохранён.${N}"
    fi
    ;;
  2)
    auto=$(~/esr_project/generate_name.sh 2>/dev/null)
    echo -n "Имя файла прошивки (Enter — авто: ${auto}): "; read -r fname
    [ -z "$fname" ] && fname="$auto"
    echo -e "${G}✔ Имя файла: ${fname}.hex${N}"
    echo -n "Прошить сразу? (y/N): "; read -r fl
    if [[ "$fl" == y* ]]; then
      ~/esr_project/program.sh
    else
      echo "Файл будет создан при сборке (меню 1)."
    fi
    ;;
  *) echo "Пропущено." ;;
esac
read -p "Нажмите Enter..."
