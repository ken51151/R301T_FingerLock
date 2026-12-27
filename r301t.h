#ifndef R301T_H
#define R301T_H

typedef enum {
    FP_OK = 0,
    FP_TIMEOUT,
    FP_BAD_FRAME,
    FP_REJECTED
} fp_result_t;

// Powers the module for one read-only command, then releases TX/RX and power.
fp_result_t r301t_probe(void);

#endif
