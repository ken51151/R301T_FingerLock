#ifndef FUNC_H
#define FUNC_H

#include "def.h"

void gpio_init(void);
void gpio_halt_test_init(void);
void relay_on(void);
void relay_off(void);
void led_set(led_color_t color);

#endif
