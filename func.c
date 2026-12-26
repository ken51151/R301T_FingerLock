#include "pinDefine.h"
#include "func.h"
#include "tim.h"

static void input_floating(volatile PORT_t *port, uint8_t mask)
{
    port->CR2.byte &= ~mask;
    port->DDR.byte &= ~mask;
    port->CR1.byte &= ~mask;
}

static void output_high(volatile PORT_t *port, uint8_t mask)
{
    port->ODR.byte |= mask;
    port->DDR.byte |= mask;
    port->CR1.byte |= mask;
}

void gpio_init(void)
{
    // Preload inactive levels before enabling outputs. Leave PD1/SWIM alone.
    clrmask(DOOR_RELAY_PORT.ODR.byte, DOOR_RELAY_PIN);
    DOOR_RELAY_PORT.DDR.byte |= DOOR_RELAY_PIN;
    DOOR_RELAY_PORT.CR1.byte |= DOOR_RELAY_PIN;

    input_floating(&UNUSED_PB5_PORT, UNUSED_PB5_PIN);
    output_high(&LED_RED_PORT, LED_RED_PIN);
    output_high(&LED_GREEN_PORT, LED_GREEN_PIN);
    output_high(&LED_BLUE_PORT, LED_BLUE_PIN);

    // Release the active-low fingerprint supply switch (external pull-up).
    FP_POWER_PORT.ODR.byte |= FP_POWER_PIN;
    FP_POWER_PORT.CR1.byte &= ~FP_POWER_PIN;
    FP_POWER_PORT.DDR.byte |= FP_POWER_PIN;

    // Keep UART high-Z while the sensor is off.
    input_floating(&BUZZER_PORT, BUZZER_PIN);
    input_floating(&FP_TOUCH_PORT, FP_TOUCH_PIN);
    input_floating(&FP_UART_TX_PORT, FP_UART_TX_PIN);
    input_floating(&FP_UART_RX_PORT, FP_UART_RX_PIN);
    input_floating(&ADC_AIN4_PORT, ADC_AIN4_PIN);
}

// Bare-board current test only. Keep PD1/SWIM and PB5 untouched.
void gpio_halt_test_init(void)
{
    // PA1 becomes a pulled-up input in HALT. Drive unused PA2/PA3 low.
    sfr_PORTA.CR1.byte |= GPIO_PIN_1;
    sfr_PORTA.ODR.byte &= ~(GPIO_PIN_2 | GPIO_PIN_3);
    sfr_PORTA.DDR.byte |= GPIO_PIN_2 | GPIO_PIN_3;
    sfr_PORTA.CR1.byte |= GPIO_PIN_2 | GPIO_PIN_3;

    // PB4 is true open-drain.
    sfr_PORTB.ODR.byte &= ~GPIO_PIN_4;
    sfr_PORTB.CR1.byte &= ~GPIO_PIN_4;
    sfr_PORTB.DDR.byte |= GPIO_PIN_4;

    BUZZER_PORT.ODR.byte &= ~BUZZER_PIN;
    BUZZER_PORT.DDR.byte |= BUZZER_PIN;
    BUZZER_PORT.CR1.byte |= BUZZER_PIN;

    // Bias disconnected inputs, including active-low PD2 (power off).
    // No strong drive on the sensor's TOUCH or TX outputs.
    FP_POWER_PORT.DDR.byte &= ~FP_POWER_PIN;
    sfr_PORTD.CR1.byte |= FP_POWER_PIN | ADC_AIN4_PIN | FP_TOUCH_PIN | FP_UART_RX_PIN;
    FP_UART_TX_PORT.ODR.byte &= ~FP_UART_TX_PIN;
    FP_UART_TX_PORT.DDR.byte |= FP_UART_TX_PIN;
    FP_UART_TX_PORT.CR1.byte |= FP_UART_TX_PIN;
}

void open_door(uint16_t duration_ms)
{
    if (duration_ms == 0) return;

    setmask(DOOR_RELAY_PORT.ODR.byte, DOOR_RELAY_PIN);
    delay_ms(duration_ms);
    clrmask(DOOR_RELAY_PORT.ODR.byte, DOOR_RELAY_PIN);
}

void led_set(led_color_t color)
{
    // The three LEDs share one resistor. Turn all off before switching.
    setmask(LED_RED_PORT.ODR.byte, LED_RED_PIN);
    setmask(LED_GREEN_PORT.ODR.byte, LED_GREEN_PIN);
    setmask(LED_BLUE_PORT.ODR.byte, LED_BLUE_PIN);
    switch (color) {
        case LED_RED:   clrmask(LED_RED_PORT.ODR.byte, LED_RED_PIN);     break;
        case LED_GREEN: clrmask(LED_GREEN_PORT.ODR.byte, LED_GREEN_PIN); break;
        case LED_BLUE:  clrmask(LED_BLUE_PORT.ODR.byte, LED_BLUE_PIN);   break;
        default:        break;  // LED_OFF or invalid color
    }
}
