#!/data/data/com.termux/files/usr/bin/bash
# Выбор процессора — автонастройка config.h + Makefile
set -u
SRC="/storage/emulated/0/Download/ESR_Project/firmware/ComponentTester-1.58"
while true; do
  clear
  echo "=== Процессор ==="
  echo "1) ATmega328P (8MHz, ST7735)"
  echo "2) ATmega644P"
  echo "3) ATmega1280"
  echo "4) ATmega8"
  echo "5) ATmega168P"
  echo "0) назад"
  read -r -p "Выбери: " m
  case "$m" in
    1) c="config_328.h" mcu="atmega328p" f="F7 D9 FC" ;;
    2) c="config_644.h" mcu="atmega644p" f="E2 D9 FF" ;;
    3) c="config_1280.h" mcu="atmega1280" f="E2 D9 FF" ;;
    4) c="config_8.h"   mcu="atmega8"    f="E1 D9 FF" ;;
    5) c="config_168.h" mcu="atmega168p" f="F7 D9 FC" ;;
    0) return ;;
    *) echo "нет такого пункта"; continue ;;
  esac
  [ -f "$SRC/$c" ] || { echo "нет конфига $c"; continue; }
  sed -i 's/^[[:space:]]*#include[[:space:]]*<config_[0-9a-zA-Z_]*\.h>/#include <config_XXX.h> \/\* off \*\//' "$SRC/config.h"
  sed -i "s|^[[:space:]]*#include[[:space:]]*<config_XXX.h> /\* off \*/|#include <$c>|" "$SRC/config.h"
  sed -i "s|^MCU[[:space:]]*:?=.*|MCU ?= $mcu|" "$SRC/Makefile"
  echo "Чип: $mcu, конфиг: $c. Пересобери (make clean && make)."
  read -r -p "Нажмите Enter..." dummy
done
