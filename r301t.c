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

// GR_ValidTempleteNum (R301T manual, section 24). No template data is read.
static const uint8_t request[] = {
    0xef, 0x01, 0xff, 0xff, 0xff, 0xff, 0x01, 0x00, 0x03, 0x1d, 0x00, 0x21
};

static fp_result_t check_ack(const uint8_t *buf, uint8_t len)
{
    uint8_t i;
    uint16_t sum = 0;
    if (len != 12 && len != 14) return FP_BAD_FRAME;
    for (i = 0; i < 6; ++i)
        if (buf[i] != request[i]) return FP_BAD_FRAME;
    if (buf[6] != 0x07 || buf[7] != 0 || buf[8] != len - 9)
        return FP_BAD_FRAME;
    for (i = 6; i < len - 2; ++i) sum += buf[i];
    if (buf[i] != (sum >> 8) || buf[i + 1] != (uint8_t)sum)
        return FP_BAD_FRAME;
    if (buf[9] != 0) return FP_REJECTED;
    return len == 14 ? FP_OK : FP_BAD_FRAME;
}

static fp_result_t query_count(void)
{
    uint8_t buf[14], i, status;
    uint16_t budget;

    for (i = 0; i < sizeof(request); ++i) {
        budget = 2000;
        while (!(UART.SR.byte & UART_TXE))
            if (!--budget) return FP_TIMEOUT;
        UART.DR.byte = request[i];
    }
    budget = 2000;
    while (!(UART.SR.byte & UART_TC))
        if (!--budget) return FP_TIMEOUT;

    // Poll continuously: a byte arrives every ~174 us at 57600 baud.
    // Bound both a missing first byte and a truncated response.
    budget = 60000;
    for (i = 0; i < sizeof(buf); ++i) {
        do {
            status = UART.SR.byte;
            if (status & UART_ERRORS) return FP_BAD_FRAME;
            if (!--budget) return i ? FP_BAD_FRAME : FP_TIMEOUT;
        } while (!(status & UART_RXNE));
        buf[i] = UART.DR.byte;
        budget = 2000;
        if (i == 11 && buf[8] == 3) return check_ack(buf, 12);
    }
    return check_ack(buf, sizeof(buf));
}

fp_result_t r301t_probe(void)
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
    result = query_count();

    UART.CR2.byte = 0;
    FP_UART_TX_PORT.CR1.byte &= ~FP_UART_TX_PIN;
    FP_UART_TX_PORT.DDR.byte &= ~FP_UART_TX_PIN;
    // RX stays floating throughout. No GPIO drives the unpowered module.
    sfr_CLK.PCKENR1.byte &= ~UART1_CLOCK;
    FP_POWER_PORT.ODR.byte |= FP_POWER_PIN;
    return result;
}
