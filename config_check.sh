#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"
CONFIG_FILE="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/config.h"
MAKEFILE="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/Makefile"
_MCU=$(grep -E "^MCU[[:space:]]*=" "$MAKEFILE" 2>/dev/null | head -n1 | sed "s/.*=[[:space:]]*//" | tr -d "\r")
case "$_MCU" in atmega328|atmega328p|atmega328pb) CONFIG_328="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/config_328.h" ;; atmega324p|atmega644|atmega644p|atmega1284|atmega1284p) CONFIG_328="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/config_644.h" ;; atmega640|atmega1280|atmega2560) CONFIG_328="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/config_1280.h" ;; *) CONFIG_328="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/config_328.h" ;; esac
MAKEFILE="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/Makefile"

ERRORS=0
WARNINGS=0

check_count() {
    local name="$1"; local pattern="$2"; local file="$3"; local max="$4"
    local count
    count=$(grep -E "^#define[[:space:]]+($pattern)([[:space:]]|$)" "$file" 2>/dev/null | wc -l | tr -d ' ')
    if [ "$count" -gt "$max" ]; then
        echo -e "${RED}✘ $name: включено $count (максимум $max)${NC}"
        ERRORS=$((ERRORS+1))
    elif [ "$count" -eq 0 ]; then
        echo -e "${YELLOW}⚠ $name: не включено ни одного${NC}"
        WARNINGS=$((WARNINGS+1))
    else
        echo -e "${GREEN}✔ $name: $count${NC}"
    fi
}

check_display() {
    local controllers="LCD_HD44780|LCD_ILI9163|LCD_ILI9341|LCD_ILI9481|LCD_ILI9486|LCD_ILI9488|LCD_PCD8544|LCD_PCF8814|LCD_SH1106|LCD_SSD1306|LCD_ST7036|LCD_ST7565R|LCD_ST7735|LCD_SEMI_ST7735|LCD_ST7920|LCD_STE2007|LCD_VT100|LCD_RD_DISPLAY"
    local count
    count=$(awk -v pat="$controllers" '
        /^[[:space:]]*#if[[:space:]]+0/ { in_if0=1; next }
        /^[[:space:]]*#endif/ { in_if0=0; next }
        in_if0 == 0 && $0 ~ "^#define[[:space:]]+(" pat ")([[:space:]]|$)" { c++ }
        END { print c+0 }
    ' "$CONFIG_328")
    if [ "$count" -gt 1 ]; then
        echo -e "${RED}✘ Дисплей: включено $count (максимум 1)${NC}"
        ERRORS=$((ERRORS+1))
    elif [ "$count" -eq 0 ]; then
        echo -e "${RED}✘ Дисплей: не включено ни одного${NC}"
        ERRORS=$((ERRORS+1))
    else
        echo -e "${GREEN}✔ Дисплей: $count${NC}"
    fi
}

check_lang() {
    local count
    count=$(grep -E "^#define[[:space:]]+(UI_ENGLISH|UI_BRAZILIAN|UI_CZECH|UI_CZECH_2|UI_DANISH|UI_FRENCH|UI_GERMAN|UI_ITALIAN|UI_POLISH|UI_POLISH_2|UI_ROMANIAN|UI_RUSSIAN|UI_RUSSIAN_2|UI_SPANISH)([[:space:]]|$)" "$CONFIG_FILE" 2>/dev/null | wc -l | tr -d ' ')
    if [ "$count" -gt 1 ]; then
        echo -e "${RED}✘ Язык: включено $count (максимум 1)${NC}"
        ERRORS=$((ERRORS+1))
    elif [ "$count" -eq 0 ]; then
        echo -e "${RED}✘ Язык: не включено ни одного${NC}"
        ERRORS=$((ERRORS+1))
    else
        echo -e "${GREEN}✔ Язык: $count${NC}"
    fi
}

# Проверка зависимостей (опция включена, но несовместима)
check_deps() {
    local freq=$(grep -E "^FREQ[[:space:]]*=" "$MAKEFILE" | head -n 1 | sed 's/.*=[[:space:]]*//' | tr -d '\r')
    local mcu=$(grep -E "^MCU[[:space:]]*=" "$MAKEFILE" | head -n 1 | sed 's/.*=[[:space:]]*//' | tr -d '\r')

    # 1. SW_ESR требует FREQ >= 8
    if grep -q "^#define[[:space:]]*SW_ESR\b" "$CONFIG_FILE" && [ "${freq:-0}" -lt 8 ]; then
        echo -e "${RED}✘ SW_ESR требует FREQ >= 8 MHz (сейчас $freq)${NC}"
        ERRORS=$((ERRORS+1))
    fi

    # 2. SW_IR_TRANSMITTER требует HW_ENCODER (или HW_INCDEC_KEYS)
    if grep -q "^#define[[:space:]]*SW_IR_TRANSMITTER" "$CONFIG_FILE"; then
        if ! grep -q "^#define[[:space:]]*HW_ENCODER" "$CONFIG_FILE" && ! grep -q "^#define[[:space:]]*HW_INCDEC_KEYS" "$CONFIG_FILE"; then
            echo -e "${YELLOW}⚠ SW_IR_TRANSMITTER требует HW_ENCODER или HW_INCDEC_KEYS${NC}"
            WARNINGS=$((WARNINGS+1))
        fi
    fi

    # 3. HW_LOGIC_PROBE требует HW_ENCODER
    if grep -q "^#define[[:space:]]*HW_LOGIC_PROBE" "$CONFIG_FILE"; then
        if ! grep -q "^#define[[:space:]]*HW_ENCODER" "$CONFIG_FILE" && ! grep -q "^#define[[:space:]]*HW_INCDEC_KEYS" "$CONFIG_FILE"; then
            echo -e "${YELLOW}⚠ HW_LOGIC_PROBE требует HW_ENCODER или HW_INCDEC_KEYS${NC}"
            WARNINGS=$((WARNINGS+1))
        fi
    fi

    # 4. HW_EVENT_COUNTER требует HW_ENCODER
    if grep -q "^#define[[:space:]]*HW_EVENT_COUNTER" "$CONFIG_FILE"; then
        if ! grep -q "^#define[[:space:]]*HW_ENCODER" "$CONFIG_FILE" && ! grep -q "^#define[[:space:]]*HW_INCDEC_KEYS" "$CONFIG_FILE"; then
            echo -e "${YELLOW}⚠ HW_EVENT_COUNTER требует HW_ENCODER или HW_INCDEC_KEYS${NC}"
            WARNINGS=$((WARNINGS+1))
        fi
    fi

    # 5. SW_SQUAREWAVE требует HW_ENCODER
    if grep -q "^#define[[:space:]]*SW_SQUAREWAVE" "$CONFIG_FILE"; then
        if ! grep -q "^#define[[:space:]]*HW_ENCODER" "$CONFIG_FILE" && ! grep -q "^#define[[:space:]]*HW_INCDEC_KEYS" "$CONFIG_FILE"; then
            echo -e "${YELLOW}⚠ SW_SQUAREWAVE требует HW_ENCODER или HW_INCDEC_KEYS${NC}"
            WARNINGS=$((WARNINGS+1))
        fi
    fi

    # 6. SW_IR_TRANSMITTER требует цветной/графический дисплей (> 4 строк)
    # (проверка сложная, оставим как есть)

    # 7. HW_ZENER требует ZENER_UNSWITCHED или ZENER_SWITCHED
    if grep -q "^#define[[:space:]]*HW_ZENER" "$CONFIG_FILE"; then
        if ! grep -q "^#define[[:space:]]*ZENER_UNSWITCHED" "$CONFIG_FILE" && ! grep -q "^#define[[:space:]]*ZENER_SWITCHED" "$CONFIG_FILE"; then
            echo -e "${YELLOW}⚠ HW_ZENER требует ZENER_UNSWITCHED или ZENER_SWITCHED${NC}"
            WARNINGS=$((WARNINGS+1))
        fi
    fi

    # 8. SW_ESR и SW_OLD_ESR — взаимоисключающие
    if grep -q "^#define[[:space:]]*SW_ESR\b" "$CONFIG_FILE" && grep -q "^#define[[:space:]]*SW_OLD_ESR" "$CONFIG_FILE"; then
        echo -e "${RED}✘ SW_ESR и SW_OLD_ESR взаимоисключающие${NC}"
        ERRORS=$((ERRORS+1))
    fi

    # 9. HW_FREQ_COUNTER_BASIC и HW_FREQ_COUNTER_EXT — взаимоисключающие
    if grep -q "^#define[[:space:]]*HW_FREQ_COUNTER_BASIC" "$CONFIG_FILE" && grep -q "^#define[[:space:]]*HW_FREQ_COUNTER_EXT" "$CONFIG_FILE"; then
        echo -e "${RED}✘ HW_FREQ_COUNTER_BASIC и HW_FREQ_COUNTER_EXT взаимоисключающие${NC}"
        ERRORS=$((ERRORS+1))
    fi

    # 10. SW_PWM_SIMPLE и SW_PWM_PLUS — взаимоисключающие
    if grep -q "^#define[[:space:]]*SW_PWM_SIMPLE" "$CONFIG_FILE" && grep -q "^#define[[:space:]]*SW_PWM_PLUS" "$CONFIG_FILE"; then
        echo -e "${RED}✘ SW_PWM_SIMPLE и SW_PWM_PLUS взаимоисключающие${NC}"
        ERRORS=$((ERRORS+1))
    fi

    # 11. SW_SYMBOLS требует графический дисплей
    if grep -q "^#define[[:space:]]*SW_SYMBOLS" "$CONFIG_FILE"; then
        if ! awk '/^[[:space:]]*#if[[:space:]]+0/ {in_if0=1; next} /^[[:space:]]*#endif/ {in_if0=0; next} in_if0==0 && /^#define[[:space:]]+LCD_(ST7565R|ST7735|ST7920|SSD1306|SH1106|ILI|PCD8544|PCF8814|STE2007)/ {found=1} END {exit !found}' "$CONFIG_328"; then
            echo -e "${RED}✘ SW_SYMBOLS требует графический дисплей${NC}"
            ERRORS=$((ERRORS+1))
        fi
    fi
}

echo -e "${CYAN}=== Проверка целостности конфигурации ===${NC}"
echo ""

echo -e "${CYAN}Дисплей ($(basename "$CONFIG_328")):${NC}"
check_display

echo ""
echo -e "${CYAN}Язык (config.h):${NC}"
check_lang

echo ""
echo -e "${CYAN}ESR (config.h):${NC}"
check_count "ESR" "SW_ESR|SW_OLD_ESR" "$CONFIG_FILE" 1

echo ""
echo -e "${CYAN}PWM (config.h):${NC}"
check_count "PWM" "SW_PWM_SIMPLE|SW_PWM_PLUS" "$CONFIG_FILE" 1

echo ""
echo -e "${CYAN}Частотомер (config.h):${NC}"
check_count "Частотомер" "HW_FREQ_COUNTER_BASIC|HW_FREQ_COUNTER_EXT" "$CONFIG_FILE" 1

echo ""
echo -e "${CYAN}Zener (config.h):${NC}"
check_count "Zener" "ZENER_UNSWITCHED|ZENER_SWITCHED" "$CONFIG_FILE" 1

echo ""
echo -e "${CYAN}I2C (config.h):${NC}"
check_count "I2C" "I2C_BITBANG|I2C_HARDWARE" "$CONFIG_FILE" 1

echo ""
echo -e "${CYAN}SPI (config.h):${NC}"
check_count "SPI" "SPI_BITBANG|SPI_HARDWARE" "$CONFIG_FILE" 1

echo ""
echo -e "${CYAN}Serial (config.h):${NC}"
check_count "Serial" "SERIAL_BITBANG|SERIAL_HARDWARE" "$CONFIG_FILE" 1

echo ""
echo -e "${CYAN}OneWire (config.h):${NC}"
check_count "OneWire" "ONEWIRE_PROBES|ONEWIRE_IO_PIN" "$CONFIG_FILE" 1

echo ""
echo -e "${CYAN}Зависимости опций:${NC}"
check_deps

echo ""
echo "========================================="
if [ $ERRORS -eq 0 ]; then
    echo -e "${GREEN}✔ Ошибок не найдено. Всё OK.${NC}"
else
    echo -e "${RED}✘ Ошибок: $ERRORS. Исправь перед сборкой!${NC}"
fi
if [ $WARNINGS -gt 0 ]; then
    echo -e "${YELLOW}⚠ Предупреждений: $WARNINGS${NC}"
fi
echo ""
read -p "Нажмите Enter..."
