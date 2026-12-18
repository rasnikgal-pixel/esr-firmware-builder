#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; YELLOW="\033[1;33m"; NC="\033[0m"
echo -e "${YELLOW}=== ГОТОВЫЕ ПРОФИЛИ ===${NC}"
echo "Доступные пресеты:"
echo "1) T7-H (ATmega328P, 8MHz, ST7735)"
echo "2) Hiland M644 (ATmega644, 16MHz, HD44780)"
echo "3) TC-1 (ATmega328P, 8MHz, ST7735)"
echo "4) Назад"
read -p "Выберите: " c
case $c in
    1) echo "T7-H: используйте config_328.h с ST7735 и 8MHz." ;;
    2) echo "Hiland M644: используйте config_644.h с HD44780 и 16MHz." ;;
    3) echo "TC-1: используйте config_328.h с ST7735 и 8MHz." ;;
    4) ;;
esac
read -p "Нажмите Enter..."
