#ifndef INDICATOR_H
#define INDICATOR_H

#include <stdint.h>

typedef enum {
    IND_OFF,
    IND_BOOT,
    IND_SCANNING,
    IND_SCAN_STEP,
    IND_UNLOCK,
    IND_IMAGE_FAILED,
    IND_FEATURE_FAILED,
    IND_DENIED,
    IND_COMM_ERROR,
    IND_SEARCH_ERROR,
    IND_LOW_BATTERY,
    IND_ENROLL_READY,
    IND_ENROLL_WAIT,
    IND_ENROLL_STEP,
    IND_ENROLL_SUCCESS
} indicator_t;

// Blocking. Call after gpio_init() and tim4_init(), outside UART transfers.
void indicator_show(indicator_t event);
void indicator_enroll_accepted(uint8_t accepted); // 1-based sample number
void indicator_enroll_error(uint8_t times);

#endif
