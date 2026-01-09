#include <avr/io.h>
#include <util/delay.h>
#include "USART.h"
void printByteBinary(uint8_t byte)
{
    for (int8_t i = 7; i >= 0; i--) {
        if (byte & (1 << i)) {
            transmitByte('1');
        } else {
            transmitByte('0');
        }
    }
}
int main(void)
{
    char serialCharacter;

    /* -------- GPIO Init -------- */
    /* PD0 = RX (input)  */
    /* PD1 = TX (USART)  */
    /* PD2–PD7 = LEDs    */
    DDRD = 0b11111100;     // Only PD2–PD7 as outputs
    DDRB = 0b00000011;     // Only PB0–PB1 as outputs

    /* -------- USART Init -------- */
    initUSART();
    printString("Hello World!\r\n");

    /* -------- Main Loop -------- */
    while (1) {
serialCharacter = receiveByte();     // Blocking receive

printString("chara : ");
transmitByte(serialCharacter);

printString("  binary: ");
printByteBinary(serialCharacter);

printString("\r\n");



        /*
         * Display received byte on LEDs:
         * - Upper 6 bits shown on PD2–PD7
         * - PD0/PD1 preserved
         */
        PORTD = (PORTD & 0x03) | (serialCharacter & 0xFC);
        PORTB = (PORTB & 0xFC) | (serialCharacter & 0x03);

    }

    return 0;
}

