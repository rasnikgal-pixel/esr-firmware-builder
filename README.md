# esr-firmware-builder
Сборка прошивки на андроид в термукс

## Установка (одна команда, Termux)

Вставь в Termux и нажми Enter — поставится само (git/proot-distro/python в Termux, Debian + make/gcc-avr/avr-libc для сборки, скрипты меню в ~/esr_project):

    bash <(curl -fsSL https://raw.githubusercontent.com/rasnikgal-pixel/esr-firmware-builder/eaa7e7a613e272374135d5b754cc9e708a34cc11/install.sh)

Ссылка на коммит (b4aee4c), не на main: raw по `main` кешируется CDN и может отдать старую версию; SHA-коммит — всегда точную.

После установки: `cd ~/esr_project && bash menu.sh` → 1 — сборка (в Debian), 2 — прошивка (нужен USBasp). hex/eep ложатся в /storage/emulated/0/Download — Termux должен иметь доступ к хранилищу (Storage: Все файлы).
