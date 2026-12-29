#include "indicator.h"
#include "func.h"
#include "tim.h"

static void blink_progress(led_color_t color)
{
    led_set(LED_OFF);
    delay_ms(20);
    led_set(color);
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

static void low_battery(void)
{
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

void indicator_enroll_error(uint8_t times)
{
    led_set(LED_RED);
    while (times--) {
        buzzer_beep(200);
        delay_ms(30);
    }
    led_set(LED_OFF);
}

void indicator_enroll_accepted(uint8_t accepted)
{
    // IND_ENROLL_STEP has already restored the blue LED.
    buzzer_tone(2000u + 100u * (accepted - 1u), 70);
    led_set(LED_OFF);
    delay_ms(30);
}

void indicator_show(indicator_t event)
{
    switch (event) {
    case IND_BOOT:
        led_set(LED_GREEN);
        buzzer_tone(2000, 120);
        buzzer_tone(2400, 150);
        buzzer_tone(3200, 300);
        led_set(LED_OFF);
        delay_ms(130); // Complete the 700 ms TOUCH calibration window.
        break;
    case IND_SCANNING:
        led_set(LED_GREEN);
        break;
    case IND_SCAN_STEP:
        blink_progress(LED_GREEN);
        break;
    case IND_UNLOCK:
        // Green stays on after the last scan step. Relay is already off.
        delay_ms(150);
        buzzer_tone(2400, 100);
        buzzer_tone(3200, 230);
        delay_ms(220);
        break;
    case IND_IMAGE_FAILED:   buzzerError(1); break;
    case IND_FEATURE_FAILED: buzzerError(2); break;
    case IND_DENIED:         buzzerError(3); break;
    case IND_COMM_ERROR:     buzzerCommError(); break;
    case IND_SEARCH_ERROR:
        led_set(LED_RED);
        delay_ms(1000);
        led_set(LED_OFF);
        break;
    case IND_LOW_BATTERY:
        low_battery();
        break;
    case IND_ENROLL_READY:
        led_set(LED_BLUE);
        buzzer_tone(2200, 100);
        buzzer_tone(2800, 100);
        buzzer_tone(2200, 100);
        break;
    case IND_ENROLL_WAIT:
        led_set(LED_BLUE);
        break;
    case IND_ENROLL_STEP:
        blink_progress(LED_BLUE);
        break;
    case IND_ENROLL_SUCCESS:
        led_set(LED_BLUE);
        buzzer_tone(2000, 80);
        buzzer_tone(2400, 120);
        buzzer_tone(2800, 160);
        buzzer_tone(3400, 360);
        break;
    case IND_OFF:
    default:
        led_set(LED_OFF);
        break;
    }
}
