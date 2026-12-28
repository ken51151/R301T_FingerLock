#include "pinDefine.h"
#include "r301t.h"
#include "tim.h"
#include "func.h"
#include "uart.h"

#define SEARCH_COUNT 0x06a0u  // old_project/main.c FINGER_LIMIT
#define COMMAND_PREFIX 0xef, 0x01, 0xff, 0xff, 0xff, 0xff, 0x01, 0x00
#define SHORT_ACK 12u
#define WORD_ACK 14u
#define SEARCH_ACK 16u
#define INDEX_ACK 44u
#define ENROLL_SAMPLES 15u
#define ADD_FINGER_TIMEOUT 5000u

// Only one UART transaction can be active. Payload is valid until the next one.
static uint8_t buf[INDEX_ACK];

// R301T command packets, including big-endian checksum.
static const uint8_t get_image[] = { COMMAND_PREFIX, 3, 1, 0, 5 };
static const uint8_t gen_char[] = { COMMAND_PREFIX, 4, 2, 1, 0, 8 };
static const uint8_t gen_second[] = { COMMAND_PREFIX, 4, 2, 2, 0, 9 };
static const uint8_t match[] = { COMMAND_PREFIX, 3, 3, 0, 7 };
static const uint8_t merge[] = { COMMAND_PREFIX, 3, 5, 0, 9 };
static const uint8_t get_count[] = { COMMAND_PREFIX, 3, 0x1d, 0, 0x21 };
static const uint8_t search[] = {
    COMMAND_PREFIX, 8, 4, 1, 0, 0, SEARCH_COUNT >> 8, SEARCH_COUNT & 0xff, 0, 0xb4
};

static uint16_t reply_word(void)
{
    return ((uint16_t)buf[10] << 8) | buf[11];
}

static fp_result_t check_ack(uint8_t len, uint8_t expected)
{
    uint8_t i;
    uint16_t sum = 0;
    for (i = 0; i < 6; ++i)
        if (buf[i] != get_image[i]) return FP_BAD_FRAME;
    if (buf[6] != 0x07 || buf[7] != 0 || buf[8] != len - 9)
        return FP_BAD_FRAME;
    for (i = 6; i < len - 2; ++i) sum += buf[i];
    if (buf[i] != (sum >> 8) || buf[i + 1] != (uint8_t)sum)
        return FP_BAD_FRAME;
    if (expected == SEARCH_ACK && buf[9] == 0x09) return FP_NO_MATCH;
    if (buf[9] == 1) return FP_PACKET_ERROR;
    if (buf[9] != 0) return FP_REJECTED;
    if (len != expected) return FP_BAD_FRAME;
    if (len == SEARCH_ACK) {
        uint16_t page = reply_word();
        if (page >= SEARCH_COUNT) return FP_BAD_FRAME;
        if (page == 0) return FP_MASTER;
    }
    return FP_OK;
}

static fp_result_t exchange(const uint8_t *command, uint8_t size, uint8_t expected)
{
    uart_result_t result;
    uint16_t timeout = (expected == SEARCH_ACK) ? 2000 : 1000;

    if (uart_write(command, size) != UART_OK) return FP_TIMEOUT;
    // A short error ACK may replace a longer reply.
    result = uart_read(buf, SHORT_ACK, timeout, 20);
    if (result == UART_OK && buf[8] == 3) return check_ack(SHORT_ACK, expected);
    if (result == UART_OK && expected > SHORT_ACK)
        result = uart_read(buf + SHORT_ACK, expected - SHORT_ACK, 20, 20);
    if (result == UART_TIMEOUT) return FP_TIMEOUT;
    if (result != UART_OK) return FP_BAD_FRAME;
    return check_ack(expected, expected);
}

static void blink_progress(led_color_t color)
{
    led_set(LED_OFF);
    delay_ms(20);
    led_set(color);
}

static fp_result_t identify(void)
{
    fp_result_t result;
    if (FP_TOUCH_PORT.IDR.byte & FP_TOUCH_PIN) return FP_IMAGE_FAILED;
    result = exchange(get_image, sizeof(get_image), SHORT_ACK);
    if (result == FP_REJECTED) return FP_IMAGE_FAILED;
    if (result != FP_OK) return result;
    blink_progress(LED_GREEN);
    result = exchange(gen_char, sizeof(gen_char), SHORT_ACK);
    if (result == FP_REJECTED) return FP_FEATURE_FAILED;
    if (result != FP_OK) return result;
    blink_progress(LED_GREEN);
    result = exchange(search, sizeof(search), SEARCH_ACK);
    if (result == FP_OK || result == FP_MASTER) blink_progress(LED_GREEN);
    return result;
}

static void sensor_on(void)
{
    FP_POWER_PORT.ODR.byte &= ~FP_POWER_PIN;
    delay_ms(500);

    uart_init();
}

static void sensor_off(void)
{
    uart_deinit();
    FP_POWER_PORT.ODR.byte |= FP_POWER_PIN;
}

fp_result_t r301t_identify(void)
{
    fp_result_t result;
    sensor_on();
    result = identify();
    sensor_off();
    return result;
}

static fp_result_t enroll_cmd(const uint8_t *cmd, uint8_t expected, uint8_t tries)
{
    fp_result_t result;
    do {
        if (cmd == get_image && (FP_TOUCH_PORT.IDR.byte & FP_TOUCH_PIN)) {
            result = FP_REJECTED;
            break;
        }
        result = exchange(cmd, cmd[8] + 9, expected);
        if (result != FP_TIMEOUT && result != FP_PACKET_ERROR) break;
    } while (--tries);
    return result;
}

static uint8_t slot_used(uint8_t bit)
{
    return buf[10 + (bit >> 3)] & (1u << (bit & 7));
}

static uint16_t free_slot(void)
{
    uint8_t index[] = { COMMAND_PREFIX, 4, 0x1f, 0, 0, 0x24 };
    uint16_t count, slot, hole = 0;
    if (enroll_cmd(get_count, WORD_ACK, 3) != FP_OK) return 0;
    count = reply_word();
    if (!count || count >= SEARCH_COUNT) return 0;

    // Prefer the old count-based ID. If occupied, use a verified hole.
    // The manual only specifies index pages 0..3. Never write an unchecked ID.
    for (index[10] = 0; index[10] < 4; ++index[10]) {
        index[12] = 0x24 + index[10];
        if (enroll_cmd(index, INDEX_ACK, 2) != FP_OK) return 0;
        if (!index[10] && !slot_used(0)) return 0;
        if (index[10] == (count >> 8) && !slot_used((uint8_t)count)) return count;
        for (slot = 0; !hole && slot < 256; ++slot) {
            if (!slot_used((uint8_t)slot))
                hole = ((uint16_t)index[10] << 8) | slot;
        }
        if (index[10] == (count >> 8)) break;
    }
    return hole;
}

static fp_result_t store_template(uint16_t slot)
{
    uint8_t cmd[] = { COMMAND_PREFIX, 6, 6, 1, 0, 0, 0, 0 };
    uint16_t sum;
    cmd[11] = slot >> 8;
    cmd[12] = (uint8_t)slot;
    sum = 14u + cmd[11] + cmd[12];
    cmd[13] = sum >> 8;
    cmd[14] = (uint8_t)sum;
    return enroll_cmd(cmd, SHORT_ACK, 2);
}

// Require a stable release followed by a new touch, even after a failed scan.
static uint8_t next_touch(void)
{
    uint16_t remaining = ADD_FINGER_TIMEOUT;
    uint8_t released = 0, stable = 0, pressed;
    while (remaining--) {
        delay_ms(1);
        pressed = !(FP_TOUCH_PORT.IDR.byte & FP_TOUCH_PIN);
        if (pressed != released) {
            stable = 0;
        } else if (++stable == 20) {
            if (released) return 1;
            released = 1;
            stable = 0;
        }
    }
    return 0;
}

static void enroll_error(uint8_t times)
{
    led_set(LED_RED);
    while (times--) {
        buzzer_beep(200);
        delay_ms(30);
    }
    led_set(LED_OFF);
}

static uint8_t capture_sample(uint8_t first)
{
    delay_ms(120); // Together with the 20 ms debounce, allow 140 ms to settle.
    if (enroll_cmd(get_image, SHORT_ACK, 3) != FP_OK) return 1;
    blink_progress(LED_BLUE);
    if (enroll_cmd(first ? gen_char : gen_second, SHORT_ACK, 2) != FP_OK) return 2;
    blink_progress(LED_BLUE);
    if (!first) {
        if (enroll_cmd(match, WORD_ACK, 2) != FP_OK) return 3;
        blink_progress(LED_BLUE);
        if (enroll_cmd(merge, SHORT_ACK, 2) != FP_OK) return 4;
    }
    return 0;
}

void r301t_enroll(void)
{
    uint16_t slot;
    uint8_t accepted = 0, error;
    led_set(LED_OFF);
    sensor_on();
    slot = free_slot();
    if (!slot) {
        enroll_error(4);
        goto done;
    }
    led_set(LED_BLUE);
    buzzer_tone(2200, 100);
    buzzer_tone(2800, 100);
    buzzer_tone(2200, 100);
    while (accepted < ENROLL_SAMPLES) {
        led_set(LED_BLUE);
        if (!next_touch()) goto done;
        error = capture_sample(accepted == 0);
        if (error) {
            enroll_error(error);
            if (!accepted && error == 1) goto done;
            continue;
        }
        ++accepted;
        buzzer_tone(2000u + 100u * (accepted - 1u), 70);
        led_set(LED_OFF);
        delay_ms(30);
    }
    if (store_template(slot) == FP_OK) {
        led_set(LED_BLUE);
        buzzer_tone(2000, 80);
        buzzer_tone(2400, 120);
        buzzer_tone(2800, 160);
        buzzer_tone(3400, 360);
    } else {
        enroll_error(5);
    }
done:
    sensor_off();
    led_set(LED_OFF);
}
