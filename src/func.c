#include "pinDefine.h"
#include "func.h"
#include "tim.h"

static void unused_pins_init(void);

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

    // Idle low when TIM1 releases PC4.
    BUZZER_PORT.ODR.byte &= ~BUZZER_PIN;
    BUZZER_PORT.DDR.byte |= BUZZER_PIN;
    BUZZER_PORT.CR1.byte |= BUZZER_PIN;

    // Keep UART high-Z while the sensor is off.
    input_floating(&FP_TOUCH_PORT, FP_TOUCH_PIN);
    input_floating(&FP_UART_TX_PORT, FP_UART_TX_PIN);
    input_floating(&FP_UART_RX_PORT, FP_UART_RX_PIN);
    // Battery through a series resistor: never pull PD3 toward VDD.
    input_floating(&ADC_AIN4_PORT, ADC_AIN4_PIN);
    sfr_CLK.PCKENR2.byte |= CLK_PCKENR2_ADC;
    sfr_ADC1.TDRL.byte |= BIT(4);
    sfr_CLK.PCKENR2.byte &= ~CLK_PCKENR2_ADC;
    unused_pins_init();
}

// Leave PD1/SWIM, PB5 and the fingerprint interface as configured above.
static void unused_pins_init(void)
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

}

// ADC reference follows VDD. Use 32-bit arithmetic for the sample sum times VREF.
#define ADC_VREF_MV       5100UL
#define ADC_MAX_CODE      1023u
#define ADC_SAMPLE_COUNT  8u

uint16_t battery_read_mv(void)
{
    volatile ADC1_t *adc = &sfr_ADC1;
    uint16_t sum = 0;
    uint8_t i, low, high;

    sfr_CLK.PCKENR2.byte |= CLK_PCKENR2_ADC;
    adc->CR2.byte = 0x08; // Right aligned
    adc->CR1.byte = 1;    // Power on, 2 MHz / 2, single conversion
    delay_ms(10);
    adc->CSR.byte = 4;
    adc->CR1.byte = 1;
    for (i = ADC_SAMPLE_COUNT; i; --i) {
        // At 2 MHz, overlap the short wait with the 14 us conversion.
        for (volatile uint8_t wait = 0; wait < 4; ++wait)       __asm__("nop");     // wait a moment between get ADC
        while (!(adc->CSR.byte & 0x80)) {}
        low = adc->DRL.byte;  // Read low byte first
        high = adc->DRH.byte;
        if (i > 1) {
            adc->CSR.byte = 4;  // Clear EOC, select AIN4
            adc->CR1.byte = 1;  // Start next sample before accumulating
        }
        sum += ((uint16_t)high << 8) | low;
    }
    adc->CR1.byte = 0;
    sfr_CLK.PCKENR2.byte &= ~CLK_PCKENR2_ADC;
    return (uint16_t)((sum * ADC_VREF_MV) / (ADC_SAMPLE_COUNT * ADC_MAX_CODE));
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
