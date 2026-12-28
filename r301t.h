#ifndef R301T_H
#define R301T_H

typedef enum {
    FP_OK = 0,
    FP_MASTER,
    FP_TIMEOUT,
    FP_BAD_FRAME,
    FP_REJECTED,
    FP_IMAGE_FAILED,
    FP_FEATURE_FAILED,
    FP_NO_MATCH,
    FP_PACKET_ERROR
} fp_result_t;

// FP_MASTER is a validated match at page 0. All paths release UART and power.
fp_result_t r301t_identify(void);
// Call only after FP_MASTER and after releasing the relay.
void r301t_enroll(void);

#endif
