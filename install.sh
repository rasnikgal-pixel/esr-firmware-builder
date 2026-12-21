#!/data/data/com.termux/files/usr/bin/bash
# Автосборка ESR-прошивки: одна команда — всё ставит само (Termux + proot Debian + меню).
# Вставь в Termux:  bash <(curl -fsSL https://raw.githubusercontent.com/rasnikgal-pixel/esr-firmware-builder/main/install.sh)
set -e
# step0: хранилище Android (нужно для записи hex/eep в /storage/emulated/0/Download). без этого шага сборка упадёт на записи в Download.
if [ ! -w /storage/emulated/0/Download ]; then echo "Открой Termux -> Storage -> Все файлы, затем нажми Enter здесь."; read _; fi
B=~/esr-firmware-builder
P=~/esr_project
echo "== 1/5 Termux: git/proot-distro/python =="
pkg update -y -q && pkg install -y -q git proot-distro python 2>/dev/null || pkg install -y git proot-distro python
echo "== 2/5 Debian (для сборки прошивки) =="
if proot-distro login debian -- true 2>/dev/null; then :; else proot-distro install debian; fi
proot-distro login debian -- sh -c 'sudo apt-get update -qq && sudo apt-get install -y -qq make gcc-avr avr-libc git wget unzip zip' || proot-distro login debian -- sh -c 'apt-get update -qq && apt-get install -y make gcc-avr avr-libc git wget unzip zip'
echo "== 3/5 Репозиторий (скрипты приложения) =="
if [ -d "$B" ]; then cd "$B" && git pull --rebase --autostash 2>/dev/null; else git clone https://github.com/rasnikgal-pixel/esr-firmware-builder.git "$B"; fi
echo "== 4/5 Рабочая копия приложения =="
mkdir -p "$P"
echo "3.2" > "$P/version.txt"
cp "$B/menu.sh" "$B/generate_name.sh" "$B/size_check.sh" "$B/check_sources.sh" "$P/" 2>/dev/null
chmod +x "$P/"*.sh "$B/"*.sh 2>/dev/null
echo "== 5/5 Проверка путей (Download для hex/eep) =="

echo "== 6/6 Автозапуск меню при входе в Termux =="
touch ~/.bashrc
grep -q 'esr-firmware-builder/menu.sh' ~/.bashrc 2>/dev/null || echo 'bash ~/esr-firmware-builder/menu.sh' >> ~/.bashrc
echo "Перезапускаю Termux..."
am start --user 0 -n com.termux/.TermuxActivity >/dev/null 2>&1
exit 0
