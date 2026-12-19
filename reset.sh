#!/data/data/com.termux/files/usr/bin/bash
read -p "Вы уверены? Всё вернётся к оригиналу (y/n): " confirm
if [ "$confirm" == "y" ]; then
    rm -rf "/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58"
    tar -xzf "$HOME/esr_project/backups/ORIGINAL_ComponentTester-1.58.tar.gz" -C "/storage/emulated/0/Download/ESR_Project/"
    echo "Оригинал восстановлен."
fi
sleep 2
