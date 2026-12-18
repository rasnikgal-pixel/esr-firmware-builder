#!/data/data/com.termux/files/usr/bin/bash
# unify_exit.sh — делает выход по кнопке 0 во всех скриптах проекта
set -u
PROJECT="$HOME/esr_project"
LOG="$PROJECT/log.txt"

fix_file() {
  local f="$1"
  [ ! -f "$f" ] && return
  echo "Правим $f..."

  # 1) Если есть строка вида "N) Выход" или "N) назад" в конце списка — меняем N на 0
  if grep -qE '^[[:space:]]*[0-9]+)[[:space:]]*(Выход|назад)' "$f"; then
    sed -i '/^[[:space:]]*[0-9]+)[[:space:]]*(Выход|назад)/s/^[[:space:]]*$[0-9]\+$[[:space:]]*)/0)/' "$f"
  fi

  # 2) Если в case есть обработка выхода по номеру (например, 24) — заменяем на 0
  # Ищем строки вида ") 24)" перед выходом
  sed -i '/^[[:space:]]*)[[:space:]]*[0-9][0-9]*)[[:space:]]*)/s/) *[0-9][0-9]*)/0)/' "$f"

  # 3) Если выход просто break/return без пункта меню — добавляем пункт 0 перед циклом
  # Это сложнее автоматизировать без знания структуры, поэтому оставляем ручной контроль
}

# Список основных скриптов проекта
for script in menu.sh firmware_editor.sh firmware_editor_extra.sh hardware_options.sh interface_options.sh display_changer.sh fuse_settings.sh profile_save.sh profile_load.sh profile_presets.sh project_check.sh chip_detect.sh cleanup.sh; do
  fix_file "$PROJECT/$script"
done

echo "Готово. Проверь пункты выхода в редакторах — теперь везде должен быть 0."
