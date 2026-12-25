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

#define TOUCH_PIN 	(PB_IDR & 0b00100000)	// Read PB5
//#define TOUCH_PIN 	(PD_IDR & 0b00010000)	// Read PD4
//#define LED_TEST_ON			clrbit(PB_ODR, 5)
//#define LED_TEST_OFF		setbit(PB_ODR, 5)
//#define LED_TEST_REV		revbit(PB_ODR, 5)
#define RELAY_ON				setbit(PC_ODR, 3)
#define RELAY_OFF				clrbit(PC_ODR, 3)
#define BEEP_ON					clrbit(PC_ODR, 4)
#define BEEP_OFF				setbit(PC_ODR, 4)
#define LED_RED_ON 			clrbit(PC_ODR, 5)
#define LED_RED_OFF			setbit(PC_ODR, 5)
#define LED_RED_REV			revbit(PC_ODR, 5)
#define LED_GREEN_ON 		clrbit(PC_ODR, 6)
#define LED_GREEN_OFF		setbit(PC_ODR, 6)
#define LED_GREEN_REV		revbit(PC_ODR, 6)
#define LED_BLUE_ON 		clrbit(PC_ODR, 7)
#define LED_BLUE_OFF		setbit(PC_ODR, 7)
#define LED_BLUE_REV		revbit(PC_ODR, 7)
#define CLEAR_LED       (PC_ODR = PC_ODR&0x1F)

// Power Control
#define MCU_POWER_LOCK 			setbit(PD_ODR, 1)
#define MCU_POWER_UNLOCK		clrbit(PD_ODR, 1)
#define FINGER_POWER_ON 		setbit(PD_ODR, 2)
#define FINGER_POWER_OFF		clrbit(PD_ODR, 2)

enum led_status{
	LED_OFF,	
	LED_GREEN,	
	LED_BLUE,	
	LED_RED
};

// passive buzzer works! but sound is too small!
//#define PASSIVE_BUZZER			// without oscillator
#define ACTIVE_BUZZER				// with oscillator




#endif