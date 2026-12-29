#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; NC="\033[0m"
VERSION=$(cat "$HOME/esr-firmware-builder/version.txt" 2>/dev/null || cat "$HOME/esr_project/version.txt" 2>/dev/null || echo "1.0")
DL_DIR="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58"
if [ -f "$HOME/esr_project/active_dir.txt" ]; then
    IFS= read -r _saved_project < "$HOME/esr_project/active_dir.txt"
    if [ -d "$_saved_project" ] && [ -f "$_saved_project/Makefile" ]; then DL_DIR="$_saved_project"; fi
fi
OUT_DIR="/storage/emulated/0/Download"
BACKUP_DIR="/data/data/com.termux/files/home/esr_project/backups"
AVR_PART=$(sed -n 's/^[[:space:]]*PARTNO[[:space:]]*=[[:space:]]*//p' "$DL_DIR/Makefile" 2>/dev/null | head -n1 | tr -d '\r')
# --- Автопроверка USBasp при запуске ---
USB_DEV=$(termux-usb -l 2>/dev/null | grep -oE '/dev/bus/usb/[0-9]+/[0-9]+' | head -1)
export USB_DEV
if [ -z "$AVR_PART" ]; then
    echo -e "${YELLOW}⚠ PARTNO не найден в активном Makefile; предварительная проверка USBasp пропущена.${NC}"
elif [ -z "$USB_DEV" ]; then
    echo -e "${YELLOW}⚠ USBasp не обнаружен. Подключите программатор через OTG.${NC}"
    sleep 2
else
    _out=$(AVRDUDE_ARGS="-c usbasp -p $AVR_PART -v" termux-usb -e "$HOME/.local/bin/avrdude-termux" "$USB_DEV" 2>&1)
    if echo "$_out" | grep -qi "Device signature"; then
        echo -e "${GREEN}✔ USBasp готов: $USB_DEV${NC}"
        sleep 1
    else
        echo -e "${YELLOW}⚠ USBasp найден ($USB_DEV), но нет доступа.${NC}"
        echo -e "${YELLOW}  Сейчас появится окно Android — нажмите «Разрешить».${NC}"
        termux-usb -r "$USB_DEV" >/dev/null 2>&1
        sleep 3
        _out=$(AVRDUDE_ARGS="-c usbasp -p $AVR_PART -v" termux-usb -e "$HOME/.local/bin/avrdude-termux" "$USB_DEV" 2>&1)
        if echo "$_out" | grep -qi "Device signature"; then
            echo -e "${GREEN}✔ USBasp готов: $USB_DEV${NC}"
            sleep 1
        else
            echo -e "${RED}✘ Разрешение не выдано. Выполните вручную: termux-usb -r $USB_DEV${NC}"
            sleep 3
        fi
    fi
fi
echo ""


# Теперь сборка идёт прямо из Download
run_in_debian() { proot-distro login debian -- bash -o pipefail -c "cd \"$DL_DIR\" && $1"; }

while true; do
    clear
    if [ -f "$HOME/esr_project/active_dir.txt" ]; then
        IFS= read -r _saved_project < "$HOME/esr_project/active_dir.txt"
        if [ -d "$_saved_project" ] && [ -f "$_saved_project/Makefile" ]; then
            DL_DIR="$_saved_project"
        else
            echo -e "${YELLOW}⚠ Сохранённый проект недоступен; используется предыдущий корректный каталог.${NC}"
        fi
    fi
    FW_VER=$(grep -o "\"v[0-9.]*\"" "$DL_DIR/variables.h" 2>/dev/null | head -1 | tr -d "\"")
    [ -z "$FW_VER" ] && FW_VER="?"
    echo -e "${YELLOW}=========================================${NC}"
    echo -e "${YELLOW}   ESR Firmware Builder  v${VERSION}${NC}"
    echo -e "   Прошивка: ${GREEN}${FW_VER}${NC}  (${DL_DIR##*/})"
    PROG_SHOW=$(cat "$HOME/esr_project/programmer.txt" 2>/dev/null); [ -z "$PROG_SHOW" ] && PROG_SHOW="не выбран (автодетект)"
    echo -e "   Программатор: ${GREEN}${PROG_SHOW}${NC}"
    if [ -n "$USB_DEV" ]; then echo -e "   USBasp: ${GREEN}подключён${NC}"; else echo -e "   USBasp: ${RED}не найден${NC}"; fi
    echo -e "${YELLOW}=========================================${NC}"
    ~/esr_project/check_update.sh; _upd=$?; [ "$_upd" = "42" ] && exit 0
    echo "1) СБОРКА — создать HEX и EEPROM"
    echo "2) НАСТРОЙКА — плата, процессор, дисплей и функции"
    echo "3) ПРОШИВКА — запись в тестер и программатор"
    echo "4) ПРОФИЛИ И БЭКАПЫ — сохранить или восстановить настройки"
    echo "5) ПРОВЕРКА И ИНСТРУМЕНТЫ — диагностика и служебные функции"
    echo "6) ОБНОВЛЕНИЕ — исходники и версия программы"
    echo "0) Выход"
    echo "? ) Справка по разделам"
    echo ""
    echo "Подсказка: если запускаете впервые, начните с пункта 2, затем 1."
    echo -n "Раздел: "
    read group
    case "$group" in
      \?)
        echo "1 Сборка: создать HEX и EEP из активного проекта."
        echo "2 Настройка: плата, MCU, частота, дисплей и функции."
        echo "3 Прошивка: операции USBasp; запись требует отдельного подтверждения."
        echo "4 Профили: резервные копии и перенос конфигураций."
        echo "5 Проверка: диагностика, справка и инструменты."
        echo "6 Обновление: исходники и программа."
        echo "Внутри раздела введите ? в поле действия, чтобы увидеть подсказку."
        read -p "Enter..."
        continue ;;
    esac
    case "$group" in
      1)
        echo "=== СБОРКА ==="
        echo "1) Обычная сборка (clean + make)"
        echo "2) Быстрая сборка (clean + make + проверка размера)"
        echo "3) Выбрать папку исходников"
        echo "4) Проверить исходники перед сборкой"
        echo "0) Назад"
        read -p "Действие: " action
        case "$action" in
          1) echo -e "${GREEN}Сборка...${NC}"; run_in_debian "make clean && make"; if [ $? -eq 0 ]; then ~/esr_project/size_check.sh; SMART_NAME=$(~/esr_project/generate_name.sh); if [ -s "$DL_DIR/ComponentTester.hex" ] && [ -s "$DL_DIR/ComponentTester.eep" ]; then cp "$DL_DIR/ComponentTester.hex" "$OUT_DIR/ComponentTester.hex" &&
               cp "$DL_DIR/ComponentTester.eep" "$OUT_DIR/ComponentTester.eep" &&
               cp "$DL_DIR/ComponentTester.hex" "$OUT_DIR/$SMART_NAME.hex" &&
               cp "$DL_DIR/ComponentTester.eep" "$OUT_DIR/$SMART_NAME.eep" &&
               echo -e "${GREEN}В Download сохранены ComponentTester.hex + ComponentTester.eep и именованная пара $SMART_NAME.${NC}"; else echo -e "${RED}Нет полной пары HEX/EEP — файлы не экспортированы${NC}"; fi; else echo -e "${RED}ОШИБКА СБОРКИ${NC}"; fi; read -p "Enter..." ;;
          2) echo -e "${YELLOW}Быстрая сборка...${NC}"; proot-distro login debian -- bash -o pipefail -c "cd '$DL_DIR' && make clean && make 2>&1 | tail -n 20"; if [ $? -eq 0 ]; then ~/esr_project/size_check.sh; SMART=$(~/esr_project/generate_name.sh); if [ -s "$DL_DIR/ComponentTester.hex" ] && [ -s "$DL_DIR/ComponentTester.eep" ]; then cp "$DL_DIR/ComponentTester.hex" "$OUT_DIR/ComponentTester.hex" &&
               cp "$DL_DIR/ComponentTester.eep" "$OUT_DIR/ComponentTester.eep" &&
               cp "$DL_DIR/ComponentTester.hex" "$OUT_DIR/$SMART.hex" &&
               cp "$DL_DIR/ComponentTester.eep" "$OUT_DIR/$SMART.eep" &&
               echo -e "${GREEN}В Download сохранены ComponentTester.hex + ComponentTester.eep и именованная пара $SMART.${NC}"; else echo -e "${RED}Нет полной пары HEX/EEP — файлы не экспортированы${NC}"; fi; else echo -e "${RED}Ошибка сборки${NC}"; fi; read -p "Enter..." ;;
          3) mapfile -t dirs < <(find /storage/emulated/0/Download/ESR_Project/firmware -maxdepth 1 -type d -name "ComponentTester-*" | sort); echo "Папки прошивки:"; i=1; for d in "${dirs[@]}"; do echo "  $i) ${d##*/}"; i=$((i+1)); done; read -p "Номер: " n; if [[ "$n" =~ ^[0-9]+$ ]] && [ "$n" -ge 1 ] && [ "$n" -le "${#dirs[@]}" ]; then source "$HOME/esr_project/project_context.sh" && esr_set_active_project "${dirs[$((n-1))]}" && DL_DIR="${dirs[$((n-1))]}" && echo "Выбрано и сохранено как последний проект: $DL_DIR"; fi; read -p "Enter..." ;;
          4) ~/esr_project/check_sources.sh ;;
        esac ;;
      2)
        echo "=== НАСТРОЙКА ==="
        echo "1) Редактор: язык, частота и функции"
        echo "2) Дисплей: тип и справочная информация"
        echo "3) Мастер пошаговой настройки"
        echo "4) Готовые профили настроек"
        echo "5) Сброс к заводским настройкам"
        echo "6) Диагностика и определение дисплея (без записи)"
        echo "? ) Справка по настройке"
        echo "0) Назад"
        read -p "Действие: " action
        case "$action" in
          1) ~/esr_project/firmware_editor.sh ;;
          2) ~/esr_project/display_changer.sh ;;
          3) ~/esr_project/setup_wizard.sh ;;
          4) ~/esr_project/profile_presets.sh ;;
          5) ~/esr_project/reset.sh ;;
          6) bash ~/esr_project/display_diagnostic.sh ;;
          \?) echo "Настройка меняет конфигурацию исходников. Перед импортом/сбросом создавайте копию. Диагностика дисплея — только чтение." ; read -p "Enter..." ;;
        esac ;;
      3)
        echo "=== ПРОШИВКА И ПРОГРАММАТОР ==="
        echo "1) Прошить HEX/EEP в тестер"
        echo "2) Расширенные операции: Flash, EEPROM и fuse"
        echo "3) Расширенная настройка fuse (предустановки + защита)"
        echo "4) Определить подключённый микроконтроллер"
        echo "0) Назад"
        read -p "Действие: " action
        case "$action" in 1) ~/esr_project/program.sh ;; 2) ~/esr_project/hardware_programmer.sh ;; 3) ~/esr_project/fuse_settings.sh ;; 4) ~/esr_project/chip_detect.sh ;; esac ;;
      4)
        echo "=== ПРОФИЛИ И РЕЗЕРВНЫЕ КОПИИ ==="
        echo "1) Сохранить профиль настроек"
        echo "2) Загрузить профиль настроек"
        echo "3) Создать резервную копию конфигурации"
        echo "4) Экспорт / импорт настроек"
        echo "5) Создать полный архив проекта"
        echo "6) Восстановить / обновить из архива"
        echo "0) Назад"
        read -p "Действие: " action
        case "$action" in
          1) ~/esr_project/profile_save.sh ;; 2) ~/esr_project/profile_load.sh ;;
          3) TIMESTAMP=$(date +%Y%m%d_%H%M%S); mkdir -p "$BACKUP_DIR"; cp "$DL_DIR/config.h" "$BACKUP_DIR/config_$TIMESTAMP.h" && echo "Копия сохранена: $BACKUP_DIR/config_$TIMESTAMP.h"; read -p "Enter..." ;;
          4) ~/esr_project/export_import.sh ;; 5) ~/esr_project/make_backup.sh ;; 6) ~/esr_project/install_or_update.sh ;;
        esac ;;
      5)
        echo "=== ПРОВЕРКА И ИНСТРУМЕНТЫ ==="
        echo "1) Общая проверка проекта"
        echo "2) Проверка конфигурации"
        echo "3) ChipID Plus — проверка микроконтроллера"
        echo "4) Очистка временных файлов"
        echo "5) Войти в Debian (ручной режим)"
        echo "6) Подробная помощь для начинающих"
        echo "0) Назад"
        read -p "Действие: " action
        case "$action" in 1) ~/esr_project/project_check.sh ;; 2) ~/esr_project/config_check.sh ;; 3) ~/esr_project/chipid_check.sh ;; 4) ~/esr_project/cleanup.sh ;; 5) proot-distro login debian ;; 6) bash ~/esr_project/beginner_guide.sh ;; esac ;;
      6)
        echo "=== ОБНОВЛЕНИЕ ==="
        echo "1) Обновить исходники прошивки"
        echo "2) Принудительно обновить программу с GitHub"
        echo "0) Назад"
        read -p "Действие: " action
        case "$action" in
          1) ~/esr_project/update_sources.sh ;;
          2) cd "$HOME/esr-firmware-builder" || { echo "Папка репозитория не найдена."; read -p "Enter..."; break; }; CURRENT_BRANCH=$(git branch --show-current); if [ -z "$CURRENT_BRANCH" ]; then echo "Не удалось определить ветку."; else echo "Будет обновлена только ветка: $CURRENT_BRANCH"; echo "Локальные незакоммиченные изменения будут потеряны."; read -p "Продолжить? (y/N): " confirm; case "$confirm" in y|Y) git fetch origin && git reset --hard "origin/$CURRENT_BRANCH" && echo "✔ Обновлено."; esac; fi; read -p "Enter..." ;;
        esac ;;
      0) exit 0 ;;
      *) echo "Нет такого раздела."; sleep 1 ;;
    esac
done
