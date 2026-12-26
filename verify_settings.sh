#!/data/data/com.termux/files/usr/bin/bash
# Проверка настроек Makefile: MCU, PARTNO, FREQ
set -u
BASE="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58"
MK="$BASE/Makefile"
[[ -f "$MK" ]] || { echo "Makefile не найден: $MK"; exit 1; }

getv() { grep "^$1[[:space:]]*=" "$MK" | head -n1 | sed "s/.*=[[:space:]]*//" | tr -d "\r"; }
setmcu() { sed -i "s/^MCU[[:space:]]*=.*/MCU = $1/;s/^PARTNO[[:space:]]*=.*/PARTNO = $2/" "$MK"; }
setfreq() { sed -i "s/^FREQ[[:space:]]*=[[:space:]]*[0-9]*/FREQ = $1/" "$MK"; }

orig_mcu=$(getv MCU); orig_part=$(getv PARTNO); orig_freq=$(getv FREQ)
echo "Исходно: MCU=$orig_mcu PARTNO=$orig_part FREQ=$orig_freq"

fail=0
check() { if [[ "$2" == "$3" ]]; then echo "  OK   $1: $2"; else echo "  FAIL $1: получили '$2', ждали '$3'"; fail=1; fi; }

echo "--- MCU/PARTNO ---"
for pair in "atmega324p:m324p" "atmega644:m644p" "atmega1284:m1284p" "atmega640:m640" "atmega1280:m1280" "atmega2560:m2560"; do
  m="${pair%%:*}"; p="${pair##*:}"
  setmcu "$m" "$p"
  check "MCU" "$(getv MCU)" "$m"
  check "PARTNO" "$(getv PARTNO)" "$p"
done

echo "--- FREQ ---"
for f in 1 8 16 20; do
  setfreq "$f"
  check "FREQ" "$(getv FREQ)" "$f"
done

echo "--- Возврат исходных ---"
setmcu "$orig_mcu" "$orig_part"; setfreq "$orig_freq"
check "MCU" "$(getv MCU)" "$orig_mcu"
check "PARTNO" "$(getv PARTNO)" "$orig_part"
check "FREQ" "$(getv FREQ)" "$orig_freq"

echo "--- Итог ---"
[[ $fail -eq 0 ]] && echo "ALL_OK" || echo "HAS_FAILURES"
exit $fail
