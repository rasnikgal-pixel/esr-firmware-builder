import io, os

PROGS = ["usbasp","avrispmkII","usbtiny","stk500v2","avr109","arduino","serialupdi"]

MENU_LIST = '''echo "Выберите программатор:"
echo "  1) usbasp"
echo "  2) avrispmkII"
echo "  3) usbtiny"
echo "  4) stk500v2"
echo "  5) avr109"
echo "  6) arduino"
echo "  7) serialupdi"
read -p "Номер (0=отмена): " n
case "$n" in
    1) P="usbasp" ;; 2) P="avrispmkII" ;; 3) P="usbtiny" ;;
    4) P="stk500v2" ;; 5) P="avr109" ;; 6) P="arduino" ;;
    7) P="serialupdi" ;;
    0|"") echo "Отмена"; read -p "Enter..."; continue ;;
    *) echo -e "${RED}Неверный номер${NC}"; read -p "Enter..."; continue ;;
esac'''

# ---------- hardware_programmer.sh ----------
p1="/data/data/com.termux/files/home/esr_project/hardware_programmer.sh"
s=open(p1,encoding="utf-8").read()

# 1) меню: перенести 10 перед 0
old_menu='    echo "0) Назад"\n    echo "10) Выбрать/изменить программатор"'
new_menu='    echo "10) Выбрать/изменить программатор"\n    echo "0) Назад"'
if old_menu in s:
    s=s.replace(old_menu,new_menu,1)
elif 'echo "10) Выбрать/изменить программатор"' in s and 'echo "0) Назад"' in s:
    s=s.replace('    echo "10) Выбрать/изменить программатор"\n','',1)
    s=s.replace('    echo "0) Назад"','    echo "10) Выбрать/изменить программатор"\n    echo "0) Назад"',1)

# 2) блок 10): заменить read -p строку + case на нумерованный список
old10='''        10)
            echo ""
            echo -e "${CYAN}Текущий программатор: ${NC}$(cat "$HOME/esr_project/programmer.txt" 2>/dev/null || echo "не выбран (автодетект)")"
            read -p "Programmer [usbasp|avrispmkII|usbtiny|stk500v2|avr109|arduino|serialupdi]: " P
            case "$P" in
                usbasp|avrispmkII|usbtiny|stk500v2|avr109|arduino|serialupdi) ;;
                "") echo "Отмена"; read -p "Enter..."; continue ;;
                *) echo -e "${RED}unknown programmer $P${NC}"; read -p "Enter..."; continue ;;
            esac
            echo "$P" > "$HOME/esr_project/programmer.txt"
            echo -e "${GREEN}✔ Сохранён программатор: $P${NC}"
            read -p "Enter..." ;;'''
new10='''        10)
            echo ""
            echo -e "${CYAN}Текущий программатор: ${NC}$(cat "$HOME/esr_project/programmer.txt" 2>/dev/null || echo "не выбран (автодетект)")"
'''+MENU_LIST+'''
            echo "$P" > "$HOME/esr_project/programmer.txt"
            echo -e "${GREEN}✔ Сохранён программатор: $P${NC}"
            read -p "Enter..." ;;'''
if old10 in s:
    s=s.replace(old10,new10,1)
open(p1,"w",encoding="utf-8").write(s)
print("OK hardware_programmer.sh")

# ---------- program.sh ----------
p2="/data/data/com.termux/files/home/esr_project/program.sh"
s=open(p2,encoding="utf-8").read()

oldres='''resolve_programmer() {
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
newres='''resolve_programmer() {
    local saved; saved=$(load_programmer)
    case "$saved" in
        usbasp|avrispmkII|usbtiny|stk500v2|avr109|arduino|serialupdi) echo "$saved"; return 0 ;;
        clear|"") : ;;
        *) echo "Сохранённый программатор '$saved' не из списка, сброс" >&2; rm -f "$HOME/esr_project/programmer.txt" ;;
    esac
    local P="" n=""
'''+MENU_LIST.replace('continue ;;','continue ;;')+'''
    echo "$P" > "$HOME/esr_project/programmer.txt"
    echo "Сохранён программатор: $P" >&2
    echo "$P"
}'''
if oldres in s:
    s=s.replace(oldres,newres,1)
open(p2,"w",encoding="utf-8").write(s)
print("OK program.sh")

# ---------- esr-firmware-builder/menu.sh: показать программатор в шапке ----------
p3="/data/data/com.termux/files/home/esr-firmware-builder/menu.sh"
if os.path.exists(p3):
    s=open(p3,encoding="utf-8").read()
    anchor='echo -e "   Прошивка: ${GREEN}${FW_VER}${NC}  (${DL_DIR##*/})"'
    add='\n    PROG_SHOW=$(cat "$HOME/esr_project/programmer.txt" 2>/dev/null); [ -z "$PROG_SHOW" ] && PROG_SHOW="не выбран (автодетект)"; echo -e "   Программатор: ${GREEN}${PROG_SHOW}${NC}"'
    if "Программатор: ${GREEN}" not in s and anchor in s:
        s=s.replace(anchor, anchor+add, 1)
        open(p3,"w",encoding="utf-8").write(s)
        print("OK esr-firmware-builder/menu.sh (header)")
    else:
        print("menu.sh: anchor не найден или уже добавлено")
else:
    print("menu.sh не найден")
