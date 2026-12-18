#!/data/data/com.termux/files/usr/bin/bash
read -p "Вы уверены? Всё вернётся к оригиналу (y/n): " confirm
if [ "$confirm" == "y" ]; then
    rm -rf "/storage/emulated/0/Download/ESR_Project/ComponentTester-1.57m"
    tar -xzf "$HOME/esr_project/backups/ORIGINAL_ComponentTester-1.57m.tar.gz" -C "/storage/emulated/0/Download/ESR_Project/"
    echo "Оригинал восстановлен."
fi
sleep 2
