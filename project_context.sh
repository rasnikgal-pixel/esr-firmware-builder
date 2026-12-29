#!/data/data/com.termux/files/usr/bin/bash
# Shared project resolver. Source this file from ESR project scripts.
ESR_HOME="${HOME}/esr_project"
ESR_DEFAULT_DIR="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58"

esr_set_active_project() {
    local dir="$1" target="${HOME}/esr_project/active_dir.txt" tmp
    [ -d "$dir" ] && [ -f "$dir/Makefile" ] || { echo "Некорректная папка проекта: $dir" >&2; return 1; }
    mkdir -p "${HOME}/esr_project" || return 1
    tmp=$(mktemp "${target}.XXXXXX") || return 1
    printf '%s\\n' "$dir" > "$tmp" && mv -f "$tmp" "$target" || { rm -f "$tmp"; return 1; }
}

esr_project_dir() {
    local dir=""
    if [ -n "${ESR_PROJECT_DIR:-}" ]; then
        dir="$ESR_PROJECT_DIR"
    elif [ -f "$ESR_HOME/active_dir.txt" ]; then
        IFS= read -r dir < "$ESR_HOME/active_dir.txt"
    fi
    [ -n "$dir" ] || dir="$ESR_DEFAULT_DIR"
    [ -d "$dir" ] || { echo "Проект не найден: $dir" >&2; return 1; }
    printf '%s\n' "$dir"
}

esr_config_for_mcu() {
    local dir="$1" mcu
    mcu=$(sed -n 's/^[[:space:]]*MCU[[:space:]]*=[[:space:]]*//p' "$dir/Makefile" | head -n1 | tr -d '\r')
    case "$mcu" in
        atmega324p|atmega644|atmega644p|atmega1284|atmega1284p) printf '%s\n' "$dir/config_644.h" ;;
        atmega640|atmega1280|atmega2560) printf '%s\n' "$dir/config_1280.h" ;;
        *) printf '%s\n' "$dir/config_328.h" ;;
    esac
}

esr_backup_project() {
    local dir="$1" dest="$2"
    mkdir -p "$dest" || return 1
    tar -czf "$dest/project-before-change.tar.gz" -C "$dir" \
        --ignore-failed-read config.h config_328.h config_644.h config_1280.h config_support.h colors.h Makefile
}
