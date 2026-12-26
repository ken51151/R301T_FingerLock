#include "func.h"
#include "power.h"
#include "tim.h"

/*
 * 舊版 HALT 實測基準（僅 PC5 紅燈亮 5 秒後熄滅）
 * 已拆除 AMS1117 及兩顆板載 LED，僅外接 PC5 紅燈。
 * 3.3 V 直供：調整前約 130 uA（浮動），調整後約 5 uA。
 * TP5410 常駐升壓至 5 V：含升壓板約 20 uA。
 */
void main(void)
{
    gpio_init();
    gpio_halt_test_init();
    tim4_init();

    led_set(LED_RED);
    delay_ms(1500);
    led_set(LED_GREEN);
    delay_ms(1500);
    led_set(LED_BLUE);
    delay_ms(1500);
    led_set(LED_OFF);

    // open_door(300);  // 僅供繼電器測試，啟用前先斷開開門迴路。

    while (1) {
        enter_halt();
    }
}
