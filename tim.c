#include "STM8S103F2.h"
#include "stm8s103_bits.h"

#include "tim.h"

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
