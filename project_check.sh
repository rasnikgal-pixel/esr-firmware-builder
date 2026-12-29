#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; NC="\033[0m"
source "$HOME/esr_project/project_context.sh"
DL_DIR=$(esr_project_dir) || exit 1
CONFIG_FILE=$(esr_config_for_mcu "$DL_DIR")
for f in config.h "$(basename "$CONFIG_FILE")" Makefile; do [ -f "$DL_DIR/$f" ] && echo -e "${GREEN}✔ $f${NC}" || echo -e "${RED}✘ $f${NC}"; done
[ "$(grep -Ec "^[[:space:]]*#define[[:space:]]+LCD_" "$CONFIG_FILE" 2>/dev/null)" -eq 1 ] && echo -e "${GREEN}✔ 1 дисплей${NC}" || echo -e "${RED}✘ дисплеев: $(grep -Ec "^[[:space:]]*#define[[:space:]]+LCD_" "$CONFIG_FILE" 2>/dev/null)${NC}"
[ "$(grep -Ec "^[[:space:]]*#define[[:space:]]+UI_" "$DL_DIR/config.h" 2>/dev/null)" -eq 1 ] && echo -e "${GREEN}✔ 1 язык${NC}" || echo -e "${RED}✘ языков: $(grep -Ec "^[[:space:]]*#define[[:space:]]+UI_" "$DL_DIR/config.h" 2>/dev/null)${NC}"
command -v avrdude &> /dev/null && echo -e "${GREEN}✔ avrdude${NC}" || echo -e "${RED}✘ avrdude${NC}"
read -p "Enter..."
