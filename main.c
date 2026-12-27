#include "func.h"
#include "pinDefine.h"
#include "power.h"
#include "r301t.h"
#include "tim.h"

void touch_irq(void) __interrupt(_EXTI3_VECTOR_)
{
    // No UART or delays in the ISR. Re-arm after recognition.
    FP_TOUCH_PORT.CR2.byte &= ~FP_TOUCH_PIN;
}

static void check_battery(void)
{
    uint8_t i;
    if (battery_read_mv() >= BATTERY_LOW_MV) return;

    for (i = 0; i < 7; ++i) {
        led_set(LED_RED);
        buzzer_beep(150);
        led_set(LED_BLUE);
        delay_ms(150);
    }
    led_set(LED_OFF);
}

static void wait_for_touch(void)
{
    for (;;) {
        DISABLE_INTERRUPTS();
        check_battery();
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

static void identify_and_signal(void)
{
    fp_result_t result;
    uint8_t i;
    led_set(LED_BLUE);
    // The module is powered down before the relay draws current.
    result = r301t_identify();
    if (result == FP_OK || result == FP_MASTER) {
        led_set(LED_GREEN);
        open_door(300);
        delay_ms(700);
        if (result == FP_MASTER) r301t_enroll();
    } else if (result == FP_NO_MATCH) {
        for (i = 0; i < 3; ++i) {
            if (i) delay_ms(120);
            led_set(LED_RED);
            buzzer_beep(120);
            led_set(LED_OFF);
        }
        return;
    } else {
        led_set(LED_RED);
        delay_ms(1000);
    }
    led_set(LED_OFF);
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
    led_set(LED_GREEN);
    buzzer_beep(400);
    led_set(LED_OFF);
    delay_ms(300);  // Complete the 700 ms TOUCH calibration window.
    while (1) {
        wait_for_touch();
        identify_and_signal();
    }
}
