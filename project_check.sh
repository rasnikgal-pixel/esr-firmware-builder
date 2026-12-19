#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; NC="\033[0m"
DL_DIR="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58"
for f in config.h config_328.h Makefile; do [ -f "$DL_DIR/$f" ] && echo -e "${GREEN}✔ $f${NC}" || echo -e "${RED}✘ $f${NC}"; done
[ "$(grep -c "^#define LCD_" "$DL_DIR/config_328.h" 2>/dev/null)" -eq 1 ] && echo -e "${GREEN}✔ 1 дисплей${NC}" || echo -e "${RED}✘ дисплеев: $(grep -c "^#define LCD_" "$DL_DIR/config_328.h" 2>/dev/null)${NC}"
[ "$(grep -c "^#define UI_" "$DL_DIR/config.h" 2>/dev/null)" -eq 1 ] && echo -e "${GREEN}✔ 1 язык${NC}" || echo -e "${RED}✘ языков: $(grep -c "^#define UI_" "$DL_DIR/config.h" 2>/dev/null)${NC}"
command -v avrdude &> /dev/null && echo -e "${GREEN}✔ avrdude${NC}" || echo -e "${RED}✘ avrdude${NC}"
read -p "Enter..."
