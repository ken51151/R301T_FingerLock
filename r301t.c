#include "pinDefine.h"
#include "r301t.h"
#include "tim.h"
#include "uart.h"

#define SEARCH_COUNT 0x06a0u  // old_project/main.c FINGER_LIMIT
#define COMMAND_PREFIX 0xef, 0x01, 0xff, 0xff, 0xff, 0xff, 0x01, 0x00
#define SHORT_ACK 12u
#define SEARCH_ACK 16u

// R301T commands 01, 02 and 04. CharBuffer1, start page 0.
static const uint8_t get_image[] = { COMMAND_PREFIX, 3, 1, 0, 5 };
static const uint8_t gen_char[] = { COMMAND_PREFIX, 4, 2, 1, 0, 8 };
static const uint8_t search[] = {
    COMMAND_PREFIX, 8, 4, 1, 0, 0, SEARCH_COUNT >> 8, SEARCH_COUNT & 0xff, 0, 0xb4
};

static fp_result_t check_ack(const uint8_t *buf, uint8_t len, uint8_t expected)
{
    uint8_t i;
    uint16_t sum = 0;
    if (len != SHORT_ACK && len != SEARCH_ACK) return FP_BAD_FRAME;
    for (i = 0; i < 6; ++i)
        if (buf[i] != get_image[i]) return FP_BAD_FRAME;
    if (buf[6] != 0x07 || buf[7] != 0 || buf[8] != len - 9)
        return FP_BAD_FRAME;
    for (i = 6; i < len - 2; ++i) sum += buf[i];
    if (buf[i] != (sum >> 8) || buf[i + 1] != (uint8_t)sum)
        return FP_BAD_FRAME;
    if (expected == SEARCH_ACK && buf[9] == 0x09) return FP_NO_MATCH;
    if (buf[9] != 0) return FP_REJECTED;
    if (len != expected) return FP_BAD_FRAME;
    if (len == SEARCH_ACK) {
        uint16_t page = ((uint16_t)buf[10] << 8) | buf[11];
        if (page >= SEARCH_COUNT) return FP_BAD_FRAME;
    }
    return FP_OK;
}

static fp_result_t exchange(const uint8_t *command, uint8_t size, uint8_t expected)
{
    uint8_t buf[SEARCH_ACK];
    uart_result_t result;
    uint16_t timeout = (expected == SEARCH_ACK) ? 2000 : 1000;

    if (uart_write(command, size) != UART_OK) return FP_TIMEOUT;
    // A short error ACK may replace a longer reply.
    result = uart_read(buf, SHORT_ACK, timeout, 20);
    if (result == UART_OK && buf[8] == 3) return check_ack(buf, SHORT_ACK, expected);
    if (result == UART_OK && expected > SHORT_ACK)
        result = uart_read(buf + SHORT_ACK, expected - SHORT_ACK, 20, 20);
    if (result == UART_TIMEOUT) return FP_TIMEOUT;
    if (result != UART_OK) return FP_BAD_FRAME;
    return check_ack(buf, expected, expected);
}

static fp_result_t identify(void)
{
    fp_result_t result;
    if (FP_TOUCH_PORT.IDR.byte & FP_TOUCH_PIN) return FP_REJECTED;
    result = exchange(get_image, sizeof(get_image), SHORT_ACK);
    if (result != FP_OK) return result;
    result = exchange(gen_char, sizeof(gen_char), SHORT_ACK);
    if (result != FP_OK) return result;
    return exchange(search, sizeof(search), SEARCH_ACK);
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
