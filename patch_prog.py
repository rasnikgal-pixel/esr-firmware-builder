p="/data/data/com.termux/files/home/esr_project/program.sh"
s=open(p,encoding="utf-8").read()

anchor='log() { echo "$(date '
# ищем строку log() по подстроке, вставляем после неё блок
i=s.find(anchor)
if i<0:
    print("log() не найден"); raise SystemExit(1)
# конец строки log()
j=s.find("\n", i)
add='''
load_programmer() {
    [ -f "$HOME/esr_project/programmer.txt" ] && cat "$HOME/esr_project/programmer.txt"
}
resolve_programmer() {
    local saved; saved=$(load_programmer)
    if [ -n "$saved" ]; then echo "$saved"; return 0; fi
    local P=""
    read -p "Programmer [usbasp|avrispmkII|usbtiny|stk500v2|avr109|arduino|serialupdi]: " P
    case "$P" in
        usbasp|avrispmkII|usbtiny|stk500v2|avr109|arduino|serialupdi) ;;
        "") P="usbasp" ;;
        *) echo "unknown programmer $P"; return 1 ;;
    esac
    echo "$P" > "$HOME/esr_project/programmer.txt"
    echo "Сохранён программатор: $P" >&2
    echo "$P"
}'''
if "load_programmer()" not in s:
    s=s[:j+1]+add+s[j+1:]

a2='echo -e "${CYAN}Что прошивать?${NC}"'
ins='''SAVED_P=$(resolve_programmer) || { read -p "Enter..."; exit 1; }
echo -e "${GREEN}✔ Программатор: $SAVED_P${NC}"
'''
if "SAVED_P=$(resolve_programmer)" not in s:
    s=s.replace(a2, ins+a2, 1)

a3="p=$(detect_programmer)\n"
if 'p="$SAVED_P"' not in s:
    s=s.replace(a3, a3+'[ -n "$SAVED_P" ] && p="$SAVED_P"\n', 1)

open(p,"w",encoding="utf-8").write(s)
print("OK patched")
