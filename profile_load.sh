#!/data/data/com.termux/files/usr/bin/bash
PROF_DIR="$HOME/esr_project/profiles"
REPO_DIR="$HOME/esr-firmware-builder/profiles"
echo "Доступные профили:"; ls "$PROF_DIR"/*_config.h "$REPO_DIR"/*_config.h 2>/dev/null 2>/dev/null | sed "s/.*\///;s/_config.h//"
echo -n "Введите имя профиля: "; read name
SRC="$PROF_DIR"; [ -f "$SRC/${name}_config.h" ] || SRC="$REPO_DIR"
if [ -f "$SRC/${name}_config.h" ]; then
    cp "$SRC/${name}_config.h" "/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/config.h"
    cp "$SRC/${name}_config_328.h" "/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/config_328.h"
    cp "$SRC/${name}_Makefile" "/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/Makefile"
    echo "Профиль $name загружен."
else echo "Профиль не найден."; fi
sleep 2
