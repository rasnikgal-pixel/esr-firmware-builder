#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; NC="\033[0m"
<<<<<<< Updated upstream
VERSION=$(cat ~/esr_project/version.txt 2>/dev/null || echo "1.0")
DL_DIR="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58"
=======
DL_DIR="/storage/emulated/0/Download/ESR_Project/ComponentTester-1.57m"
>>>>>>> Stashed changes
OUT_DIR="/storage/emulated/0/Download"
BACKUP_DIR="/data/data/com.termux/files/home/esr_project/backups"

# Теперь сборка идёт прямо из Download
run_in_debian() { proot-distro login debian -- bash -c "cd \"$DL_DIR\" && $1"; }

while true; do
    clear
    [ -f ~/esr_project/active_dir.txt ] && DL_DIR=$(cat ~/esr_project/active_dir.txt)
    FW_VER=$(grep -o "\"v[0-9.]*\"" "$DL_DIR/variables.h" 2>/dev/null | head -1 | tr -d "\"")
    [ -z "$FW_VER" ] && FW_VER="?"
    echo -e "${YELLOW}=========================================${NC}"
<<<<<<< Updated upstream
    echo -e "${YELLOW}   ESR Firmware Builder  v${VERSION}${NC}"
    prog=$(detect_programmer)
    echo -e "   Прошивка: ${GREEN}${FW_VER}${NC}  (${DL_DIR##*/})"
    PROG_SHOW=$(cat "$HOME/esr_project/programmer.txt" 2>/dev/null); [ -z "$PROG_SHOW" ] && PROG_SHOW="не выбран (автодетект)"; echo -e "   Программатор: ${GREEN}${PROG_SHOW}${NC}"
    echo -e "${YELLOW}=========================================${NC}"
    echo "1) Собрать прошивку (из Download) -> Download"
    echo "2) РЕДАКТОР ПРОШИВКИ (язык, частота, опции)"
    echo "3) НАСТРОЙКА ДИСПЛЕЯ (тип, пины, справка)"
    echo "4) Прошить тестер (avrdude, USBasp)"
    echo "5) Сохранить профиль настроек"
    echo "6) Загрузить профиль настроек"
    echo "7) Сбросить на заводские настройки"
    echo "8) Создать резервную копию config.h"
    echo "9) Войти в Debian (ручное редактирование)"
    echo "10) Настройка фьюз-битов"
    echo "11) Проверка проекта"
    echo "12) Определить чип"
    echo "13) Готовые профили"
    echo "14) Очистка временных файлов"
    echo "15) Проверка целостности config.h"
    echo "16) Экспорт/импорт настроек"
    echo "17) Создать полный бэкап (esr_full_backup.tar.gz)"
    echo "18) Установить/обновить из бэкапа"
    echo "19) Программатор и железо (Flash/EEPROM/fuse)"
    echo "20) Быстрая сборка (clean + make + size + hex)"
echo "21) Обновить исходники прошивки (заменить все файлы)"
echo "22) Проверить исходники прошивки (перед сборкой)"
    echo "23) Выбрать папку прошивки (${DL_DIR##*/})"
    echo "24) Обновить с GitHub (принудительно)"
    echo "0) Выйти из приложения"
    echo -n "Выберите действие: "
    read choice
    case $choice in
        21) ~/esr_project/update_sources.sh ;;
        22) ~/esr_project/check_sources.sh ;;
        1)     read -p "Папка исходников прошивки [$(grep -oE ComponentTester[^[:space:]]* ~/esr_project/active_dir.txt 2>/dev/null || echo "$BASE_DIR")]: " sdir ;;
        2) ~/esr_project/firmware_editor.sh ;;
        3) ~/esr_project/display_changer.sh ;;
        4) ~/esr_project/program.sh ;;
        5) ~/esr_project/profile_save.sh ;;
        6) ~/esr_project/profile_load.sh ;;
        7) ~/esr_project/reset.sh ;;
        8) TIMESTAMP=$(date +%Y%m%d_%H%M%S); cp "$DL_DIR/config.h" "$HOME/esr_project/backups/config_$TIMESTAMP.h"; echo "Копия сохранена"; sleep 2 ;;
        9) proot-distro login debian ;;
        10) ~/esr_project/fuse_settings.sh ;;
        11) ~/esr_project/project_check.sh ;;
        12) ~/esr_project/chip_detect.sh ;;
        13) ~/esr_project/profile_presets.sh ;;
        14) ~/esr_project/cleanup.sh ;;
        15) ~/esr_project/config_check.sh ;;
        16) ~/esr_project/export_import.sh ;;
        17) ~/esr_project/make_backup.sh ;;
        18) ~/esr_project/install_or_update.sh ;;
        19) ~/esr_project/hardware_programmer.sh ;;
        20)
            echo -e "${YELLOW}Быстрая сборка...${NC}"
            proot-distro login debian -- bash -c "cd '$DL_DIR' && make clean && make 2>&1 | tail -n 20"
            if [ $? -eq 0 ]; then
                ~/esr_project/size_check.sh
                SMART=$(~/esr_project/generate_name.sh)
                cp "$DL_DIR/ComponentTester.hex" "$OUT_DIR/${SMART}.hex" 2>/dev/null
                cp "$DL_DIR/ComponentTester.eep" "$OUT_DIR/${SMART}.eep" 2>/dev/null
                echo -e "${GREEN}✔ Готово: ${SMART}.hex${NC}"
            else
                echo -e "${RED}✘ Ошибка сборки${NC}"
            fi
            read -p "Enter..." ;;
        23)
            mapfile -t dirs < <(find /storage/emulated/0/Download/ESR_Project/firmware -maxdepth 1 -type d -name "ComponentTester-*" | sort)
            echo "Выберите папку:"
        i=1; for d in "${dirs[@]}"; do v=${d##*/}; v=${v#ComponentTester-}; echo "  $i) $v"; i=$((i+1)); done
            read -p "Выбор: " n
            if [[ "$n" =~ ^[0-9]+$ ]] && [ $n -ge 1 ] && [ $n -le ${#dirs[@]} ]; then
                echo "${dirs[$((n-1))]}" > ~/esr_project/active_dir.txt
                echo "Выбрано: ${dirs[$((n-1))]##*/}"
            fi
            sleep 1 ;;
        24)
            echo -e "${CYAN}Обновление с GitHub...${NC}"
            cd ~/esr_project && git fetch origin && git reset --hard origin/main && git pull --rebase 2>&1 | tail -5
            echo -e "${GREEN}✔ Обновлено до последней версии с GitHub${NC}"
            read -p "Enter..." ;;
        0) exit 0 ;;
=======
    echo -e "${YELLOW}   Управление прошивкой ESR-тестера       ${NC}"
    echo -e "${YELLOW}=========================================${NC}"
    echo "1) Собрать прошивку (из Download) -> Download"
    echo "2) Скопировать исходники в Download (обновить)"
    echo "3) РЕДАКТОР ПРОШИВКИ (язык, частота, опции)"
    echo "4) Собрать прошивку ИЗ ПАПКИ DOWNLOAD (дубль пункта 1)"
    echo "5) Войти в Debian (ручное редактирование)"
    echo "6) Создать резервную копию config.h"
    echo "7) Восстановить оригинальный исходник"
    echo "8) Очистить результаты сборки (make clean)"
    echo "9) Выйти"
    echo -n "Выберите действие: "
    read choice
    case $choice in
        1|4)
            echo -e "${GREEN}Сборка и копирование...${NC}"
            run_in_debian "make"
            SMART_NAME=$(~/esr_project/generate_name.sh)
            echo -e "${GREEN}Имя прошивки: ${SMART_NAME}${NC}"
            cp "$DL_DIR/ComponentTester.hex" "$OUT_DIR/${SMART_NAME}.hex" 2>/dev/null
            cp "$DL_DIR/ComponentTester.eep" "$OUT_DIR/${SMART_NAME}.eep" 2>/dev/null
            echo -e "${GREEN}Готово! Файлы в $OUT_DIR:${NC}"
            echo "  ${SMART_NAME}.hex"
            echo "  ${SMART_NAME}.eep"
            read -p "Нажмите Enter..."
            ;;
        2)
            # Копируем из Termux в Download (обновить)
            cp -r /data/data/com.termux/files/home/esr_project/sources/ComponentTester-1.57m/* "$DL_DIR/" 2>/dev/null
            echo -e "${GREEN}Исходники обновлены в Download.${NC}"
            read -p "Нажмите Enter..."
            ;;
        3) ~/esr_project/firmware_editor.sh ;;
        5) proot-distro login debian ;;
        6) TIMESTAMP=$(date +%Y%m%d_%H%M%S); cp "$DL_DIR/config.h" "$BACKUP_DIR/config_$TIMESTAMP.h"; read -p "Нажмите Enter..." ;;
        7)
            read -p "Уверены? (y/n): " confirm
            if [[ "$confirm" == "y" ]]; then
                rm -rf "$DL_DIR"
                tar -xzf "$BACKUP_DIR/ORIGINAL_ComponentTester-1.57m.tar.gz" -C "$(dirname "$DL_DIR")"
            fi
            read -p "Нажмите Enter..." ;;
        8) run_in_debian "make clean"; read -p "Нажмите Enter..." ;;
        9) exit 0 ;;
>>>>>>> Stashed changes
        *) sleep 1 ;;
    esac
        echo "Справка: hex = код прошивки (Flash), шить всегда (program.sh пункт 1); eep = калибровка/настройки (EEPROM), шить при смене версии или после калибровки (пункт 3)."
done
