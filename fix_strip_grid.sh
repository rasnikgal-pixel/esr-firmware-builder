#!/data/data/com.termux/files/usr/bin/bash
set -e
FE="$HOME/esr-firmware-builder/firmware_editor.sh"
MK="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/Makefile"

echo "[1/4] Патчим set_board в firmware_editor.sh..."
python3 - <<'PY'
from pathlib import Path
p=Path.home()/"esr-firmware-builder/firmware_editor.sh"
s=p.read_text(encoding="utf-8")
start=s.find("set_board() {")
end=s.find("get_board()", start)
if start==-1 or end==-1:
    raise SystemExit("set_board/get_board not found")
new='''set_board() {
    echo "1) No Strip Grid (штатная)"
    echo "2) Strip Grid"
    echo -n "Выбор: "; read -r b
    case "$b" in
      2)
        if grep -q "^#STRIP_GRID_BOARD" "$MAKEFILE"; then
            sed -i 's/^#STRIP_GRID_BOARD.*/STRIP_GRID_BOARD = 1/' "$MAKEFILE"
        elif ! grep -q "^STRIP_GRID_BOARD" "$MAKEFILE"; then
            echo "STRIP_GRID_BOARD = 1" >> "$MAKEFILE"
        fi
        grep -q -- "-DSTRIP_GRID_BOARD" "$MAKEFILE" || sed -i '/^CFLAGS += -DF_CPU/i\CFLAGS += -DSTRIP_GRID_BOARD' "$MAKEFILE"
        echo "✔ Плата: Strip Grid"
        ;;
      *)
        sed -i 's/^STRIP_GRID_BOARD.*/#STRIP_GRID_BOARD = 1/' "$MAKEFILE"
        sed -i '/-DSTRIP_GRID_BOARD/d' "$MAKEFILE"
        echo "✔ Плата: No Strip Grid"
        ;;
    esac
    sleep 1
}
'''
p.write_text(s[:start]+new+s[end:],encoding="utf-8")
PY

echo "[2/4] Проверяем синтаксис..."
bash -n "$FE"

echo "[3/4] Копируем в ~/esr_project..."
cp -f "$FE" "$HOME/esr_project/firmware_editor.sh"
chmod +x "$HOME/esr_project/firmware_editor.sh"

echo "[4/4] Применяем Strip Grid в Makefile..."
if grep -q "^#STRIP_GRID_BOARD" "$MK"; then
  sed -i 's/^#STRIP_GRID_BOARD.*/STRIP_GRID_BOARD = 1/' "$MK"
elif ! grep -q "^STRIP_GRID_BOARD" "$MK"; then
  echo "STRIP_GRID_BOARD = 1" >> "$MK"
fi
grep -q -- "-DSTRIP_GRID_BOARD" "$MK" || sed -i '/^CFLAGS += -DF_CPU/i\CFLAGS += -DSTRIP_GRID_BOARD' "$MK"

echo
echo "Готово. Текущие строки в Makefile:"
grep -n "STRIP_GRID_BOARD\|DSTRIP_GRID_BOARD" "$MK"
