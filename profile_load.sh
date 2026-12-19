#!/data/data/com.termux/files/usr/bin/bash
PROF_DIR="$HOME/esr_project/profiles"
echo "Доступные профили:"; ls "$PROF_DIR"/*_config.h 2>/dev/null | sed "s/.*\///;s/_config.h//"
echo -n "Введите имя профиля: "; read name
if [ -f "$PROF_DIR/${name}_config.h" ]; then
    cp "$PROF_DIR/${name}_config.h" "/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/config.h"
    cp "$PROF_DIR/${name}_config_328.h" "/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/config_328.h"
    cp "$PROF_DIR/${name}_Makefile" "/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/Makefile"
    echo "Профиль $name загружен."
else echo "Профиль не найден."; fi
sleep 2
