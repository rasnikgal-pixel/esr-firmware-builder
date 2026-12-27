#!/data/data/com.termux/files/usr/bin/bash
set -e
CFG="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/config_328.h"
MK="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/Makefile"

echo "[1/3] Добавляем ветку STRIP_GRID_BOARD == 34 в config_328.h..."
python3 - "$CFG" <<'PY'
import sys, re
p = sys.argv[1]
s = open(p, 'rb').read().decode('cp1251')
if "STRIP_GRID_BOARD == 34" in s:
    print("already patched"); sys.exit(0)
m = re.search(r'#if defined\(STRIP_GRID_BOARD\) && \(STRIP_GRID_BOARD == 5\).*?#endif', s, re.S)
assert m, "block == 5 not found"
block34 = m.group(0).replace("== 5", "== 34")
block34 = block34.replace("LCD_RESET        PD2", "LCD_RESET        PD4")
block34 = block34.replace("LCD_A0           PD1", "LCD_A0           PD3")
block34 = block34.replace("LCD_SCL          PD3", "LCD_SCL          PD2")
block34 = block34.replace("LCD_SI           PD4", "LCD_SI           PD1")
block34 = block34.replace("LCD_CS           PD5", "LCD_CS           PD5 /* virtual: real CS=GND */")
block34 = block34.replace("#define SPI_BITBANG", "#define SPI_BITBANG\n#define LCD_LONG_RESET")
s = s[:m.end()] + "\n\n" + block34 + s[m.end():]
open(p, 'wb').write(s.encode('cp1251'))
print("patched config_328.h (== 34)")
PY

echo "[2/3] Добавляем вариант 4 в set_board..."
python3 - <<'PY'
from pathlib import Path
p = Path.home()/"esr-firmware-builder/firmware_editor.sh"
s = p.read_text(encoding="utf-8")
if "Strip Grid = 34" in s:
    print("already in editor"); raise SystemExit(0)
old = '    echo -n "Выбор: "; read -r b\n'
new = old + '    echo "4) Strip Grid = 34 (WL12864/ST7567: A0=PD3, RST=PD4, SCL=PD2, SI=PD1, CS=GND)"\n'
s = s.replace(old, new, 1)
s = s.replace('      2|3)\n        local v=5; [ "$b" = "2" ] && v=1',
              '      2|3|4)\n        local v=5; [ "$b" = "2" ] && v=1; [ "$b" = "4" ] && v=34', 1)
p.write_text(s, encoding="utf-8")
print("patched firmware_editor.sh")
PY

echo "[3/3] Применяем к Makefile (STRIP_GRID_BOARD=34)..."
sed -i 's/^#\?STRIP_GRID_BOARD.*/STRIP_GRID_BOARD = 34/' "$MK"
if grep -q -- "-DSTRIP_GRID_BOARD" "$MK"; then
  sed -i 's/-DSTRIP_GRID_BOARD[=0-9]*/-DSTRIP_GRID_BOARD=34/' "$MK"
else
  sed -i '/^CFLAGS += -DF_CPU/i\CFLAGS += -DSTRIP_GRID_BOARD=34' "$MK"
fi
echo "Готово."
grep -n "STRIP_GRID_BOARD\|DSTRIP_GRID_BOARD" "$MK"
