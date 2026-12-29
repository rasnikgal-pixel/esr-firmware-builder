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
if ! python3 - "$archive" "$tmp" <<'PYPROFILE'
import os, sys, tarfile
archive, destination = sys.argv[1:3]
MAX_FILES = 128
MAX_FILE_SIZE = 16 * 1024 * 1024
MAX_TOTAL_SIZE = 64 * 1024 * 1024
MAX_ARCHIVE_SIZE = 64 * 1024 * 1024
if os.path.getsize(archive) > MAX_ARCHIVE_SIZE:
    raise SystemExit("сжатый архив превышает лимит 64 MiB")
allowed = {"Makefile", "config.h", "colors.h", "profile.meta"}
seen = set()
try:
    with tarfile.open(archive, "r:gz") as tf:
        members = tf.getmembers()
        if not members:
            raise ValueError("архив пуст")
        if len(members) > MAX_FILES + 1:
            raise ValueError("слишком много объектов в архиве (лимит 128 файлов)")
        total_size = 0
        for m in members:
            name = m.name
            if not name or "\\x00" in name or any(ord(c) < 32 for c in name):
                raise ValueError("имя файла содержит управляющие символы")
            normalized = name[2:] if name.startswith("./") else name
            if normalized in ("", "."):
                if not m.isdir():
                    raise ValueError("корень архива должен быть каталогом")
                continue
            if normalized.startswith("/") or "/" in normalized or normalized in (".", ".."):
                raise ValueError("разрешены только файлы в корне архива")
            if normalized not in allowed and not (normalized.startswith("config_") and normalized.endswith(".h")):
                raise ValueError("недопустимый путь: " + repr(name))
            if normalized in seen:
                raise ValueError("повторяющийся путь: " + repr(name))
            seen.add(normalized)
            if not m.isfile():
                raise ValueError("ссылки, каталоги и специальные файлы запрещены: " + repr(name))
            if m.size < 0 or m.size > MAX_FILE_SIZE:
                raise ValueError("размер файла превышает лимит 16 MiB: " + repr(name))
            total_size += m.size
            if total_size > MAX_TOTAL_SIZE:
                raise ValueError("суммарный распакованный размер превышает лимит 64 MiB")
        if not {"Makefile", "config.h"}.issubset(seen):
            raise ValueError("архив должен содержать Makefile и config.h")
        for m in members:
            normalized = m.name[2:] if m.name.startswith("./") else m.name
            if normalized in ("", "."):
                continue
            target = os.path.join(destination, normalized)
            source = tf.extractfile(m)
            if source is None:
                raise ValueError("не удалось прочитать " + repr(m.name))
            with source, open(target, "xb") as out:
                remaining = m.size
                while remaining:
                    chunk = source.read(min(1024 * 1024, remaining))
                    if not chunk:
                        raise ValueError("обрезанный файл " + repr(m.name))
                    out.write(chunk)
                    remaining -= len(chunk)
except Exception as exc:
    print("Архив профиля отклонён: " + str(exc), file=sys.stderr)
    sys.exit(1)
PYPROFILE
then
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
