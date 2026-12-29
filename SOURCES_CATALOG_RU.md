# Каталог исходников Markus (m-firmware)

Официальные исходные архивы Markus Reschke публикуются в каталоге
[kubi48/TransistorTester-source/Markus](https://github.com/kubi48/TransistorTester-source/tree/master/Markus).
Дополнительный архивный каталог проекта: [Transistortester-Warehouse](https://github.com/madires/Transistortester-Warehouse/tree/master/Firmware/m-firmware).

## Версии, отсутствующие среди текущих исходников проекта

| Версия | Официальный архив | Примечание |
|---|---|---|
| 1.55m | [ComponentTester-1.55m.tgz](https://github.com/kubi48/TransistorTester-source/blob/master/Markus/ComponentTester-1.55m.tgz) | Исходный архив upstream |
| 1.56m | [ComponentTester-1.56m.tgz](https://github.com/kubi48/TransistorTester-source/blob/master/Markus/ComponentTester-1.56m.tgz) | Исходный архив upstream |
| 1.57m | [ComponentTester-1.57m.tgz](https://github.com/kubi48/TransistorTester-source/blob/master/Markus/ComponentTester-1.57m.tgz) | Уже представлен в репозитории в виде архива |

## Важные правила

- Это исходные версии, а не готовые HEX/EEP для конкретной платы.
- Не переключайте активный проект автоматически при скачивании или распаковке.
- Перед сборкой каждой версии нужно отдельно проверить Makefile, MCU, частоту, дисплей, кнопки/энкодер и EEPROM-настройки.
- Не переносите конфигурацию Strip Grid 34 из проекта 1.58 на старые версии без отдельной проверки исходников и аппаратной схемы.
- Сохраняйте исходный архив и лицензионные файлы из него. Условия распространения указаны в документации/лицензии соответствующего архива (EUPL-1.2 для m-firmware).

Каталог добавлен как указатель на upstream. Бинарные архивы 1.55m и 1.56m в этот репозиторий пока не копировались.
