#!/data/data/com.termux/files/usr/bin/bash
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"

SRC="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58"
ERRORS=0
WARNINGS=0

echo -e "${CYAN}=== Проверка исходников прошивки ===${NC}"
echo ""

# 1) Обязательные файлы
for f in config.h config_328.h Makefile main.c display.c common.h; do
    if [ -f "$SRC/$f" ]; then
        echo -e "${GREEN}✔ $f${NC}"
    else
        echo -e "${RED}✘ $f — ОТСУТСТВУЕТ${NC}"
        ERRORS=$((ERRORS+1))
    fi
done

# 2) Файлы .c, на которые ссылается Makefile
echo ""
echo -e "${CYAN}Проверка правил Makefile...${NC}"
echo ""

# Извлекаем все цели вида xxx.o: xxx.c
MISSING_C=0
while IFS= read -r line; do
    # Ищем "target.o: source.c"
    obj=$(echo "$line" | sed -n 's/^\([A-Za-z0-9_]*\)\.o:.*/\1.o/p')
    src=$(echo "$line" | sed -n 's/.*\.o:[[:space:]]*\([A-Za-z0-9_]*\.c\).*/\1/p')
    if [ -n "$src" ] && [ -n "$obj" ]; then
        if [ ! -f "$SRC/$src" ]; then
            echo -e "${RED}✘ $obj требует $src — файла НЕТ${NC}"
            MISSING_C=$((MISSING_C+1))
            ERRORS=$((ERRORS+1))
        fi
    fi
done < <(grep -E '^[A-Za-z0-9_]+\.o:[[:space:]]*[A-Za-z0-9_]+\.c' "$SRC/Makefile")

# 3) Проверка wait.S / wait.c
echo ""
if [ -f "$SRC/wait.S" ]; then
    if grep -q 'wait\.c' "$SRC/Makefile"; then
        echo -e "${RED}✘ Makefile ссылается на wait.c, но в проекте только wait.S${NC}"
        echo -e "   Исправление: sed -i 's/wait\\.c/wait.S/g' $SRC/Makefile"
        ERRORS=$((ERRORS+1))
    else
        echo -e "${GREEN}✔ wait.S / Makefile — корректно${NC}"
    fi
else
    if [ -f "$SRC/wait.c" ]; then
        echo -e "${GREEN}✔ wait.c (стандартный C)${NC}"
    else
        echo -e "${RED}✘ Нет ни wait.S, ни wait.c${NC}"
        ERRORS=$((ERRORS+1))
    fi
fi

# 4) Дублирование целей в Makefile
echo ""
echo -e "${CYAN}Проверка дублей в Makefile...${NC}"
DUP=$(grep -E '^[A-Za-z0-9_]+\.o:' "$SRC/Makefile" | sed 's/:.*//' | sort | uniq -d)
if [ -n "$DUP" ]; then
    echo -e "${YELLOW}⚠ Дублирующиеся цели:${NC}"
    echo "$DUP" | sed 's/^/  - /'
    WARNINGS=$((WARNINGS+1))
else
    echo -e "${GREEN}✔ Дублей нет${NC}"
fi

# 5) Итог
echo ""
echo "========================================="
if [ $ERRORS -eq 0 ]; then
    echo -e "${GREEN}✔ Ошибок нет. Можно собирать.${NC}"
else
    echo -e "${RED}✘ Ошибок: $ERRORS${NC}"
fi
if [ $WARNINGS -gt 0 ]; then
    echo -e "${YELLOW}⚠ Предупреждений: $WARNINGS${NC}"
fi
echo ""
read -p "Enter..."
