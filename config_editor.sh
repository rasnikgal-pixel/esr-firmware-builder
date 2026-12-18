#!/data/data/com.termux/files/usr/bin/bash

GREEN="\033[0;32m"
YELLOW="\033[1;33m"
CYAN="\033[0;36m"
NC="\033[0m"

WORK_DIR="/data/data/com.termux/files/home/esr_project/sources/ComponentTester-1.57m"
CONFIG_FILE="$WORK_DIR/config.h"
MAKEFILE="$WORK_DIR/Makefile"

while true; do
    clear
    echo -e "${YELLOW}=========================================${NC}"
    echo -e "${YELLOW}   Информация о текущей конфигурации      ${NC}"
    echo -e "${YELLOW}=========================================${NC}"
    
    # Показываем текущую частоту из Makefile
    echo -e "${CYAN}Частота процессора (F_CPU):${NC}"
    grep "F_CPU=" "$MAKEFILE" | head -n 1 | sed "s/^/  /"
    
    echo ""
    echo -e "${CYAN}Активные экраны (из Makefile):${NC}"
    # Ищем, какие объектные файлы экранов включены (не закомментированы)
    grep -E "^OBJECTS_C \+=" "$MAKEFILE" | grep -v "^\s*#" | head -n 3 | sed "s/^/  /"
    
    echo ""
    echo -e "${CYAN}Выбранный язык (файл var_*.h):${NC}"
    grep -o "var_[a-z_]*\.h" "$MAKEFILE" | head -n 5 | sed "s/^/  /"
    
    echo ""
    echo "========================================="
    echo "1) Открыть Makefile для редактирования (nano)"
    echo "2) Открыть config.h для редактирования (nano)"
    echo "0) Назад"
    echo -n "Выберите действие: "
    read choice
    
    case $choice in
        1)
            echo "Открытие Makefile в Debian..."
            proot-distro login debian -- bash -c "nano $MAKEFILE"
            read -p "Нажмите Enter..."
            ;;
        2)
            echo "Открытие config.h в Debian..."
            proot-distro login debian -- bash -c "nano $CONFIG_FILE"
            read -p "Нажмите Enter..."
            ;;
        0)
            break
            ;;
        *)
            echo "Неверный ввод."
            sleep 1
            ;;
    esac
done
