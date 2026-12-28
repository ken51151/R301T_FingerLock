#include "uart.h"
#include "pinDefine.h"
#include "tim.h"

// The upstream register mapping does not include volatile.
#define UART (*(volatile UART1_t *)&sfr_UART1)
#define TX_POLL_LIMIT 2000u

void uart_init(void)
{
    sfr_CLK.PCKENR1.byte |= CLK_PCKENR1_UART1;
    UART.CR2.byte = sfr_UART1_CR2_RESET_VALUE;
    UART.CR1.byte = sfr_UART1_CR1_RESET_VALUE;
    UART.CR3.byte = sfr_UART1_CR3_RESET_VALUE;
    // HSI / 8 = 2 MHz, nearest divider 35 (0x023). Write BRR2 first.
    UART.BRR2.byte = 0x03;
    UART.BRR1.byte = 0x02;
    FP_UART_TX_PORT.ODR.byte |= FP_UART_TX_PIN;
    FP_UART_TX_PORT.DDR.byte |= FP_UART_TX_PIN;
    FP_UART_TX_PORT.CR1.byte |= FP_UART_TX_PIN;
    (void)UART.SR.byte;
    (void)UART.DR.byte;
    UART.CR2.TEN = 1;
    UART.CR2.REN = 1;
}

void uart_deinit(void)
{
    UART.CR2.byte = sfr_UART1_CR2_RESET_VALUE;
    // RX remains floating. Release TX before removing peripheral power.
    FP_UART_TX_PORT.CR1.byte &= ~FP_UART_TX_PIN;
    FP_UART_TX_PORT.DDR.byte &= ~FP_UART_TX_PIN;
    sfr_CLK.PCKENR1.byte &= ~CLK_PCKENR1_UART1;
}

uart_result_t uart_write(const uint8_t *data, uint8_t len)
{
    uint16_t budget;
    if (!len) return UART_OK;
    while (len--) {
        budget = TX_POLL_LIMIT;
        while (!UART.SR.TXE)
            if (!--budget) return UART_TIMEOUT;
        UART.DR.byte = *data++;
    }
    budget = TX_POLL_LIMIT;
    while (!UART.SR.TC)
        if (!--budget) return UART_TIMEOUT;
    return UART_OK;
}

uart_result_t uart_read(uint8_t *data, uint8_t len, uint16_t first_ms, uint16_t gap_ms)
{
    volatile TIM4_t *timer = &sfr_TIM4;
    uart_result_t result = UART_OK;
    uint16_t remaining = first_ms;
    tim4_start_ms();
    while (len--) {
        while (!UART.SR.RXNE && !(UART.SR.byte & UART1_SR_ERRORS)) {
            if (!remaining) {
                result = UART_TIMEOUT;
                goto done;
            }
            if (timer->SR.UIF) {
                timer->SR.byte = 0;
                --remaining;
            }
        }
        // Read SR then DR to clear receive errors, including overrun.
        if (UART.SR.byte & UART1_SR_ERRORS) {
            (void)UART.DR.byte;
            result = UART_RX_ERROR;
            break;
        }
        *data++ = UART.DR.byte;
        remaining = gap_ms;
    }
done:
    tim4_stop();
    return result;
}
