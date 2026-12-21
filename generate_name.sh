<<<<<<< Updated upstream
#!/data/data/com.termux/files/usr/bin/bash
BASE_DIR="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58"
[ -f ~/esr_project/active_dir.txt ] && BASE_DIR=$(cat ~/esr_project/active_dir.txt)
CONFIG_FILE="$BASE_DIR/config.h"; MAKEFILE="$BASE_DIR/Makefile"; CONFIG_328="$BASE_DIR/config_328.h"
VERSION_FILE="$HOME/esr_project/version.txt"
VER=$(cat "$VERSION_FILE" 2>/dev/null || echo "1")
FWVER=$(grep -oE "Version_str\[\][^\"]*\"v[0-9.]+\"" "$BASE_DIR/variables.h" 2>/dev/null | grep -oE "v[0-9.]+" | head -1 | sed "s/^v//")
[ -n "$FWVER" ] && VER="$FWVER"
FREQ=$(grep -E "^FREQ[[:space:]]*=" "$MAKEFILE" | head -n 1 | sed -E "s/^FREQ[[:space:]]*=[[:space:]]*//" | tr -d "\r"); if [ -z "$FREQ" ]; then FREQ="8"; fi

if grep -qE "^#define[[:space:]]+UI_RUSSIAN" "$CONFIG_FILE"; then LANG="RU"
elif grep -qE "^#define[[:space:]]+UI_ENGLISH" "$CONFIG_FILE"; then LANG="EN"
else LANG="UNK"; fi

# Правильное определение дисплея (не внутри #if 0)
DISP="UNK"
in_if0=0
while IFS= read -r line; do
    if [[ "$line" =~ ^[[:space:]]*#if[[:space:]]+0 ]]; then in_if0=1; continue; fi
    if [[ "$line" =~ ^[[:space:]]*#endif ]]; then in_if0=0; continue; fi
    if [[ $in_if0 -eq 0 ]] && [[ "$line" =~ ^#define[[:space:]]+(LCD_[A-Z0-9]+) ]]; then
        case "${BASH_REMATCH[1]}" in
            LCD_ST7565R) DISP="ST7565R" ;;
            LCD_ST7735) DISP="ST7735" ;;
            LCD_HD44780) DISP="HD44780" ;;
            LCD_ILI9341) DISP="ILI9341" ;;
            LCD_SSD1306) DISP="SSD1306" ;;
            *) DISP="${BASH_REMATCH[1]#LCD_}" ;;
        esac
        break
    fi
done < "$CONFIG_328"

OPTS=""
if grep -qE "^#define[[:space:]]+SW_ESR" "$CONFIG_FILE"; then OPTS="${OPTS}_ESR"; fi
if grep -qE "^#define[[:space:]]+HW_ZENER" "$CONFIG_FILE"; then OPTS="${OPTS}_Zener"; fi
if grep -qE "^#define[[:space:]]+HW_BUZZER" "$CONFIG_FILE"; then OPTS="${OPTS}_Buzzer"; fi
if grep -qE "^#define[[:space:]]+SW_SELFTEST" "$CONFIG_FILE"; then OPTS="${OPTS}_Cal"; fi
if grep -qE "^#define[[:space:]]+BAT_DIVIDER" "$CONFIG_FILE"; then OPTS="${OPTS}_Bat"; fi
if grep -qE "^#define[[:space:]]+SW_SYMBOLS" "$CONFIG_FILE"; then OPTS="${OPTS}_Sym"; fi
printf "ESR_v%s_%s_%sMHz_%s%s\n" "$VER" "$LANG" "$FREQ" "$DISP" "$OPTS"
=======
#!/data/data/com.termux/files/usr/bin/bash
BASE_DIR="/storage/emulated/0/Download/ESR_Project/ComponentTester-1.57m"
CONFIG_FILE="$BASE_DIR/config.h"; MAKEFILE="$BASE_DIR/Makefile"; CONFIG_328="$BASE_DIR/config_328.h"

# Частота (ищем FREQ = 8 или FREQ=8)
FREQ=$(grep -E "^FREQ[[:space:]]*=" "$MAKEFILE" | head -n 1 | sed -E "s/^FREQ[[:space:]]*=[[:space:]]*//" | tr -d "\r")
if [ -z "$FREQ" ]; then FREQ="8"; fi

# Язык (ищем UI_ENGLISH, UI_RUSSIAN и т.д.)
if grep -qE "^#define[[:space:]]+UI_RUSSIAN" "$CONFIG_FILE"; then LANG="RU"
elif grep -qE "^#define[[:space:]]+UI_ENGLISH" "$CONFIG_FILE"; then LANG="EN"
elif grep -qE "^#define[[:space:]]+UI_GERMAN" "$CONFIG_FILE"; then LANG="DE"
elif grep -qE "^#define[[:space:]]+UI_FRENCH" "$CONFIG_FILE"; then LANG="FR"
elif grep -qE "^#define[[:space:]]+UI_SPANISH" "$CONFIG_FILE"; then LANG="ES"
elif grep -qE "^#define[[:space:]]+UI_ITALIAN" "$CONFIG_FILE"; then LANG="IT"
else LANG="UNK"; fi

# Дисплей (ищем активные LCD_*)
if grep -qE "^#define[[:space:]]+LCD_ST7735" "$CONFIG_328"; then DISP="ST7735"
elif grep -qE "^#define[[:space:]]+LCD_HD44780" "$CONFIG_328"; then DISP="HD44780"
elif grep -qE "^#define[[:space:]]+LCD_ILI9341" "$CONFIG_328"; then DISP="ILI9341"
elif grep -qE "^#define[[:space:]]+LCD_SSD1306" "$CONFIG_328"; then DISP="SSD1306"
elif grep -qE "^#define[[:space:]]+LCD_ST7565R" "$CONFIG_328"; then DISP="ST7565R"
elif grep -qE "^#define[[:space:]]+LCD_PCD8544" "$CONFIG_328"; then DISP="PCD8544"
else DISP="UNK"; fi

# Опции
OPTS=""
if grep -qE "^#define[[:space:]]+SW_ESR" "$CONFIG_FILE"; then OPTS="${OPTS}_ESR"; fi
if grep -qE "^#define[[:space:]]+SW_OLD_ESR" "$CONFIG_FILE"; then OPTS="${OPTS}_OLDESR"; fi
if grep -qE "^#define[[:space:]]+HW_ZENER" "$CONFIG_FILE"; then OPTS="${OPTS}_Zener"; fi
if grep -qE "^#define[[:space:]]+HW_BUZZER" "$CONFIG_FILE"; then OPTS="${OPTS}_Buzzer"; fi
if grep -qE "^#define[[:space:]]+SW_INDUCTOR" "$CONFIG_FILE"; then OPTS="${OPTS}_L"; fi
if grep -qE "^#define[[:space:]]+SW_SELFTEST" "$CONFIG_FILE"; then OPTS="${OPTS}_Cal"; fi
if grep -qE "^#define[[:space:]]+HW_ENCODER" "$CONFIG_FILE"; then OPTS="${OPTS}_Enc"; fi
if grep -qE "^#define[[:space:]]+SW_IR_RECEIVER" "$CONFIG_FILE"; then OPTS="${OPTS}_IR"; fi
if grep -qE "^#define[[:space:]]+BAT_DIVIDER" "$CONFIG_FILE"; then OPTS="${OPTS}_Bat"; fi
if grep -qE "^#define[[:space:]]+SW_SYMBOLS" "$CONFIG_FILE"; then OPTS="${OPTS}_Sym"; fi

# Выводим ОДНУ строку
printf "ESR_%s_%sMHz_%s%s\n" "$LANG" "$FREQ" "$DISP" "$OPTS"
>>>>>>> Stashed changes
