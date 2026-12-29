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

#define TIMER4 (*(volatile TIM4_t *)&sfr_TIM4)
static volatile uint16_t base_ms;

void tim4_init(void)
{
    sfr_CLK.PCKENR1.byte |= CLK_PCKENR1_TIM4;
    TIMER4.CR1.byte = TIM4_CR1_URS;  // No ARR preload, overflow only.
    TIMER4.PSCR.byte = TIM4_PRESCALER_128;
    // 156 × 64 µs = 9.984 ms，分頻誤差 -0.16%，設定 1000 ms 實際為 998.4 ms。
    TIMER4.ARR.byte = 155;
    TIMER4.EGR.byte = TIM4_EGR_UG;
    TIMER4.SR.byte = 0;
    base_ms = 0;
    TIMER4.IER.byte = TIM4_IER_UIE;
    TIMER4.CR1.byte = TIM4_CR1_URS | TIM4_CR1_CEN;
}

void tim4_irq(void) __interrupt(_TIM4_OVR_UIF_VECTOR_)
{
    TIMER4.SR.byte = 0;
    base_ms += TIM4_TICK_MS;
}

void tim4_stop(void)
{
    TIMER4.IER.byte = 0;
    TIMER4.CR1.byte = TIM4_CR1_URS;
    TIMER4.SR.byte = 0;
    sfr_CLK.PCKENR1.byte &= ~CLK_PCKENR1_TIM4;
}

uint16_t tim4_base_ms(void)
{
    return base_ms;
}

uint16_t tim4_now(void)
{
    uint16_t base;
    uint8_t count;
    // Retry if an overflow is pending or the ISR changed the snapshot.
    do {
        base = base_ms;
        count = TIMER4.CNTR.byte;
    } while ((TIMER4.SR.byte & TIM4_SR_UIF) || base != base_ms);
    return base + (uint16_t)count * TIM4_TICK_MS / 156u;
}

uint16_t tim4_elapsed(uint16_t start)
{
    return (uint16_t)(tim4_now() - start);
}

void delay_ms(uint16_t ms)
{
    uint16_t start = tim4_now();
    while (tim4_elapsed(start) < ms) {}
}
