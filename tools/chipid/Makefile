MCU=atmega328p
F_CPU=16000000UL
CFLAGS=-mmcu=$(MCU) -DF_CPU=$(F_CPU) -Os -Wall
all: chipid.hex
chipid.elf: chipid.c
	avr-gcc $(CFLAGS) -o $@ $<
chipid.hex: chipid.elf
	avr-objcopy -O ihex $< $@
clean:
	rm -f chipid.elf chipid.hex
