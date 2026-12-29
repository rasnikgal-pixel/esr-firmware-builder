#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"
source "$HOME/esr_project/project_context.sh"
BASE_DIR=$(esr_project_dir) || exit 1
CONFIG_FILE=$(esr_config_for_mcu "$BASE_DIR")
DL_DIR="/storage/emulated/0/Download"
[ -f "$CONFIG_FILE" ] || { echo "Не найдена конфигурация процессора: $CONFIG_FILE"; exit 1; }

get_current_display() {
    if grep -q "^#define[[:space:]]*LCD_ST7735" "$CONFIG_FILE"; then echo "ST7735 (1.8\" TFT)"
    elif grep -q "^#define[[:space:]]*LCD_HD44780" "$CONFIG_FILE"; then echo "HD44780 (16x2 текстовый)"
    elif grep -q "^#define[[:space:]]*LCD_ILI9341" "$CONFIG_FILE"; then echo "ILI9341 (2.4\" TFT)"
    elif grep -q "^#define[[:space:]]*LCD_SSD1306" "$CONFIG_FILE"; then echo "SSD1306 (OLED 128x64)"
    elif grep -q "^#define[[:space:]]*LCD_ST7565R" "$CONFIG_FILE"; then echo "ST7565R (LCD 128x64)"
    elif grep -q "^#define[[:space:]]*LCD_PCD8544" "$CONFIG_FILE"; then echo "PCD8544 (Nokia 5110)"
    else echo "Неизвестно (возможно, закомментировано)"; fi
}

show_display_help() {
    local num="$1"; clear
    echo -e "${YELLOW}=========================================${NC}"
    case $num in
        1) echo -e "${CYAN}HD44780 (16x2 текстовый)${NC}"
           echo "Интерфейс: 4-бит параллельный."
           echo "Пины по умолчанию ($(basename "$CONFIG_FILE")):"
           echo "  DB4-DB7 -> PD0-PD3"
           echo "  RS -> PD4"
           echo "  E -> PD5"
           echo "  R/W -> GND"
           echo "Особенности: самый простой и дешёвый, но только текст." ;;
        2) echo -e "${CYAN}ST7735 (1.8\" TFT)${NC}"
           echo "Интерфейс: 4-проводный SPI (bit-bang)."
           echo "Пины по умолчанию ($(basename "$CONFIG_FILE")):"
           echo "  /RES -> PD4"
           echo "  /CS -> PD5"
           echo "  D/C -> PD3"
           echo "  SCL -> PD2"
           echo "  SDA -> PD1"
           echo "Особенности: цветной, 128x160, требует настройки LCD_OFFSET_X/Y." ;;
        3) echo -e "${CYAN}ST7735 Semi (частично совместимый)${NC}"
           echo "Интерфейс: 4-проводный SPI."
           echo "Отличается от обычного ST7735 тем, что поддерживает не все SPI-команды." ;;
        4) echo -e "${CYAN}ILI9341 (2.4\" TFT)${NC}"
           echo "Интерфейс: 4-проводный SPI или 8-бит параллельный."
           echo "Пины по умолчанию ($(basename "$CONFIG_FILE")):"
           echo "  /RES -> PD4"
           echo "  /CS -> PD5"
           echo "  D/C -> PD3"
           echo "  SCK -> PD2"
           echo "  SDI -> PD1"
           echo "Особенности: цветной, 240x320." ;;
        5) echo -e "${CYAN}SSD1306 (OLED 128x64)${NC}"
           echo "Интерфейс: I2C или SPI."
           echo "Пины по умолчанию ($(basename "$CONFIG_FILE")):"
           echo "  /RES -> PD4"
           echo "  /CS -> PD5"
           echo "  D/C -> PD3"
           echo "  SCLK -> PD2"
           echo "  SDIN -> PD1"
           echo "Особенности: монохромный, маленький, но очень контрастный." ;;
        6) echo -e "${CYAN}ST7565R (LCD 128x64)${NC}"
           echo "Интерфейс: SPI."
           echo "Пины по умолчанию ($(basename "$CONFIG_FILE")):"
           echo "  /RES -> PD0"
           echo "  /CS1 -> PD5"
           echo "  A0 -> PD1"
           echo "  SCL -> PD2"
           echo "  SI -> PD3"
           echo "Особенности: монохромный, часто используется в ESR-тестерах." ;;
        7) echo -e "${CYAN}PCD8544 (Nokia 5110)${NC}"
           echo "Интерфейс: SPI."
           echo "Пины по умолчанию ($(basename "$CONFIG_FILE")):"
           echo "  /RES -> PD4"
           echo "  /SCE -> PD5"
           echo "  D/C -> PD3"
           echo "  SCLK -> PD2"
           echo "  SDIN -> PD1"
           echo "Особенности: монохромный, 84x48." ;;
        8) echo -e "${CYAN}Инструкция по смене дисплея${NC}"
           echo "1. В этом меню выберите экспорт конфигурации."
           echo "2. Откройте скачанный файл в любом редакторе на телефоне."
           echo "3. Раскомментируйте нужный блок (#if 0 -> #if 1 или уберите //)."
           echo "4. Закомментируйте старый блок."
           echo "5. Сохраните файл."
           echo "6. Вернитесь сюда и выберите импорт конфигурации."
           echo "7. Пересоберите прошивку." ;;
    esac
    echo ""; read -p "Нажмите Enter..."
}

while true; do
    clear
    echo -e "${YELLOW}=========================================${NC}"
    echo -e "${YELLOW}   НАСТРОЙКА ДИСПЛЕЯ                     ${NC}"
    echo -e "${YELLOW}=========================================${NC}"
    echo -e "Текущий дисплей: ${CYAN}$(get_current_display)${NC}"
    echo "========================================="
    echo "1) Справка: HD44780 (16x2)"
    echo "2) Справка: ST7735 (1.8\" TFT)"
    echo "3) Справка: ST7735 Semi"
    echo "4) Справка: ILI9341 (2.4\" TFT)"
    echo "5) Справка: SSD1306 (OLED)"
    echo "6) Справка: ST7565R (LCD)"
    echo "7) Справка: PCD8544 (Nokia)"
    echo "8) Инструкция по смене дисплея"
    echo "9) Экспорт $(basename "$CONFIG_FILE") для редактирования"
    echo "10) Импорт отредактированного $(basename "$CONFIG_FILE")"
    echo "0) Назад"
    echo -n "Выберите действие: "
    read choice
    case $choice in
        1|2|3|4|5|6|7) show_display_help "$choice" ;;
        8) show_display_help 8 ;;
        9) EDIT_FILE="$DL_DIR/$(basename "$CONFIG_FILE" .h)_edit.h"; cp -p "$CONFIG_FILE" "$EDIT_FILE" && echo "Копия для редактирования: $EDIT_FILE"; read -p "Нажмите Enter..." ;;
        10) EDIT_FILE="$DL_DIR/$(basename "$CONFIG_FILE" .h)_edit.h"; if [ -f "$EDIT_FILE" ]; then mkdir -p "$HOME/esr_project/backups/display"; BK="$HOME/esr_project/backups/display/$(basename "$CONFIG_FILE").$(date +%Y%m%d_%H%M%S).bak"; if cp -p "$CONFIG_FILE" "$BK" && cp "$EDIT_FILE" "$CONFIG_FILE"; then echo "Обновлён $(basename "$CONFIG_FILE")."; echo "Резервная копия: $BK"; else [ -f "$BK" ] && cp -p "$BK" "$CONFIG_FILE"; echo "Ошибка импорта; исходный файл восстановлен."; fi; else echo "Файл $EDIT_FILE не найден в $DL_DIR"; fi; read -p "Нажмите Enter..." ;;
        0) break ;;
        *) sleep 1 ;;
    esac
done
