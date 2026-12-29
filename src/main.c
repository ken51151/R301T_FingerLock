#include "func.h"
#include "indicator.h"
#include "pinDefine.h"
#include "power.h"
#include "r301t.h"
#include "tim.h"

// SDCC builds the interrupt vector table in the translation unit containing main.
void tim4_irq(void) __interrupt(_TIM4_OVR_UIF_VECTOR_);

void touch_irq(void) __interrupt(_EXTI3_VECTOR_)
{
    // 只關閉 PD4 的 TOUCH 外部中斷，避免彈跳重複觸發。下次進入 HALT 前再開啟。
    FP_TOUCH_PORT.CR2.byte &= ~FP_TOUCH_PIN;
}

static void check_battery(void)
{
    if (battery_read_mv() < BATTERY_LOW_MV) indicator_show(IND_LOW_BATTERY);
}

static void wait_for_touch(void)
{
    for (;;) {
        check_battery();        // check if low battery and alarm
        DISABLE_INTERRUPTS();
        tim4_stop();
        // A held finger must be released before another falling edge.
        sfr_ITC.CR1.byte = (sfr_ITC.CR1.byte & 0x3f) | 0x80;
        FP_TOUCH_PORT.CR2.byte |= FP_TOUCH_PIN;

        enter_halt();               // HALT指令會自動開啟全域中斷, 無須手動呼叫 ENABLE_INTERRUPTS()
        //----------------------------------------
        //   ... halt until touch triggered ...
        //----------------------------------------
        // 喚醒的 touch_irq() 會在中斷中關閉自己 TOUCH 的中斷功能，全域中斷保持開啟供 TIM4 使用。

        tim4_init();        // delay timer (wallclock)
        delay_ms(10);
        if (FP_TOUCH_PRESS()) {     // debounce
            delay_ms(10);
            if (FP_TOUCH_PRESS()) break;
        }
    }
    indicator_show(IND_SCANNING);
}

static void identify_and_signal(void)
{
    fp_result_t result;
    // The module is powered down before the relay draws current.
    result = r301t_identify();
    if (result == FP_OK || result == FP_MASTER) {
        open_door(300);
        indicator_show(IND_UNLOCK);
        if (result == FP_MASTER) r301t_enroll();
    } else if (result == FP_IMAGE_FAILED) {
        indicator_show(IND_IMAGE_FAILED);
    } else if (result == FP_FEATURE_FAILED) {
        indicator_show(IND_FEATURE_FAILED);
    } else if (result == FP_NO_MATCH) {
        indicator_show(IND_DENIED);
    } else if (result == FP_TIMEOUT || result == FP_BAD_FRAME || result == FP_PACKET_ERROR) {
        indicator_show(IND_COMM_ERROR);
    } else {
        indicator_show(IND_SEARCH_ERROR);
    }
    indicator_show(IND_OFF);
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
    ENABLE_INTERRUPTS();
    indicator_show(IND_BOOT);
    while (1) {
        wait_for_touch();
        identify_and_signal();
    }
}
