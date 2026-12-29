#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"
source "$HOME/esr_project/project_context.sh"
BASE_DIR=$(esr_project_dir) || exit 1
CONFIG_FILE=$(esr_config_for_mcu "$BASE_DIR")
MAKEFILE="$BASE_DIR/Makefile"
CONFIG_328="$CONFIG_FILE"
[ -f "$CONFIG_FILE" ] || { echo "Ошибка: конфигурация MCU не найдена: $CONFIG_FILE"; exit 1; }
TMP_FILE="$HOME/esr_project/temp_$(basename "$CONFIG_FILE")_$(printf '%s' "$BASE_DIR" | cksum | awk '{print $1}').h"

prepare_file() { cp "$CONFIG_FILE" "$TMP_FILE" 2>/dev/null; sed -i "s/\r$//" "$TMP_FILE" 2>/dev/null; }
save_file() { cp "$TMP_FILE" "$CONFIG_FILE" 2>/dev/null; }
get_lang() {
    prepare_file
    if grep -q "^#define[[:space:]]*UI_RUSSIAN_2" "$TMP_FILE"; then echo "Русский 2"
    elif grep -q "^#define[[:space:]]*UI_RUSSIAN" "$TMP_FILE"; then echo "Русский 1"
    elif grep -q "^#define[[:space:]]*UI_ENGLISH" "$TMP_FILE"; then echo "Английский"
    elif grep -q "^#define[[:space:]]*UI_GERMAN" "$TMP_FILE"; then echo "Немецкий"
    elif grep -q "^#define[[:space:]]*UI_FRENCH" "$TMP_FILE"; then echo "Французский"
    elif grep -q "^#define[[:space:]]*UI_SPANISH" "$TMP_FILE"; then echo "Испанский"
    elif grep -q "^#define[[:space:]]*UI_ITALIAN" "$TMP_FILE"; then echo "Итальянский"
    else echo "Неизвестно"; fi
}
get_freq() { sed -n 's/^[[:space:]]*FREQ[[:space:]]*=[[:space:]]*//p' "$MAKEFILE" | head -n 1 | tr -d '\r'; }
get_display() {
    # Проверяем только активные (не внутри #if 0) блоки
    local active=""
    local in_if0=0
    while IFS= read -r line; do
        if [[ "$line" =~ ^[[:space:]]*#if[[:space:]]+0 ]]; then in_if0=1; continue; fi
        if [[ "$line" =~ ^[[:space:]]*#endif ]]; then in_if0=0; continue; fi
        if [[ $in_if0 -eq 0 ]] && [[ "$line" =~ ^[[:space:]]*#define[[:space:]]+(LCD_[A-Z0-9]+) ]]; then
            active="${BASH_REMATCH[1]}"
            break
        fi
    done < "$CONFIG_328"
    case "$active" in
        LCD_ST7565R) echo "ST7565R (LCD 128x64)" ;;
        LCD_ST7735) echo "ST7735 (1.8\" TFT)" ;;
        LCD_HD44780) echo "HD44780 (16x2)" ;;
        LCD_ILI9341) echo "ILI9341 (2.4\")" ;;
        LCD_ILI9163) echo "ILI9163 (1.8\")" ;;
        LCD_ILI9481) echo "ILI9481 (3.5\")" ;;
        LCD_ILI9486) echo "ILI9486 (3.5\")" ;;
        LCD_ILI9488) echo "ILI9488 (3.5\")" ;;
        LCD_SSD1306) echo "SSD1306 (OLED)" ;;
        LCD_SH1106) echo "SH1106 (OLED)" ;;
        LCD_PCD8544) echo "PCD8544 (Nokia)" ;;
        LCD_PCF8814) echo "PCF8814 (96x65)" ;;
        LCD_ST7920) echo "ST7920 (128x64)" ;;
        LCD_STE2007) echo "STE2007 (96x68)" ;;
        LCD_ST7036) echo "ST7036 (16x3)" ;;
        LCD_VT100) echo "VT100 (serial)" ;;
        *) echo "Не найден" ;;
    esac
}
get_status() {
    prepare_file
    local define_name="$1"
    if grep -q "^#define[[:space:]]*$define_name" "$TMP_FILE"; then echo -e "${GREEN}[ВКЛ]${NC}"
    elif grep -q "^// line was: #define[[:space:]]*$define_name" "$TMP_FILE"; then echo -e "${RED}[ВЫКЛ]${NC}"
    elif grep -q "^//#define[[:space:]]*$define_name" "$TMP_FILE"; then echo -e "${RED}[ВЫКЛ]${NC}"
    else echo -e "${YELLOW}[НЕТ]${NC}"; fi
}
toggle_define() {
    local define_name="$1"; local description="$2"; prepare_file
    if grep -q "^#define[[:space:]]*$define_name" "$TMP_FILE"; then
        sed -i "s/^#define[[:space:]]*$define_name/\/\/#define $define_name/" "$TMP_FILE"
        save_file; echo -e "${RED}✔ $description: ВЫКЛЮЧЕНО${NC}"
    elif grep -q "^// line was: #define[[:space:]]*$define_name" "$TMP_FILE"; then
        sed -i "s|^// line was: #define[[:space:]]*$define_name|#define $define_name|" "$TMP_FILE"
        save_file; echo -e "${GREEN}✔ $description: ВКЛЮЧЕНО${NC}"
    elif grep -q "^//#define[[:space:]]*$define_name" "$TMP_FILE"; then
        sed -i "s/^\/\/#define[[:space:]]*$define_name/#define $define_name/" "$TMP_FILE"
        save_file; echo -e "${GREEN}✔ $description: ВКЛЮЧЕНО${NC}"
    else echo -e "${RED}✘ $description: строка не найдена${NC}"; fi
}

# Обновлённая функция смены языка (с поддержкой Русский 1 и Русский 2)
set_language() {
    local lang="$1"; local description="$2"; prepare_file
    for l in UI_ENGLISH UI_BRAZILIAN UI_CZECH UI_CZECH_2 UI_DANISH UI_FRENCH UI_GERMAN UI_ITALIAN UI_POLISH UI_POLISH_2 UI_ROMANIAN UI_RUSSIAN UI_RUSSIAN_2 UI_SPANISH; do
        sed -i -E "s/^([[:space:]]*)#define([[:space:]]+)$l([^A-Za-z0-9_].*)?$/\1\/\/#define\2$l\3/" "$TMP_FILE"
    done
    sed -i -E "s/^([[:space:]]*)\/\/[[:space:]]*#?define[[:space:]]*$lang([^A-Za-z0-9_].*)?$/\1#define $lang\2/" "$TMP_FILE"
    if grep -qE "^#define[[:space:]]*$lang" "$TMP_FILE"; then
        save_file; echo -e "${GREEN}✔ Язык: $description${NC}"
    else echo -e "${RED}✘ Язык $lang не найден${NC}"; fi
}

# Смена MCU (меняет MCU= и PARTNO= в Makefile)
set_board() {
    echo "1) No Strip Grid (штатная)"
    echo "2) Strip Grid = 1 (RES=PD4, A0=PD3, SCL=PD2, SI=PD1)"
    echo "3) Strip Grid = 5 (RES=PD2, A0=PD1, SCL=PD3, SI=PD4, T5)"
    echo "4) Strip Grid = 34 (WL12864/ST7567: A0=PD3, RST=PD4, SCL=PD2, SI=PD1, CS=GND)"
    echo -n "Выбор: "; read -r b
    case "$b" in
      2|3|4)
        local v=5
        [ "$b" = "2" ] && v=1
        [ "$b" = "4" ] && v=34
        local backup_dir="$HOME/esr_project/backups/makefile"
        mkdir -p "$backup_dir" || { echo "Не удалось создать папку резервных копий"; return 1; }
        local backup_file="$backup_dir/Makefile.$(date +%Y%m%d_%H%M%S).bak"
        cp -p "$MAKEFILE" "$backup_file" || { echo "Не удалось создать резервную копию Makefile"; return 1; }
        if grep -qE '^[[:space:]]*#[[:space:]]*STRIP_GRID_BOARD[[:space:]]*=' "$MAKEFILE"; then
            sed -i -E 's/^[[:space:]]*#[[:space:]]*STRIP_GRID_BOARD[[:space:]]*=.*/STRIP_GRID_BOARD = '"$v"'/' "$MAKEFILE"
        elif grep -qE '^[[:space:]]*STRIP_GRID_BOARD[[:space:]]*=' "$MAKEFILE"; then
            sed -i -E 's/^[[:space:]]*STRIP_GRID_BOARD[[:space:]]*=.*/STRIP_GRID_BOARD = '"$v"'/' "$MAKEFILE"
        else
            printf '\nSTRIP_GRID_BOARD = %s\n' "$v" >> "$MAKEFILE"
        fi
        if grep -q -- "-DSTRIP_GRID_BOARD" "$MAKEFILE"; then
            sed -i 's/-DSTRIP_GRID_BOARD[=0-9]*/-DSTRIP_GRID_BOARD='"$v"'/' "$MAKEFILE"
        else
            sed -i '/^[[:space:]]*CFLAGS[[:space:]]*+=[[:space:]]*-DF_CPU/i\CFLAGS += -DSTRIP_GRID_BOARD='"$v" "$MAKEFILE"
        fi
        echo "✔ Плата: Strip Grid (вариант $v)"
        if [ "$v" = "34" ]; then
            echo "Пины: A0=PD3, RESET=PD4, SCL=PD2, SI=PD1, CS=GND."
            echo "Настройки дисплея Strip Grid 34 оставлены без изменений."
        else
            echo "⚠ На Strip Grid PD4 занят LCD_SI — внешний частотомер (T0/PD4) без доработки недоступен."
        fi
        ;;
      1)
        local backup_dir="$HOME/esr_project/backups/makefile"
        mkdir -p "$backup_dir" || { echo "Не удалось создать папку резервных копий"; return 1; }
        local backup_file="$backup_dir/Makefile.$(date +%Y%m%d_%H%M%S).bak"
        cp -p "$MAKEFILE" "$backup_file" || { echo "Не удалось создать резервную копию Makefile"; return 1; }
        sed -i -E 's/^[[:space:]]*STRIP_GRID_BOARD[[:space:]]*=.*/#STRIP_GRID_BOARD = 5/' "$MAKEFILE"
        sed -i '/-DSTRIP_GRID_BOARD/d' "$MAKEFILE"
        echo "✔ Плата: No Strip Grid"
        ;;
      *)
        echo "Отмена: конфигурация платы не изменена."
        ;;
    esac
    sleep 1
}
get_board() {
    local variant
    variant=$(sed -n 's/^[[:space:]]*STRIP_GRID_BOARD[[:space:]]*=[[:space:]]*//p' "$MAKEFILE" | head -n1 | tr -d '\r')
    case "$variant" in
        1|5|34) echo "[Strip Grid $variant]" ;;
        *) echo "[No Strip Grid]" ;;
    esac
}
set_mcu() {
    local mcu="$1"; local partno="$2"; local desc="$3"
    sed -i "s/^MCU[[:space:]]*=.*/MCU = $mcu/" "$MAKEFILE"
    sed -i "s/^PARTNO[[:space:]]*=.*/PARTNO = $partno/" "$MAKEFILE"
    echo -e "${GREEN}✔ MCU: $desc ($mcu / $partno)${NC}"
}

get_mcu() {
    sed -n 's/^[[:space:]]*MCU[[:space:]]*=[[:space:]]*//p' "$MAKEFILE" | head -n 1 | tr -d '\r'
}

set_display() {
    local new_lcd="$1" desc="$2"
    local tmp backup_dir backup_file
    [ -f "$CONFIG_328" ] || { echo -e "${RED}✘ Не найден файл конфигурации: $CONFIG_328${NC}"; return 1; }
    command -v python3 >/dev/null 2>&1 || { echo -e "${RED}✘ Для выбора дисплея нужен Python 3 в Termux.${NC}"; return 1; }

    tmp=$(mktemp "${TMPDIR:-$HOME}/esr-display.XXXXXX") || { echo "Не удалось создать временный файл"; return 1; }
    if ! cp -f "$CONFIG_328" "$tmp"; then
        rm -f "$tmp"
        echo -e "${RED}✘ Не удалось подготовить конфигурацию${NC}"
        return 1
    fi
    sed -i "s/\\r$//" "$tmp"

    if ! python3 - "$tmp" "$new_lcd" << 'PYEOF2'
import sys, re
path, target = sys.argv[1], sys.argv[2]
with open(path, encoding="utf-8") as f:
    lines = f.readlines()

out, i, found = [], 0, False
while i < len(lines):
    line = lines[i]
    stripped = line.strip()
    if re.match(r'^(//)?#if\s+0\b', stripped):
        block = [line]
        i += 1
        while i < len(lines) and not re.match(r'^(//)?#endif\b', lines[i].strip()):
            block.append(lines[i]); i += 1
        if i < len(lines):
            block.append(lines[i]); i += 1
        block_text = ''.join(block)
        has_target = re.search(r'#define\s+' + re.escape(target) + r'\b', block_text) is not None
        has_lcd = re.search(r'#define\s+LCD_[A-Z0-9]+', block_text) is not None
        if has_target:
            found = True
            block = [re.sub(r'^\s*//#if\s+0', '#if 0', x) if re.match(r'^\s*//#if\s+0', x) else x for x in block]
            block = [re.sub(r'^\s*//#endif', '#endif', x) if re.match(r'^\s*//#endif', x) else x for x in block]
        elif has_lcd:
            block = [re.sub(r'^(\s*)#if\s+0', r'\1//#if 0', x) if re.match(r'^\s*#if\s+0', x) else x for x in block]
            block = [re.sub(r'^(\s*)#endif', r'\1//#endif', x) if re.match(r'^\s*#endif', x) else x for x in block]
        out.extend(block)
        continue
    out.append(line); i += 1

if not found:
    print("Не найден блок #if 0 с выбранным дисплеем " + target, file=sys.stderr)
    sys.exit(2)
with open(path, 'w', encoding="utf-8", newline="") as f:
    f.writelines(out)
PYEOF2
    then
        rm -f "$tmp"
        echo -e "${RED}✘ Конфигурация не изменена: не удалось выбрать блок дисплея.${NC}"
        return 1
    fi

    backup_dir="$HOME/esr_project/backups/display"
    mkdir -p "$backup_dir" || { rm -f "$tmp"; echo "Не удалось создать папку резервных копий"; return 1; }
    backup_file="$backup_dir/$(basename "$CONFIG_328").$(date +%Y%m%d_%H%M%S).bak"
    if ! cp -p "$CONFIG_328" "$backup_file"; then
        rm -f "$tmp"
        echo -e "${RED}✘ Не удалось создать резервную копию; исходный файл не изменён.${NC}"
        return 1
    fi
    if ! cp -f "$tmp" "$CONFIG_328"; then
        cp -f "$backup_file" "$CONFIG_328"
        rm -f "$tmp"
        echo -e "${RED}✘ Ошибка записи. Восстановлена резервная копия.${NC}"
        return 1
    fi
    rm -f "$tmp"
    echo -e "${GREEN}✔ Дисплей выбран: $desc${NC}"
    echo "Изменён: $CONFIG_328"
    echo "Резервная копия: $backup_file"
}
# Массовое управление опциями
mass_toggle() {
    local mode="$1"
    local tmp="$TMP_FILE"
    cp "$CONFIG_FILE" "$tmp"
    sed -i "s/\r$//" "$tmp"

    # Список опций, которые можно массово менять
    local opts_on=""
    local opts_off=""
    case "$mode" in
        minimal)
            opts_off="SW_ESR_TOOL SW_UJT SW_SCHOTTKY_BJT SW_C_BE SW_CAP_LEAKAGE SW_PHOTODIODE SW_DIODE_LED SW_R_E24_5_T UI_AUTOHOLD_FOUND BAT_DIVIDER SAVE_POWER SW_SYMBOLS SW_SELFTEST"
            opts_on="SW_ESR"
            ;;
        medium)
            opts_on="SW_ESR SW_ESR_TOOL SW_SELFTEST SW_CAP_LEAKAGE SW_PHOTODIODE SW_DIODE_LED SW_SYMBOLS UI_AUTOHOLD_FOUND BAT_DIVIDER SAVE_POWER"
            opts_off="SW_UJT SW_SCHOTTKY_BJT SW_C_BE SW_R_E24_5_T"
            ;;
        maximum)
            opts_on="SW_ESR SW_ESR_TOOL SW_SELFTEST SW_UJT SW_SCHOTTKY_BJT SW_C_BE SW_CAP_LEAKAGE SW_PHOTODIODE SW_DIODE_LED SW_R_E24_5_T SW_SYMBOLS UI_AUTOHOLD_FOUND BAT_DIVIDER SAVE_POWER"
            opts_off=""
            ;;
        disable_all)
            opts_off="SW_ESR_TOOL SW_UJT SW_SCHOTTKY_BJT SW_C_BE SW_CAP_LEAKAGE SW_PHOTODIODE SW_DIODE_LED SW_R_E24_5_T UI_AUTOHOLD_FOUND SAVE_POWER"
            opts_on="SW_ESR SW_SELFTEST SW_SYMBOLS BAT_DIVIDER"
            ;;
    esac

    for opt in $opts_on; do
        if grep -q "^//#define[[:space:]]*$opt" "$tmp"; then
            sed -i "s|^//#define[[:space:]]*$opt|#define $opt|" "$tmp"
        fi
    done
    for opt in $opts_off; do
        if grep -q "^#define[[:space:]]*$opt" "$tmp"; then
            sed -i "s|^#define[[:space:]]*$opt|//#define $opt|" "$tmp"
        fi
    done

    cp "$tmp" "$CONFIG_FILE"
    echo -e "${GREEN}✔ Профиль применён: $mode${NC}"
    echo "  Включено: $opts_on"
    echo "  Выключено: $opts_off"
    echo ""
    echo -e "${YELLOW}Не забудь пересобрать прошивку (menu.sh → 1)!${NC}"
}





show_fw_map() {
    clear
    echo -e "${CYAN}=== КАРТА ПРОШИВКИ (активные настройки) ===${NC}"
    echo "Процессор:  $(grep -E "^MCU[[:space:]]*=" "$MAKEFILE" | head -1 | sed "s/.*=[[:space:]]*//")"
    echo "Частота:    $(grep -E "^FREQ[[:space:]]*=" "$MAKEFILE" | head -1 | sed "s/.*=[[:space:]]*//") МГц"
    echo "Плата:      $(get_board)"
    local disp=$(awk '/^[[:space:]]*#if[[:space:]]+0/{f=1;next} /^[[:space:]]*#endif/{f=0;next} !f && /^#define[[:space:]]+LCD_(ST7565R|ST7735|HD44780|SSD1306|ILI9341|ST7920|SH1106|PCD8544|PCF8814|STE2007)/{print $2; exit}' "$CONFIG_328")
    echo "Дисплей:    ${disp:-не определён}"
    local sg=$(grep -E "^STRIP_GRID_BOARD[[:space:]]*=" "$MAKEFILE" | head -1 | sed "s/.*=[[:space:]]*//" | tr -d "\r")
    [ -z "$sg" ] && sg=0
    local p_reset p_cs p_a0 p_scl p_si
    if [ "$sg" = "5" ]; then p_reset=PD2; p_cs=PD5; p_a0=PD1; p_scl=PD3; p_si=PD4
    elif [ "$sg" = "1" ]; then p_reset=PD4; p_cs=PD5; p_a0=PD3; p_scl=PD2; p_si=PD1
    else p_reset=PD0; p_cs=PD5; p_a0=PD1; p_scl=PD2; p_si=PD3; fi
    echo "Пины LCD:   PORT=PORTD RESET=$p_reset CS=$p_cs A0=$p_a0 SCL=$p_scl SI=$p_si"
    echo
    echo "Включённые опции:"
    grep -E "^#define[[:space:]]+(SW_|HW_|UI_|BAT_|LC_|FREQ_|POWER_|DATA_|SAVE_|FUNC_)" "$CONFIG_FILE" | awk '{print "  + " $2}' | sort -u
    echo
    read -p "Enter..."
}
show_configuration_overview() {
    clear
    local mcu partno freq board display enabled disabled missing
    mcu=$(grep -E "^[[:space:]]*MCU[[:space:]]*=" "$MAKEFILE" | head -1 | cut -d= -f2- | xargs)
    partno=$(grep -E "^[[:space:]]*PARTNO[[:space:]]*=" "$MAKEFILE" | head -1 | cut -d= -f2- | xargs)
    freq=$(get_freq | tr -d '\r')
    board=$(get_board)
    display=$(get_display)
    enabled=$(grep -Ec '^[[:space:]]*#define[[:space:]]+(SW_|HW_|UI_|BAT_|LC_|FREQ_|POWER_|DATA_|SAVE_|FUNC_)' "$CONFIG_FILE" || true)
    disabled=$(grep -Ec '^[[:space:]]*//[[:space:]]*#define[[:space:]]+(SW_|HW_|UI_|BAT_|LC_|FREQ_|POWER_|DATA_|SAVE_|FUNC_)' "$CONFIG_FILE" || true)
    echo -e "${CYAN}=== ОБЗОР КОНФИГУРАЦИИ ТЕСТЕРА ===${NC}"
    echo "Проект:       $BASE_DIR"
    echo "Конфигурация: $CONFIG_FILE"
    echo "MCU:          ${mcu:-не задан} (avrdude: ${partno:-не задан})"
    echo "Частота:      ${freq:-не задан} МГц"
    echo "Плата:        $board"
    echo "Дисплей:      $display"
    echo "Опции:        включено $enabled / выключено $disabled"
    echo
    echo "--- Включённые опции ---"
    grep -E '^[[:space:]]*#define[[:space:]]+(SW_|HW_|UI_|BAT_|LC_|FREQ_|POWER_|DATA_|SAVE_|FUNC_)' "$CONFIG_FILE" |
      sed -E 's/^[[:space:]]*#define[[:space:]]+//' | sort -u | sed 's/^/  + /'
    echo
    echo "--- Выключенные опции ---"
    grep -E '^[[:space:]]*//[[:space:]]*#define[[:space:]]+(SW_|HW_|UI_|BAT_|LC_|FREQ_|POWER_|DATA_|SAVE_|FUNC_)' "$CONFIG_FILE" |
      sed -E 's/^[[:space:]]*\/\/[[:space:]]*#define[[:space:]]+//' | sort -u | sed 's/^/  - /'
    echo
    echo "Примечание: это состояние макросов в выбранном MCU-файле."
    read -p "Enter..."
}

show_fw_map_full() {
    clear
    echo -e "${CYAN}=== ПОЛНАЯ КАРТА ПРОШИВКИ ===${NC}"
    echo "Процессор:  $(grep -E "^MCU[[:space:]]*=" "$MAKEFILE" | head -1 | sed "s/.*=[[:space:]]*//")"
    echo "Частота:    $(grep -E "^FREQ[[:space:]]*=" "$MAKEFILE" | head -1 | sed "s/.*=[[:space:]]*//") МГц"
    echo "Плата:      $(get_board)"
    echo
    echo "--- Опции ---"
    grep -E "^(//)?#define[[:space:]]+(SW_|HW_|UI_|BAT_|LC_|FREQ_|POWER_|DATA_|SAVE_|FUNC_)" "$CONFIG_FILE" | awk '{on=(substr($0,1,2)!="//"); printf "  %s %s\n", (on?"[ON ]":"[OFF]"), $2}' | sort -k2
    echo
    read -p "Enter..."
}

build_firmware() {
    if [ -f ~/esr_project/active_dir.txt ]; then
        BASE_DIR=$(cat ~/esr_project/active_dir.txt)
    fi
    echo "Папка исходников: $BASE_DIR"
    echo -n "Enter — собирать здесь, или введите другой путь: "
    read -r src
    [ -n "$src" ] && BASE_DIR="$src"
    if [ ! -d "$BASE_DIR" ] || [ ! -f "$BASE_DIR/Makefile" ]; then echo -e "${RED}✘ Некорректная папка проекта: $BASE_DIR${NC}"; read -p "Enter..."; return 1; fi
    esr_set_active_project "$BASE_DIR" || { echo -e "${RED}✘ Не удалось сохранить последний проект${NC}"; read -p "Enter..."; return 1; }
    proot-distro login debian -- bash -o pipefail -c "cd '$BASE_DIR' && make -j4 2>&1 | tee /dev/stderr | tail -n 30"
    if [ $? -eq 0 ] && [ -s "$BASE_DIR/ComponentTester.hex" ] && [ -s "$BASE_DIR/ComponentTester.eep" ]; then
        ~/esr_project/size_check.sh
        local smart=$(~/esr_project/generate_name.sh)
        if cp -f "$BASE_DIR/ComponentTester.hex" "/storage/emulated/0/Download/${smart}.hex" &&
           cp -f "$BASE_DIR/ComponentTester.eep" "/storage/emulated/0/Download/${smart}.eep" &&
           cp -f "$BASE_DIR/ComponentTester.hex" "/storage/emulated/0/Download/ComponentTester.hex" &&
           cp -f "$BASE_DIR/ComponentTester.eep" "/storage/emulated/0/Download/ComponentTester.eep"; then
            echo -e "${GREEN}✔ Готово: HEX + EEP сохранены в Download (именованная и базовая пары).${NC}"
        else
            echo -e "${RED}✘ Сборка прошла, но экспорт пары HEX/EEP не удался.${NC}"
        fi
    else
        echo -e "${RED}✘ Ошибка сборки или отсутствует HEX/EEP; экспорт отменён.${NC}"
    fi
    read -p "Enter..."
}

source ~/esr_project/help_main.sh
# Приоритет — последний корректный проект; список показывается только при отсутствии сохранённого пути.
if [ ! -d "$BASE_DIR" ] || [ ! -f "$BASE_DIR/Makefile" ]; then
  src_count=$(find "/storage/emulated/0/Download/ESR_Project/firmware" -mindepth 1 -maxdepth 1 -type d -name 'ComponentTester-*' 2>/dev/null | wc -l)
  if [ "$src_count" -eq 1 ]; then
    BASE_DIR=$(find "/storage/emulated/0/Download/ESR_Project/firmware" -mindepth 1 -maxdepth 1 -type d -name 'ComponentTester-*' 2>/dev/null | head -n 1)
  elif [ "$src_count" -gt 1 ]; then
    mapfile -t projects < <(find "/storage/emulated/0/Download/ESR_Project/firmware" -mindepth 1 -maxdepth 1 -type d -name 'ComponentTester-*' 2>/dev/null | sort)
    echo "Выберите папку исходников прошивки:"
    for i in "${!projects[@]}"; do printf '  %d) %s\n' "$((i+1))" "${projects[$i]}"; done
    read -r -p "Ваш выбор: " c
    if [[ "$c" =~ ^[0-9]+$ ]] && [ "$c" -ge 1 ] && [ "$c" -le "${#projects[@]}" ]; then BASE_DIR="${projects[$((c-1))]}"; fi
  fi
fi
[ -d "$BASE_DIR" ] && [ -f "$BASE_DIR/Makefile" ] || { echo "Ошибка: папка проекта не найдена или нет Makefile: $BASE_DIR"; exit 1; }
esr_set_active_project "$BASE_DIR" || { echo "Не удалось сохранить активный проект"; exit 1; }
MAKEFILE="$BASE_DIR/Makefile"
CONFIG_FILE=$(esr_config_for_mcu "$BASE_DIR")
CONFIG_328="$CONFIG_FILE"
[ -f "$MAKEFILE" ] || { echo "Ошибка: Makefile не найден: $MAKEFILE"; exit 1; }
[ -f "$CONFIG_FILE" ] || { echo "Ошибка: конфигурация MCU не найдена: $CONFIG_FILE"; exit 1; }
TMP_FILE="$HOME/esr_project/temp_$(basename "$CONFIG_FILE")_$(printf '%s' "$BASE_DIR" | cksum | awk '{print $1}').h"
echo "Папка исходников: $BASE_DIR"

while true; do
    clear
    ~/esr_project/size_check.sh 2>/dev/null | tail -n 8
    echo -e "${YELLOW}=========================================${NC}"
    echo -e "${YELLOW}   РЕДАКТОР ПРОШИВКИ ESR-ТЕСТЕРА        ${NC}"
    echo -e "${YELLOW}=========================================${NC}"
    echo -e "  Язык:    ${CYAN}$(get_lang)${NC}"
    echo -e "  MCU:     ${CYAN}$(get_mcu)${NC}  (PARTNO: $(grep -E '^[[:space:]]*PARTNO[[:space:]]*=' "$MAKEFILE" | head -1 | cut -d= -f2- | xargs))"
    echo -e "  Частота: ${CYAN}$(get_freq) МГц${NC}"
    echo -e "  Дисплей: ${CYAN}$(get_display)${NC}"
    echo -e "  Плата:   ${CYAN}$(get_board)${NC}"
    echo -e "  Опции:   ${CYAN}$(grep -Ec '^[[:space:]]*#define[[:space:]]+(SW_|HW_|UI_|BAT_|LC_|FREQ_|POWER_|DATA_|SAVE_|FUNC_)' "$CONFIG_FILE" || true) включено${NC}"
    echo "========================================="
    echo "1) Язык интерфейса"
    echo "2) Частота кварца (Makefile)"
    echo "3) Микроконтроллер (MCU): $(get_mcu)"
    echo "4) Дисплей: $(get_display)"
    echo "5) ESR-измерения (SW_ESR) $(get_status SW_ESR)"
    echo "6) Старая ESR-методика (SW_OLD_ESR) $(get_status SW_OLD_ESR)"
    echo "7) Проверка стабилитронов (HW_ZENER) $(get_status HW_ZENER)"
    echo "8) Калибровка (SW_SELFTEST) $(get_status SW_SELFTEST)"
    echo "9) Генератор ШИМ (SW_PWM_SIMPLE) $(get_status SW_PWM_SIMPLE)"
    echo "10) Измерение индуктивности (SW_INDUCTOR) $(get_status SW_INDUCTOR)"
    echo "11) IR-приёмник (SW_IR_RECEIVER) $(get_status SW_IR_RECEIVER)"
    echo "12) Buzzer (HW_BUZZER) $(get_status HW_BUZZER)"
    echo "13) Логический пробник (HW_LOGIC_PROBE) $(get_status HW_LOGIC_PROBE)"
    echo "14) Проверка батареи (BAT_DIVIDER) $(get_status BAT_DIVIDER)"
    echo "15) Цветной дисплей (UI_PROBE_COLORS) $(get_status UI_PROBE_COLORS)"
    echo "16) Символы на дисплее (SW_SYMBOLS) $(get_status SW_SYMBOLS)"
    echo "17) Настройка энкодера (пины + вкл/выкл)"
    echo "18) Частотомер (HW_FREQ_COUNTER_EXT) $(get_status HW_FREQ_COUNTER_EXT)"
    echo "19) Оптопары (SW_OPTO_COUPLER) $(get_status SW_OPTO_COUPLER)"
    echo "20) UJT (SW_UJT) $(get_status SW_UJT)"
    echo "21) Диод Шоттки (SW_SCHOTTKY_BJT) $(get_status SW_SCHOTTKY_BJT)"
    echo "22) Ёмкость База-Эмиттер (SW_C_BE) $(get_status SW_C_BE)"
    echo "23) Аппаратные опции..."
    echo "24) Настройки интерфейса..."
    echo "25) Дополнительные функции..."
    echo "26) Массовое управление опциями (профили)"
    echo "27) Настройка точности измерений"
    echo "28) Собрать прошивку"
    echo "29) Плата (Strip Grid / No Strip Grid) $(get_board)"
    echo "30) Карта прошивки (только включённые)"
    echo "31) Полная карта прошивки (все опции)"
    echo "32) Обзор конфигурации (проект, MCU, плата, все опции)"
    echo "0) Назад"
    echo -n "Выберите действие (или номер с ? для справки): "
    read choice
    if [[ "$choice" =~ ^([0-9]+)\?$ ]]; then show_help "${BASH_REMATCH[1]}"; continue; fi

    # === Массовое переключение опций через пробел/запятую ===
    if [[ "$choice" =~ [[:space:],] ]] && [[ ! "$choice" =~ ^[0-9]+\?$ ]]; then
        for c in $(echo "$choice" | tr ',' ' '); do
            if [[ "$c" =~ ^[0-9]+$ ]]; then
                case $c in
                    5) toggle_define "SW_ESR" "ESR";;
                    6) toggle_define "SW_OLD_ESR" "Старая ESR";;
                    7) toggle_define "HW_ZENER" "Стабилитроны";;
                    8) toggle_define "SW_SELFTEST" "Калибровка";;
                    9) toggle_define "SW_PWM_SIMPLE" "ШИМ";;
                    10) toggle_define "SW_INDUCTOR" "Индуктивность";;
                    11) toggle_define "SW_IR_RECEIVER" "IR-приёмник";;
                    12) toggle_define "HW_BUZZER" "Buzzer";;
                    13) toggle_define "HW_LOGIC_PROBE" "Логич. пробник";;
                    14) toggle_define "BAT_DIVIDER" "Батарея";;
                    15) toggle_define "UI_PROBE_COLORS" "Цветной дисплей";;
                    16) toggle_define "SW_SYMBOLS" "Символы";;
                    18) toggle_define "HW_FREQ_COUNTER_EXT" "Частотомер";;
                    19) toggle_define "SW_OPTO_COUPLER" "Оптопары";;
                    20) toggle_define "SW_UJT" "UJT";;
                    21) toggle_define "SW_SCHOTTKY_BJT" "Диод Шоттки";;
                    22) toggle_define "SW_C_BE" "Ёмкость Б-Э";;
                    *) echo -e "${YELLOW}Пункт $c не поддерживает массовое переключение${NC}";;
                esac
            fi
        done
        sleep 2
        continue
    fi
    # === Конец массового переключения ===
    case $choice in
        24) ~/esr_project/interface_options.sh ;;
        1)
            clear
            echo "Выберите язык:"
            echo "1) Английский"
            echo "2) Русский 1 (стандартный шрифт)"
            echo "3) Русский 2 (альтернативный шрифт)"
            echo "4) Немецкий"
            echo "5) Французский"
            echo "6) Испанский"
            echo "7) Итальянский"
            echo "0) Назад"
            read -p "Ваш выбор: " lang
            case $lang in
                1) set_language "UI_ENGLISH" "Английский" ;;
                2) set_language "UI_RUSSIAN" "Русский 1" ;;
                3) set_language "UI_RUSSIAN_2" "Русский 2" ;;
                4) set_language "UI_GERMAN" "Немецкий" ;;
                5) set_language "UI_FRENCH" "Французский" ;;
                6) set_language "UI_SPANISH" "Испанский" ;;
                7) set_language "UI_ITALIAN" "Итальянский" ;;
                0) ;;
            esac; sleep 1 ;;
        4)
            clear
            echo "Выберите дисплей:"
            echo "1) ST7565R (LCD 128x64) — DUOWEISI 12864B5, стандартный T4"
            echo "2) ST7735 (1.8\" TFT) — цветной"
            echo "3) HD44780 (16x2) — текстовый"
            echo "4) SSD1306 (OLED 128x64)"
            echo "5) SH1106 (OLED 128x64)"
            echo "6) ILI9341 (2.4\" TFT)"
            echo "7) ILI9163 (1.8\" TFT)"
            echo "8) PCD8544 (Nokia 5110)"
            echo "9) ST7920 (128x64)"
            echo "0) Назад"
            read -p "Ваш выбор: " d
            case $d in
                1) set_display "LCD_ST7565R" "ST7565R (LCD 128x64)" ;;
                2) set_display "LCD_ST7735" "ST7735 (1.8\" TFT)" ;;
                3) set_display "LCD_HD44780" "HD44780 (16x2)" ;;
                4) set_display "LCD_SSD1306" "SSD1306 (OLED)" ;;
                5) set_display "LCD_SH1106" "SH1106 (OLED)" ;;
                6) set_display "LCD_ILI9341" "ILI9341 (2.4\")" ;;
                7) set_display "LCD_ILI9163" "ILI9163 (1.8\")" ;;
                8) set_display "LCD_PCD8544" "PCD8544 (Nokia)" ;;
                9) set_display "LCD_ST7920" "ST7920 (128x64)" ;;
                0) ;;
            esac; sleep 1 ;;
        2) clear; echo -n "Частота (8/16/20): "; read freq; if [[ "$freq" =~ ^(8|16|20)$ ]]; then sed -i "s/^FREQ[[:space:]]*=[[:space:]]*[0-9]*/FREQ = $freq/" "$MAKEFILE"; echo -e "${GREEN}✔ Частота: $freq МГц${NC}"; else echo -e "${RED}Неверно.${NC}"; fi; sleep 1 ;;
        3)
            clear
            echo "Выберите MCU:"
            echo "1) ATmega328/328P  (atmega328 / m328p)  — 32KB Flash, 2KB RAM, 1KB EEPROM"
            echo "2) ATmega324P      (atmega324p / m324p) — 32KB Flash, 2KB RAM, 1KB EEPROM"
            echo "3) ATmega644/644P  (atmega644 / m644p)  — 64KB Flash, 4KB RAM, 2KB EEPROM"
            echo "4) ATmega1284/1284P (atmega1284 / m1284p) — 128KB Flash, 16KB RAM, 4KB EEPROM"
            echo "5) ATmega640       (atmega640 / m640)   — 64KB Flash, 8KB RAM, 4KB EEPROM"
            echo "6) ATmega1280      (atmega1280 / m1280) — 128KB Flash, 8KB RAM, 4KB EEPROM"
            echo "7) ATmega2560      (atmega2560 / m2560) — 256KB Flash, 8KB RAM, 4KB EEPROM"
            echo "0) Назад"
            read -p "Ваш выбор: " mcu
            case $mcu in
                1) set_mcu "atmega328" "m328p" "ATmega328/328P" ;;
                2) set_mcu "atmega324p" "m324p" "ATmega324P" ;;
                3) set_mcu "atmega644" "m644p" "ATmega644/644P" ;;
                4) set_mcu "atmega1284" "m1284p" "ATmega1284/1284P" ;;
                5) set_mcu "atmega640" "m640" "ATmega640" ;;
                6) set_mcu "atmega1280" "m1280" "ATmega1280" ;;
                7) set_mcu "atmega2560" "m2560" "ATmega2560" ;;
                0) ;;
            esac; sleep 1 ;;
        5) toggle_define "SW_ESR" "ESR"; sleep 1 ;;
        6) toggle_define "SW_OLD_ESR" "Старая ESR"; sleep 1 ;;
        7) toggle_define "HW_ZENER" "Стабилитроны"; sleep 1 ;;
        9) toggle_define "SW_PWM_SIMPLE" "ШИМ"; sleep 1 ;;
        10) toggle_define "SW_INDUCTOR" "Индуктивность"; sleep 1 ;;
        11) toggle_define "SW_IR_RECEIVER" "IR-приёмник"; sleep 1 ;;
        12) toggle_define "HW_BUZZER" "Buzzer"; sleep 1 ;;
        13) toggle_define "HW_LOGIC_PROBE" "Логич. пробник"; sleep 1 ;;
        14) toggle_define "BAT_DIVIDER" "Батарея"; sleep 1 ;;
        15) toggle_define "UI_PROBE_COLORS" "Цветной дисплей"; sleep 1 ;;
        16) toggle_define "SW_SYMBOLS" "Символы"; sleep 1 ;;
        17) ~/esr_project/encoder_pins.sh ;;
        18) toggle_define "HW_FREQ_COUNTER_EXT" "Частотомер"; sleep 1 ;;
        19) toggle_define "SW_OPTO_COUPLER" "Оптопары"; sleep 1 ;;
        20) toggle_define "SW_UJT" "UJT"; sleep 1 ;;
        21) toggle_define "SW_SCHOTTKY_BJT" "Диод Шоттки"; sleep 1 ;;
        22) toggle_define "SW_C_BE" "Ёмкость Б-Э"; sleep 1 ;;
        23) ~/esr_project/hardware_options.sh ;;
        24) ~/esr_project/interface_options.sh ;;
        25) ~/esr_project/firmware_editor_extra.sh ;;
        27) ~/esr_project/precision_editor.sh ;;
        28) build_firmware ;;
        29) set_board ;;
        30) show_fw_map ;;
        31) show_fw_map_full ;;
        32) show_configuration_overview ;;
        26)
            clear
            echo "Массовое управление опциями:"
            echo "1) Профиль «Минимальная» (только базовые измерения, максимум свободного места)"
            echo "2) Профиль «Средняя» (ESR + калибровка + батарея)"
            echo "3) Профиль «Максимальная» (всё, что влезет)"
            echo "4) Отключить все второстепенные (оставить базовые + ESR)"
            echo "0) Назад"
            read -p "Ваш выбор: " m
            case $m in
                1) mass_toggle "minimal"; sleep 3 ;;
                2) mass_toggle "medium"; sleep 3 ;;
                3) mass_toggle "maximum"; sleep 3 ;;
                4) mass_toggle "disable_all"; sleep 3 ;;
                0) ;;
            esac ;;
        8)
            toggle_define "SW_SELFTEST" "Калибровка"
            ;;
        0) break ;;
        *) sleep 1 ;;
    esac
done
