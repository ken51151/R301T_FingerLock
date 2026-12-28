#include "STM8S103F2.h"
#include "stm8s103_bits.h"

#include "tim.h"

#define TIM1_CLOCK 0x80u
void buzzer_beep(uint16_t ms)
{
    buzzer_tone(2800, ms);
}

void buzzer_tone(uint16_t hz, uint16_t ms)
{
    volatile TIM1_t *tim = &sfr_TIM1;
    uint16_t period, half;
    if (!ms || hz < 31) return; // Period must fit TIM1's 16-bit counter.
    period = (uint16_t)((2000000UL + hz / 2u) / hz);
    half = period / 2u;
    sfr_CLK.PCKENR1.byte |= TIM1_CLOCK;
    tim->PSCRH.byte = 0;
    tim->PSCRL.byte = 0;
    tim->ARRH.byte = (period - 1) >> 8;
    tim->ARRL.byte = (uint8_t)(period - 1);
    tim->CCR4H.byte = half >> 8;
    tim->CCR4L.byte = (uint8_t)half;
    tim->CCMR4.byte = 0x60; // PWM mode 1, 50% duty
    tim->EGR.byte = 0x01;   // Load prescaler and reset counter
    tim->CCER2.byte = 0x10; // Enable only CH4 (PC4), leave PC3 to GPIO
    tim->BKR.byte = 0x80;   // Main output enable
    tim->CR1.byte = 1;
    delay_ms(ms);
    tim->CCER2.byte = 0;
    tim->BKR.byte = 0;
    tim->CR1.byte = 0;
    sfr_CLK.PCKENR1.byte &= ~TIM1_CLOCK;
}

void tim4_init(void)
{
    sfr_CLK.PCKENR1.byte |= CLK_PCKENR1_TIM4;
    sfr_TIM4.CR1.byte = TIM4_CR1_URS;  // Only overflow sets UIF.
    sfr_TIM4.PSCR.byte = TIM4_PRESCALER_16;  // 2 MHz / 16 / 125 = 1 kHz
    sfr_TIM4.ARR.byte = 124;
    sfr_CLK.PCKENR1.byte &= ~CLK_PCKENR1_TIM4;
}

void tim4_start_ms(void)
{
    sfr_CLK.PCKENR1.byte |= CLK_PCKENR1_TIM4;
    sfr_TIM4.EGR.byte = TIM4_EGR_UG;  // Load prescaler and reset counter
    sfr_TIM4.SR.byte = 0;
    sfr_TIM4.CR1.byte = TIM4_CR1_URS | TIM4_CR1_CEN;
}

void tim4_stop(void)
{
    sfr_TIM4.CR1.byte = TIM4_CR1_URS;
    sfr_CLK.PCKENR1.byte &= ~CLK_PCKENR1_TIM4;
}

void delay_ms(uint16_t ms)
{
    if (!ms) return;
    tim4_start_ms();
    while (ms--) {
        while (!(sfr_TIM4.SR.byte & TIM4_SR_UIF)) {}
        sfr_TIM4.SR.byte = 0;
    }
    tim4_stop();
}
