#!/data/data/com.termux/files/usr/bin/bash
avrdude -c usbasp -p m328p 2>&1 | grep "Device signature" || echo "Чип не найден."
read -p "Enter..."
