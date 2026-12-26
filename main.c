#include "func.h"
#include "power.h"
#include "tim.h"

void main(void)
{
    gpio_init();
    tim4_init();
    while (1) {
        test_led_on();
        delay_ms(5000);
        test_led_off();

        enter_halt();
        // Repeat the indication only after waking.
    }
}
