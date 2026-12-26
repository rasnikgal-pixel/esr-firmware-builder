#!/data/data/com.termux/files/usr/bin/bash
set -e
CFG="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/config_328.h"
MK="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58/Makefile"

echo "[1/3] Патчим config_328.h (блок ST7565R -> Strip Grid 1/5)..."
python3 - "$CFG" <<'PY'
import sys, re
p = sys.argv[1]
s = open(p, encoding="cp1251").read()

# Находим блок ST7565R (bit-bang SPI) по маркеру "ST7565R"
m = re.search(r'(/\*\s*\n\s*\*\s*ST7565R\b.*?)(?=\n/\*\s*\n\s*\*\s*[A-Z0-9]|\Z)', s, re.S)
if not m:
    raise SystemExit("ST7565R block not found")
block = m.group(1)

# Уже пропатчен?
if "STRIP_GRID_BOARD == 5" in s:
    print("already patched")
    sys.exit(0)

# Оборачиваем исходный блок (No Strip Grid / STRIP_GRID_BOARD=0)
new_block = "#if !defined(STRIP_GRID_BOARD) || (STRIP_GRID_BOARD == 0)\n" + block + "\n#endif\n"
# Ветка 1: PD4=RES, PD2=CLK, PD3=RS, PD1=SI, PD5=CE
new_block += """
#if defined(STRIP_GRID_BOARD) && (STRIP_GRID_BOARD == 1)
#define LCD_ST7565R
#define LCD_GRAPHIC
#define LCD_SPI
#define SPI_BITBANG
#define LCD_PORT         PORTD
#define LCD_DDR          DDRD
#define LCD_REST         PD4
#define LCD_SCLK         PD2
#define LCD_RS           PD3
#define LCD_SI           PD1
#define LCD_CE           PD5
#endif

#if defined(STRIP_GRID_BOARD) && (STRIP_GRID_BOARD == 5)
#define LCD_ST7565R
#define LCD_GRAPHIC
#define LCD_SPI
#define SPI_BITBANG
#define LCD_PORT         PORTD
#define LCD_DDR          DDRD
#define LCD_REST         PD2
#define LCD_SCLK         PD3
#define LCD_RS           PD1
#define LCD_SI           PD4
#define LCD_CE           PD5
#endif
"""
s = s[:m.start(1)] + new_block + s[m.end(1):]
open(p, 'w', encoding="cp1251").write(s)
print("patched")
PY

echo "[2/3] Патчим set_board в firmware_editor.sh (номер варианта)..."
python3 - <<'PY'
from pathlib import Path
p = Path.home()/"esr-firmware-builder/firmware_editor.sh"
s = p.read_text(encoding="utf-8")
old = 'STRIP_GRID_BOARD = 1'
new = 'STRIP_GRID_BOARD = 5'
# Меняем дефолт на 5 (T5); при желании можно 1
s = s.replace('STRIP_GRID_BOARD = 1', 'STRIP_GRID_BOARD = 5')
s = s.replace('-DSTRIP_GRID_BOARD', '-DSTRIP_GRID_BOARD=5')
p.write_text(s, encoding="utf-8")
print("set_board -> STRIP_GRID_BOARD=5")
PY

echo "[3/3] Применяем к Makefile (T5 -> 5)..."
sed -i 's/^#\?STRIP_GRID_BOARD.*/STRIP_GRID_BOARD = 5/' "$MK"
grep -q -- "-DSTRIP_GRID_BOARD=5" "$MK" || sed -i '/^CFLAGS += -DSTRIP_GRID_BOARD$/d' "$MK"
grep -q -- "-DSTRIP_GRID_BOARD=5" "$MK" || sed -i '/^CFLAGS += -DF_CPU/i\CFLAGS += -DSTRIP_GRID_BOARD=5' "$MK"

echo "Готово."
grep -n "STRIP_GRID_BOARD\|DSTRIP_GRID_BOARD" "$MK"
