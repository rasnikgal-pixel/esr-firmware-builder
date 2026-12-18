#!/data/data/com.termux/files/usr/bin/bash
LOG_FILE="$HOME/esr_project/log.txt"
log() { echo "$(date "+%Y-%m-%d %H:%M:%S") | $1" >> "$LOG_FILE"; }
