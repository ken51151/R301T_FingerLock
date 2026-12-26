#include "STM8S103F2.h"
#include "stm8s103_bits.h"

#define TEST_LED GPIO_PIN_5

void main(void)
{
    uint8_t ticks = 0;

    // PB5 is true open-drain. Sink current to turn TestLED on.
    sfr_PORTB.ODR.byte &= ~TEST_LED;
    sfr_PORTB.CR1.byte &= ~TEST_LED;
    sfr_PORTB.DDR.byte |= TEST_LED;

    sfr_CLK.CKDIVR.byte = CLK_PRESCALER_HSIDIV8;  // Reset HSI 16 MHz / 8 = 2 MHz
    sfr_CLK.PCKENR1.byte |= CLK_PCKENR1_TIM4;  // TIM4
    sfr_TIM4.PSCR.byte = TIM4_PRESCALER_64;  // 2 MHz / 64 / 125 = 250 Hz
    sfr_TIM4.ARR.byte = 124;
    sfr_TIM4.EGR.byte = TIM4_EGR_UG;  // Load prescaler and reset counter
    sfr_TIM4.SR.byte = 0;
    sfr_TIM4.CR1.byte = TIM4_CR1_CEN;

    while (1)
    {
        while (!(sfr_TIM4.SR.byte & TIM4_SR_UIF)) {}
        sfr_TIM4.SR.byte = 0;
        if (++ticks == 125) {
            ticks = 0;
            sfr_PORTB.ODR.byte ^= TEST_LED;
        }
    }
}
