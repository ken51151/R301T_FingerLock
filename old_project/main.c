/* MAIN.C file
 * 
 * Copyright (c) 2002-2005 STMicroelectronics
 */
 
#include <iostm8s103.h>
#include "def.h"

//#define DELAY_BASE 9998			// Debug
#define DELAY_BASE 17500			// Release
#define DELAY_BASE_100US 437			// Release (~17500/40)

#define MASTER_INDEX 0x00
#define FINGER_LIMIT 0x6A0		// approx. 1700

#define TIMES_TIMEOUT   400
#define TIMES_RESEND 	  2
#define TIMES_GETIMAGE  3
#define TIMES_GET_COUNT 3
#define TIMES_MERGE 	  15

#define TIME_RELAY_ON 20		// [10ms]

// continue error will enable beep alart   
#define ERROR_LIMIT		20

#define SUCCESS 			0x00
#define ERROR_PACK 		0x01

//const uint HALT_DELAY = (uint)(976.5*3);	// 976.5 = ~ 1 sec.
const uint HALT_DELAY_NORMAL = (uint)(976.5*2);	// 976.5 = ~ 1 sec.
const uint HALT_DELAY_LONG = (uint)(976.5*5);	// 976.5 = ~ 1 sec.


// ---------- initial function ----------
void init_clock(void);
void init_uart1(void);
void init_gpio(void);
void init_timer(void);
void init_buffer(void);
void reset_rxBuffer(void);

// ---------- Actions Function ----------
bool getImage(void);
bool genChar(uchar bufferIndex);
int  searchChar(uchar bufferIndex);
int  getCharCount(void);
bool matchChar(void);
bool mergeChar(void);
bool storeChar(uchar bufferIndex, uint targetIndex);

// ---------- Send Command Function ----------
void sendCmd_GetImage(void);
void sendCmd_GenChar(uchar bufferIndex);
void sendCmd_SearchChar(uchar bufferIndex);
void sendCmd_GetCharCount(void);
void sendCmd_MatchChar(void);
void sendCmd_MergeChar(void);
void sendCmd_StoreChar(uchar bufferIndex, uint targetIndex);


// ---------- Handle Rx Buffer Function ----------
uchar recvRxData(uchar TimeOutCnt);
uchar scanRxBuffer(void);

// ---------- other ----------
uint calcSum(uchar *data, uchar dataLen);
void memcpy(uchar *src, uchar *dest, uchar len);
void errorHandle(uchar beepTimes);
void beep(uchar count_10ms);
void emergency_alert(void);
void LedBlink_Blue(void);
void LedBlink_Green(void);
void change_led(uchar led);
void change_halt_time(uint HALT_TIME);

// ---------- Delay Function ----------
/// Debug/Release Have different loop Times
void delay250us(void);
void delay10ms(void);
void delay100ms(unsigned char cnt);

// ---------- Send UART1 Function ----------
void sendByte(char ch);
void sendBytes(char *ch, uint len);


// UART Receiver Buffer
unsigned char rxBuf[RX_INDEX_COUNT][RX_CMD_LEN];	// Data Buffer
unsigned char rxLen[RX_INDEX_COUNT];		// Data Length
unsigned char rxFlag[RX_INDEX_COUNT];		// Data exist or not

// Local Buffer for Rx/Tx
static unsigned char rxData[RX_CMD_LEN];
static unsigned char txData[RX_CMD_LEN];

extern unsigned char touch_flag;
extern unsigned char idle_flag;



/****************** ===== Main =====  *********************/
main()
{
	uchar i = 0;
	uchar j = 0;
	uint cnt = 0;
	uchar tarBuf = 1;
	uchar errorCount = 0;
	int searchIndex = 0;
	int fingerCount = 0;
	bool firstTime = true;	
	//setbit(CLK_PCKENR1, 5);
	
	//ADC_CSR = 0x00;
	//_asm("halt\n");			// Halt Mode
	
	init_clock();			// initial internal clock
	init_gpio();			// initial GPIO
	init_uart1();			// initial UART1
	init_timer();			// initial timer
	init_buffer();		// initial Buffer
	
	delay100ms(2);		// Waiting for Finger Module Start-up
	_asm("rim\n");		// Enable Global Interrupt
	
	if(!TOUCH_PIN){		// Finger exist
		touch_flag = true;
	}
	
	while (1){
		
		change_halt_time(HALT_DELAY_NORMAL);
		
		// check if error times too much then start alart
		if(errorCount > ERROR_LIMIT){
			emergency_alert();
		}
		
		
		LED_GREEN_ON;
		idle_flag = false;		// working now, not idle
		
		//_asm("wfi\n");				// Waiting for interrupt
		//_asm("wfe\n");				// Waiting for event
		//while(!touch_flag);		// Waiting Touch
		
		while(!touch_flag){ _asm("wfi\n"); }
		
		idle_flag = false;		// working now, not idle
		
		if(!getImage()){
			errorHandle(1);
			errorCount++;
			continue;
		}
		LedBlink_Green();
		
		if(!genChar(1)){
			errorHandle(2);
			errorCount++;
			continue;
		}
		LedBlink_Green();
		
		searchIndex = searchChar(1);
		if(searchIndex < 0){
			errorHandle(3);
			errorCount++;
			continue;
		}
		LedBlink_Green();
		
		// Open Relay
		LED_GREEN_ON;
		RELAY_ON;
		beep(TIME_RELAY_ON);
		RELAY_OFF;
		beep(80-TIME_RELAY_ON);
		
		touch_flag = false;		// reset touch flag
		errorCount = 0;				// reset error count
		
		
		
		
		if(searchIndex != MASTER_INDEX)
			continue;		// Normal Finger, open relay only


		// ----------- Master Finger Below ----------
		change_halt_time(HALT_DELAY_LONG);
		
		LED_GREEN_OFF;
		LED_BLUE_ON;		delay100ms(1);		LED_BLUE_OFF;
		
		fingerCount = getCharCount();
		if(fingerCount < 0 || fingerCount > FINGER_LIMIT){
			errorHandle(4);
			continue;
		}
		
		tarBuf = 1;
		firstTime = true;
		cnt = 0;
		while(cnt < TIMES_MERGE){
			
			LED_BLUE_ON;
			idle_flag = false;			// working now, not idle
			while(!touch_flag){ _asm("wfi\n"); }
			idle_flag = false;			// working now, not idle
			
			if(!getImage()){
				errorHandle(1);
				if(firstTime){
					LED_BLUE_OFF;
					break;							// Cancel Add Function
				}
				continue;
			}
			LedBlink_Blue();
		
			if(!genChar(tarBuf)){
				errorHandle(2);
				continue;
			}
			LedBlink_Blue();
			
			// Merge Command Except First Time
			if(!firstTime){
				if(!matchChar()){
					errorHandle(3);
					continue;
				}
				LedBlink_Blue();
				
				if(!mergeChar()){
					errorHandle(4);
					continue;
				}
			}
			cnt++;
			beep(10);
			tarBuf = 2;
			firstTime = false;
			touch_flag = false;
		}
		
		if(!firstTime && cnt >= TIMES_MERGE){
			if(!storeChar(1, fingerCount)){
				errorHandle(5);
			}
			
			LED_BLUE_ON;		beep(150);		LED_BLUE_OFF;
			touch_flag = false;
		}
		LED_BLUE_OFF;
	}
}

// ---------- initial function ----------
void init_clock(){	
	CLK_ICKCR=0x00;			// Reset the Internal Clock Register.
	CLK_ECKCR=0x00;			// Disable external Clock
	CLK_CKDIVR=0x00;		// Internal Divider = 16M /1
	//CLK_CKDIVR=0x18;		// Internal Divider = 16M /8
	CLK_SWR=0xE1;				// Use HSI as the clock source.		
	//CLK_SWR=0xD2;				// Use LSI as the clock source.
	
	CLK_PCKENR1 = 0x00;  	// Disable All Peripheral clock
	CLK_PCKENR2 = 0x00;		// Disable All Peripheral clock
}
void init_gpio(){
	PA_DDR = 0xFF;		// output
	PB_DDR = 0xFF;		// 
	PC_DDR = 0xFF;		// 
	PD_DDR = 0xFF;		// 
	PA_CR1 = 0xFF;		// push-pull
	PB_CR1 = 0xFF;		// 
	PC_CR1 = 0xFF;		// 
	PD_CR1 = 0xFF;		// 
	PA_CR2 = 0;				// low spped mode
	PB_CR2 = 0;				// 
	PC_CR2 = 0;				// 
	PD_CR2 = 0;				// 
	PA_ODR = 0;				// output low
	PB_ODR = 0;				//
	PC_ODR = 0;				//
	PD_ODR = 0;				//
	
	// PD1 Output (MCU Self Power Control) (Brown)
	setbit(PD_DDR, 1);	// set PD1 as output
	setbit(PD_CR1, 1);	// Set push-pull output
	clrbit(PD_CR2, 1);	// Output speed up to 2 MHz (Low-Speed)
	MCU_POWER_LOCK;	
	
	// PD2 Output (Finger Module Power Control) (White)
	setbit(PD_DDR, 2);	// set PD2 as output
	setbit(PD_CR1, 2);	// Set push-pull output
	clrbit(PD_CR2, 2);	// Output speed up to 2 MHz (Low-Speed)
	FINGER_POWER_ON;
	
	// PB5 Input  (Touch Pin + Test LED) (Green)
	clrbit(PB_DDR, 5);	// set PB5 as input
	clrbit(PB_CR1, 5);	// input with floating
	//setbit(PB_CR1, 5);	// input with pull-up
	//clrbit(PB_CR2, 5);	// External interrupt disable
	setbit(PB_CR2, 5);	// External interrupt enable
	EXTI_CR1 |= 0b00001000;		// Port B external interrupt Falling edge only
	
	// PD4 Input  (Touch Pin)
	//clrbit(PD_DDR, 4);	// set PD4 as input
	//clrbit(PD_CR1, 4);	// input with floating
	//setbit(PD_CR2, 4);	// External interrupt enable
	//EXTI_CR1 |= 0b10000000;		// Port D external interrupt Falling edge only
	
	
/*
	// PB5 Output (Test LED)
	setbit(PB_DDR, 5);	// set PB5 as output
	setbit(PB_CR1, 5);	// Set push-pull output
	clrbit(PB_CR1, 5);	// Set Open drain output
	clrbit(PB_CR2, 5);	// Output speed up to 2 MHz (Low-Speed)
	setbit(PB_CR2, 5);	// Output speed up to 10 MHz (High-Speed)
	setbit(PB_ODR, 5);	// PB5 Set High
*/
	
	// PC3 Output (Relay Pin)
	setbit(PC_DDR, 3);	// Set PC4 as output
	setbit(PC_CR1, 3);	// Set push-pull output
	clrbit(PC_CR2, 3);	// Output speed up to 2 MHz (Low-Speed)
	RELAY_OFF;
	
	// PC4 Output (Beep)
	setbit(PC_DDR, 4);	// set PC4 as output
	setbit(PC_CR1, 4);	// Set push-pull output
	clrbit(PC_CR2, 4);	// Output speed up to 2 MHz (Low-Speed)
	BEEP_OFF;
	
	// PC5 Output (LED Red) (Red)
	setbit(PC_DDR, 5);	// set PC5 as output
	setbit(PC_CR1, 5);	// Set push-pull output
	clrbit(PC_CR2, 5);	// Output speed up to 2 MHz (Low-Speed)
	LED_RED_OFF;
	
	// PC6 Output (LED Green) (Green)
	setbit(PC_DDR, 6);	// set PC6 as output
	setbit(PC_CR1, 6);	// Set push-pull output
	clrbit(PC_CR2, 6);	// Output speed up to 2 MHz (Low-Speed)
	LED_GREEN_OFF;
	
	// PC7 Output (LED Blue) (Blue)
	setbit(PC_DDR, 7);	// set PC7 as output
	setbit(PC_CR1, 7);	// Set push-pull output
	clrbit(PC_CR2, 7);	// Output speed up to 2 MHz (Low-Speed)
	LED_BLUE_OFF;
	
}
void init_uart1(){
	// PD5 as UART1_Tx(White) ,   PD6 as UART1_Rx(Yellow)
  //CLK_PCKENR1 |= 0x04;	  // Enable USART1 Clock
	setbit(CLK_PCKENR1, 3);		// Enable USART1 Clock
  
  UART1_CR1=0x00;
  UART1_CR2=0x00;
  UART1_CR3=0x00;
  
	// Clock: 16MHz
  // e.g.baud:115200, 16000000/115200=139=0x008B
  // Hex:0x008B¡ABBR1=08,BBR2=0B
	// MUST SET BRR2 FIRST!!
  
	//UART1_BRR2=0x03;		UART1_BRR1=0x68;		// 16MHz/9600   = 0x0683
	//UART1_BRR2=0x01;		UART1_BRR1=0x34;		// 16MHz/19200  = 0x0341
	//UART1_BRR2=0x01;		UART1_BRR1=0x1A;		// 16MHz/38400  = 0x01A1
	UART1_BRR2=0x06;		UART1_BRR1=0x11;		// 16MHz/57600  = 0x0116
	//UART1_BRR2=0x0B;		UART1_BRR1=0x08;		// 16MHz/115200 = 0x008B

	UART1_CR2=0x2C;				// Enable Tx/Rx, Rx enable interrupt
	
}
void init_timer(){
	// Timer2
	// Internal RC = 16MHz, (16384+1) /16M *976.5 ~= 1 sec.
	setbit(CLK_PCKENR1, 5);	// Enable Timer2 Clock
	
	TIM2_PSCR = 0x0E;				// Prescaler: 16384
	//TIM2_ARRH = (uchar)(HALT_DELAY >> 8);	// AutoReload Value (MSB)
	//TIM2_ARRL = (uchar)(HALT_DELAY);		  // AutoReload Value (LSB)
	change_halt_time(HALT_DELAY_NORMAL);
	clrbit(TIM2_SR1, 0);		// Clear Trigger&Update Flag
	setbit(TIM2_IER, 0);		// Enable Interrupt	
	setbit(TIM2_CR1, 0);		// Enable Timer2
	
	/*
	// Timer4 (1ms)
	TIM4_PSCR = 7;				// Prescaler: 128
	TIM4_ARR = 124;				// Auto-reload register
	TIM4_SR = 0x00;				// Clear Trigger&Update Flag
	setbit(TIM4_IER, 0);	// Enable Interrupt
	setbit(TIM4_CR1, 0);	// Enable Timer4
	//clrbit(TIM4_IER, 0);	// Disable Interrupt
	//clrbit(TIM4_CR1, 0);	// Disable Timer4
	*/
	
	//_asm("rim\n");		// Enable Global Interrupt
}
void init_buffer(){
	
	reset_rxBuffer();

	txData[0] = 0xEF;	// Header1
	txData[1] = 0x01;	// Header2
	txData[2] = 0xFF;	// Address1 (MSB)
	txData[3] = 0xFF;	// Address2
	txData[4] = 0xFF;	// Address3
	txData[5] = 0xFF;	// Address4 (LSB)
	txData[6] = 0x01;	// Package Type (1:Command Type)
	txData[7] = 0x00;	// Length1 (MSB) 
	txData[8] = 0x00;	// Length2 (LSB) (Count of Data to Sum)
}
void reset_rxBuffer(){
	uint i = 0;
	for(i=0 ; i<RX_INDEX_COUNT ; i++){
		rxLen[i] = 0;
		rxFlag[i] = 0;
	}
}
void deinit_all(){
	FINGER_POWER_OFF;
	MCU_POWER_UNLOCK;
	RELAY_OFF;
	LED_RED_OFF;
	LED_GREEN_OFF;
	LED_BLUE_OFF;
	BEEP_OFF;
	
	CLK_PCKENR1 = 0x00;  	// Disable All Peripheral clock
	CLK_PCKENR2 = 0x00;		// Disable All Peripheral clock
	
	clrbit(TIM2_SR1, 0);	// Clear Trigger&Update Flag
	clrbit(TIM2_IER, 0);	// Disable Interrupt
	clrbit(TIM2_CR1, 0);	// Disable Timer2
	
	UART1_CR2 = 0x00;  		// Disable Tx/Rx, Rx Disable interrupt
	
	CLK_ICKCR=0x00;				// Reset the Internal Clock Register.
	//CLK_CKDIVR=0x1F;		// Internal Divider = 16M /8 /128
	CLK_SWR=0xD2;					// Use LSI as the clock source.
	
	
	/*
	// PB5 Input  (Touch Pin)
	clrbit(PB_DDR, 5);	// set PB5 as input
	setbit(PB_CR1, 5);	// intput with pull-up
	//clrbit(PB_CR2, 5);	// External interrupt disable
	setbit(PB_CR2, 5);	// External interrupt enable
	EXTI_CR1 = 0b00001000;		// Port B external interrupt Falling edge only
	*/
	
}

// ---------- Action function ----------
bool getImage(){
	unsigned char cnt = 0;
	if(TOUCH_PIN)
		return false;
	
	delay100ms(1);
	delay10ms();
	delay10ms();
	delay10ms();
	delay10ms();
	
	while(cnt < TIMES_GETIMAGE){
		if(TOUCH_PIN)		// touch pin not active
			return false;
			
		cnt++;
		sendCmd_GetImage();
		
		if(recvRxData(20) > 0){		// Timeout 200ms
			if(rxData[9] == SUCCESS){
				return true;  // Module Get Image Success
			}else{
				return false; // Get Image Failed
			}
		}
		
	}
	// Timeout with a long beep
	LED_RED_ON;		beep(60);
	
	return false;
}
bool genChar(uchar bufIdx){
	unsigned char cnt = 0;
	while(cnt < TIMES_RESEND){
		cnt++;
		sendCmd_GenChar(bufIdx);
		
		if(recvRxData(TIMES_TIMEOUT) > 0){
			
			if(rxData[9] == SUCCESS){
				return true;
			}else if(rxData[9] == ERROR_PACK){
				continue;	// if package error then send again
			}else{		
				return false; // Generate Character Failed
			}
			
		}
	}
	// Timeout with a long beep
	LED_RED_ON;		beep(60);
		
	return false;
}
int searchChar(uchar bufIdx){
	unsigned char cnt = 0;
	while(cnt < TIMES_RESEND){
		cnt++;
		sendCmd_SearchChar(bufIdx);
		
		if(recvRxData(TIMES_TIMEOUT) > 0){
			
			if(rxData[9] == SUCCESS){
				return ((rxData[10] << 8) + rxData[11]);
			}else if(rxData[9] == ERROR_PACK){
				continue;	// if package error then send again
			}else{		
				return -1;	// search character failed
			}
			
		}
		
	}
	// Timeout with a long beep
	LED_RED_ON;		beep(60);
	
	return -1;
	
}
int getCharCount(){
	unsigned char cnt = 0;
	while(cnt < TIMES_GET_COUNT){
		cnt++;
		sendCmd_GetCharCount();
		
		if(recvRxData(10) > 0){
			if(rxData[9] == SUCCESS){
				return ((rxData[10] << 8) + rxData[11]);
			}else{
				return -1; // failed in get character count
			}
		}
	}
	// Timeout with a long beep
	LED_RED_ON;		beep(60);
	
	return -1;
}
bool matchChar(){
	unsigned char cnt = 0;
	while(cnt < TIMES_RESEND){
		cnt++;
		sendCmd_MatchChar();
		
		if(recvRxData(TIMES_TIMEOUT) > 0){
			
			if(rxData[9] == SUCCESS){
				return true;
			}else if(rxData[9] == ERROR_PACK){
				continue;	// if package error then send again
			}else{		
				return false;
			}
			
		}
	}
	// Timeout with a long beep
	LED_RED_ON;		beep(60);
	
	return false;
}
bool mergeChar(){
	unsigned char cnt = 0;
	while(cnt < TIMES_RESEND){
		cnt++;
		sendCmd_MergeChar();
		
		if(recvRxData(TIMES_TIMEOUT) > 0){
			
			if(rxData[9] == SUCCESS){
				return true;
			}else if(rxData[9] == ERROR_PACK){
				continue;	// if package error then send again
			}else{		
				return false;
			}
			
		}
	}
	// Timeout with a long beep
	LED_RED_ON;		beep(60);
	
	return false;
	
}
bool storeChar(uchar bufIdx, uint tarIdx){
	unsigned char cnt = 0;
	while(cnt < TIMES_RESEND){
		cnt++;
		sendCmd_StoreChar(bufIdx, tarIdx);
		
		if(recvRxData(TIMES_TIMEOUT) > 0){
			
			if(rxData[9] == SUCCESS){
				return true;
			}else if(rxData[9] == ERROR_PACK){
				continue;	// if package error then send again
			}else{		
				return false;
			}
			
		}
	}
	// Timeout with a long beep
	LED_RED_ON;		beep(60);
	
	return false;
}

// ---------- Send Command Function ----------
void sendCmd_GetImage(){
	// EF 01,FF FF FF FF,01,00 03,01,00 05 
	uchar txLen = 12;
	txData[7]  = 0x00;			// Length1 (MSB) 
	txData[8]  = txLen-9;		// Length2 (LSB) (Count of Data to Sum)
	txData[9]  = 0x01;			// Command Code (01:GetImage)
	
	txData[txLen-2] = 0x00;		// Sum1 (MSB)
	txData[txLen-1] = 0x05;		// Sum2 (LSB)
	
	sendBytes(txData, txLen);
}
void sendCmd_GenChar(uchar bufIdx){
	// EF 01 FF FF FF FF 01 00 04 02 01 00 08 (Index=1)
	uchar txLen = 13;
	if(1 > bufIdx || bufIdx > 2)
		bufIdx = 1;
		
	
	txData[7]  = 0x00;			// Length1 (MSB) 
	txData[8]  = txLen-9;		// Length2 (LSB) (Count of Data to Sum)
	txData[9]  = 0x02;			// Command Code (02:Generate Characteristic)
	txData[10] = bufIdx;		// Destination index of buffer
	
	txData[txLen-2] = 0x00;						// Sum1 (MSB)
	txData[txLen-1] = 0x07 + bufIdx;	// Sum2 (LSB)
	sendBytes(txData, txLen);
}
void sendCmd_SearchChar(uchar bufIdx){
	// EF 01 FF FF FF FF 01 00 08 04 01 00 00 06 A0 00 B4
	uint sum = 0;
	uchar txLen = 17;
	if(1 > bufIdx || bufIdx > 2)
		bufIdx = 1;
	
	
	txData[7]  = 0x00;			// Length1 (MSB) 
	txData[8]  = txLen-9;		// Length2 (LSB) (Count of Data to Sum)
	txData[9]  = 0x04;			// Command Code (04:Search Characteristic)
	txData[10] = bufIdx;		// Destination index of buffer
	txData[11] = 0x00;		// Start Index (MSB)
	txData[12] = 0x00;		// Start Index (LSB)
	txData[13] = FINGER_LIMIT >> 8;			// Sreach Count (MSB)
	txData[14] = FINGER_LIMIT & (0xFF);	// Sreach Count (LSB)
	
	sum = calcSum(txData, txLen);
	txData[txLen-2] = sum >> 8;		// Sum1 (MSB)
	txData[txLen-1] = sum & 0xFF;	// Sum2 (LSB)
	sendBytes(txData, txLen);
}
void sendCmd_GetCharCount(){
	// EF 01 FF FF FF FF 01 00 03 1D 00 21 
	uchar txLen = 12;
	txData[7]  = 0x00;			// Length1 (MSB) 
	txData[8]  = txLen-9;		// Length2 (LSB) (Count of Data to Sum)
	txData[9]  = 0x1D;			// Command Code (1D:Request Stored)
	
	txData[txLen-2] = 0x00;		// Sum1 (MSB)
	txData[txLen-1] = 0x21;		// Sum2 (LSB)
	
	sendBytes(txData, txLen);
}
void sendCmd_MatchChar(){
	// EF 01 FF FF FF FF 01 00 03 03 00 07
	uchar txLen = 12;
	txData[7]  = 0x00;			// Length1 (MSB) 
	txData[8]  = txLen-9;		// Length2 (LSB) (Count of Data to Sum)
	txData[9]  = 0x03;			// Command Code (03:Compare buf1&buf2)
	
	txData[txLen-2] = 0x00;		// Sum1 (MSB)
	txData[txLen-1] = 0x07;		// Sum2 (LSB)
	
	sendBytes(txData, txLen);
}
void sendCmd_MergeChar(){
	// EF 01 FF FF FF FF 01 00 03 05 00 09
	uchar txLen = 12;
	txData[7]  = 0x00;			// Length1 (MSB) 
	txData[8]  = txLen-9;		// Length2 (LSB) (Count of Data to Sum)
	txData[9]  = 0x05;			// Command Code (05:Merge buf1&buf2)
	
	txData[txLen-2] = 0x00;		// Sum1 (MSB)
	txData[txLen-1] = 0x09;		// Sum2 (LSB)
	
	sendBytes(txData, txLen);
}
void sendCmd_StoreChar(uchar bufIdx, uint tarIdx){
	// EF 01 FF FF FF FF 01 00 06 06 02 00 88 00 97 (buf2 to 0x88)
	uint sum = 0;
	uchar txLen = 15;
	if(1 > bufIdx || bufIdx > 2)
		bufIdx = 1;
	
	txData[7]  = 0x00;			// Length1 (MSB) 
	txData[8]  = txLen-9;		// Length2 (LSB) (Count of Data to Sum)
	txData[9]  = 0x06;			// Command Code (06:Store Characteristic)
	txData[10] = bufIdx;		// Source buffer
	txData[11] = tarIdx >> 8;			// Destination Index (MSB)
	txData[12] = tarIdx & (0xFF);	// Destination Index (LSB)
	
	sum = calcSum(txData, txLen);
	txData[txLen-2] = sum >> 8;		// Sum1 (MSB)
	txData[txLen-1] = sum & 0xFF;	// Sum2 (LSB)
	sendBytes(txData, txLen);
}


uchar recvRxData(uchar TimeOutCnt){
	uchar len = 0;
	uchar cnt = 0;
	while (cnt < TimeOutCnt){
		cnt++;
		delay10ms();
		
		len = scanRxBuffer();
		if(len > 0){		// Buffer have data
			// ------ Debug ------ (Receive Time)
			//sendByte(cnt);		// Receive Data Time
			//sendByte(0xBB);
			// -------------------
			return len;
		}
	}

	
	return 0;
}
uchar scanRxBuffer(){
	uchar idx = 0;
	uchar len = 0;
	for(idx=0 ; idx<RX_INDEX_COUNT ; idx++){
		if(rxFlag[idx] > 0){
			len = rxFlag[idx];
			memcpy(rxBuf[idx], rxData, len);
			
			// ------ Debug ------ (Receive Data)
			//rxData[0] = 0x88;
			//sendBytes(rxData, len);
			// -------------------
			
			rxFlag[idx] = 0;
			return len;
		}
	}
	return 0;
}


uint calcSum(uchar *data, uchar dataLen){
	uint sum = 0;
	uint i = 0;
	for(i=6 ; i<dataLen-2 ; i++){
		sum += data[i];
	}
	return sum;
}
void memcpy(uchar *src, uchar *dest, uchar len){
	while(len--)
		*(dest++) = *(src++);
}
void errorHandle(uchar beepTimes){
	LED_BLUE_OFF;
	LED_GREEN_OFF;
	LED_RED_ON;
	while(beepTimes--){
		beep(20);
	}
	LED_RED_OFF;
	reset_rxBuffer();
	touch_flag = false;
}

/*void beep_100ms(uchar time){
	// ACTIVE_BUZZER
	BEEP_ON;		// Beep (PC3) Set Low
	delay100ms(time);
	BEEP_OFF;		// Beep (PC3) Set High
	delay10ms();
	delay10ms();
	delay10ms();
}
*/
void beep(uchar time_10ms){
	uchar i = 0;
	uchar j = 0;
	
#if defined(PASSIVE_BUZZER)
	// Passive Beep	
	for (i=0 ; i<time_10ms ; i++){		
		for (j=0 ; j<10 ; j++){	// ~10ms.
			BEEP_ON;			delay250us();
			BEEP_OFF;			delay250us();
			BEEP_ON;			delay250us();
			BEEP_OFF;			delay250us();
		}
	}
	
#elif defined(ACTIVE_BUZZER)
	// Active Beep
	
	BEEP_ON;		// Beep (PC3) Set Low
	for (j=0 ; j<time_10ms ; j++){	// ~10ms.
		delay10ms();
	}
	BEEP_OFF;		// Beep (PC3) Set High
	
#else
	return;
#endif
	
	delay10ms();
	delay10ms();
	delay10ms();
	
}
void emergency_alert(void){
	uchar i = 0;
	uchar j = 0;
	
	LED_BLUE_OFF;
	LED_GREEN_OFF;
	LED_RED_ON;
	idle_flag = false;		// working now, not idle
	
	for (i=0;i<30;i++){		// 30*3sec = 90 sec.
		for (j=0;j<17;j++){	// 170ms*17 ~= 3 sec. (j<17)
			
			beep(6);
			BEEP_OFF;
			
			delay10ms();
			delay100ms(1);
					
			idle_flag = false;		// working now, not idle
		}
	}
		LED_RED_OFF;
		//errorCount = 0;
}


void LedBlink_Green(){
	LED_GREEN_REV;
	delay10ms();
	delay10ms();
	LED_GREEN_REV;
}
void LedBlink_Blue(){
	LED_BLUE_REV;
	delay10ms();
	delay10ms();
	LED_BLUE_REV;
}
void change_led(uchar led){
	CLEAR_LED;
	switch(led){
		case LED_GREEN:		LED_GREEN_ON;		break;
		case LED_BLUE:		LED_BLUE_ON;		break;
		case LED_RED:			LED_RED_ON;			break;
	}
}
void change_halt_time(uint halt_time){
	TIM2_ARRH = (uchar)(halt_time >> 8);	// AutoReload Value (MSB)
	TIM2_ARRL = (uchar)(halt_time);		  	// AutoReload Value (LSB)
}

void delay250us(){
	unsigned int i = 0;
	_asm("nop");
	_asm("nop");
	_asm("nop");
	_asm("nop");
	_asm("nop");
	for(i=0 ; i<DELAY_BASE_100US ; i++){
		_asm("nop");
		_asm("nop");
		_asm("nop");
		_asm("nop");
	}
}
void delay10ms(){
	unsigned int i = 0;
	_asm("nop");
	_asm("nop");
	_asm("nop");
	_asm("nop");
	_asm("nop");
	for(i=0 ; i<DELAY_BASE ; i++){
		_asm("nop");
		_asm("nop");
		_asm("nop");
		_asm("nop");
	}
}
void delay100ms(unsigned char cnt){
	unsigned char clk1 = 0;
	unsigned char clk2 = 0;
	for(clk1=0 ; clk1<cnt ; clk1++){
		for(clk2=0 ; clk2<10 ; clk2++){
			delay10ms();
		}
	}
}


void sendByte(char ch){
	while( (UART1_SR & 0x80)==0x00 );
	UART1_DR=ch;
}
void sendBytes(char *ch, uint len){
	while(len--)
		sendByte( *(ch++) );
	// ------ Debug ------ (Data Tail)
	//sendByte(0xBB);
	// -------------------
}

