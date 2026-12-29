#ifndef TIM_H
#define TIM_H

#include <stdint.h>

// Start at boot and after HALT. Stop with interrupts masked before HALT.
void tim4_init(void);
void tim4_stop(void);
// Foreground only, with interrupts enabled. Timestamps reset on wake.
uint16_t tim4_now(void);
uint16_t tim4_elapsed(uint16_t start);
void delay_ms(uint16_t ms);
void buzzer_tone(uint16_t hz, uint16_t ms);
void buzzer_beep(uint16_t ms);

#endif
