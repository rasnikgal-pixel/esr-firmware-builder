#!/data/data/com.termux/files/usr/bin/bash
set -e
source "$HOME/esr_project/project_context.sh"
BASE_DIR=$(esr_project_dir) || exit 1
PROF_DIR="$HOME/esr_project/profiles"
echo "Доступные профили:"
find "$PROF_DIR" -maxdepth 1 -type f -name '*.tar.gz' -printf '  %f\n' 2>/dev/null | sed 's/\.tar\.gz$//' || true
read -r -p "Имя профиля: " name
[[ "$name" =~ ^[A-Za-z0-9_-]{1,48}$ ]] || { echo "Некорректное имя."; exit 1; }
archive="$PROF_DIR/$name.tar.gz"
[ -f "$archive" ] || { echo "Профиль не найден: $name"; exit 1; }
backup="$HOME/esr_project/backups/pre_profile_load_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$backup"
tar -czf "$backup/current-project.tar.gz" -C "$BASE_DIR" --ignore-failed-read Makefile config.h config_*.h colors.h
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# Validate the complete archive listing before extraction. Do not let a
# malformed archive write outside the temporary directory or replace links.
if ! tar -tzf "$archive" > "$tmp/archive.list"; then
  echo "Не удалось прочитать архив профиля." >&2
  exit 1
fi
invalid=0
while IFS= read -r item || [ -n "$item" ]; do
  case "$item" in
    ./) ;;
    ./Makefile|./config.h|./config_*.h|./colors.h|./profile.meta) ;;
    *) echo "Недопустимый путь в архиве: $item" >&2; invalid=1 ;;
  esac
done < "$tmp/archive.list"
if [ "$invalid" -ne 0 ]; then
  echo "Архив отклонён; файлы не извлечены." >&2
  exit 1
fi
# Accept only regular files and the archive's root directory; reject links.
if ! tar -tvzf "$archive" > "$tmp/archive.verbose"; then
  echo "Не удалось проверить типы объектов архива." >&2
  exit 1
fi
while IFS= read -r entry; do
  kind="${entry:0:1}"
  case "$kind" in
    -) ;;
    d) case "$entry" in "drwx"* ) ;; *) echo "Недопустимый объект архива." >&2; exit 1;; esac ;;
    *) echo "Ссылки и специальные файлы в профиле запрещены." >&2; exit 1 ;;
  esac
done < "$tmp/archive.verbose"
tar -xzf "$archive" -C "$tmp" --no-same-owner --no-same-permissions
[ -f "$tmp/Makefile" ] && [ -f "$tmp/config.h" ] || { echo "Архив профиля неполный."; exit 1; }
cp "$tmp"/Makefile "$tmp"/config.h "$BASE_DIR/"
# Remove MCU configs absent from the selected profile so a previous board\x27s
# configuration cannot silently remain active. The complete project backup
# above preserves every existing config before this cleanup.
shopt -s nullglob
for current in "$BASE_DIR"/config_*.h; do
  [ -f "$tmp/$(basename "$current")" ] || rm -f "$current"
done
for f in "$tmp"/config_*.h "$tmp"/colors.h; do [ -f "$f" ] && cp "$f" "$BASE_DIR/"; done
echo "Профиль $name загружен в $BASE_DIR"
echo "Резервная копия: $backup/current-project.tar.gz"
