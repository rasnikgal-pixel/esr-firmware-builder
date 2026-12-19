#!/data/data/com.termux/files/usr/bin/bash
PROF_DIR="$HOME/esr_project/profiles"; mkdir -p "$PROF_DIR"
echo -n "Имя профиля: "; read name
if [ -z "$name" ]; then exit 1; fi
cp "/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/config.h" "$PROF_DIR/${name}_config.h" 2>/dev/null
cp "/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/config_328.h" "$PROF_DIR/${name}_config_328.h" 2>/dev/null
cp "/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/Makefile" "$PROF_DIR/${name}_Makefile" 2>/dev/null
echo "Профиль $name сохранён."; sleep 2
