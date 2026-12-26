#include "STM8S103F2.h"
#include "stm8s103_bits.h"
#include "power.h"

void enter_halt(void)
{
    sfr_FLASH.CR1.byte &= ~FLASH_CR1_HALT;  // 0 = Flash power-down in HALT
    sfr_CLK.PCKENR1.byte = 0;
    sfr_CLK.PCKENR2.byte = 0;
    ENTER_HALT();
}
