#!/data/data/com.termux/files/usr/bin/bash
G="\033[0;32m"; R="\033[0;31m"; Y="\033[1;33m"; N="\033[0m"
D="/data/data/com.termux/files/home/esr-firmware-builder/tools/chipid"
HEX="$D/chipid.hex"
AVRDUDE="$HOME/.local/bin/avrdude-termux"

echo -e "${Y}=== ChipID Plus ===${N}"
echo "1) Собрать chipid.hex"
echo "2) Прошить в тестер (USBasp)"
echo "3) Назад"
echo "4) Быстрая проверка (SIG + calib)"
read -p "Выбор: " c
case "$c" in
  1) proot-distro login debian -- bash -lc "cd $D && make clean && make" ;;
  2)
     [ -f "$HEX" ] || { echo -e "${R}Нет chipid.hex — сначала соберите${N}"; exit 1; }
     USB_DEV=$(termux-usb -l 2>/dev/null | grep -oE '/dev/bus/usb/[0-9]+/[0-9]+' | head -1)
     [ -z "$USB_DEV" ] && { echo -e "${R}USBasp не найден${N}"; read -p "Enter..."; exit 1; }
     AVRDUDE_ARGS="-c usbasp -p m328p -v" termux-usb -e "$AVRDUDE" "$USB_DEV" 2>&1 | tail -5
     if [ $? -ne 0 ]; then
        echo -e "${Y}Запрос доступа...${N}"
        termux-usb -r "$USB_DEV" >/dev/null 2>&1
     fi
     echo -e "${Y}Прошивка...${N}"
     AVRDUDE_ARGS="-c usbasp -p m328p -U flash:w:$HEX:i" termux-usb -e "$AVRDUDE" "$USB_DEV" 2>&1 | tee ~/chipid_flash.log | tail -30
     echo -e "${G}✔ Готово. Лог: ~/chipid_flash.log${N}"
     read -p "Enter..."
     ;;
  4)
     USB_DEV=$(termux-usb -l 2>/dev/null | grep -oE '/dev/bus/usb/[0-9]+/[0-9]+' | head -1)
     [ -z "$USB_DEV" ] && { echo -e "${R}USBasp не найден${N}"; read -p "Enter..."; exit 1; }
     AVRDUDE_ARGS="-c usbasp -p m328p -U signature:r:-:h -U calib:r:-:h -v" termux-usb -e "$AVRDUDE" "$USB_DEV" 2>&1 | tail -25
     read -p "Enter..."
     ;;
  3) exit 0 ;;
  *) echo "?" ;;
esac
read -p "Enter..."
