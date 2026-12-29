#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"
source "$HOME/esr_project/project_context.sh"
BASE_DIR=$(esr_project_dir) || exit 1
EXPORT_DIR="/storage/emulated/0/Download/ESR_Exports"
mkdir -p "$EXPORT_DIR"
archive_project() {
 local destination="$1"
 tar -czf "$destination" -C "$BASE_DIR" --ignore-failed-read Makefile config.h config_*.h config_support.h colors.h
}
export_settings() {
 local name="$1"
 [[ "$name" =~ ^[A-Za-z0-9_-]{1,48}$ ]] || { echo -e "${RED}Недопустимое имя архива${NC}"; return 1; }
 local archive="$EXPORT_DIR/$name.tar.gz"
 if archive_project "$archive"; then echo -e "${GREEN}✔ Экспорт: $archive${NC}"; du -h "$archive"; else echo -e "${RED}✘ Ошибка экспорта${NC}"; return 1; fi
}
import_settings() {
 local file="$1"
 [ -f "$file" ] || { echo -e "${RED}✘ Файл не найден: $file${NC}"; return 1; }
 local backup="$HOME/esr_project/backups/pre_import_$(date +%Y%m%d_%H%M%S).tar.gz"
 archive_project "$backup" || { echo "Не удалось создать резервную копию."; return 1; }
 local tmp; tmp=$(mktemp -d); trap 'rm -rf "$tmp"' RETURN
 tar -tzf "$file" | while IFS= read -r item; do
   case "$item" in ./Makefile|./config.h|./config_*.h|./config_support.h|./colors.h) ;; *) echo "Недопустимый файл в архиве: $item" >&2; exit 1;; esac
 done || return 1
 tar -xzf "$file" -C "$tmp" || return 1
 [ -f "$tmp/Makefile" ] && [ -f "$tmp/config.h" ] || { echo "Архив не содержит Makefile/config.h"; return 1; }
 cp "$tmp"/Makefile "$tmp"/config.h "$BASE_DIR/"
 for f in "$tmp"/config_*.h "$tmp"/config_support.h "$tmp"/colors.h; do [ -f "$f" ] && cp "$f" "$BASE_DIR/"; done
 echo -e "${GREEN}✔ Импорт выполнен в $BASE_DIR${NC}"
 echo -e "${YELLOW}Резервная копия: $backup${NC}"
}
while true; do
 clear
 echo -e "${YELLOW}=== ЭКСПОРТ / ИМПОРТ НАСТРОЕК ===${NC}"
 echo "Активный проект: $BASE_DIR"
 echo "Архивы: "; ls -1 "$EXPORT_DIR"/*.tar.gz 2>/dev/null | sed 's|.*/||' || true
 echo "1) Экспортировать текущие настройки"; echo "2) Импортировать настройки"; echo "0) Назад"
 read -r -p "Выберите действие: " c
 case $c in
  1) read -r -p "Имя архива: " name; [ -n "$name" ] && export_settings "$name"; read -p "Enter...";;
  2) read -r -p "Имя архива: " name; [[ "$name" =~ ^[A-Za-z0-9_-]{1,48}$ ]] && import_settings "$EXPORT_DIR/$name.tar.gz"; read -p "Enter...";;
  0) break;;
  *) sleep 1;;
 esac
done
