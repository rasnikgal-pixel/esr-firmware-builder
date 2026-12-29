#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"
source "$HOME/esr_project/project_context.sh"
BASE_DIR=$(esr_project_dir) || exit 1
CONFIG_FILE=$(esr_config_for_mcu "$BASE_DIR")
EDIT_FILE="$BASE_DIR/$(basename "${CONFIG_FILE%.h}")_edit.h"
DL_DIR="/storage/emulated/0/Download"
TMP_FILE="$HOME/esr_project/temp_$(basename "$CONFIG_FILE")"

prepare_file() { cp "$CONFIG_FILE" "$TMP_FILE" 2>/dev/null; sed -i "s/\r$//" "$TMP_FILE" 2>/dev/null; }
save_file() { mkdir -p "$HOME/esr_project/backups/display"; cp -p "$CONFIG_FILE" "$HOME/esr_project/backups/display/$(basename "$CONFIG_FILE").$(date +%Y%m%d_%H%M%S).bak" && cp "$TMP_FILE" "$CONFIG_FILE" 2>/dev/null; }

get_current_display() {
    prepare_file
    if grep -q "^[[:space:]]*#define[[:space:]]*LCD_ST7735" "$TMP_FILE"; then echo "ST7735"
    elif grep -q "^#define[[:space:]]*LCD_HD44780" "$TMP_FILE"; then echo "HD44780"
    elif grep -q "^#define[[:space:]]*LCD_ILI9341" "$TMP_FILE"; then echo "ILI9341"
    elif grep -q "^#define[[:space:]]*LCD_SSD1306" "$TMP_FILE"; then echo "SSD1306"
    elif grep -q "^#define[[:space:]]*LCD_ST7565R" "$TMP_FILE"; then echo "ST7565R"
    elif grep -q "^#define[[:space:]]*LCD_PCD8544" "$TMP_FILE"; then echo "PCD8544"
    else echo "Неизвестно"; fi
}

while true; do
    clear
    echo -e "${YELLOW}=========================================${NC}"
    echo -e "${YELLOW}   НАСТРОЙКА ДИСПЛЕЯ (без nano)         ${NC}"
    echo -e "${YELLOW}=========================================${NC}"
    echo -e "Текущий дисплей: ${CYAN}$(get_current_display)${NC}"
    echo "========================================="
    echo "1) Экспорт $(basename "$CONFIG_FILE") для редактирования"
    echo "2) Импорт отредактированного $(basename "$CONFIG_FILE")"
    echo "3) Справка по дисплеям"
    echo "0) Назад"
    echo -n "Выберите действие: "
    read choice
    case $choice in
        1)
            cp "$CONFIG_FILE" "$EDIT_FILE"
            echo "Файл скопирован в: $EDIT_FILE"
            echo "Откройте его в DroidScript или другом редакторе на телефоне."
            echo "После редактирования вернитесь сюда и выберите пункт 2."
            read -p "Нажмите Enter..."
            ;;
        2)
            if [ -f "$EDIT_FILE" ]; then
                mkdir -p "$HOME/esr_project/backups/display"
                BK="$HOME/esr_project/backups/display/$(basename "$CONFIG_FILE").$(date +%Y%m%d_%H%M%S).bak"
                if cp -p "$CONFIG_FILE" "$BK" && cp "$EDIT_FILE" "$CONFIG_FILE"; then
                    echo "Файл $(basename "$CONFIG_FILE") обновлён."
                    echo "Резервная копия: $BK"
                else
                    [ -f "$BK" ] && cp -p "$BK" "$CONFIG_FILE"
                    echo "Ошибка импорта. Исходная конфигурация восстановлена."
                fi
            else
                echo "Файл $EDIT_FILE не найден. Сначала сделайте экспорт (пункт 1)."
            fi
            read -p "Нажмите Enter..."
            ;;
        3)
            clear
            echo "Справка по дисплеям:"
            echo "1) HD44780 — 4-бит параллельный. Пины: DB4-PD0, DB5-PD1, DB6-PD2, DB7-PD3, RS-PD4, E-PD5."
            echo "2) ST7735 — SPI. Пины: /RES-PD4, /CS-PD5, D/C-PD3, SCL-PD2, SDA-PD1."
            echo "3) ST7735 Semi — то же, но для частично совместимых модулей."
            echo "4) ILI9341 — SPI или 8-бит параллельный. 240x320."
            echo "5) SSD1306 — I2C или SPI. 128x64 OLED."
            echo "6) ST7565R — SPI. 128x64 LCD."
            echo "7) PCD8544 — SPI. 84x48 Nokia."
            read -p "Нажмите Enter..."
            ;;
        0) break ;;
        *) sleep 1 ;;
    esac
done
