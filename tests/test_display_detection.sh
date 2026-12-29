#!/usr/bin/env bash
set -euo pipefail

detect_lcd() {
  awk '
    /^[[:space:]]*#if[[:space:]]+0([[:space:]]|$)/ { disabled++; next }
    /^[[:space:]]*#endif/ { if (disabled > 0) disabled--; next }
    disabled == 0 && /^[[:space:]]*#define[[:space:]]+LCD_[A-Z0-9]+([[:space:]]|$)/ {
      name=$2
      sub(/^#define[[:space:]]+/, "", name)
      print name
      exit
    }
  ' "$1"
}

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
cat > "$tmp" <<'CONF'
#if 0
#define LCD_WRONG_DISABLED
#if 0
#define LCD_ALSO_DISABLED
#endif
#endif
#define LCD_ACTIVE_DRIVER
#if 0
#define LCD_LATER_DISABLED
#endif
CONF

actual=$(detect_lcd "$tmp")
[[ "$actual" == "LCD_ACTIVE_DRIVER" ]] || {
  echo "Expected LCD_ACTIVE_DRIVER, got: ${actual:-<empty>}" >&2
  exit 1
}
echo "Display detection test passed."
