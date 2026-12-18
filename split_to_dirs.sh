#!/data/data/com.termux/files/usr/bin/bash
# split_to_dirs.sh — termux
# Раскладывает уже переименованные файлы из rez/ по папкам rez/1/ .. rez/N/
# по 10 файлов в каждой (последняя — остаток). Префикс имени: <папка>_<номер>_
# НЕ переименовывает повторно — только раскладка.
# Печатает порядок отправки: 1 сообщение = 1 файл, по папкам.
set -u
GREEN="\033[0;32m"; RED="\033[0;31m"; YELLOW="\033[1;33m"; CYAN="\033[0;36m"; NC="\033[0m"

DEST="/storage/emulated/0/Download/ESR_Project/rez"
PER_DIR=10

[ -d "$DEST" ] || { echo -e "${RED}Нет $DEST (сначала rename_to_txt.sh)${NC}"; exit 1; }

# собрать список .txt (и вообще всех файлов в rez/, без поддиректорий)
mapfile -t FILES < <(find "$DEST" -maxdepth 1 -type f | sort)
TOTAL=${#FILES[@]}
[ "$TOTAL" -eq 0 ] && { echo -e "${RED}В $DEST нет файлов${NC}"; exit 1; }
DIRS=$(( (TOTAL + PER_DIR - 1) / PER_DIR ))
echo -e "${YELLOW}Файлов: $TOTAL -> папок: $DIRS (по $PER_DIR, последняя: $(( TOTAL - (DIRS-1)*PER_DIR )))${NC}"

# очистить старые rez/1/ .. rez/99/ (чтобы не копились дубли от прошлых запусков)
for d in "$DEST"/*/; do
    # удаляем только числовые папки (1, 2, ...), не трогаем другие
    base=$(basename "$d")
    [[ "$base" =~ ^[0-9]+$ ]] && rm -rf "$d"
done

# раскладка
i=0
for dir_num in $(seq 1 "$DIRS"); do
    mkdir -p "$DEST/$dir_num"
    for slot in $(seq 1 "$PER_DIR"); do
        idx=$(( (dir_num - 1) * PER_DIR + slot ))
        [ "$idx" -gt "$TOTAL" ] && break
        src="${FILES[$((idx-1))]}"
        base=$(basename "$src")
        # префикс: <папка>_<слот>_  ->  3_21_config.h.txt
        cp -f "$src" "$DEST/$dir_num/${dir_num}_${slot}_${base}" 2>/dev/null
        i=$((i+1))
    done
done
echo -e "${GREEN}Разложено: $i файлов в $DIRS папок${NC}"

# печать порядка отправки: по одному, сгруппировано по папкам
echo -e "${CYAN}--- Порядок отправки (1 сообщение = 1 файл). Папка = группа из $PER_DIR сообщений ---${NC}"
msg=1
for dir_num in $(seq 1 "$DIRS"); do
    echo -e "${YELLOW}Папка $dir_num (сообщения $msg–$((msg+PER_DIR-1))):${NC}"
    for slot in $(seq 1 "$PER_DIR"); do
        idx=$(( (dir_num - 1) * PER_DIR + slot ))
        [ "$idx" -gt "$TOTAL" ] && break
        f=$(ls "$DEST/$dir_num/${dir_num}_${slot}_"* 2>/dev/null | head -n1)
        [ -n "$f" ] && echo "  $msg) $(basename "$f")"
        msg=$((msg+1))
    done
done
echo -e "${YELLOW}Правило: прикладывайте к сообщению ОДИН файл (из любой папки). 10 за раз — не прочитаются.${NC}"
