#ifndef FUNC_H
#define FUNC_H

#include <stdint.h>
#include "def.h"

void gpio_init(void);
// Battery voltage in mV from 8 AIN4 readings. Requires gpio_init() and tim4_init().
uint16_t battery_read_mv(void);
// Blocking relay pulse. Requires tim4_init(). Zero skips the pulse.
void open_door(uint16_t duration_ms);
void led_set(led_color_t color);

#endif
