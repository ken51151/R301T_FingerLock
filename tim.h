#ifndef TIM_H
#define TIM_H

#include <stdint.h>

// Call once before delay_ms(). Assumes the reset master clock (HSI / 8).
void tim4_init(void);
void delay_ms(uint16_t ms);

#endif
