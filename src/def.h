#ifndef FINGER_STM8_DEF_H
#define FINGER_STM8_DEF_H

#define _VERSION        0
#define _REVISION       0

#define BATTERY_LOW_MV 3500u

typedef enum {
    LED_OFF = 0,
    LED_RED,
    LED_GREEN,
    LED_BLUE
} led_color_t;

// Masks, e.g. setmask(sfr_PORTC.ODR.byte, GPIO_PIN_5 | GPIO_PIN_6).
#define setmask(reg, mask) ((reg) |= (mask))
#define clrmask(reg, mask) ((reg) &= ~(mask))
#define revmask(reg, mask) ((reg) ^= (mask))

// Bit numbers (0..7 for byte registers), e.g. clrbit(sfr_PORTC.ODR.byte, 5).
#define BIT(n)          (1u << (n))
#define setbit(reg, n)  setmask((reg), BIT(n))
#define clrbit(reg, n)  clrmask((reg), BIT(n))
#define revbit(reg, n)  revmask((reg), BIT(n))
#define getbit(reg, n)  (((reg) & BIT(n)) != 0u)

#endif
