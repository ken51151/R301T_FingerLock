#ifndef FINGER_STM8_UART_H
#define FINGER_STM8_UART_H

#include <stdint.h>

typedef enum {
    UART_OK,
    UART_TIMEOUT,
    UART_RX_ERROR
} uart_result_t;

// UART1, 57600 baud, 8N1. Call after gpio_init() and tim4_init().
void uart_init(void);
void uart_deinit(void);
uart_result_t uart_write(const uint8_t *data, uint8_t len);
// Read exactly len bytes. Uses TIM4 exclusively; timeout restarts for each byte.
uart_result_t uart_read(uint8_t *data, uint8_t len, uint16_t first_ms, uint16_t gap_ms);

#endif
