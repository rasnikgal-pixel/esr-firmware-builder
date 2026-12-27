#include <avr/io.h>
#include <avr/boot.h>
#include <util/delay.h>

#define BAUD 9600
#include <util/setbaud.h>

static void uart_init(void){UBRR0H=UBRR_VALUE>>8;UBRR0L=UBRR_VALUE;UCSR0B=(1<<TXEN0)|(1<<RXEN0);UCSR0C=(3<<UCSZ00);}
static void uart_putc(char c){while(!(UCSR0A&(1<<UDRE0)));UDR0=c;}
static void uart_puts(const char*s){while(*s)uart_putc(*s++);}
static void uart_hex(uint8_t v){const char*h="0123456789ABCDEF";uart_putc(h[v>>4]);uart_putc(h[v&15]);}

static uint8_t rd(uint16_t i){uint8_t v=boot_signature_byte_get(i);int m=1;for(int k=0;k<5;k++){uint8_t r=boot_signature_byte_get(i);if(r==v){if(++m>=3)return v;}else{v=r;m=1;}_delay_ms(3);}return 0xFF;}

int main(void){
  uart_init();
  uart_puts("\r\n=== ChipID Plus (ESR T4) ===\r\n");
  uint8_t s[3]={rd(0),rd(2),rd(4)};
  uart_puts("SIG: ");uart_hex(s[0]);uart_putc(' ');uart_hex(s[1]);uart_putc(' ');uart_hex(s[2]);uart_puts("\r\n");
  const char*model="unknown";
  if(s[0]==0x1E&&s[1]==0x95&&s[2]==0x0F)model="ATmega328P";
  else if(s[0]==0x1E&&s[1]==0x95&&s[2]==0x14)model="ATmega328";
  else if(s[0]==0x1E&&s[1]==0x94&&s[2]==0x06)model="ATmega168";
  else if(s[0]==0x1E&&s[1]==0x96&&s[2]==0x0A)model="ATmega644";
  else if(s[0]==0x1E&&s[1]==0x97&&s[2]==0x02)model="ATmega1284";
  uart_puts("Model: ");uart_puts(model);uart_puts("\r\n");

  uint8_t sn[4];for(int i=0;i<4;i++)sn[i]=rd(0x0E + i);
  uart_puts("SN: ");for(int i=0;i<4;i++){uart_hex(sn[i]);uart_putc(' ');}uart_puts("\r\n");
  uart_puts("Lot ID: 0x");uart_hex(sn[0]);uart_hex(sn[1]);
  uart_puts("  Wafer ID: 0x");uart_hex(sn[2]);uart_hex(sn[3]);uart_puts("\r\n");

  uint8_t osc=rd(0x01);
  uart_puts("OSCCAL: 0x");uart_hex(osc);uart_puts("\r\n");

  uint8_t uniq = (sn[0]!=0xFF&&sn[0]!=0x00&&sn[1]!=0xFF&&sn[2]!=0xFF&&sn[3]!=0xFF);
  uint8_t calOK = (osc!=0xFF&&osc!=0x00);
  uart_puts("RESULT: ");
  if(s[0]==0x1E&&s[1]==0x95&&s[2]==0x0F&&uniq&&calOK)uart_puts("ORIGINAL\r\n");
  else if(s[0]==0x1E&&s[1]==0x95&&s[2]==0x0F&&!uniq)uart_puts("POSSIBLE CLONE / LGT\r\n");
  else if(s[0]!=0x1E)uart_puts("NOT AVR\r\n");
  else uart_puts("SUSPICIOUS\r\n");
  uart_puts("--- END ---\r\n");
  for(;;){}
}
