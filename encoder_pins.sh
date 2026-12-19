#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"
CONFIG_328="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/config_328.h"
CONFIG_H="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/config.h"
TMP_328="$HOME/esr_project/temp_config_328.h"

prepare_file() { cp "$CONFIG_328" "$TMP_328" 2>/dev/null; sed -i "s/\r$//" "$TMP_328" 2>/dev/null; }
save_file() { cp "$TMP_328" "$CONFIG_328" 2>/dev/null; }
get_pin() {
    prepare_file
    local var="$1"
    grep "^#define[[:space:]]*$var" "$TMP_328" | head -n 1 | sed "s/.*[[:space:]]//"
}
get_encoder_status() {
    if grep -q "^#define[[:space:]]*HW_ENCODER" "$CONFIG_H"; then
        echo -e "${GREEN}[ВКЛ]${NC}"
    else
        echo -e "${RED}[ВЫКЛ]${NC}"
    fi
}

show_encoder_help() {
    clear
    echo -e "${YELLOW}=========================================${NC}"
    echo -e "${CYAN}Подключение энкодера (EC11 / Bourns PEC11R)${NC}"
    echo -e "${YELLOW}=========================================${NC}"
    echo ""
    echo -e "${CYAN}Схема подключения:${NC}"
    echo "  Энкодер имеет 5 выводов:"
    echo "    A     — сигнал A (к PD3 для ATmega328)"
    echo "    B     — сигнал B (к PD2 для ATmega328)"
    echo "    C     — общий (GND)"
    echo "    SW    — кнопка (к TEST_BUTTON PD7, опционально)"
    echo "    SW_G  — общий кнопки (GND)"
    echo ""
    echo -e "${CYAN}Пины по умолчанию (ATmega328, config_328.h):${NC}"
    echo "  ENCODER_PORT  = PORTD"
    echo "  ENCODER_A     = PD3"
    echo "  ENCODER_B     = PD2"
    echo "  KEY_PORT      = PORTD"
    echo "  KEY_INC       = PD2 (если используются кнопки)"
    echo "  KEY_DEC       = PD3"
    echo ""
    echo -e "${RED}⚠ КОНФЛИКТ С ДИСПЛЕЕМ (ST7565R):${NC}"
    echo "  ST7565R использует:"
    echo "    LCD_RESET = PD0"
    echo "    LCD_A0    = PD1"
    echo "    LCD_SCL   = PD2  ← КОНФЛИКТ с ENCODER_B!"
    echo "    LCD_SI    = PD3  ← КОНФЛИКТ с ENCODER_A!"
    echo "    LCD_CS    = PD5  ← КОНФЛИКТ с TEST_BUTTON? нет, но проверь"
    echo ""
    echo -e "${YELLOW}Что делать при конфликте:${NC}"
    echo "  1. Если энкодер на PD2/PD3 — дисплей ST7565R НЕ РАБОТАЕТ (те же пины)."
    echo "  2. Решения:"
    echo "     a) Перепаять энкодер на другие пины (свободные: PB0, PB1, PB4, PB5, PC0-PC5)."
    echo "     b) Использовать другой дисплей (не ST7565R)."
    echo "     c) Не использовать энкодер (оставить кнопку)."
    echo ""
    echo -e "${CYAN}Как включить энкодер:${NC}"
    echo "  1. В config.h раскомментировать: #define HW_ENCODER"
    echo "  2. Проверить ENCODER_PULSES (обычно 4) и ENCODER_STEPS (обычно 24)."
    echo "  3. Если пины конфликтуют с дисплеем — перепаять энкодер или сменить дисплей."
    echo "  4. Пересобрать прошивку."
    echo "  5. Проверить через меню: 'Проверка энкодера' (SW_ENCODER)."
    echo ""
    echo -e "${CYAN}Проверка энкодера в меню:${NC}"
    echo "  В firmware_editor.sh → пункт 23 (Доп. функции) → SW_ENCODER"
    echo "  Или в config.h раскомментировать #define SW_ENCODER"
    echo "  Затем в тестере: Меню → Проверка энкодера → подключить энкодер →"
    echo "  вращать вправо → тестер определит пины."
    echo ""
    read -p "Нажмите Enter..."
}

show_conflict_check() {
    clear
    echo -e "${YELLOW}=== Проверка конфликтов энкодер ↔ дисплей ===${NC}"
    echo ""
    local disp=$(grep -n "^#define LCD_" "$CONFIG_328" | grep -v "^.*//" | head -n 1 | sed 's/.*#define //' | sed 's/ .*//')
    echo "Активный дисплей: $disp"
    echo ""
    echo "Пины энкодера:"
    echo "  ENCODER_A = $(get_pin ENCODER_A)"
    echo "  ENCODER_B = $(get_pin ENCODER_B)"
    echo ""
    echo "Пины дисплея (ST7565R, если активен):"
    echo "  LCD_RESET = $(get_pin LCD_RESET)"
    echo "  LCD_CS    = $(get_pin LCD_CS)"
    echo "  LCD_A0    = $(get_pin LCD_A0)"
    echo "  LCD_SCL   = $(get_pin LCD_SCL)"
    echo "  LCD_SI    = $(get_pin LCD_SI)"
    echo ""
    read -p "Enter..."
}

while true; do
    clear
    echo -e "${YELLOW}=========================================${NC}"
    echo -e "${YELLOW}   НАСТРОЙКА ЭНКОДЕРА (ПИНЫ + ВКЛ)     ${NC}"
    echo -e "${YELLOW}=========================================${NC}"
    echo -e "  Состояние HW_ENCODER: $(get_encoder_status)"
    echo -e "  Порт:     ${CYAN}$(get_pin ENCODER_PORT)${NC}"
    echo -e "  Пин A:    ${CYAN}$(get_pin ENCODER_A)${NC}"
    echo -e "  Пин B:    ${CYAN}$(get_pin ENCODER_B)${NC}"
    echo "========================================="
    echo "1) Изменить порт (PORTB/PORTC/PORTD)"
    echo "2) Изменить пин A (ENCODER_A)"
    echo "3) Изменить пин B (ENCODER_B)"
    echo "4) Справка по подключению энкодера"
    echo "5) Проверка конфликтов энкодер ↔ дисплей"
    echo "6) Включить/выключить HW_ENCODER (в config.h)"
    echo "0) Назад"
    echo -n "Выберите действие: "
    read choice
    case $choice in
        1) clear; echo "Введите порт (PORTB, PORTC, PORTD): "; read p; if [[ "$p" =~ ^PORT[B-D]$ ]]; then prepare_file; sed -i "s/^#define[[:space:]]*ENCODER_PORT.*/#define ENCODER_PORT  $p/" "$TMP_328"; save_file; echo -e "${GREEN}✔ Порт: $p${NC}"; else echo -e "${RED}Неверный порт.${NC}"; fi; sleep 1 ;;
        2) clear; echo "Введите пин A (0-7): "; read p; if [[ "$p" =~ ^[0-7]$ ]]; then prepare_file; sed -i "s/^#define[[:space:]]*ENCODER_A.*/#define ENCODER_A  PD$p/" "$TMP_328"; save_file; echo -e "${GREEN}✔ Пин A: PD$p${NC}"; else echo -e "${RED}Неверный пин.${NC}"; fi; sleep 1 ;;
        3) clear; echo "Введите пин B (0-7): "; read p; if [[ "$p" =~ ^[0-7]$ ]]; then prepare_file; sed -i "s/^#define[[:space:]]*ENCODER_B.*/#define ENCODER_B  PD$p/" "$TMP_328"; save_file; echo -e "${GREEN}✔ Пин B: PD$p${NC}"; else echo -e "${RED}Неверный пин.${NC}"; fi; sleep 1 ;;
        4) show_encoder_help ;;
        5) show_conflict_check ;;
        6)
            if grep -q "^#define[[:space:]]*HW_ENCODER" "$CONFIG_H"; then
                sed -i "s/^#define[[:space:]]*HW_ENCODER/\/\/#define HW_ENCODER/" "$CONFIG_H"
                echo -e "${RED}✔ HW_ENCODER: ВЫКЛЮЧЕН${NC}"
            elif grep -q "^//#define[[:space:]]*HW_ENCODER" "$CONFIG_H"; then
                sed -i "s/^\/\/#define[[:space:]]*HW_ENCODER/#define HW_ENCODER/" "$CONFIG_H"
                echo -e "${GREEN}✔ HW_ENCODER: ВКЛЮЧЕН${NC}"
            else
                echo -e "${YELLOW}Строка HW_ENCODER не найдена в config.h${NC}"
            fi
            sleep 2
            ;;
        0) break ;;
        *) sleep 1 ;;
    esac
done
