# ESR Firmware Builder v3.3

Проект для сборки и прошивки прошивки ComponentTester (ESR) на Android через Termux.

## 🚀 Быстрый старт

1. **Подключите USBasp** через OTG-кабель к телефону.
2. Установите **Termux** (F-Droid) и **Termux:API** (F-Droid).
3. **Запустите Termux:API** один раз (откройте приложение).
4. В Termux выполните одну команду:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/rasnikgal-pixel/esr-firmware-builder/main/install.sh)
```

5. Дождитесь установки. Когда появится инструкция по Termux:API — нажмите Enter.
6. Termux перезапустится — откроется меню `ESR Firmware Builder v3.3`.
7. При запросе разрешения на USBasp — нажмите **«Разрешить»**.

## 📌 Что нового в v3.3

- **Полная рабочая версия 3.3**: `esr_project` содержит все 45+ скриптов.
- **Установка одной командой**: `install.sh` ставит пакеты Termux, Debian + `avr-gcc`, `avrdude` (бинарник), `avrdude.conf`, обёртки и все скрипты.
- **Работа с USBasp через Termux**: `avrdude` 8.3 с патчем `usbasp.c` (`TERMUX_USB_FD` + `libusb_wrap_sys_device()`).
- **Автодетект USBasp**: при запуске проверяется наличие USBasp и при необходимости вызывается `termux-usb -r`.
- **Статус USBasp в шапке меню**: `USBasp: готов` или `USBasp: не найден`.
- **Упрощённый выбор программатора**: всегда `usbasp`.
- **Пункт 4 (`program.sh`)** работает как пункт 19: список файлов, прошивка через `termux-usb -e`.

## ⚠️ Важно перед запуском

### 1. USBasp подключается ДО запуска Termux
- Подключите USBasp через OTG.
- **Затем** откройте Termux.
- При запуске `menu.sh` появится окно Android «Разрешить доступ к USBasp» — нажмите **«Разрешить»**.
- Если USBasp подключён после запуска Termux — разрешение может не примениться. В этом случае:
  ```bash
  termux-usb -l
  termux-usb -r /dev/bus/usb/001/002
  ```
  и нажмите «Разрешить».

### 2. Termux:API должен быть установлен и запущен
- Приложение **Termux:API** (с F-Droid: https://f-droid.org/packages/com.termux.api) должно быть установлено.
- **Termux:API должен быть запущен** (открыт хотя бы раз) — иначе `termux-usb` не работает.
- Пакет `termux-api` в Termux — это только CLI-обёртка, ей нужно приложение-мост.
- Без Termux:API команда `termux-usb` зависает или выдаёт ошибку.

### 3. Доступ к хранилищу
- Выполните `termux-setup-storage` один раз.
- Иначе прошивка не сможет записать `.hex`/`.eep` в Download.

### 4. Разрешение USBasp сбрасывается
- При каждом перезапуске Termux или переподключении USBasp разрешение сбрасывается.
- При запуске скриптов появится окно Android — нажмите «Разрешить».
- Если окно не появилось — выполните вручную:
  ```bash
  termux-usb -r /dev/bus/usb/001/002
  ```

### 5. Прошивка
- Перед реальной прошивкой убедитесь, что в Download есть **бэкап текущей прошивки**.
- Прошивайте только проверенные `.hex`/`.eep`.
- Не трогайте fuse-биты без необходимости.

## 🛠️ Использование

После установки открывается меню:

```
=========================================
   ESR Firmware Builder  v3.3
   Прошивка: v1.58  (ComponentTester-1.58)
   Программатор: usbasp
   USBasp: готов (/dev/bus/usb/001/002)
=========================================
1) Собрать прошивку (из Download) -> Download
4) Прошить тестер (avrdude, USBasp)
19) Программатор и железо (Flash/EEPROM/fuse)
0) Выйти из приложения
```

### Основные пункты
- **1** — собрать прошивку (исходники из Download), готовые `.hex`/`.eep` лягут в Download.
- **4** — прошить тестер: выбор `.hex`/`.eep` из Download, прошивка через USBasp.
- **19** — программатор и железо: автоопределить, проверить чип, прошить Flash/EEPROM, прочитать Flash, fuse-биты, лог операций.

## 📦 Что в репозитории

- `install.sh` — установщик одной командой
- `menu.sh`, `program.sh`, `hardware_programmer.sh` — пропатченные скрипты
- `bin/avrdude` — готовый бинарник (aarch64, ~20 МБ)
- `bin/avrdude-usb`, `bin/avrdude-termux` — обёртки
- `conf/avrdude.conf` — очищенный конфиг
- `sources/ComponentTester-1.58/` — исходники прошивки

## 🔧 Известные ограничения

- **Разрешение USBasp** сбрасывается при перезапуске Termux / переподключении USBasp.
- **Termux:API** нельзя установить автоматически — нужно один раз установить вручную с F-Droid.
- **Скорость прошивки** через `termux-usb` — ~60 с на запись 32 КБ + ~30 с на верификацию.
- **Только aarch64** — бинарник `avrdude` собран под ARM64.

## 🔗 Ссылки

- Termux: https://f-droid.org/packages/com.termux/
- Termux:API: https://f-droid.org/packages/com.termux.api
- Репозиторий: https://github.com/rasnikgal-pixel/esr-firmware-builder
