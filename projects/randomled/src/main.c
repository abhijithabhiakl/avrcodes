
// ------- Preamble -------- //
#include <avr/io.h>
#include <util/delay.h>
#include <avr/power.h>
#define DELAYTIME 1 /* milliseconds */
#define LED_PORT PORTD
#define LED_DDR DDRD
// ---------- Main ---------- //

int main(void) {
    clock_prescale_set(clock_div_1);
    uint8_t i;
    uint8_t whichLED;
    uint16_t randomNumber = 0x1234;
    // -------- Inits --------- //
    LED_DDR = 0xff; 
    
        // ------ Event loop ------ //
        while (1) {
                for (i = 0; i < 255; i++) {
                    /* "random" number generator */
                    randomNumber = 2053 * randomNumber + 13849;
                    /* low three bits from high byte */
                    whichLED = (randomNumber >> 8) & 0b0000111;
                    LED_PORT ^= (1 << whichLED); /* toggle our LED */
                    _delay_ms(DELAYTIME);
                }
        } /* End event loop */
}