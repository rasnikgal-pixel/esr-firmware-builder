#!/data/data/com.termux/files/usr/bin/bash
# ESR Firmware Builder v3.7 — полная автоматическая установка
set -e

B=~/esr-firmware-builder
P=~/esr_project
AVR=~/termux-avrdude/avrdude/build_linux/src

echo "========================================="
echo "  ESR Firmware Builder v3.7 — установка"
echo "========================================="

# Запрашиваем разрешение Android на доступ к общему хранилищу ДО установки.
echo "== Доступ к памяти Android =="
if ! command -v termux-setup-storage >/dev/null 2>&1; then
    echo "✘ Команда termux-setup-storage не найдена."
    echo "Установите актуальный Termux из F-Droid или GitHub и повторите запуск."
    exit 1
fi
termux-setup-storage
echo ""
echo "Разрешите Termux доступ к фото, видео и файлам в системном окне Android."
echo "Проверяю доступ к Download..."
storage_ok=0
for attempt in $(seq 1 30); do
    if [ -d "$HOME/storage/shared" ] && [ -d "/storage/emulated/0/Download" ] && [ -r "/storage/emulated/0/Download" ] && [ -w "/storage/emulated/0/Download" ]; then
        storage_ok=1
        break
    fi
    sleep 1
done
if [ "$storage_ok" -ne 1 ]; then
    echo "✘ Доступ к общей памяти не получен."
    echo "Разрешите доступ в настройках Android для Termux, затем повторите команду установки."
    exit 1
fi
echo "✔ Доступ к общей памяти получен."

if [ ! -w /storage/emulated/0/Download ]; then
    echo "⚠ Нет доступа к /storage/emulated/0/Download."
    echo "  Открой Termux -> Storage -> Все файлы (разреши доступ)."
fi

echo "== 1/8 Termux: пакеты =="
echo "deb https://packages-cf.termux.dev/apt/termux-main stable main" > $PREFIX/etc/apt/sources.list
export TERMUX_PKG_NO_MIRROR_SELECT=1
export DEBIAN_FRONTEND=noninteractive
apt update -y
apt install -y -o Dpkg::Options::="--force-confnew" -o Dpkg::Options::="--force-confdef" openssl python git proot-distro termux-api cmake clang make libusb pkg-config libelf autoconf automake libtool flex bison readline libarchive

echo "== 2/8 Debian + avr-gcc =="
if ! proot-distro login debian -- true 2>/dev/null; then
    proot-distro install debian
fi
proot-distro login debian -- sh -c 'DEBIAN_FRONTEND=noninteractive apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq make gcc-avr avr-libc git wget unzip zip' 2>/dev/null || \
proot-distro login debian -- sh -c 'sudo DEBIAN_FRONTEND=noninteractive apt-get update -qq && sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq make gcc-avr avr-libc git wget unzip zip'

echo "== 3/8 Termux:API =="
echo "Приложение Termux:API нужно установить вручную (один раз):"
echo "  1. Откройте F-Droid или браузер"
echo "  2. Перейдите на https://f-droid.org/packages/com.termux.api"
echo "  3. Скачайте и установите APK (нажмите «Установить»)"
echo "  4. Вернитесь в Termux и нажмите Enter"
echo ""
echo "Без Termux:API команда termux-usb не будет работать."
read -p "Нажмите Enter после установки Termux:API..."

echo "== 4/8 Репозиторий =="
if [ -d "$B/.git" ]; then
    cd "$B"
    git fetch origin
    git checkout fix/isolated-board-build-profiles
    git pull --ff-only origin fix/isolated-board-build-profiles
else
    git clone --branch fix/isolated-board-build-profiles --single-branch https://github.com/rasnikgal-pixel/esr-firmware-builder.git "$B"
fi
cd "$B"
echo "✔ Загружена ветка: $(git branch --show-current)"
echo "✔ Версия репозитория: $(cat version.txt)"

echo "== 5/8 avrdude =="
mkdir -p "$AVR" ~/.local/bin ~/termux-avrdude/avrdude/build_linux/src
[ -f "$B/bin/avrdude" ] && cp "$B/bin/avrdude" "$AVR/avrdude" && chmod +x "$AVR/avrdude" && echo "✔ avrdude"
[ -f "$B/conf/avrdude.conf" ] && cp "$B/conf/avrdude.conf" "$AVR/avrdude.conf" && echo "✔ avrdude.conf"
[ -f "$B/bin/avrdude-usb" ] && cp "$B/bin/avrdude-usb" ~/.local/bin/avrdude-usb && chmod +x ~/.local/bin/avrdude-usb && echo "✔ avrdude-usb"
[ -f "$B/bin/avrdude-termux" ] && cp "$B/bin/avrdude-termux" ~/.local/bin/avrdude-termux && chmod +x ~/.local/bin/avrdude-termux && echo "✔ avrdude-termux"

echo "== 6/8 esr_project =="
mkdir -p "$P"
BACKUP="$P/installer_backup_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP"
for file in "$P"/*.sh "$P"/*.py "$P"/version.txt "$P"/README.md "$P"/DOCUMENTATION_RU.md; do
    [ -f "$file" ] && cp -p "$file" "$BACKUP/"
done
echo "✔ Резервная копия старых файлов: $BACKUP"
cp "$B"/*.sh "$P/" 2>/dev/null || true
cp "$B"/*.py "$P/" 2>/dev/null || true
cp "$B"/config.h "$B"/functions.h "$B"/variables.h "$B"/main.c "$B"/user.c "$B"/var_english.h "$B"/README.md "$B"/DOCUMENTATION_RU.md "$P/" 2>/dev/null || true
cp "$B/version.txt" "$P/version.txt"
echo "usbasp" > "$P/programmer.txt"
chmod +x "$P"/*.sh "$B"/*.sh 2>/dev/null || true

echo "== 7/8 Автозапуск =="
touch ~/.bashrc
if ! grep -q 'esr_project/menu.sh' ~/.bashrc 2>/dev/null; then
    echo 'bash ~/esr_project/menu.sh' >> ~/.bashrc
    echo "✔ Автозапуск добавлен"
fi

echo "== 8/8 Перезапуск Termux =="
sleep 1
am start --user 0 -n com.termux/.TermuxActivity >/dev/null 2>&1 || true
exit 0
