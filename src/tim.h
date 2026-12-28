#ifndef TIM_H
#define TIM_H

#include <stdint.h>

// Call once before delay_ms(). Assumes the reset master clock (HSI / 8).
void tim4_init(void);
// Exclusive use of the 1 ms tick. Stop before calling delay_ms().
void tim4_start_ms(void);
void tim4_stop(void);
void delay_ms(uint16_t ms);
void buzzer_tone(uint16_t hz, uint16_t ms);
void buzzer_beep(uint16_t ms);

#endif
