#include <avr/io.h>
#include <util/delay.h>

int main(void) {
    // Set PD5 (pin 13 LED) as output
    DDRD = 0b11111111; // Set all PORTD pins as output

    while (1) {
        PORTD |= (1 << DDD5);   // toggle LED
        _delay_ms(500);
        PORTD &= ~(1 << DDD5);  // toggle LED
        _delay_ms(500);
    }
}
