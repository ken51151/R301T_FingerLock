#ifndef DEF_H
#define DEF_H

#define RX_INDEX_COUNT 2
#define RX_CMD_LEN 50

typedef unsigned char uchar;
typedef unsigned int  uint;
typedef unsigned char bool;
#define true  1
#define false 0

#define setbit(var,bit) (var |= (0x01 << (bit)))
#define clrbit(var,bit) (var &= (~(0x01 << (bit))))
#define revbit(var,bit) (var ^= (0x01 << (bit)))

#define TOUCH_PIN 	(PB_IDR & 0b00100000)
//#define LED_TEST_ON			clrbit(PB_ODR, 5)
//#define LED_TEST_OFF		setbit(PB_ODR, 5)
//#define LED_TEST_REV		revbit(PB_ODR, 5)
#define LED_RED_ON 			clrbit(PC_ODR, 5)
#define LED_RED_OFF			setbit(PC_ODR, 5)
#define LED_RED_REV			revbit(PC_ODR, 5)
#define LED_GREEN_ON 		clrbit(PC_ODR, 6)
#define LED_GREEN_OFF		setbit(PC_ODR, 6)
#define LED_GREEN_REV		revbit(PC_ODR, 6)
#define LED_BLUE_ON 		clrbit(PC_ODR, 7)
#define LED_BLUE_OFF		setbit(PC_ODR, 7)
#define LED_BLUE_REV		revbit(PC_ODR, 7)
#define BEEP_ON				clrbit(PC_ODR, 3)
#define BEEP_OFF			setbit(PC_ODR, 3)

#endif