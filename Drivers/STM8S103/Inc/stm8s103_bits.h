#ifndef STM8S103_BITS_H
#define STM8S103_BITS_H

// STM8S RM0016. Masks and field values used by the application.
#define GPIO_PIN_0 (1u << 0)
#define GPIO_PIN_1 (1u << 1)
#define GPIO_PIN_2 (1u << 2)
#define GPIO_PIN_3 (1u << 3)
#define GPIO_PIN_4 (1u << 4)
#define GPIO_PIN_5 (1u << 5)
#define GPIO_PIN_6 (1u << 6)
#define GPIO_PIN_7 (1u << 7)

#define CLK_PRESCALER_HSIDIV8  0x18u
#define CLK_PCKENR1_UART1      0x08u
#define CLK_PCKENR1_TIM4       0x10u
#define CLK_PCKENR2_ADC        0x08u
#define ADC_TDRL_AIN5          0x20u
#define ADC_TDRL_AIN6          0x40u
#define FLASH_CR1_HALT         0x08u
#define UART1_SR_ERRORS        0x0fu  // OR_LHE, NF, FE, PE

#define TIM4_PRESCALER_16      4u
#define TIM4_PRESCALER_64      6u
#define TIM4_PRESCALER_128     7u
#define TIM4_IER_UIE           0x01u
#define TIM4_EGR_UG            0x01u
#define TIM4_CR1_CEN           0x01u
#define TIM4_CR1_URS           0x04u
#define TIM4_SR_UIF            0x01u

#endif
