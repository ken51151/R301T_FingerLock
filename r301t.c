#include "pinDefine.h"
#include "r301t.h"
#include "tim.h"

#define UART (*(volatile UART1_t *)&sfr_UART1)
#define UART1_CLOCK 0x08u
#define UART_TXE    0x80u
#define UART_TC     0x40u
#define UART_RXNE   0x20u
#define UART_ERRORS 0x0fu
#define UART_TX_RX  0x0cu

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
    uint8_t buf[SEARCH_ACK], i, status;
    uint16_t budget, remaining_ms;

    for (i = 0; i < size; ++i) {
        budget = 2000;
        while (!(UART.SR.byte & UART_TXE))
            if (!--budget) return FP_TIMEOUT;
        UART.DR.byte = command[i];
    }
    budget = 2000;
    while (!(UART.SR.byte & UART_TC))
        if (!--budget) return FP_TIMEOUT;

    // Poll at full speed between 1 ms ticks. Never sleep across UART bytes.
    remaining_ms = (expected == SEARCH_ACK) ? 2000 : 1000;
    for (i = 0; i < expected; ++i) {
        do {
            status = UART.SR.byte;
            if (status & UART_ERRORS) return FP_BAD_FRAME;
            if (sfr_TIM4.SR.byte & TIM4_SR_UIF) {
                sfr_TIM4.SR.byte = 0;
                if (!--remaining_ms) return FP_TIMEOUT;
            }
        } while (!(status & UART_RXNE));
        buf[i] = UART.DR.byte;
        remaining_ms = 20;
        if (i == 11 && buf[8] == 3) return check_ack(buf, SHORT_ACK, expected);
    }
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

fp_result_t r301t_identify(void)
{
    fp_result_t result;
    FP_POWER_PORT.ODR.byte &= ~FP_POWER_PIN;
    delay_ms(500);

    sfr_CLK.PCKENR1.byte |= UART1_CLOCK;
    UART.CR2.byte = 0;
    UART.CR1.byte = 0;
    UART.CR3.byte = 0;
    // HSI / 8 = 2 MHz, nearest divider 35 (0x023), 8N1.
    UART.BRR2.byte = 0x03;
    UART.BRR1.byte = 0x02;
    FP_UART_TX_PORT.ODR.byte |= FP_UART_TX_PIN;
    FP_UART_TX_PORT.DDR.byte |= FP_UART_TX_PIN;
    FP_UART_TX_PORT.CR1.byte |= FP_UART_TX_PIN;
    (void)UART.SR.byte;
    (void)UART.DR.byte;
    UART.CR2.byte = UART_TX_RX;
    tim4_start_ms();
    result = identify();
    tim4_stop();

    UART.CR2.byte = 0;
    FP_UART_TX_PORT.CR1.byte &= ~FP_UART_TX_PIN;
    FP_UART_TX_PORT.DDR.byte &= ~FP_UART_TX_PIN;
    // RX stays floating throughout. No GPIO drives the unpowered module.
    sfr_CLK.PCKENR1.byte &= ~UART1_CLOCK;
    FP_POWER_PORT.ODR.byte |= FP_POWER_PIN;
    return result;
}
