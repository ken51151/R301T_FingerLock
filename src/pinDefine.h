#ifndef PIN_DEFINE_H
#define PIN_DEFINE_H

#include "STM8S103F2.h"
#include "stm8s103_bits.h"

// STM8 v2 wiring. Common-anode RGB and FP_POWER are active low.
// DOOR_RELAY is active high, push-pull, idle low.
// UART directions are relative to the MCU. Reserve PD1 for SWIM.
#define UNUSED_PB5_PORT sfr_PORTB
#define UNUSED_PB5_PIN  GPIO_PIN_5

#define LED_RED_PORT sfr_PORTC
#define LED_RED_PIN  GPIO_PIN_5

#define LED_GREEN_PORT sfr_PORTC
#define LED_GREEN_PIN  GPIO_PIN_6

#define LED_BLUE_PORT sfr_PORTC
#define LED_BLUE_PIN  GPIO_PIN_7

#define BUZZER_PORT sfr_PORTC
#define BUZZER_PIN  GPIO_PIN_4

#define DOOR_RELAY_PORT sfr_PORTC
#define DOOR_RELAY_PIN  GPIO_PIN_3

#define FP_POWER_PORT sfr_PORTD
#define FP_POWER_PIN  GPIO_PIN_2

#define FP_TOUCH_PORT sfr_PORTD
#define FP_TOUCH_PIN  GPIO_PIN_4
#define FP_TOUCH_PRESS()   ((FP_TOUCH_PORT.IDR.byte & FP_TOUCH_PIN) == 0u)
#define FP_TOUCH_RELEASE() (!FP_TOUCH_PRESS())

#define FP_UART_TX_PORT sfr_PORTD
#define FP_UART_TX_PIN  GPIO_PIN_5

#define FP_UART_RX_PORT sfr_PORTD
#define FP_UART_RX_PIN  GPIO_PIN_6

#define ADC_AIN4_PORT sfr_PORTD
#define ADC_AIN4_PIN  GPIO_PIN_3

#define SWIM_PORT sfr_PORTD
#define SWIM_PIN  GPIO_PIN_1

#endif
