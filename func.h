#ifndef FUNC_H
#define FUNC_H

#include <stdint.h>
#include "def.h"

void gpio_init(void);
void gpio_halt_test_init(void);
// Blocking relay pulse. Requires tim4_init(). Zero skips the pulse.
void open_door(uint16_t duration_ms);
void led_set(led_color_t color);

#endif
