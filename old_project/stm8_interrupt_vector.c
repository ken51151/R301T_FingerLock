/*	BASIC INTERRUPT VECTOR TABLE FOR STM8 devices
 *	Copyright (c) 2007 STMicroelectronics
 */

#include <iostm8s103.h>
#include "def.h"

typedef void @far (*interrupt_handler_t)(void);

struct interrupt_vector {
	unsigned char interrupt_instruction;
	interrupt_handler_t interrupt_handler;
};

@far @interrupt void NonHandledInterrupt (void)
{
	/* in order to detect unexpected events during development, 
	   it is recommended to set a breakpoint on the following instruction
	*/
	return;
}

extern unsigned char rxBuf[RX_INDEX_COUNT][RX_CMD_LEN];		// Data Buffer
extern unsigned char rxLen[RX_INDEX_COUNT];			// Data Length
extern unsigned char rxFlag[RX_INDEX_COUNT];		// Data exist or not

extern void init_clock(void);
extern void init_gpio(void);
extern void init_uart1(void);
extern void init_timer(void);
extern void deinit_all(void);

unsigned char rxByte = 0;
unsigned char rxIdx = 0;
unsigned int rxPackLen = 0;

unsigned char halt_now = false;

@far @interrupt void UART1_Rx_IRQHandler (void)
{	
	/* receive */
	//unsigned int len = rxLen[rxIdx];
	
	if(UART1_SR & 0x20){
		UART1_SR &= ~0x20;
		
		rxByte = UART1_DR;
		
		if(rxLen[rxIdx] < 2){
			// Header Data
			if((rxLen[rxIdx]==0) && (rxByte==0xEF) || 
			   (rxLen[rxIdx]==1) && (rxByte==0x01) ){
				// Header1&2, save byte
				rxBuf[rxIdx][rxLen[rxIdx]++] = rxByte;
				
			}else{
				// Header Error, Reset data
				rxLen[rxIdx] = 0;
			}
		}else{
			
			// After Header Data
			rxBuf[rxIdx][rxLen[rxIdx]++] = rxByte;
			
			if(rxLen[rxIdx] == 9){
				// read done Length data
				rxPackLen = ((rxBuf[rxIdx][7] << 8) | rxBuf[rxIdx][8]) +9;
				
			}else if(rxLen[rxIdx] < 9){
				// Do nothing
				
			}else if(rxLen[rxIdx] >= rxPackLen){
				// Reach Package Length, finish this command
								
				rxFlag[rxIdx] = rxLen[rxIdx];
				rxIdx = (++rxIdx) % RX_INDEX_COUNT;
				rxLen[rxIdx] = 0;
				rxPackLen = 0;
				
			}else if(rxLen[rxIdx] >= RX_CMD_LEN){
				// length out of index, discord the command
				rxIdx = (++rxIdx) % RX_INDEX_COUNT;
				rxLen[rxIdx] = 0;
				rxPackLen = 0;
			}
			
		}
		
	}
	return;
}

unsigned char touch_flag = false;
@far @interrupt void PortB_Ext_IRQHandler (void){
	if(!TOUCH_PIN){			// Touch Pin = Low (Finger Exist)
		touch_flag = true;
		if(halt_now){			// Wake-up form halt
			halt_now = false;
			WWDG_CR = 0x80;		// WatchDog Enable (Reset STM8)
			//init_clock();			// initial Clock
			//init_gpio();			// initial GPIO
			//init_uart1();			// initial UART1
			//init_timer();			// initial timer
		}
	}
	return;
}

unsigned char idle_flag = false;
@far @interrupt void Timer2_Overflow (void){
	clrbit(TIM2_SR1, 0);		// Clear Trigger&Update Flag
	
	if(idle_flag){
		deinit_all();
		halt_now = true;
		_asm("halt\n");		// Halt Mode
	}else{
		idle_flag = true;
	}
	
	return;
}

// !!! Timer4 not using in this project
static unsigned int Tcount = 0;
@far @interrupt void Timer4_Overflow (void){
	// Interval: 1ms (16MHz)
	if(Tcount < 2000)
		Tcount++;
	else{
		revbit(PB_ODR, 5);	// Test LED rev
		Tcount = 0;
	}
	TIM4_SR = 0x00;				// Clear Trigger&Update Flag
	return;
}
extern void _stext();     /* startup routine */

struct interrupt_vector const _vectab[] = {
	{0x82, (interrupt_handler_t)_stext}, /* reset */
	{0x82, NonHandledInterrupt},  /* TRAP  */
	{0x82, NonHandledInterrupt},  /* irq0  */
	{0x82, NonHandledInterrupt},  /* irq1  */
	{0x82, NonHandledInterrupt},  /* irq2  */
	{0x82, NonHandledInterrupt},  /* Port A external interrupts  */
	{0x82, PortB_Ext_IRQHandler}, /* Port B external interrupts  */
	{0x82, NonHandledInterrupt},  /* Port C external interrupts  */
	{0x82, PortB_Ext_IRQHandler}, /* Port D external interrupts  */
	{0x82, NonHandledInterrupt},  /* Port E external interrupts  */
	{0x82, NonHandledInterrupt},  /* irq8  */
	{0x82, NonHandledInterrupt},  /* irq9  */
	{0x82, NonHandledInterrupt},  /* irq10 */
	{0x82, NonHandledInterrupt},  /* irq11 */
	{0x82, NonHandledInterrupt},  /* irq12 */
	{0x82, Timer2_Overflow}, 			/* TIM2 update/overflow */
	{0x82, NonHandledInterrupt},  /* irq14 */
	{0x82, NonHandledInterrupt},  /* irq15 */
	{0x82, NonHandledInterrupt},  /* irq16 */
	{0x82, NonHandledInterrupt},  /* irq17 */
	{0x82, UART1_Rx_IRQHandler},  /* Receive register DATA FULL */
	{0x82, NonHandledInterrupt},  /* irq19 */
	{0x82, NonHandledInterrupt},  /* irq20 */
	{0x82, NonHandledInterrupt},  /* irq21 */
	{0x82, NonHandledInterrupt},  /* irq22 */
	{0x82, Timer4_Overflow}, 			/* TIM4 update/overflow */
	{0x82, NonHandledInterrupt},  /* irq24 */
	{0x82, NonHandledInterrupt},  /* irq25 */
	{0x82, NonHandledInterrupt},  /* irq26 */
	{0x82, NonHandledInterrupt},  /* irq27 */
	{0x82, NonHandledInterrupt},  /* irq28 */
	{0x82, NonHandledInterrupt},  /* irq29 */
	
};
