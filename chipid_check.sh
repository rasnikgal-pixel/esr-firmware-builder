#!/data/data/com.termux/files/usr/bin/bash
G="\033[0;32m"; R="\033[0;31m"; Y="\033[1;33m"; N="\033[0m"
D="/data/data/com.termux/files/home/esr-firmware-builder/tools/chipid"
HEX="$D/chipid.hex"
echo -e "${Y}=== ChipID Plus ===${N}"
echo "1) Собрать chipid.hex"
echo "2) Прошить в тестер (USBasp)"
echo "3) Назад"
read -p "Выбор: " c
case "$c" in
  1) proot-distro login debian -- bash -lc "cd $D && make clean && make" ;;
  2) [ -f "$HEX" ] || { echo -e "${R}Нет chipid.hex — сначала соберите${N}"; exit 1; }
     avrdude -c usbasp -p m328p -U flash:w:"$HEX":i && echo -e "${G}✔ Прошито. Откройте UART 9600 для вывода.${N}" ;;
  3) exit 0 ;;
  *) echo "?" ;;
esac
read -p "Enter..."
