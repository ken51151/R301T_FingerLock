#include "pinDefine.h"
#include "func.h"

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
    relay_off();
    DOOR_RELAY_PORT.DDR.byte |= DOOR_RELAY_PIN;
    DOOR_RELAY_PORT.CR1.byte |= DOOR_RELAY_PIN;

    TEST_LED_PORT.ODR.byte |= TEST_LED_PIN;
    TEST_LED_PORT.CR1.byte &= ~TEST_LED_PIN;
    TEST_LED_PORT.DDR.byte |= TEST_LED_PIN;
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

void relay_on(void)
{
    DOOR_RELAY_PORT.ODR.byte |= DOOR_RELAY_PIN;
}

void relay_off(void)
{
    DOOR_RELAY_PORT.ODR.byte &= ~DOOR_RELAY_PIN;
}

void test_led_on(void)
{
    // PB5 is true open-drain. Sink current to turn TestLED on.
    TEST_LED_PORT.ODR.byte &= ~TEST_LED_PIN;
}

void test_led_off(void)
{
    TEST_LED_PORT.ODR.byte |= TEST_LED_PIN;
}
