#include <avr/io.h>
#include <util/delay.h>
#include "USART.h"

int main(void)
{
    char serialCharacter;

    /* -------- GPIO Init -------- */
    /* PD0 = RX (input)  */
    /* PD1 = TX (USART)  */
    /* PD2–PD7 = LEDs    */
    DDRD = 0b11111100;     // Only PD2–PD7 as outputs

    /* -------- USART Init -------- */
    initUSART();
    printString("Hello World!\r\n");

    /* -------- Main Loop -------- */
    while (1) {
        serialCharacter = receiveByte();     // Blocking receive
        transmitByte(serialCharacter);       // Echo back

        /*
         * Display received byte on LEDs:
         * - Upper 6 bits shown on PD2–PD7
         * - PD0/PD1 preserved
         */
        PORTD = (PORTD & 0x03) | (serialCharacter & 0xFC);
    }

    return 0;
}
