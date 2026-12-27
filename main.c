#include "func.h"
#include "pinDefine.h"
#include "power.h"
#include "r301t.h"
#include "tim.h"

void touch_irq(void) __interrupt(_EXTI3_VECTOR_)
{
    // No UART or delays in the ISR. Re-arm after the test.
    FP_TOUCH_PORT.CR2.byte &= ~FP_TOUCH_PIN;
}

static void wait_for_touch(void)
{
    for (;;) {
        DISABLE_INTERRUPTS();
        // A held finger must be released before another falling edge.
        sfr_ITC.CR1.byte = (sfr_ITC.CR1.byte & 0x3f) | 0x80;
        FP_TOUCH_PORT.CR2.byte |= FP_TOUCH_PIN;
        enter_halt();
        DISABLE_INTERRUPTS();
        FP_TOUCH_PORT.CR2.byte &= ~FP_TOUCH_PIN;
        delay_ms(20);
        if (!(FP_TOUCH_PORT.IDR.byte & FP_TOUCH_PIN)) return;
    }
}

static void test_fingerprint_cable(void)
{
    fp_result_t result;
    led_set(LED_BLUE);
    result = r301t_probe();
    led_set(LED_OFF);
    delay_ms(100);
    if (result == FP_OK) {
        led_set(LED_GREEN);
        delay_ms(1000);
        led_set(LED_OFF);
    } else {
        uint8_t flashes = (uint8_t)result;
        while (flashes--) {
            led_set(LED_RED);
            delay_ms(250);
            led_set(LED_OFF);
            delay_ms(200);
        }
    }
}

/*
 * HALT 電池端實測（TP5410 常駐升壓至 5 V，Relay、R301T 完整接線）
 * LED 熄滅、Relay 釋放、指紋主電源關閉，TOUCH 持續供電。
 * PD5、PD6 均為浮接輸入，TX、RX 保持接線。
 * 待機時 Schmitt Trigger 開啟約 150 uA，關閉約 30 uA。
 * 喚醒後恢復 Schmitt Trigger，已驗證開機與觸摸喚醒後的 UART 通訊。
 *
 * 舊版 HALT 實測基準（僅 PC5 紅燈亮 5 秒後熄滅）
 * 已拆除 AMS1117 及兩顆板載 LED，僅外接 PC5 紅燈。
 * 3.3 V 直供：調整前約 130 uA（浮動），調整後約 5 uA。
 * TP5410 常駐升壓至 5 V：含升壓板約 20 uA。
 */
void main(void)
{
    gpio_init();
    tim4_init();
    delay_ms(700);  // Keep the sensor untouched during TOUCH calibration.
    while (1) {
        test_fingerprint_cable();
        wait_for_touch();
    }
}
