p="/data/data/com.termux/files/home/esr_project/hardware_programmer.sh"
s=open(p,encoding="utf-8").read()
a1='echo "0) Назад"'
if '10) Выбрать/изменить программатор' not in s:
    s=s.replace(a1, a1+'\n    echo "10) Выбрать/изменить программатор"', 1)
a3='        *) sleep 1 ;;'
block='''        10)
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
            read -p "Enter..." ;;
'''
if '        10)' not in s:
    s=s.replace(a3, block+a3, 1)
open(p,"w",encoding="utf-8").write(s)
print("OK hw patched")
