#ifndef R301T_H
#define R301T_H

typedef enum {
    FP_OK = 0,
    FP_TIMEOUT,
    FP_BAD_FRAME,
    FP_REJECTED,
    FP_NO_MATCH
} fp_result_t;

// FP_OK requires a matched template. Always releases UART and module power.
fp_result_t r301t_identify(void);

#endif
