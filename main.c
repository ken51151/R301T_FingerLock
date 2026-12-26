#include "func.h"
#include "power.h"
#include "tim.h"

/*
 * HALT 實測（PC5 紅燈亮 5 秒後熄滅）
 * 已拆除 AMS1117 及兩顆板載 LED，僅外接 PC5 紅燈。
 * 3.3 V 直供：調整前約 130 uA（浮動），目前約 5 uA。
 * TP5410 常駐升壓至 5 V：含升壓板約 20 uA。
 */
void main(void)
{
    gpio_init();
    gpio_halt_test_init();
    tim4_init();
    while (1) {
        test_led_on();
        delay_ms(5000);
        test_led_off();

        enter_halt();
        // Repeat the indication only after waking.
    }
}
