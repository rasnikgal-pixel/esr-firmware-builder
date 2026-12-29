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
# Собираем только существующие файлы проекта; архив должен быть непустым
# и содержать обязательные Makefile/config.h до любых изменений.
shopt -s nullglob
backup_files=(Makefile config.h)
[[ -f "$BASE_DIR/colors.h" ]] && backup_files+=(colors.h)
for current in "$BASE_DIR"/config_*.h; do
  [[ -f "$current" ]] && backup_files+=("$(basename "$current")")
done
tar -czf "$backup/current-project.tar.gz" -C "$BASE_DIR" -- "${backup_files[@]}" || {
  echo "Не удалось создать резервную копию; проект не изменён." >&2
  exit 1
}
tar -tzf "$backup/current-project.tar.gz" >/dev/null || {
  echo "Резервная копия не прошла проверку; проект не изменён." >&2
  exit 1
}
tmp=$(mktemp -d)
apply_started=0
rollback_profile_load() {
  status=$?
  trap - EXIT
  rm -rf "$tmp"
  if [[ $status -ne 0 && $apply_started -eq 1 ]]; then
    echo "Ошибка применения профиля; восстанавливаю исходные файлы..." >&2
    rm -f "$BASE_DIR"/config_*.h "$BASE_DIR/colors.h"
    if tar -xzf "$backup/current-project.tar.gz" -C "$BASE_DIR"; then
      echo "Исходные файлы восстановлены из резервной копии." >&2
    else
      echo "КРИТИЧЕСКИ: автоматический откат не удался. Резервная копия: $backup/current-project.tar.gz" >&2
    fi
  fi
  exit "$status"
}
trap rollback_profile_load EXIT
# Python tarfile валидирует имена и типы объектов структурно, не разбирая
# человекочитаемый вывод tar. Извлечение выполняется вручную только в tmp.
command -v python3 >/dev/null 2>&1 || { echo "Для безопасной проверки архива требуется Python 3."; exit 1; }
if ! python3 "$HOME/esr_project/profile_archive_validate.py" "$archive" "$tmp"; then
  echo "Архив отклонён; проект не изменён." >&2
  exit 1
fi
[ -f "$tmp/Makefile" ] && [ -f "$tmp/config.h" ] || { echo "Архив профиля неполный."; exit 1; }
apply_started=1
cp "$tmp"/Makefile "$tmp"/config.h "$BASE_DIR/"
# Remove MCU configs absent from the selected profile so a previous board\x27s
# configuration cannot silently remain active. The complete project backup
# above preserves every existing config before this cleanup.
shopt -s nullglob
for current in "$BASE_DIR"/config_*.h; do
  [ -f "$tmp/$(basename "$current")" ] || rm -f "$current"
done
for f in "$tmp"/config_*.h "$tmp"/colors.h; do [ -f "$f" ] && cp "$f" "$BASE_DIR/"; done
apply_started=0
echo "Профиль $name загружен в $BASE_DIR"
echo "Резервная копия: $backup/current-project.tar.gz"
