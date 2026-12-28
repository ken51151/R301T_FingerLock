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
    if (battery_read_mv() >= BATTERY_LOW_MV) return;
    led_set(LED_OFF);
    delay_ms(300);      // 固定延遲讓其他音效有個分隔
    uint8_t i;
    uint16_t hz;
    for (i = 0; i < 5; ++i) {
        led_set(LED_RED);
        for (hz = 3400; hz >= 1600; hz -= 60) buzzer_tone(hz, 10);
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
        led_set(LED_GREEN);
        FP_TOUCH_PORT.CR2.byte &= ~FP_TOUCH_PIN;
        delay_ms(20);
        if (!(FP_TOUCH_PORT.IDR.byte & FP_TOUCH_PIN)) return;
        led_set(LED_OFF);
    }
}

static void buzzerError(uint8_t times)
{
    uint16_t hz = 2200;
    while (times) {
        led_set(LED_RED);
        buzzer_tone(hz, 120);
        hz -= 150;
        led_set(LED_OFF);
        if (--times) delay_ms(120);
    }
}

static void buzzerCommError(void)
{
    uint8_t i;
    led_set(LED_RED);
    for (i = 0; i < 4; ++i) {
        buzzer_tone(2800, 150);
        buzzer_tone(1800, 150);
    }
    led_set(LED_OFF);
}

static void identify_and_signal(void)
{
    fp_result_t result;
    // The module is powered down before the relay draws current.
    result = r301t_identify();
    if (result == FP_OK || result == FP_MASTER) {
        open_door(300);
        // Green stays on after the last scan step. Relay is already off.
        delay_ms(150);
        buzzer_tone(2400, 100);
        buzzer_tone(3200, 230);
        delay_ms(220);
        if (result == FP_MASTER) r301t_enroll();
    } else if (result == FP_IMAGE_FAILED) {
        buzzerError(1);
    } else if (result == FP_FEATURE_FAILED) {
        buzzerError(2);
    } else if (result == FP_NO_MATCH) {
        buzzerError(3);
    } else if (result == FP_TIMEOUT || result == FP_BAD_FRAME || result == FP_PACKET_ERROR) {
        buzzerCommError();
    } else {
        led_set(LED_RED);
        delay_ms(1000);
        led_set(LED_OFF);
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
    buzzer_tone(2000, 120);
    buzzer_tone(2400, 150);
    buzzer_tone(2800, 300);
    led_set(LED_OFF);
    delay_ms(130); // Complete the 700 ms TOUCH calibration window.
    while (1) {
        wait_for_touch();
        identify_and_signal();
    }
}
