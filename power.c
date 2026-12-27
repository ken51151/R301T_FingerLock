#include "STM8S103F2.h"
#include "stm8s103_bits.h"
#include "power.h"

#define UART_SCHMITT_MASK (ADC_TDRL_AIN5 | ADC_TDRL_AIN6)

void enter_halt(void)
{
    volatile CLK_t *clk = &sfr_CLK;
    volatile ADC1_t *adc = &sfr_ADC1;

    // PD5/TX and PD6/RX are floating. Gate only their digital input buffers.
    clk->PCKENR2.byte |= CLK_PCKENR2_ADC;
    adc->TDRL.byte |= UART_SCHMITT_MASK;
    sfr_FLASH.CR1.byte &= ~FLASH_CR1_HALT;  // 0 = Flash power-down in HALT
    clk->PCKENR1.byte = 0;
    clk->PCKENR2.byte = 0;
    ENTER_HALT();

    // Restore digital inputs before the next UART transaction.
    clk->PCKENR2.byte |= CLK_PCKENR2_ADC;
    adc->TDRL.byte &= ~UART_SCHMITT_MASK;
    clk->PCKENR2.byte &= ~CLK_PCKENR2_ADC;
}
