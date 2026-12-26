   1                     ; C Compiler for STM8 (COSMIC Software)
   2                     ; Parser V4.11.13 - 05 Feb 2019
   3                     ; Generator (Limited) V4.4.9 - 06 Feb 2019
2172                     .const:	section	.text
2173  0000               _HALT_DELAY:
2174  0000 0b71          	dc.w	2929
2272                     ; 90 main()
2272                     ; 91 {
2274                     .text:	section	.text,new
2275  0000               _main:
2277  0000 5206          	subw	sp,#6
2278       00000006      OFST:	set	6
2281                     ; 92 	uint cnt = 0;
2283                     ; 93 	uchar tarBuf = 1;
2285                     ; 94 	int sreachIndex = 0;
2287                     ; 95 	int fingerCount = 0;
2289                     ; 96 	bool firstTime = true;	
2291                     ; 102 	init_clock();			// initial internal clock
2293  0002 cd0000        	call	_init_clock
2295                     ; 103 	init_gpio();			// initial GPIO
2297  0005 cd0000        	call	_init_gpio
2299                     ; 104 	init_uart1();			// initial UART1
2301  0008 cd0000        	call	_init_uart1
2303                     ; 105 	init_timer();			// initial timer
2305  000b cd0000        	call	_init_timer
2307                     ; 106 	init_buffer();		// initial Buffer
2309  000e cd0000        	call	_init_buffer
2311                     ; 108 	delay100ms(2);		// Waiting for Finger Module Start-up
2313  0011 a602          	ld	a,#2
2314  0013 cd0000        	call	_delay100ms
2316                     ; 109 	_asm("rim\n");		// Enable Global Interrupt
2319  0016 9a            rim
2321                     ; 111 	if(!TOUCH_PIN){		// Finger exist
2323  0017 c65006        	ld	a,_PB_IDR
2324  001a a520          	bcp	a,#32
2325  001c 2604          	jrne	L5741
2326                     ; 112 		touch_flag = true;
2328  001e 35010000      	mov	_touch_flag,#1
2329  0022               L5741:
2330                     ; 117 		LED_GREEN_ON;
2332  0022 721d500a      	bres	_PC_ODR,#6
2333                     ; 118 		idle_flag = false;		// working now, not idle
2335  0026 3f00          	clr	_idle_flag
2337  0028 2001          	jra	L5051
2338  002a               L1051:
2339                     ; 124 		while(!touch_flag){ _asm("wfi\n"); }
2342  002a 8f            wfi
2344  002b               L5051:
2347  002b 3d00          	tnz	_touch_flag
2348  002d 27fb          	jreq	L1051
2349                     ; 126 		idle_flag = false;		// working now, not idle
2351  002f 3f00          	clr	_idle_flag
2352                     ; 128 		if(!getImage()){
2354  0031 cd0000        	call	_getImage
2356  0034 4d            	tnz	a
2357  0035 2607          	jrne	L1151
2358                     ; 129 			errorHandle(1);
2360  0037 a601          	ld	a,#1
2361  0039 cd0000        	call	_errorHandle
2363                     ; 130 			continue;
2365  003c 20e4          	jra	L5741
2366  003e               L1151:
2367                     ; 132 		LedBlink_Green();
2369  003e cd0000        	call	_LedBlink_Green
2371                     ; 134 		if(!genChar(1)){
2373  0041 a601          	ld	a,#1
2374  0043 cd0000        	call	_genChar
2376  0046 4d            	tnz	a
2377  0047 2607          	jrne	L3151
2378                     ; 135 			errorHandle(2);
2380  0049 a602          	ld	a,#2
2381  004b cd0000        	call	_errorHandle
2383                     ; 136 			continue;
2385  004e 20d2          	jra	L5741
2386  0050               L3151:
2387                     ; 138 		LedBlink_Green();
2389  0050 cd0000        	call	_LedBlink_Green
2391                     ; 140 		sreachIndex = serachChar(1);
2393  0053 a601          	ld	a,#1
2394  0055 cd0000        	call	_serachChar
2396  0058 1f05          	ldw	(OFST-1,sp),x
2398                     ; 141 		if(sreachIndex < 0){
2400  005a 9c            	rvf
2401  005b 1e05          	ldw	x,(OFST-1,sp)
2402  005d 2e07          	jrsge	L5151
2403                     ; 142 			errorHandle(3);
2405  005f a603          	ld	a,#3
2406  0061 cd0000        	call	_errorHandle
2408                     ; 143 			continue;
2410  0064 20bc          	jra	L5741
2411  0066               L5151:
2412                     ; 145 		LedBlink_Green();
2414  0066 cd0000        	call	_LedBlink_Green
2416                     ; 148 		LED_GREEN_ON;
2418  0069 721d500a      	bres	_PC_ODR,#6
2419                     ; 149 		BEEP_ON;
2421  006d 7219500a      	bres	_PC_ODR,#4
2422                     ; 150 		RELAY_ON;
2424  0071 7216500a      	bset	_PC_ODR,#3
2425                     ; 151 		delay100ms(3);
2427  0075 a603          	ld	a,#3
2428  0077 cd0000        	call	_delay100ms
2430                     ; 152 		RELAY_OFF;
2432  007a 7217500a      	bres	_PC_ODR,#3
2433                     ; 153 		delay100ms(5);
2435  007e a605          	ld	a,#5
2436  0080 cd0000        	call	_delay100ms
2438                     ; 154 		BEEP_OFF;
2440  0083 7218500a      	bset	_PC_ODR,#4
2441                     ; 155 		touch_flag = false;
2443  0087 3f00          	clr	_touch_flag
2444                     ; 158 		if(sreachIndex != MASTER_INDEX)
2446  0089 1e05          	ldw	x,(OFST-1,sp)
2447  008b 2695          	jrne	L5741
2448                     ; 159 			continue;		// Normal Finger, only open door
2450                     ; 163 		LED_GREEN_OFF;
2452  008d 721c500a      	bset	_PC_ODR,#6
2453                     ; 164 		LED_BLUE_ON;		delay100ms(1);		LED_BLUE_OFF;
2455  0091 721f500a      	bres	_PC_ODR,#7
2458  0095 a601          	ld	a,#1
2459  0097 cd0000        	call	_delay100ms
2463  009a 721e500a      	bset	_PC_ODR,#7
2464                     ; 166 		fingerCount = getCharCount();
2466  009e cd0000        	call	_getCharCount
2468  00a1 1f05          	ldw	(OFST-1,sp),x
2470                     ; 167 		if(fingerCount < 0 || fingerCount > FINGER_LIMIT){
2472  00a3 9c            	rvf
2473  00a4 1e05          	ldw	x,(OFST-1,sp)
2474  00a6 2f08          	jrslt	L3251
2476  00a8 9c            	rvf
2477  00a9 1e05          	ldw	x,(OFST-1,sp)
2478  00ab a306a1        	cpw	x,#1697
2479  00ae 2f09          	jrslt	L1251
2480  00b0               L3251:
2481                     ; 168 			errorHandle(4);
2483  00b0 a604          	ld	a,#4
2484  00b2 cd0000        	call	_errorHandle
2486                     ; 169 			continue;
2488  00b5 ac220022      	jpf	L5741
2489  00b9               L1251:
2490                     ; 172 		tarBuf = 1;
2492  00b9 a601          	ld	a,#1
2493  00bb 6b01          	ld	(OFST-5,sp),a
2495                     ; 173 		firstTime = true;
2497  00bd a601          	ld	a,#1
2498  00bf 6b04          	ld	(OFST-2,sp),a
2500                     ; 174 		cnt = 0;
2502  00c1 5f            	clrw	x
2503  00c2 1f02          	ldw	(OFST-4,sp),x
2505  00c4               L5251:
2506                     ; 177 			LED_BLUE_ON;
2508  00c4 721f500a      	bres	_PC_ODR,#7
2509                     ; 178 			idle_flag = false;			// working now, not idle
2511  00c8 3f00          	clr	_idle_flag
2513  00ca 2001          	jra	L7351
2514  00cc               L3351:
2515                     ; 183 			while(!touch_flag){ _asm("wfi\n"); }
2518  00cc 8f            wfi
2520  00cd               L7351:
2523  00cd 3d00          	tnz	_touch_flag
2524  00cf 27fb          	jreq	L3351
2525                     ; 184 			idle_flag = false;			// working now, not idle
2527  00d1 3f00          	clr	_idle_flag
2528                     ; 186 			if(!getImage()){
2530  00d3 cd0000        	call	_getImage
2532  00d6 4d            	tnz	a
2533  00d7 260f          	jrne	L3451
2534                     ; 187 				errorHandle(1);
2536  00d9 a601          	ld	a,#1
2537  00db cd0000        	call	_errorHandle
2539                     ; 188 				if(firstTime){
2541  00de 0d04          	tnz	(OFST-2,sp)
2542  00e0 2750          	jreq	L7251
2543                     ; 189 					LED_BLUE_OFF;
2545  00e2 721e500a      	bset	_PC_ODR,#7
2546                     ; 190 					break;							// Cancel Add Function
2548  00e6 2051          	jra	L1351
2549  00e8               L3451:
2550                     ; 194 			LedBlink_Blue();
2552  00e8 cd0000        	call	_LedBlink_Blue
2554                     ; 196 			if(!genChar(tarBuf)){
2556  00eb 7b01          	ld	a,(OFST-5,sp)
2557  00ed cd0000        	call	_genChar
2559  00f0 4d            	tnz	a
2560  00f1 2607          	jrne	L7451
2561                     ; 197 				errorHandle(2);
2563  00f3 a602          	ld	a,#2
2564  00f5 cd0000        	call	_errorHandle
2566                     ; 198 				continue;
2568  00f8 2038          	jra	L7251
2569  00fa               L7451:
2570                     ; 200 			LedBlink_Blue();
2572  00fa cd0000        	call	_LedBlink_Blue
2574                     ; 203 			if(!firstTime){
2576  00fd 0d04          	tnz	(OFST-2,sp)
2577  00ff 261d          	jrne	L1551
2578                     ; 204 				if(!matchChar()){
2580  0101 cd0000        	call	_matchChar
2582  0104 4d            	tnz	a
2583  0105 2607          	jrne	L3551
2584                     ; 205 					errorHandle(3);
2586  0107 a603          	ld	a,#3
2587  0109 cd0000        	call	_errorHandle
2589                     ; 206 					continue;
2591  010c 2024          	jra	L7251
2592  010e               L3551:
2593                     ; 208 				LedBlink_Blue();
2595  010e cd0000        	call	_LedBlink_Blue
2597                     ; 210 				if(!mergeChar()){
2599  0111 cd0000        	call	_mergeChar
2601  0114 4d            	tnz	a
2602  0115 2607          	jrne	L1551
2603                     ; 211 					errorHandle(4);
2605  0117 a604          	ld	a,#4
2606  0119 cd0000        	call	_errorHandle
2608                     ; 212 					continue;
2610  011c 2014          	jra	L7251
2611  011e               L1551:
2612                     ; 215 			cnt++;
2614  011e 1e02          	ldw	x,(OFST-4,sp)
2615  0120 1c0001        	addw	x,#1
2616  0123 1f02          	ldw	(OFST-4,sp),x
2618                     ; 216 			beep(1);
2620  0125 a601          	ld	a,#1
2621  0127 cd0000        	call	_beep
2623                     ; 217 			tarBuf = 2;
2625  012a a602          	ld	a,#2
2626  012c 6b01          	ld	(OFST-5,sp),a
2628                     ; 218 			firstTime = false;
2630  012e 0f04          	clr	(OFST-2,sp)
2632                     ; 219 			touch_flag = false;
2634  0130 3f00          	clr	_touch_flag
2635  0132               L7251:
2636                     ; 175 		while(cnt < TIMES_MERGE){
2638  0132 1e02          	ldw	x,(OFST-4,sp)
2639  0134 a3000f        	cpw	x,#15
2640  0137 258b          	jrult	L5251
2641  0139               L1351:
2642                     ; 222 		if(!firstTime && cnt >= TIMES_MERGE){
2644  0139 0d04          	tnz	(OFST-2,sp)
2645  013b 2627          	jrne	L7551
2647  013d 1e02          	ldw	x,(OFST-4,sp)
2648  013f a3000f        	cpw	x,#15
2649  0142 2520          	jrult	L7551
2650                     ; 223 			if(!storeChar(1, fingerCount)){
2652  0144 1e05          	ldw	x,(OFST-1,sp)
2653  0146 89            	pushw	x
2654  0147 a601          	ld	a,#1
2655  0149 cd0000        	call	_storeChar
2657  014c 85            	popw	x
2658  014d 4d            	tnz	a
2659  014e 2605          	jrne	L1651
2660                     ; 224 				errorHandle(5);
2662  0150 a605          	ld	a,#5
2663  0152 cd0000        	call	_errorHandle
2665  0155               L1651:
2666                     ; 227 			LED_BLUE_ON;		beep(15);		LED_BLUE_OFF;
2668  0155 721f500a      	bres	_PC_ODR,#7
2671  0159 a60f          	ld	a,#15
2672  015b cd0000        	call	_beep
2676  015e 721e500a      	bset	_PC_ODR,#7
2677                     ; 228 			touch_flag = false;
2679  0162 3f00          	clr	_touch_flag
2680  0164               L7551:
2681                     ; 230 		LED_BLUE_OFF;
2683  0164 721e500a      	bset	_PC_ODR,#7
2685  0168 ac220022      	jpf	L5741
2714                     ; 235 void init_clock(){	
2715                     .text:	section	.text,new
2716  0000               _init_clock:
2720                     ; 236 	CLK_ICKCR=0x00;			// Reset the Internal Clock Register.
2722  0000 725f50c0      	clr	_CLK_ICKCR
2723                     ; 237 	CLK_ECKCR=0x00;			// Disable external Clock
2725  0004 725f50c1      	clr	_CLK_ECKCR
2726                     ; 238 	CLK_CKDIVR=0x00;		// Internal Divider = 16M /1
2728  0008 725f50c6      	clr	_CLK_CKDIVR
2729                     ; 240 	CLK_SWR=0xE1;				// Use HSI as the clock source.		
2731  000c 35e150c4      	mov	_CLK_SWR,#225
2732                     ; 243 	CLK_PCKENR1 = 0x00;  	// Disable All Peripheral clock
2734  0010 725f50c7      	clr	_CLK_PCKENR1
2735                     ; 244 	CLK_PCKENR2 = 0x00;		// Disable All Peripheral clock
2737  0014 725f50ca      	clr	_CLK_PCKENR2
2738                     ; 245 }
2741  0018 81            	ret
2781                     ; 246 void init_gpio(){
2782                     .text:	section	.text,new
2783  0000               _init_gpio:
2787                     ; 247 	PA_DDR = 0xFF;		// output
2789  0000 35ff5002      	mov	_PA_DDR,#255
2790                     ; 248 	PB_DDR = 0xFF;		// 
2792  0004 35ff5007      	mov	_PB_DDR,#255
2793                     ; 249 	PC_DDR = 0xFF;		// 
2795  0008 35ff500c      	mov	_PC_DDR,#255
2796                     ; 250 	PD_DDR = 0xFF;		// 
2798  000c 35ff5011      	mov	_PD_DDR,#255
2799                     ; 251 	PA_CR1 = 0xFF;		// push-pull
2801  0010 35ff5003      	mov	_PA_CR1,#255
2802                     ; 252 	PB_CR1 = 0xFF;		// 
2804  0014 35ff5008      	mov	_PB_CR1,#255
2805                     ; 253 	PC_CR1 = 0xFF;		// 
2807  0018 35ff500d      	mov	_PC_CR1,#255
2808                     ; 254 	PD_CR1 = 0xFF;		// 
2810  001c 35ff5012      	mov	_PD_CR1,#255
2811                     ; 255 	PA_CR2 = 0;				// low spped mode
2813  0020 725f5004      	clr	_PA_CR2
2814                     ; 256 	PB_CR2 = 0;				// 
2816  0024 725f5009      	clr	_PB_CR2
2817                     ; 257 	PC_CR2 = 0;				// 
2819  0028 725f500e      	clr	_PC_CR2
2820                     ; 258 	PD_CR2 = 0;				// 
2822  002c 725f5013      	clr	_PD_CR2
2823                     ; 259 	PA_ODR = 0;				// output low
2825  0030 725f5000      	clr	_PA_ODR
2826                     ; 260 	PB_ODR = 0;				//
2828  0034 725f5005      	clr	_PB_ODR
2829                     ; 261 	PC_ODR = 0;				//
2831  0038 725f500a      	clr	_PC_ODR
2832                     ; 262 	PD_ODR = 0;				//
2834  003c 725f500f      	clr	_PD_ODR
2835                     ; 265 	setbit(PD_DDR, 1);	// set PD1 as output
2837  0040 72125011      	bset	_PD_DDR,#1
2838                     ; 266 	setbit(PD_CR1, 1);	// Set push-pull output
2840  0044 72125012      	bset	_PD_CR1,#1
2841                     ; 267 	clrbit(PD_CR2, 1);	// Output speed up to 2 MHz (Low-Speed)
2843  0048 72135013      	bres	_PD_CR2,#1
2844                     ; 268 	MCU_POWER_LOCK;	
2846  004c 7212500f      	bset	_PD_ODR,#1
2847                     ; 271 	setbit(PD_DDR, 2);	// set PD2 as output
2849  0050 72145011      	bset	_PD_DDR,#2
2850                     ; 272 	setbit(PD_CR1, 2);	// Set push-pull output
2852  0054 72145012      	bset	_PD_CR1,#2
2853                     ; 273 	clrbit(PD_CR2, 2);	// Output speed up to 2 MHz (Low-Speed)
2855  0058 72155013      	bres	_PD_CR2,#2
2856                     ; 274 	FINGER_POWER_ON;
2858  005c 7214500f      	bset	_PD_ODR,#2
2859                     ; 287 	clrbit(PB_DDR, 5);	// set PB5 as input
2861  0060 721b5007      	bres	_PB_DDR,#5
2862                     ; 289 	setbit(PB_CR1, 5);	// input with pull-up
2864  0064 721a5008      	bset	_PB_CR1,#5
2865                     ; 291 	setbit(PB_CR2, 5);	// External interrupt enable
2867  0068 721a5009      	bset	_PB_CR2,#5
2868                     ; 292 	EXTI_CR1 = 0b00001000;		// Port B external interrupt Falling edge only
2870  006c 350850a0      	mov	_EXTI_CR1,#8
2871                     ; 306 	setbit(PC_DDR, 3);	// Set PC4 as output
2873  0070 7216500c      	bset	_PC_DDR,#3
2874                     ; 307 	setbit(PC_CR1, 3);	// Set push-pull output
2876  0074 7216500d      	bset	_PC_CR1,#3
2877                     ; 308 	clrbit(PC_CR2, 3);	// Output speed up to 2 MHz (Low-Speed)
2879  0078 7217500e      	bres	_PC_CR2,#3
2880                     ; 309 	RELAY_OFF;
2882  007c 7217500a      	bres	_PC_ODR,#3
2883                     ; 312 	setbit(PC_DDR, 4);	// set PC4 as output
2885  0080 7218500c      	bset	_PC_DDR,#4
2886                     ; 313 	setbit(PC_CR1, 4);	// Set push-pull output
2888  0084 7218500d      	bset	_PC_CR1,#4
2889                     ; 314 	clrbit(PC_CR2, 4);	// Output speed up to 2 MHz (Low-Speed)
2891  0088 7219500e      	bres	_PC_CR2,#4
2892                     ; 315 	BEEP_OFF;
2894  008c 7218500a      	bset	_PC_ODR,#4
2895                     ; 318 	setbit(PC_DDR, 5);	// set PC5 as output
2897  0090 721a500c      	bset	_PC_DDR,#5
2898                     ; 319 	setbit(PC_CR1, 5);	// Set push-pull output
2900  0094 721a500d      	bset	_PC_CR1,#5
2901                     ; 320 	clrbit(PC_CR2, 5);	// Output speed up to 2 MHz (Low-Speed)
2903  0098 721b500e      	bres	_PC_CR2,#5
2904                     ; 321 	LED_RED_OFF;
2906  009c 721a500a      	bset	_PC_ODR,#5
2907                     ; 324 	setbit(PC_DDR, 6);	// set PC6 as output
2909  00a0 721c500c      	bset	_PC_DDR,#6
2910                     ; 325 	setbit(PC_CR1, 6);	// Set push-pull output
2912  00a4 721c500d      	bset	_PC_CR1,#6
2913                     ; 326 	clrbit(PC_CR2, 6);	// Output speed up to 2 MHz (Low-Speed)
2915  00a8 721d500e      	bres	_PC_CR2,#6
2916                     ; 327 	LED_GREEN_OFF;
2918  00ac 721c500a      	bset	_PC_ODR,#6
2919                     ; 330 	setbit(PC_DDR, 7);	// set PC7 as output
2921  00b0 721e500c      	bset	_PC_DDR,#7
2922                     ; 331 	setbit(PC_CR1, 7);	// Set push-pull output
2924  00b4 721e500d      	bset	_PC_CR1,#7
2925                     ; 332 	clrbit(PC_CR2, 7);	// Output speed up to 2 MHz (Low-Speed)
2927  00b8 721f500e      	bres	_PC_CR2,#7
2928                     ; 333 	LED_BLUE_OFF;
2930  00bc 721e500a      	bset	_PC_ODR,#7
2931                     ; 335 }
2934  00c0 81            	ret
2963                     ; 336 void init_uart1(){
2964                     .text:	section	.text,new
2965  0000               _init_uart1:
2969                     ; 339 	setbit(CLK_PCKENR1, 3);		// Enable USART1 Clock
2971  0000 721650c7      	bset	_CLK_PCKENR1,#3
2972                     ; 341   UART1_CR1=0x00;
2974  0004 725f5234      	clr	_UART1_CR1
2975                     ; 342   UART1_CR2=0x00;
2977  0008 725f5235      	clr	_UART1_CR2
2978                     ; 343   UART1_CR3=0x00;
2980  000c 725f5236      	clr	_UART1_CR3
2981                     ; 353 	UART1_BRR2=0x06;		UART1_BRR1=0x11;		// 16MHz/57600  = 0x0116
2983  0010 35065233      	mov	_UART1_BRR2,#6
2986  0014 35115232      	mov	_UART1_BRR1,#17
2987                     ; 356 	UART1_CR2=0x2C;				// Enable Tx/Rx, Rx enable interrupt
2989  0018 352c5235      	mov	_UART1_CR2,#44
2990                     ; 358 }
2993  001c 81            	ret
3022                     ; 359 void init_timer(){
3023                     .text:	section	.text,new
3024  0000               _init_timer:
3028                     ; 362 	setbit(CLK_PCKENR1, 5);	// Enable Timer2 Clock
3030  0000 721a50c7      	bset	_CLK_PCKENR1,#5
3031                     ; 364 	TIM2_PSCR = 0x0E;				// Prescaler: 16384
3033  0004 350e530e      	mov	_TIM2_PSCR,#14
3034                     ; 365 	TIM2_ARRH = (uchar)(HALT_DELAY >> 8);	// AutoReload Value (MSB)
3036  0008 350b530f      	mov	_TIM2_ARRH,#11
3037                     ; 366 	TIM2_ARRL = (uchar)(HALT_DELAY);		  // AutoReload Value (LSB)
3039  000c 35715310      	mov	_TIM2_ARRL,#113
3040                     ; 367 	clrbit(TIM2_SR1, 0);		// Clear Trigger&Update Flag
3042  0010 72115304      	bres	_TIM2_SR1,#0
3043                     ; 383 }
3046  0014 81            	ret
3071                     ; 384 void init_buffer(){
3072                     .text:	section	.text,new
3073  0000               _init_buffer:
3077                     ; 386 	reset_rxBuffer();
3079  0000 cd0000        	call	_reset_rxBuffer
3081                     ; 388 	txData[0] = 0xEF;	// Header1
3083  0003 35ef0000      	mov	L5241_txData,#239
3084                     ; 389 	txData[1] = 0x01;	// Header2
3086  0007 35010001      	mov	L5241_txData+1,#1
3087                     ; 390 	txData[2] = 0xFF;	// Address1 (MSB)
3089  000b 35ff0002      	mov	L5241_txData+2,#255
3090                     ; 391 	txData[3] = 0xFF;	// Address2
3092  000f 35ff0003      	mov	L5241_txData+3,#255
3093                     ; 392 	txData[4] = 0xFF;	// Address3
3095  0013 35ff0004      	mov	L5241_txData+4,#255
3096                     ; 393 	txData[5] = 0xFF;	// Address4 (LSB)
3098  0017 35ff0005      	mov	L5241_txData+5,#255
3099                     ; 394 	txData[6] = 0x01;	// Package Type (1:Command Type)
3101  001b 35010006      	mov	L5241_txData+6,#1
3102                     ; 395 	txData[7] = 0x00;	// Length1 (MSB) 
3104  001f 3f07          	clr	L5241_txData+7
3105                     ; 396 	txData[8] = 0x00;	// Length2 (LSB) (Count of Data to Sum)
3107  0021 3f08          	clr	L5241_txData+8
3108                     ; 397 }
3111  0023 81            	ret
3147                     ; 398 void reset_rxBuffer(){
3148                     .text:	section	.text,new
3149  0000               _reset_rxBuffer:
3151  0000 89            	pushw	x
3152       00000002      OFST:	set	2
3155                     ; 399 	uint i = 0;
3157                     ; 400 	for(i=0 ; i<RX_INDEX_COUNT ; i++){
3159  0001 5f            	clrw	x
3160  0002 1f01          	ldw	(OFST-1,sp),x
3162  0004               L1561:
3163                     ; 401 		rxLen[i] = 0;
3165  0004 1e01          	ldw	x,(OFST-1,sp)
3166  0006 6f66          	clr	(_rxLen,x)
3167                     ; 402 		rxFlag[i] = 0;
3169  0008 1e01          	ldw	x,(OFST-1,sp)
3170  000a 6f64          	clr	(_rxFlag,x)
3171                     ; 400 	for(i=0 ; i<RX_INDEX_COUNT ; i++){
3173  000c 1e01          	ldw	x,(OFST-1,sp)
3174  000e 1c0001        	addw	x,#1
3175  0011 1f01          	ldw	(OFST-1,sp),x
3179  0013 1e01          	ldw	x,(OFST-1,sp)
3180  0015 a30002        	cpw	x,#2
3181  0018 25ea          	jrult	L1561
3182                     ; 404 }
3185  001a 85            	popw	x
3186  001b 81            	ret
3219                     ; 405 void deinit_all(){
3220                     .text:	section	.text,new
3221  0000               _deinit_all:
3225                     ; 406 	FINGER_POWER_OFF;
3227  0000 7215500f      	bres	_PD_ODR,#2
3228                     ; 407 	MCU_POWER_UNLOCK;
3230  0004 7213500f      	bres	_PD_ODR,#1
3231                     ; 408 	RELAY_OFF;
3233  0008 7217500a      	bres	_PC_ODR,#3
3234                     ; 409 	LED_RED_OFF;
3236  000c 721a500a      	bset	_PC_ODR,#5
3237                     ; 410 	LED_GREEN_OFF;
3239  0010 721c500a      	bset	_PC_ODR,#6
3240                     ; 411 	LED_BLUE_OFF;
3242  0014 721e500a      	bset	_PC_ODR,#7
3243                     ; 412 	BEEP_OFF;
3245  0018 7218500a      	bset	_PC_ODR,#4
3246                     ; 414 	CLK_PCKENR1 = 0x00;  	// Disable All Peripheral clock
3248  001c 725f50c7      	clr	_CLK_PCKENR1
3249                     ; 415 	CLK_PCKENR2 = 0x00;		// Disable All Peripheral clock
3251  0020 725f50ca      	clr	_CLK_PCKENR2
3252                     ; 417 	clrbit(TIM2_SR1, 0);	// Clear Trigger&Update Flag
3254  0024 72115304      	bres	_TIM2_SR1,#0
3255                     ; 418 	clrbit(TIM2_IER, 0);	// Disable Interrupt
3257  0028 72115303      	bres	_TIM2_IER,#0
3258                     ; 419 	clrbit(TIM2_CR1, 0);	// Disable Timer2
3260  002c 72115300      	bres	_TIM2_CR1,#0
3261                     ; 421 	UART1_CR2 = 0x00;  		// Disable Tx/Rx, Rx Disable interrupt
3263  0030 725f5235      	clr	_UART1_CR2
3264                     ; 423 	CLK_ICKCR=0x00;				// Reset the Internal Clock Register.
3266  0034 725f50c0      	clr	_CLK_ICKCR
3267                     ; 425 	CLK_SWR=0xD2;					// Use LSI as the clock source.
3269  0038 35d250c4      	mov	_CLK_SWR,#210
3270                     ; 437 }
3273  003c 81            	ret
3315                     ; 440 bool getImage(){
3316                     .text:	section	.text,new
3317  0000               _getImage:
3319  0000 88            	push	a
3320       00000001      OFST:	set	1
3323                     ; 441 	unsigned char cnt = 0;
3325  0001 0f01          	clr	(OFST+0,sp)
3327                     ; 442 	if(TOUCH_PIN)
3329  0003 c65006        	ld	a,_PB_IDR
3330  0006 a520          	bcp	a,#32
3331  0008 2704          	jreq	L5071
3332                     ; 443 		return false;
3334  000a 4f            	clr	a
3337  000b 5b01          	addw	sp,#1
3338  000d 81            	ret
3339  000e               L5071:
3340                     ; 445 	delay100ms(1);
3342  000e a601          	ld	a,#1
3343  0010 cd0000        	call	_delay100ms
3345                     ; 446 	delay10ms();
3347  0013 cd0000        	call	_delay10ms
3349                     ; 447 	delay10ms();
3351  0016 cd0000        	call	_delay10ms
3353                     ; 448 	delay10ms();
3355  0019 cd0000        	call	_delay10ms
3357                     ; 449 	delay10ms();
3359  001c cd0000        	call	_delay10ms
3362  001f 2021          	jra	L1171
3363  0021               L7071:
3364                     ; 452 		if(TOUCH_PIN)		// touch pin not active
3366  0021 c65006        	ld	a,_PB_IDR
3367  0024 a520          	bcp	a,#32
3368  0026 2704          	jreq	L5171
3369                     ; 453 			return false;
3371  0028 4f            	clr	a
3374  0029 5b01          	addw	sp,#1
3375  002b 81            	ret
3376  002c               L5171:
3377                     ; 455 		cnt++;
3379  002c 0c01          	inc	(OFST+0,sp)
3381                     ; 456 		sendCmd_GetImage();
3383  002e cd0000        	call	_sendCmd_GetImage
3385                     ; 458 		if(recvRxData(20) > 0){		// Timeout 200ms
3387  0031 a614          	ld	a,#20
3388  0033 cd0000        	call	_recvRxData
3390  0036 4d            	tnz	a
3391  0037 2709          	jreq	L1171
3392                     ; 459 			if(rxData[9] == SUCCESS){
3394  0039 3d3b          	tnz	L3241_rxData+9
3395  003b 2605          	jrne	L1171
3396                     ; 460 				return true;
3398  003d a601          	ld	a,#1
3401  003f 5b01          	addw	sp,#1
3402  0041 81            	ret
3403  0042               L1171:
3404                     ; 451 	while(cnt < TIMES_GETIMAGE){
3406  0042 7b01          	ld	a,(OFST+0,sp)
3407  0044 a103          	cp	a,#3
3408  0046 25d9          	jrult	L7071
3409                     ; 466 	LED_RED_ON;		beep(6);
3411  0048 721b500a      	bres	_PC_ODR,#5
3414  004c a606          	ld	a,#6
3415  004e cd0000        	call	_beep
3417                     ; 468 	return false;
3419  0051 4f            	clr	a
3422  0052 5b01          	addw	sp,#1
3423  0054 81            	ret
3471                     ; 470 bool genChar(uchar bufIdx){
3472                     .text:	section	.text,new
3473  0000               _genChar:
3475  0000 88            	push	a
3476  0001 88            	push	a
3477       00000001      OFST:	set	1
3480                     ; 471 	unsigned char cnt = 0;
3482  0002 0f01          	clr	(OFST+0,sp)
3484  0004               L5471:
3485                     ; 473 		cnt++;
3487  0004 0c01          	inc	(OFST+0,sp)
3489                     ; 474 		sendCmd_GenChar(bufIdx);
3491  0006 7b02          	ld	a,(OFST+1,sp)
3492  0008 cd0000        	call	_sendCmd_GenChar
3494                     ; 476 		if(recvRxData(TIMES_TIMEOUT) > 0){
3496  000b a65e          	ld	a,#94
3497  000d cd0000        	call	_recvRxData
3499  0010 4d            	tnz	a
3500  0011 270e          	jreq	L7471
3501                     ; 478 			if(rxData[9] == SUCCESS){
3503  0013 3d3b          	tnz	L3241_rxData+9
3504  0015 2604          	jrne	L5571
3505                     ; 479 				return true;
3507  0017 a601          	ld	a,#1
3509  0019 2016          	jra	L03
3510  001b               L5571:
3511                     ; 480 			}else if(rxData[9] == ERROR_PACK){
3513  001b b63b          	ld	a,L3241_rxData+9
3514  001d a101          	cp	a,#1
3515  001f 2606          	jrne	L1571
3516                     ; 481 				continue;	// if package error then send again
3518  0021               L7471:
3519                     ; 472 	while(cnt < TIMES_RESEND){
3521  0021 7b01          	ld	a,(OFST+0,sp)
3522  0023 a102          	cp	a,#2
3523  0025 25dd          	jrult	L5471
3524  0027               L1571:
3525                     ; 489 	LED_RED_ON;		beep(6);
3527  0027 721b500a      	bres	_PC_ODR,#5
3530  002b a606          	ld	a,#6
3531  002d cd0000        	call	_beep
3533                     ; 491 	return false;
3535  0030 4f            	clr	a
3537  0031               L03:
3539  0031 85            	popw	x
3540  0032 81            	ret
3588                     ; 493 int serachChar(uchar bufIdx){
3589                     .text:	section	.text,new
3590  0000               _serachChar:
3592  0000 88            	push	a
3593  0001 88            	push	a
3594       00000001      OFST:	set	1
3597                     ; 494 	unsigned char cnt = 0;
3599  0002 0f01          	clr	(OFST+0,sp)
3601  0004               L7002:
3602                     ; 496 		cnt++;
3604  0004 0c01          	inc	(OFST+0,sp)
3606                     ; 497 		sendCmd_SerachChar(bufIdx);
3608  0006 7b02          	ld	a,(OFST+1,sp)
3609  0008 cd0000        	call	_sendCmd_SerachChar
3611                     ; 499 		if(recvRxData(TIMES_TIMEOUT) > 0){
3613  000b a65e          	ld	a,#94
3614  000d cd0000        	call	_recvRxData
3616  0010 4d            	tnz	a
3617  0011 2719          	jreq	L1102
3618                     ; 501 			if(rxData[9] == SUCCESS){
3620  0013 3d3b          	tnz	L3241_rxData+9
3621  0015 260f          	jrne	L7102
3622                     ; 502 				return ((rxData[10] << 8) + rxData[11]);
3624  0017 b63c          	ld	a,L3241_rxData+10
3625  0019 5f            	clrw	x
3626  001a 97            	ld	xl,a
3627  001b 4f            	clr	a
3628  001c 02            	rlwa	x,a
3629  001d 01            	rrwa	x,a
3630  001e bb3d          	add	a,L3241_rxData+11
3631  0020 2401          	jrnc	L43
3632  0022 5c            	incw	x
3633  0023               L43:
3634  0023 02            	rlwa	x,a
3636  0024 2018          	jra	L63
3637  0026               L7102:
3638                     ; 503 			}else if(rxData[9] == ERROR_PACK){
3640  0026 b63b          	ld	a,L3241_rxData+9
3641  0028 a101          	cp	a,#1
3642  002a 2606          	jrne	L3102
3643                     ; 504 				continue;	// if package error then send again
3645  002c               L1102:
3646                     ; 495 	while(cnt < TIMES_RESEND){
3648  002c 7b01          	ld	a,(OFST+0,sp)
3649  002e a102          	cp	a,#2
3650  0030 25d2          	jrult	L7002
3651  0032               L3102:
3652                     ; 513 	LED_RED_ON;		beep(6);
3654  0032 721b500a      	bres	_PC_ODR,#5
3657  0036 a606          	ld	a,#6
3658  0038 cd0000        	call	_beep
3660                     ; 515 	return -1;
3662  003b aeffff        	ldw	x,#65535
3664  003e               L63:
3666  003e 5b02          	addw	sp,#2
3667  0040 81            	ret
3706                     ; 518 int getCharCount(){
3707                     .text:	section	.text,new
3708  0000               _getCharCount:
3710  0000 88            	push	a
3711       00000001      OFST:	set	1
3714                     ; 519 	unsigned char cnt = 0;
3716  0001 0f01          	clr	(OFST+0,sp)
3718  0003               L5402:
3719                     ; 521 		cnt++;
3721  0003 0c01          	inc	(OFST+0,sp)
3723                     ; 522 		sendCmd_GetCharCount();
3725  0005 cd0000        	call	_sendCmd_GetCharCount
3727                     ; 524 		if(recvRxData(10) > 0){
3729  0008 a60a          	ld	a,#10
3730  000a cd0000        	call	_recvRxData
3732  000d 4d            	tnz	a
3733  000e 2713          	jreq	L3502
3734                     ; 525 			if(rxData[9] == SUCCESS){
3736  0010 3d3b          	tnz	L3241_rxData+9
3737  0012 260f          	jrne	L3502
3738                     ; 526 				return ((rxData[10] << 8) + rxData[11]);
3740  0014 b63c          	ld	a,L3241_rxData+10
3741  0016 5f            	clrw	x
3742  0017 97            	ld	xl,a
3743  0018 4f            	clr	a
3744  0019 02            	rlwa	x,a
3745  001a 01            	rrwa	x,a
3746  001b bb3d          	add	a,L3241_rxData+11
3747  001d 2401          	jrnc	L24
3748  001f 5c            	incw	x
3749  0020               L24:
3750  0020 02            	rlwa	x,a
3753  0021 84            	pop	a
3754  0022 81            	ret
3755  0023               L3502:
3756                     ; 520 	while(cnt < TIMES_GET_COUNT){
3758  0023 7b01          	ld	a,(OFST+0,sp)
3759  0025 a103          	cp	a,#3
3760  0027 25da          	jrult	L5402
3761                     ; 531 	LED_RED_ON;		beep(6);
3763  0029 721b500a      	bres	_PC_ODR,#5
3766  002d a606          	ld	a,#6
3767  002f cd0000        	call	_beep
3769                     ; 533 	return -1;
3771  0032 aeffff        	ldw	x,#65535
3774  0035 84            	pop	a
3775  0036 81            	ret
3814                     ; 535 bool matchChar(){
3815                     .text:	section	.text,new
3816  0000               _matchChar:
3818  0000 88            	push	a
3819       00000001      OFST:	set	1
3822                     ; 536 	unsigned char cnt = 0;
3824  0001 0f01          	clr	(OFST+0,sp)
3826  0003               L5702:
3827                     ; 538 		cnt++;
3829  0003 0c01          	inc	(OFST+0,sp)
3831                     ; 539 		sendCmd_MatchChar();
3833  0005 cd0000        	call	_sendCmd_MatchChar
3835                     ; 541 		if(recvRxData(TIMES_TIMEOUT) > 0){
3837  0008 a65e          	ld	a,#94
3838  000a cd0000        	call	_recvRxData
3840  000d 4d            	tnz	a
3841  000e 270f          	jreq	L7702
3842                     ; 543 			if(rxData[9] == SUCCESS){
3844  0010 3d3b          	tnz	L3241_rxData+9
3845  0012 2605          	jrne	L5012
3846                     ; 544 				return true;
3848  0014 a601          	ld	a,#1
3851  0016 5b01          	addw	sp,#1
3852  0018 81            	ret
3853  0019               L5012:
3854                     ; 545 			}else if(rxData[9] == ERROR_PACK){
3856  0019 b63b          	ld	a,L3241_rxData+9
3857  001b a101          	cp	a,#1
3858  001d 2606          	jrne	L1012
3859                     ; 546 				continue;	// if package error then send again
3861  001f               L7702:
3862                     ; 537 	while(cnt < TIMES_RESEND){
3864  001f 7b01          	ld	a,(OFST+0,sp)
3865  0021 a102          	cp	a,#2
3866  0023 25de          	jrult	L5702
3867  0025               L1012:
3868                     ; 554 	LED_RED_ON;		beep(6);
3870  0025 721b500a      	bres	_PC_ODR,#5
3873  0029 a606          	ld	a,#6
3874  002b cd0000        	call	_beep
3876                     ; 556 	return false;
3878  002e 4f            	clr	a
3881  002f 5b01          	addw	sp,#1
3882  0031 81            	ret
3921                     ; 558 bool mergeChar(){
3922                     .text:	section	.text,new
3923  0000               _mergeChar:
3925  0000 88            	push	a
3926       00000001      OFST:	set	1
3929                     ; 559 	unsigned char cnt = 0;
3931  0001 0f01          	clr	(OFST+0,sp)
3933  0003               L3312:
3934                     ; 561 		cnt++;
3936  0003 0c01          	inc	(OFST+0,sp)
3938                     ; 562 		sendCmd_MergeChar();
3940  0005 cd0000        	call	_sendCmd_MergeChar
3942                     ; 564 		if(recvRxData(TIMES_TIMEOUT) > 0){
3944  0008 a65e          	ld	a,#94
3945  000a cd0000        	call	_recvRxData
3947  000d 4d            	tnz	a
3948  000e 270f          	jreq	L5312
3949                     ; 566 			if(rxData[9] == SUCCESS){
3951  0010 3d3b          	tnz	L3241_rxData+9
3952  0012 2605          	jrne	L3412
3953                     ; 567 				return true;
3955  0014 a601          	ld	a,#1
3958  0016 5b01          	addw	sp,#1
3959  0018 81            	ret
3960  0019               L3412:
3961                     ; 568 			}else if(rxData[9] == ERROR_PACK){
3963  0019 b63b          	ld	a,L3241_rxData+9
3964  001b a101          	cp	a,#1
3965  001d 2606          	jrne	L7312
3966                     ; 569 				continue;	// if package error then send again
3968  001f               L5312:
3969                     ; 560 	while(cnt < TIMES_RESEND){
3971  001f 7b01          	ld	a,(OFST+0,sp)
3972  0021 a102          	cp	a,#2
3973  0023 25de          	jrult	L3312
3974  0025               L7312:
3975                     ; 577 	LED_RED_ON;		beep(6);
3977  0025 721b500a      	bres	_PC_ODR,#5
3980  0029 a606          	ld	a,#6
3981  002b cd0000        	call	_beep
3983                     ; 579 	return false;
3985  002e 4f            	clr	a
3988  002f 5b01          	addw	sp,#1
3989  0031 81            	ret
4046                     ; 582 bool storeChar(uchar bufIdx, uint tarIdx){
4047                     .text:	section	.text,new
4048  0000               _storeChar:
4050  0000 88            	push	a
4051  0001 88            	push	a
4052       00000001      OFST:	set	1
4055                     ; 583 	unsigned char cnt = 0;
4057  0002 0f01          	clr	(OFST+0,sp)
4059  0004               L1022:
4060                     ; 585 		cnt++;
4062  0004 0c01          	inc	(OFST+0,sp)
4064                     ; 586 		sendCmd_StoreChar(bufIdx, tarIdx);
4066  0006 1e05          	ldw	x,(OFST+4,sp)
4067  0008 89            	pushw	x
4068  0009 7b04          	ld	a,(OFST+3,sp)
4069  000b cd0000        	call	_sendCmd_StoreChar
4071  000e 85            	popw	x
4072                     ; 588 		if(recvRxData(TIMES_TIMEOUT) > 0){
4074  000f a65e          	ld	a,#94
4075  0011 cd0000        	call	_recvRxData
4077  0014 4d            	tnz	a
4078  0015 270e          	jreq	L3022
4079                     ; 590 			if(rxData[9] == SUCCESS){
4081  0017 3d3b          	tnz	L3241_rxData+9
4082  0019 2604          	jrne	L1122
4083                     ; 591 				return true;
4085  001b a601          	ld	a,#1
4087  001d 2016          	jra	L25
4088  001f               L1122:
4089                     ; 592 			}else if(rxData[9] == ERROR_PACK){
4091  001f b63b          	ld	a,L3241_rxData+9
4092  0021 a101          	cp	a,#1
4093  0023 2606          	jrne	L5022
4094                     ; 593 				continue;	// if package error then send again
4096  0025               L3022:
4097                     ; 584 	while(cnt < TIMES_RESEND){
4099  0025 7b01          	ld	a,(OFST+0,sp)
4100  0027 a102          	cp	a,#2
4101  0029 25d9          	jrult	L1022
4102  002b               L5022:
4103                     ; 601 	LED_RED_ON;		beep(6);
4105  002b 721b500a      	bres	_PC_ODR,#5
4108  002f a606          	ld	a,#6
4109  0031 cd0000        	call	_beep
4111                     ; 603 	return false;
4113  0034 4f            	clr	a
4115  0035               L25:
4117  0035 85            	popw	x
4118  0036 81            	ret
4154                     ; 607 void sendCmd_GetImage(){
4155                     .text:	section	.text,new
4156  0000               _sendCmd_GetImage:
4158  0000 88            	push	a
4159       00000001      OFST:	set	1
4162                     ; 609 	uchar txLen = 12;
4164                     ; 610 	txData[7]  = 0x00;			// Length1 (MSB) 
4166  0001 3f07          	clr	L5241_txData+7
4167                     ; 611 	txData[8]  = txLen-9;		// Length2 (LSB) (Count of Data to Sum)
4169  0003 35030008      	mov	L5241_txData+8,#3
4170                     ; 612 	txData[9]  = 0x01;			// Command Code (01:GetImage)
4172  0007 35010009      	mov	L5241_txData+9,#1
4173                     ; 614 	txData[txLen-2] = 0x00;		// Sum1 (MSB)
4175  000b 3f0a          	clr	L5241_txData+10
4176                     ; 615 	txData[txLen-1] = 0x05;		// Sum2 (LSB)
4178  000d 3505000b      	mov	L5241_txData+11,#5
4179                     ; 617 	sendBytes(txData, txLen);
4181  0011 ae000c        	ldw	x,#12
4182  0014 89            	pushw	x
4183  0015 ae0000        	ldw	x,#L5241_txData
4184  0018 cd0000        	call	_sendBytes
4186  001b 85            	popw	x
4187                     ; 618 }
4190  001c 84            	pop	a
4191  001d 81            	ret
4236                     ; 619 void sendCmd_GenChar(uchar bufIdx){
4237                     .text:	section	.text,new
4238  0000               _sendCmd_GenChar:
4240  0000 88            	push	a
4241  0001 88            	push	a
4242       00000001      OFST:	set	1
4245                     ; 621 	uchar txLen = 13;
4247  0002 a60d          	ld	a,#13
4248  0004 6b01          	ld	(OFST+0,sp),a
4250                     ; 622 	if(1 > bufIdx || bufIdx > 2)
4252  0006 0d02          	tnz	(OFST+1,sp)
4253  0008 2706          	jreq	L3622
4255  000a 7b02          	ld	a,(OFST+1,sp)
4256  000c a103          	cp	a,#3
4257  000e 2504          	jrult	L1622
4258  0010               L3622:
4259                     ; 623 		bufIdx = 1;
4261  0010 a601          	ld	a,#1
4262  0012 6b02          	ld	(OFST+1,sp),a
4263  0014               L1622:
4264                     ; 626 	txData[7]  = 0x00;			// Length1 (MSB) 
4266  0014 3f07          	clr	L5241_txData+7
4267                     ; 627 	txData[8]  = txLen-9;		// Length2 (LSB) (Count of Data to Sum)
4269  0016 7b01          	ld	a,(OFST+0,sp)
4270  0018 a009          	sub	a,#9
4271  001a b708          	ld	L5241_txData+8,a
4272                     ; 628 	txData[9]  = 0x02;			// Command Code (02:Generate Characteristic)
4274  001c 35020009      	mov	L5241_txData+9,#2
4275                     ; 629 	txData[10] = bufIdx;		// Destination index of buffer
4277  0020 7b02          	ld	a,(OFST+1,sp)
4278  0022 b70a          	ld	L5241_txData+10,a
4279                     ; 631 	txData[txLen-2] = 0x00;						// Sum1 (MSB)
4281  0024 7b01          	ld	a,(OFST+0,sp)
4282  0026 5f            	clrw	x
4283  0027 97            	ld	xl,a
4284  0028 5a            	decw	x
4285  0029 5a            	decw	x
4286  002a 6f00          	clr	(L5241_txData,x)
4287                     ; 632 	txData[txLen-1] = 0x07 + bufIdx;	// Sum2 (LSB)
4289  002c 7b01          	ld	a,(OFST+0,sp)
4290  002e 5f            	clrw	x
4291  002f 97            	ld	xl,a
4292  0030 5a            	decw	x
4293  0031 7b02          	ld	a,(OFST+1,sp)
4294  0033 ab07          	add	a,#7
4295  0035 e700          	ld	(L5241_txData,x),a
4296                     ; 633 	sendBytes(txData, txLen);
4298  0037 7b01          	ld	a,(OFST+0,sp)
4299  0039 5f            	clrw	x
4300  003a 97            	ld	xl,a
4301  003b 89            	pushw	x
4302  003c ae0000        	ldw	x,#L5241_txData
4303  003f cd0000        	call	_sendBytes
4305  0042 85            	popw	x
4306                     ; 634 }
4309  0043 85            	popw	x
4310  0044 81            	ret
4365                     ; 635 void sendCmd_SerachChar(uchar bufIdx){
4366                     .text:	section	.text,new
4367  0000               _sendCmd_SerachChar:
4369  0000 88            	push	a
4370  0001 5203          	subw	sp,#3
4371       00000003      OFST:	set	3
4374                     ; 637 	uint sum = 0;
4376                     ; 638 	uchar txLen = 17;
4378  0003 a611          	ld	a,#17
4379  0005 6b03          	ld	(OFST+0,sp),a
4381                     ; 639 	if(1 > bufIdx || bufIdx > 2)
4383  0007 0d04          	tnz	(OFST+1,sp)
4384  0009 2706          	jreq	L5132
4386  000b 7b04          	ld	a,(OFST+1,sp)
4387  000d a103          	cp	a,#3
4388  000f 2504          	jrult	L3132
4389  0011               L5132:
4390                     ; 640 		bufIdx = 1;
4392  0011 a601          	ld	a,#1
4393  0013 6b04          	ld	(OFST+1,sp),a
4394  0015               L3132:
4395                     ; 643 	txData[7]  = 0x00;			// Length1 (MSB) 
4397  0015 3f07          	clr	L5241_txData+7
4398                     ; 644 	txData[8]  = txLen-9;		// Length2 (LSB) (Count of Data to Sum)
4400  0017 7b03          	ld	a,(OFST+0,sp)
4401  0019 a009          	sub	a,#9
4402  001b b708          	ld	L5241_txData+8,a
4403                     ; 645 	txData[9]  = 0x04;			// Command Code (04:Serach Characteristic)
4405  001d 35040009      	mov	L5241_txData+9,#4
4406                     ; 646 	txData[10] = bufIdx;		// Destination index of buffer
4408  0021 7b04          	ld	a,(OFST+1,sp)
4409  0023 b70a          	ld	L5241_txData+10,a
4410                     ; 647 	txData[11] = 0x00;		// Start Index (MSB)
4412  0025 3f0b          	clr	L5241_txData+11
4413                     ; 648 	txData[12] = 0x00;		// Start Index (LSB)
4415  0027 3f0c          	clr	L5241_txData+12
4416                     ; 649 	txData[13] = FINGER_LIMIT >> 8;			// Sreach Count (MSB)
4418  0029 3506000d      	mov	L5241_txData+13,#6
4419                     ; 650 	txData[14] = FINGER_LIMIT & (0xFF);	// Sreach Count (LSB)
4421  002d 35a0000e      	mov	L5241_txData+14,#160
4422                     ; 652 	sum = calcSum(txData, txLen);
4424  0031 7b03          	ld	a,(OFST+0,sp)
4425  0033 88            	push	a
4426  0034 ae0000        	ldw	x,#L5241_txData
4427  0037 cd0000        	call	_calcSum
4429  003a 84            	pop	a
4430  003b 1f01          	ldw	(OFST-2,sp),x
4432                     ; 653 	txData[txLen-2] = sum >> 8;		// Sum1 (MSB)
4434  003d 7b03          	ld	a,(OFST+0,sp)
4435  003f 5f            	clrw	x
4436  0040 97            	ld	xl,a
4437  0041 5a            	decw	x
4438  0042 5a            	decw	x
4439  0043 7b01          	ld	a,(OFST-2,sp)
4440  0045 e700          	ld	(L5241_txData,x),a
4441                     ; 654 	txData[txLen-1] = sum & 0xFF;	// Sum2 (LSB)
4443  0047 7b03          	ld	a,(OFST+0,sp)
4444  0049 5f            	clrw	x
4445  004a 97            	ld	xl,a
4446  004b 5a            	decw	x
4447  004c 7b02          	ld	a,(OFST-1,sp)
4448  004e a4ff          	and	a,#255
4449  0050 e700          	ld	(L5241_txData,x),a
4450                     ; 655 	sendBytes(txData, txLen);
4452  0052 7b03          	ld	a,(OFST+0,sp)
4453  0054 5f            	clrw	x
4454  0055 97            	ld	xl,a
4455  0056 89            	pushw	x
4456  0057 ae0000        	ldw	x,#L5241_txData
4457  005a cd0000        	call	_sendBytes
4459  005d 85            	popw	x
4460                     ; 656 }
4463  005e 5b04          	addw	sp,#4
4464  0060 81            	ret
4501                     ; 657 void sendCmd_GetCharCount(){
4502                     .text:	section	.text,new
4503  0000               _sendCmd_GetCharCount:
4505  0000 88            	push	a
4506       00000001      OFST:	set	1
4509                     ; 659 	uchar txLen = 12;
4511                     ; 660 	txData[7]  = 0x00;			// Length1 (MSB) 
4513  0001 3f07          	clr	L5241_txData+7
4514                     ; 661 	txData[8]  = txLen-9;		// Length2 (LSB) (Count of Data to Sum)
4516  0003 35030008      	mov	L5241_txData+8,#3
4517                     ; 662 	txData[9]  = 0x1D;			// Command Code (1D:Request Stored)
4519  0007 351d0009      	mov	L5241_txData+9,#29
4520                     ; 664 	txData[txLen-2] = 0x00;		// Sum1 (MSB)
4522  000b 3f0a          	clr	L5241_txData+10
4523                     ; 665 	txData[txLen-1] = 0x21;		// Sum2 (LSB)
4525  000d 3521000b      	mov	L5241_txData+11,#33
4526                     ; 667 	sendBytes(txData, txLen);
4528  0011 ae000c        	ldw	x,#12
4529  0014 89            	pushw	x
4530  0015 ae0000        	ldw	x,#L5241_txData
4531  0018 cd0000        	call	_sendBytes
4533  001b 85            	popw	x
4534                     ; 668 }
4537  001c 84            	pop	a
4538  001d 81            	ret
4574                     ; 669 void sendCmd_MatchChar(){
4575                     .text:	section	.text,new
4576  0000               _sendCmd_MatchChar:
4578  0000 88            	push	a
4579       00000001      OFST:	set	1
4582                     ; 671 	uchar txLen = 12;
4584                     ; 672 	txData[7]  = 0x00;			// Length1 (MSB) 
4586  0001 3f07          	clr	L5241_txData+7
4587                     ; 673 	txData[8]  = txLen-9;		// Length2 (LSB) (Count of Data to Sum)
4589  0003 35030008      	mov	L5241_txData+8,#3
4590                     ; 674 	txData[9]  = 0x03;			// Command Code (03:Compare buf1&buf2)
4592  0007 35030009      	mov	L5241_txData+9,#3
4593                     ; 676 	txData[txLen-2] = 0x00;		// Sum1 (MSB)
4595  000b 3f0a          	clr	L5241_txData+10
4596                     ; 677 	txData[txLen-1] = 0x07;		// Sum2 (LSB)
4598  000d 3507000b      	mov	L5241_txData+11,#7
4599                     ; 679 	sendBytes(txData, txLen);
4601  0011 ae000c        	ldw	x,#12
4602  0014 89            	pushw	x
4603  0015 ae0000        	ldw	x,#L5241_txData
4604  0018 cd0000        	call	_sendBytes
4606  001b 85            	popw	x
4607                     ; 680 }
4610  001c 84            	pop	a
4611  001d 81            	ret
4647                     ; 681 void sendCmd_MergeChar(){
4648                     .text:	section	.text,new
4649  0000               _sendCmd_MergeChar:
4651  0000 88            	push	a
4652       00000001      OFST:	set	1
4655                     ; 683 	uchar txLen = 12;
4657                     ; 684 	txData[7]  = 0x00;			// Length1 (MSB) 
4659  0001 3f07          	clr	L5241_txData+7
4660                     ; 685 	txData[8]  = txLen-9;		// Length2 (LSB) (Count of Data to Sum)
4662  0003 35030008      	mov	L5241_txData+8,#3
4663                     ; 686 	txData[9]  = 0x05;			// Command Code (05:Merge buf1&buf2)
4665  0007 35050009      	mov	L5241_txData+9,#5
4666                     ; 688 	txData[txLen-2] = 0x00;		// Sum1 (MSB)
4668  000b 3f0a          	clr	L5241_txData+10
4669                     ; 689 	txData[txLen-1] = 0x09;		// Sum2 (LSB)
4671  000d 3509000b      	mov	L5241_txData+11,#9
4672                     ; 691 	sendBytes(txData, txLen);
4674  0011 ae000c        	ldw	x,#12
4675  0014 89            	pushw	x
4676  0015 ae0000        	ldw	x,#L5241_txData
4677  0018 cd0000        	call	_sendBytes
4679  001b 85            	popw	x
4680                     ; 692 }
4683  001c 84            	pop	a
4684  001d 81            	ret
4748                     ; 693 void sendCmd_StoreChar(uchar bufIdx, uint tarIdx){
4749                     .text:	section	.text,new
4750  0000               _sendCmd_StoreChar:
4752  0000 88            	push	a
4753  0001 5203          	subw	sp,#3
4754       00000003      OFST:	set	3
4757                     ; 695 	uint sum = 0;
4759                     ; 696 	uchar txLen = 15;
4761  0003 a60f          	ld	a,#15
4762  0005 6b03          	ld	(OFST+0,sp),a
4764                     ; 697 	if(1 > bufIdx || bufIdx > 2)
4766  0007 0d04          	tnz	(OFST+1,sp)
4767  0009 2706          	jreq	L5242
4769  000b 7b04          	ld	a,(OFST+1,sp)
4770  000d a103          	cp	a,#3
4771  000f 2504          	jrult	L3242
4772  0011               L5242:
4773                     ; 698 		bufIdx = 1;
4775  0011 a601          	ld	a,#1
4776  0013 6b04          	ld	(OFST+1,sp),a
4777  0015               L3242:
4778                     ; 700 	txData[7]  = 0x00;			// Length1 (MSB) 
4780  0015 3f07          	clr	L5241_txData+7
4781                     ; 701 	txData[8]  = txLen-9;		// Length2 (LSB) (Count of Data to Sum)
4783  0017 7b03          	ld	a,(OFST+0,sp)
4784  0019 a009          	sub	a,#9
4785  001b b708          	ld	L5241_txData+8,a
4786                     ; 702 	txData[9]  = 0x06;			// Command Code (06:Store Characteristic)
4788  001d 35060009      	mov	L5241_txData+9,#6
4789                     ; 703 	txData[10] = bufIdx;		// Source buffer
4791  0021 7b04          	ld	a,(OFST+1,sp)
4792  0023 b70a          	ld	L5241_txData+10,a
4793                     ; 704 	txData[11] = tarIdx >> 8;			// Destination Index (MSB)
4795  0025 7b07          	ld	a,(OFST+4,sp)
4796  0027 b70b          	ld	L5241_txData+11,a
4797                     ; 705 	txData[12] = tarIdx & (0xFF);	// Destination Index (LSB)
4799  0029 7b08          	ld	a,(OFST+5,sp)
4800  002b a4ff          	and	a,#255
4801  002d b70c          	ld	L5241_txData+12,a
4802                     ; 707 	sum = calcSum(txData, txLen);
4804  002f 7b03          	ld	a,(OFST+0,sp)
4805  0031 88            	push	a
4806  0032 ae0000        	ldw	x,#L5241_txData
4807  0035 cd0000        	call	_calcSum
4809  0038 84            	pop	a
4810  0039 1f01          	ldw	(OFST-2,sp),x
4812                     ; 708 	txData[txLen-2] = sum >> 8;		// Sum1 (MSB)
4814  003b 7b03          	ld	a,(OFST+0,sp)
4815  003d 5f            	clrw	x
4816  003e 97            	ld	xl,a
4817  003f 5a            	decw	x
4818  0040 5a            	decw	x
4819  0041 7b01          	ld	a,(OFST-2,sp)
4820  0043 e700          	ld	(L5241_txData,x),a
4821                     ; 709 	txData[txLen-1] = sum & 0xFF;	// Sum2 (LSB)
4823  0045 7b03          	ld	a,(OFST+0,sp)
4824  0047 5f            	clrw	x
4825  0048 97            	ld	xl,a
4826  0049 5a            	decw	x
4827  004a 7b02          	ld	a,(OFST-1,sp)
4828  004c a4ff          	and	a,#255
4829  004e e700          	ld	(L5241_txData,x),a
4830                     ; 710 	sendBytes(txData, txLen);
4832  0050 7b03          	ld	a,(OFST+0,sp)
4833  0052 5f            	clrw	x
4834  0053 97            	ld	xl,a
4835  0054 89            	pushw	x
4836  0055 ae0000        	ldw	x,#L5241_txData
4837  0058 cd0000        	call	_sendBytes
4839  005b 85            	popw	x
4840                     ; 711 }
4843  005c 5b04          	addw	sp,#4
4844  005e 81            	ret
4898                     ; 714 uchar recvRxData(uchar TimeOutCnt){
4899                     .text:	section	.text,new
4900  0000               _recvRxData:
4902  0000 88            	push	a
4903  0001 89            	pushw	x
4904       00000002      OFST:	set	2
4907                     ; 715 	uchar len = 0;
4909                     ; 716 	uchar cnt = 0;
4911  0002 0f01          	clr	(OFST-1,sp)
4914  0004 2012          	jra	L1642
4915  0006               L5542:
4916                     ; 718 		cnt++;
4918  0006 0c01          	inc	(OFST-1,sp)
4920                     ; 719 		delay10ms();
4922  0008 cd0000        	call	_delay10ms
4924                     ; 721 		len = scanRxBuffer();
4926  000b cd0000        	call	_scanRxBuffer
4928  000e 6b02          	ld	(OFST+0,sp),a
4930                     ; 722 		if(len > 0){		// Buffer have data
4932  0010 0d02          	tnz	(OFST+0,sp)
4933  0012 2704          	jreq	L1642
4934                     ; 727 			return len;
4936  0014 7b02          	ld	a,(OFST+0,sp)
4938  0016 2007          	jra	L47
4939  0018               L1642:
4940                     ; 717 	while (cnt < TimeOutCnt){
4942  0018 7b01          	ld	a,(OFST-1,sp)
4943  001a 1103          	cp	a,(OFST+1,sp)
4944  001c 25e8          	jrult	L5542
4945                     ; 732 	return 0;
4947  001e 4f            	clr	a
4949  001f               L47:
4951  001f 5b03          	addw	sp,#3
4952  0021 81            	ret
4999                     ; 734 uchar scanRxBuffer(){
5000                     .text:	section	.text,new
5001  0000               _scanRxBuffer:
5003  0000 89            	pushw	x
5004       00000002      OFST:	set	2
5007                     ; 735 	uchar idx = 0;
5009                     ; 736 	uchar len = 0;
5011                     ; 737 	for(idx=0 ; idx<RX_INDEX_COUNT ; idx++){
5013  0001 0f02          	clr	(OFST+0,sp)
5015  0003               L1152:
5016                     ; 738 		if(rxFlag[idx] > 0){
5018  0003 7b02          	ld	a,(OFST+0,sp)
5019  0005 5f            	clrw	x
5020  0006 97            	ld	xl,a
5021  0007 6d64          	tnz	(_rxFlag,x)
5022  0009 272c          	jreq	L7152
5023                     ; 739 			len = rxFlag[idx];
5025  000b 7b02          	ld	a,(OFST+0,sp)
5026  000d 5f            	clrw	x
5027  000e 97            	ld	xl,a
5028  000f e664          	ld	a,(_rxFlag,x)
5029  0011 6b01          	ld	(OFST-1,sp),a
5031                     ; 740 			memcpy(rxBuf[idx], rxData, len);
5033  0013 7b01          	ld	a,(OFST-1,sp)
5034  0015 88            	push	a
5035  0016 ae0032        	ldw	x,#L3241_rxData
5036  0019 89            	pushw	x
5037  001a 7b05          	ld	a,(OFST+3,sp)
5038  001c 97            	ld	xl,a
5039  001d a632          	ld	a,#50
5040  001f 42            	mul	x,a
5041  0020 01            	rrwa	x,a
5042  0021 ab68          	add	a,#_rxBuf
5043  0023 2401          	jrnc	L001
5044  0025 5c            	incw	x
5045  0026               L001:
5046  0026 5f            	clrw	x
5047  0027 97            	ld	xl,a
5048  0028 cd0000        	call	_memcpy
5050  002b 5b03          	addw	sp,#3
5051                     ; 747 			rxFlag[idx] = 0;
5053  002d 7b02          	ld	a,(OFST+0,sp)
5054  002f 5f            	clrw	x
5055  0030 97            	ld	xl,a
5056  0031 6f64          	clr	(_rxFlag,x)
5057                     ; 748 			return len;
5059  0033 7b01          	ld	a,(OFST-1,sp)
5061  0035 2009          	jra	L201
5062  0037               L7152:
5063                     ; 737 	for(idx=0 ; idx<RX_INDEX_COUNT ; idx++){
5065  0037 0c02          	inc	(OFST+0,sp)
5069  0039 7b02          	ld	a,(OFST+0,sp)
5070  003b a102          	cp	a,#2
5071  003d 25c4          	jrult	L1152
5072                     ; 751 	return 0;
5074  003f 4f            	clr	a
5076  0040               L201:
5078  0040 85            	popw	x
5079  0041 81            	ret
5141                     ; 755 uint calcSum(uchar *data, uchar dataLen){
5142                     .text:	section	.text,new
5143  0000               _calcSum:
5145  0000 89            	pushw	x
5146  0001 5204          	subw	sp,#4
5147       00000004      OFST:	set	4
5150                     ; 756 	uint sum = 0;
5152  0003 5f            	clrw	x
5153  0004 1f01          	ldw	(OFST-3,sp),x
5155                     ; 757 	uint i = 0;
5157                     ; 758 	for(i=6 ; i<dataLen-2 ; i++){
5159  0006 ae0006        	ldw	x,#6
5160  0009 1f03          	ldw	(OFST-1,sp),x
5163  000b 2015          	jra	L7552
5164  000d               L3552:
5165                     ; 759 		sum += data[i];
5167  000d 1e05          	ldw	x,(OFST+1,sp)
5168  000f 72fb03        	addw	x,(OFST-1,sp)
5169  0012 f6            	ld	a,(x)
5170  0013 1b02          	add	a,(OFST-2,sp)
5171  0015 6b02          	ld	(OFST-2,sp),a
5172  0017 2402          	jrnc	L601
5173  0019 0c01          	inc	(OFST-3,sp)
5174  001b               L601:
5176                     ; 758 	for(i=6 ; i<dataLen-2 ; i++){
5178  001b 1e03          	ldw	x,(OFST-1,sp)
5179  001d 1c0001        	addw	x,#1
5180  0020 1f03          	ldw	(OFST-1,sp),x
5182  0022               L7552:
5185  0022 7b09          	ld	a,(OFST+5,sp)
5186  0024 5f            	clrw	x
5187  0025 97            	ld	xl,a
5188  0026 5a            	decw	x
5189  0027 5a            	decw	x
5190  0028 1303          	cpw	x,(OFST-1,sp)
5191  002a 22e1          	jrugt	L3552
5192                     ; 761 	return sum;
5194  002c 1e01          	ldw	x,(OFST-3,sp)
5197  002e 5b06          	addw	sp,#6
5198  0030 81            	ret
5252                     ; 763 void memcpy(uchar *src, uchar *dest, uchar len){
5253                     .text:	section	.text,new
5254  0000               _memcpy:
5256  0000 89            	pushw	x
5257       00000000      OFST:	set	0
5260  0001 2016          	jra	L3162
5261  0003               L1162:
5262                     ; 765 		*(dest++) = *(src++);
5264  0003 1e01          	ldw	x,(OFST+1,sp)
5265  0005 1c0001        	addw	x,#1
5266  0008 1f01          	ldw	(OFST+1,sp),x
5267  000a 1d0001        	subw	x,#1
5268  000d f6            	ld	a,(x)
5269  000e 1e05          	ldw	x,(OFST+5,sp)
5270  0010 1c0001        	addw	x,#1
5271  0013 1f05          	ldw	(OFST+5,sp),x
5272  0015 1d0001        	subw	x,#1
5273  0018 f7            	ld	(x),a
5274  0019               L3162:
5275                     ; 764 	while(len--)
5277  0019 7b07          	ld	a,(OFST+7,sp)
5278  001b 0a07          	dec	(OFST+7,sp)
5279  001d 4d            	tnz	a
5280  001e 26e3          	jrne	L1162
5281                     ; 766 }
5284  0020 85            	popw	x
5285  0021 81            	ret
5323                     ; 767 void errorHandle(uchar beepTimes){
5324                     .text:	section	.text,new
5325  0000               _errorHandle:
5327  0000 88            	push	a
5328       00000000      OFST:	set	0
5331                     ; 768 	LED_BLUE_OFF;
5333  0001 721e500a      	bset	_PC_ODR,#7
5334                     ; 769 	LED_GREEN_OFF;
5336  0005 721c500a      	bset	_PC_ODR,#6
5337                     ; 770 	LED_RED_ON;
5339  0009 721b500a      	bres	_PC_ODR,#5
5341  000d 2005          	jra	L7362
5342  000f               L5362:
5343                     ; 772 		beep(2);
5345  000f a602          	ld	a,#2
5346  0011 cd0000        	call	_beep
5348  0014               L7362:
5349                     ; 771 	while(beepTimes--)
5351  0014 7b01          	ld	a,(OFST+1,sp)
5352  0016 0a01          	dec	(OFST+1,sp)
5353  0018 4d            	tnz	a
5354  0019 26f4          	jrne	L5362
5355                     ; 773 	LED_RED_OFF;
5357  001b 721a500a      	bset	_PC_ODR,#5
5358                     ; 774 	reset_rxBuffer();
5360  001f cd0000        	call	_reset_rxBuffer
5362                     ; 775 	touch_flag = 0;
5364  0022 3f00          	clr	_touch_flag
5365                     ; 776 }
5368  0024 84            	pop	a
5369  0025 81            	ret
5406                     ; 777 void beep(uchar cnt){
5407                     .text:	section	.text,new
5408  0000               _beep:
5412                     ; 778 	BEEP_ON;		// Beep (PC3) Set Low
5414  0000 7219500a      	bres	_PC_ODR,#4
5415                     ; 779 	delay100ms(cnt);
5417  0004 cd0000        	call	_delay100ms
5419                     ; 780 	BEEP_OFF;		// Beep (PC3) Set High
5421  0007 7218500a      	bset	_PC_ODR,#4
5422                     ; 781 	delay10ms();
5424  000b cd0000        	call	_delay10ms
5426                     ; 782 	delay10ms();
5428  000e cd0000        	call	_delay10ms
5430                     ; 783 	delay10ms();
5432  0011 cd0000        	call	_delay10ms
5434                     ; 784 }
5437  0014 81            	ret
5462                     ; 785 void LedBlink_Green(){
5463                     .text:	section	.text,new
5464  0000               _LedBlink_Green:
5468                     ; 786 	LED_GREEN_REV;
5470  0000 901c500a      	bcpl	_PC_ODR,#6
5471                     ; 787 	delay10ms();	delay10ms();
5473  0004 cd0000        	call	_delay10ms
5477  0007 cd0000        	call	_delay10ms
5479                     ; 788 	LED_GREEN_REV;
5481  000a 901c500a      	bcpl	_PC_ODR,#6
5482                     ; 789 }
5485  000e 81            	ret
5510                     ; 790 void LedBlink_Blue(){
5511                     .text:	section	.text,new
5512  0000               _LedBlink_Blue:
5516                     ; 791 	LED_BLUE_REV;
5518  0000 901e500a      	bcpl	_PC_ODR,#7
5519                     ; 792 	delay10ms();	delay10ms();
5521  0004 cd0000        	call	_delay10ms
5525  0007 cd0000        	call	_delay10ms
5527                     ; 793 	LED_BLUE_REV;
5529  000a 901e500a      	bcpl	_PC_ODR,#7
5530                     ; 794 }
5533  000e 81            	ret
5568                     ; 797 void delay10ms(){
5569                     .text:	section	.text,new
5570  0000               _delay10ms:
5572  0000 89            	pushw	x
5573       00000002      OFST:	set	2
5576                     ; 798 	unsigned int i = 0;
5578                     ; 799 	_asm("nop");
5581  0001 9d            nop
5583                     ; 800 	_asm("nop");
5586  0002 9d            nop
5588                     ; 801 	_asm("nop");
5591  0003 9d            nop
5593                     ; 802 	_asm("nop");
5596  0004 9d            nop
5598                     ; 803 	_asm("nop");
5601  0005 9d            nop
5603                     ; 804 	for(i=0 ; i<DELAY_BASE ; i++){
5605  0006 5f            	clrw	x
5606  0007 1f01          	ldw	(OFST-1,sp),x
5608  0009               L7172:
5609                     ; 805 		_asm("nop");
5612  0009 9d            nop
5614                     ; 806 		_asm("nop");
5617  000a 9d            nop
5619                     ; 807 		_asm("nop");
5622  000b 9d            nop
5624                     ; 808 		_asm("nop");
5627  000c 9d            nop
5629                     ; 804 	for(i=0 ; i<DELAY_BASE ; i++){
5631  000d 1e01          	ldw	x,(OFST-1,sp)
5632  000f 1c0001        	addw	x,#1
5633  0012 1f01          	ldw	(OFST-1,sp),x
5637  0014 1e01          	ldw	x,(OFST-1,sp)
5638  0016 a3445c        	cpw	x,#17500
5639  0019 25ee          	jrult	L7172
5640                     ; 810 }
5643  001b 85            	popw	x
5644  001c 81            	ret
5697                     ; 811 void delay100ms(unsigned char cnt){
5698                     .text:	section	.text,new
5699  0000               _delay100ms:
5701  0000 88            	push	a
5702  0001 89            	pushw	x
5703       00000002      OFST:	set	2
5706                     ; 812 	unsigned char clk1 = 0;
5708                     ; 813 	unsigned char clk2 = 0;
5710                     ; 814 	for(clk1=0 ; clk1<cnt ; clk1++){
5712  0002 0f01          	clr	(OFST-1,sp)
5715  0004 200f          	jra	L7572
5716  0006               L3572:
5717                     ; 815 		for(clk2=0 ; clk2<10 ; clk2++){
5719  0006 0f02          	clr	(OFST+0,sp)
5721  0008               L3672:
5722                     ; 816 			delay10ms();
5724  0008 cd0000        	call	_delay10ms
5726                     ; 815 		for(clk2=0 ; clk2<10 ; clk2++){
5728  000b 0c02          	inc	(OFST+0,sp)
5732  000d 7b02          	ld	a,(OFST+0,sp)
5733  000f a10a          	cp	a,#10
5734  0011 25f5          	jrult	L3672
5735                     ; 814 	for(clk1=0 ; clk1<cnt ; clk1++){
5737  0013 0c01          	inc	(OFST-1,sp)
5739  0015               L7572:
5742  0015 7b01          	ld	a,(OFST-1,sp)
5743  0017 1103          	cp	a,(OFST+1,sp)
5744  0019 25eb          	jrult	L3572
5745                     ; 819 }
5748  001b 5b03          	addw	sp,#3
5749  001d 81            	ret
5785                     ; 822 void sendByte(char ch){
5786                     .text:	section	.text,new
5787  0000               _sendByte:
5789  0000 88            	push	a
5790       00000000      OFST:	set	0
5793  0001               L1103:
5794                     ; 823 	while( (UART1_SR & 0x80)==0x00 );
5796  0001 c65230        	ld	a,_UART1_SR
5797  0004 a580          	bcp	a,#128
5798  0006 27f9          	jreq	L1103
5799                     ; 824 	UART1_DR=ch;
5801  0008 7b01          	ld	a,(OFST+1,sp)
5802  000a c75231        	ld	_UART1_DR,a
5803                     ; 825 }
5806  000d 84            	pop	a
5807  000e 81            	ret
5852                     ; 826 void sendBytes(char *ch, uint len){
5853                     .text:	section	.text,new
5854  0000               _sendBytes:
5856  0000 89            	pushw	x
5857       00000000      OFST:	set	0
5860  0001 200e          	jra	L1403
5861  0003               L7303:
5862                     ; 828 		sendByte( *(ch++) );
5864  0003 1e01          	ldw	x,(OFST+1,sp)
5865  0005 1c0001        	addw	x,#1
5866  0008 1f01          	ldw	(OFST+1,sp),x
5867  000a 1d0001        	subw	x,#1
5868  000d f6            	ld	a,(x)
5869  000e cd0000        	call	_sendByte
5871  0011               L1403:
5872                     ; 827 	while(len--)
5874  0011 1e05          	ldw	x,(OFST+5,sp)
5875  0013 1d0001        	subw	x,#1
5876  0016 1f05          	ldw	(OFST+5,sp),x
5877  0018 1c0001        	addw	x,#1
5878  001b a30000        	cpw	x,#0
5879  001e 26e3          	jrne	L7303
5880                     ; 832 }
5883  0020 85            	popw	x
5884  0021 81            	ret
5959                     	xdef	_deinit_all
5960                     	xdef	_main
5961                     	xref.b	_idle_flag
5962                     	xref.b	_touch_flag
5963                     	switch	.ubsct
5964  0000               L5241_txData:
5965  0000 000000000000  	ds.b	50
5966  0032               L3241_rxData:
5967  0032 000000000000  	ds.b	50
5968  0064               _rxFlag:
5969  0064 0000          	ds.b	2
5970                     	xdef	_rxFlag
5971  0066               _rxLen:
5972  0066 0000          	ds.b	2
5973                     	xdef	_rxLen
5974  0068               _rxBuf:
5975  0068 000000000000  	ds.b	100
5976                     	xdef	_rxBuf
5977                     	xdef	_sendBytes
5978                     	xdef	_sendByte
5979                     	xdef	_delay100ms
5980                     	xdef	_delay10ms
5981                     	xdef	_LedBlink_Green
5982                     	xdef	_LedBlink_Blue
5983                     	xdef	_beep
5984                     	xdef	_errorHandle
5985                     	xdef	_memcpy
5986                     	xdef	_calcSum
5987                     	xdef	_scanRxBuffer
5988                     	xdef	_recvRxData
5989                     	xdef	_sendCmd_StoreChar
5990                     	xdef	_sendCmd_MergeChar
5991                     	xdef	_sendCmd_MatchChar
5992                     	xdef	_sendCmd_GetCharCount
5993                     	xdef	_sendCmd_SerachChar
5994                     	xdef	_sendCmd_GenChar
5995                     	xdef	_sendCmd_GetImage
5996                     	xdef	_storeChar
5997                     	xdef	_mergeChar
5998                     	xdef	_matchChar
5999                     	xdef	_getCharCount
6000                     	xdef	_serachChar
6001                     	xdef	_genChar
6002                     	xdef	_getImage
6003                     	xdef	_reset_rxBuffer
6004                     	xdef	_init_buffer
6005                     	xdef	_init_timer
6006                     	xdef	_init_gpio
6007                     	xdef	_init_uart1
6008                     	xdef	_init_clock
6009                     	xdef	_HALT_DELAY
6029                     	end
