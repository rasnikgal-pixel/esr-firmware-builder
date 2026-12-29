#!/data/data/com.termux/files/usr/bin/bash
set -e
source "$HOME/esr_project/project_context.sh"
BASE_DIR=$(esr_project_dir) || exit 1
PROF_DIR="$HOME/esr_project/profiles"
mkdir -p "$PROF_DIR"
read -r -p "Имя профиля: " name
[[ "$name" =~ ^[A-Za-z0-9_-]{1,48}$ ]] || { echo "Имя: латинские буквы, цифры, _ или - (до 48 символов)."; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp "$BASE_DIR"/Makefile "$BASE_DIR"/config*.h "$BASE_DIR"/colors.h "$tmp/" 2>/dev/null || true
[ -f "$tmp/config.h" ] && [ -f "$tmp/Makefile" ] || { echo "Не найдены config.h и Makefile."; exit 1; }
{
  printf 'profile=%s\n' "$name"
  printf 'source_dir=%s\n' "$BASE_DIR"
  printf 'saved_at=%s\n' "$(date -Iseconds 2>/dev/null || date)"
  printf 'mcu=%s\n' "$(sed -n 's/^[[:space:]]*MCU[[:space:]]*=[[:space:]]*//p' "$BASE_DIR/Makefile" | head -n1)"
} > "$tmp/profile.meta"
tar -czf "$PROF_DIR/$name.tar.gz" -C "$tmp" .
echo "Профиль $name сохранён: $PROF_DIR/$name.tar.gz"
