#ifndef TIM_H
#define TIM_H

#include <stdint.h>

// Start at boot and after HALT. Stop with interrupts masked before HALT.
void tim4_init(void);
void tim4_stop(void);
// Foreground only, with interrupts enabled. Timestamps reset on wake.
#define TIM4_TICK_MS 10u
uint16_t tim4_base_ms(void);  // Last completed tick, no counter interpolation.
uint16_t tim4_now(void);
uint16_t tim4_elapsed(uint16_t start);
void delay_ms(uint16_t ms);
void buzzer_tone(uint16_t hz, uint16_t ms);
void buzzer_beep(uint16_t ms);

#endif
