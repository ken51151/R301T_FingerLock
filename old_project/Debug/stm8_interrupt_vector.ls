   1                     ; C Compiler for STM8 (COSMIC Software)
   2                     ; Parser V4.11.13 - 05 Feb 2019
   3                     ; Generator (Limited) V4.4.9 - 06 Feb 2019
2201                     ; 15 @far @interrupt void NonHandledInterrupt (void)
2201                     ; 16 {
2202                     .text:	section	.text,new
2203  0000               f_NonHandledInterrupt:
2207                     ; 20 	return;
2210  0000 80            	iret
2212                     	bsct
2213  0000               _rxByte:
2214  0000 00            	dc.b	0
2215  0001               _rxIdx:
2216  0001 00            	dc.b	0
2217  0002               _rxPackLen:
2218  0002 0000          	dc.w	0
2219  0004               _halt_now:
2220  0004 00            	dc.b	0
2250                     ; 39 @far @interrupt void UART1_Rx_IRQHandler (void)
2250                     ; 40 {	
2251                     .text:	section	.text,new
2252  0000               f_UART1_Rx_IRQHandler:
2254       00000001      OFST:	set	1
2255  0000 88            	push	a
2258                     ; 44 	if(UART1_SR & 0x20){
2260  0001 c65230        	ld	a,_UART1_SR
2261  0004 a520          	bcp	a,#32
2262  0006 2604          	jrne	L41
2263  0008 acf300f3      	jpf	L1541
2264  000c               L41:
2265                     ; 45 		UART1_SR &= ~0x20;
2267  000c 721b5230      	bres	_UART1_SR,#5
2268                     ; 47 		rxByte = UART1_DR;
2270  0010 5552310000    	mov	_rxByte,_UART1_DR
2271                     ; 49 		if(rxLen[rxIdx] < 2){
2273  0015 b601          	ld	a,_rxIdx
2274  0017 5f            	clrw	x
2275  0018 97            	ld	xl,a
2276  0019 e600          	ld	a,(_rxLen,x)
2277  001b a102          	cp	a,#2
2278  001d 2447          	jruge	L3541
2279                     ; 51 			if((rxLen[rxIdx]==0) && (rxByte==0xEF) || 
2279                     ; 52 			   (rxLen[rxIdx]==1) && (rxByte==0x01) ){
2281  001f b601          	ld	a,_rxIdx
2282  0021 5f            	clrw	x
2283  0022 97            	ld	xl,a
2284  0023 6d00          	tnz	(_rxLen,x)
2285  0025 2606          	jrne	L1641
2287  0027 b600          	ld	a,_rxByte
2288  0029 a1ef          	cp	a,#239
2289  002b 2710          	jreq	L7541
2290  002d               L1641:
2292  002d b601          	ld	a,_rxIdx
2293  002f 5f            	clrw	x
2294  0030 97            	ld	xl,a
2295  0031 e600          	ld	a,(_rxLen,x)
2296  0033 a101          	cp	a,#1
2297  0035 2625          	jrne	L5541
2299  0037 b600          	ld	a,_rxByte
2300  0039 a101          	cp	a,#1
2301  003b 261f          	jrne	L5541
2302  003d               L7541:
2303                     ; 54 				rxBuf[rxIdx][rxLen[rxIdx]++] = rxByte;
2305  003d b601          	ld	a,_rxIdx
2306  003f 5f            	clrw	x
2307  0040 97            	ld	xl,a
2308  0041 e600          	ld	a,(_rxLen,x)
2309  0043 6c00          	inc	(_rxLen,x)
2310  0045 6b01          	ld	(OFST+0,sp),a
2312  0047 b601          	ld	a,_rxIdx
2313  0049 97            	ld	xl,a
2314  004a a632          	ld	a,#50
2315  004c 42            	mul	x,a
2316  004d 01            	rrwa	x,a
2317  004e 1b01          	add	a,(OFST+0,sp)
2318  0050 2401          	jrnc	L01
2319  0052 5c            	incw	x
2320  0053               L01:
2321  0053 02            	rlwa	x,a
2322  0054 b600          	ld	a,_rxByte
2323  0056 e700          	ld	(_rxBuf,x),a
2325  0058 acf300f3      	jpf	L1541
2326  005c               L5541:
2327                     ; 58 				rxLen[rxIdx] = 0;
2329  005c b601          	ld	a,_rxIdx
2330  005e 5f            	clrw	x
2331  005f 97            	ld	xl,a
2332  0060 6f00          	clr	(_rxLen,x)
2333  0062 acf300f3      	jpf	L1541
2334  0066               L3541:
2335                     ; 63 			rxBuf[rxIdx][rxLen[rxIdx]++] = rxByte;
2337  0066 b601          	ld	a,_rxIdx
2338  0068 5f            	clrw	x
2339  0069 97            	ld	xl,a
2340  006a e600          	ld	a,(_rxLen,x)
2341  006c 6c00          	inc	(_rxLen,x)
2342  006e 6b01          	ld	(OFST+0,sp),a
2344  0070 b601          	ld	a,_rxIdx
2345  0072 97            	ld	xl,a
2346  0073 a632          	ld	a,#50
2347  0075 42            	mul	x,a
2348  0076 01            	rrwa	x,a
2349  0077 1b01          	add	a,(OFST+0,sp)
2350  0079 2401          	jrnc	L21
2351  007b 5c            	incw	x
2352  007c               L21:
2353  007c 02            	rlwa	x,a
2354  007d b600          	ld	a,_rxByte
2355  007f e700          	ld	(_rxBuf,x),a
2356                     ; 65 			if(rxLen[rxIdx] == 9){
2358  0081 b601          	ld	a,_rxIdx
2359  0083 5f            	clrw	x
2360  0084 97            	ld	xl,a
2361  0085 e600          	ld	a,(_rxLen,x)
2362  0087 a109          	cp	a,#9
2363  0089 261c          	jrne	L7641
2364                     ; 67 				rxPackLen = ((rxBuf[rxIdx][7] << 8) | rxBuf[rxIdx][8]) +9;
2366  008b b601          	ld	a,_rxIdx
2367  008d 97            	ld	xl,a
2368  008e a632          	ld	a,#50
2369  0090 42            	mul	x,a
2370  0091 e607          	ld	a,(_rxBuf+7,x)
2371  0093 5f            	clrw	x
2372  0094 97            	ld	xl,a
2373  0095 89            	pushw	x
2374  0096 b601          	ld	a,_rxIdx
2375  0098 97            	ld	xl,a
2376  0099 a632          	ld	a,#50
2377  009b 42            	mul	x,a
2378  009c e608          	ld	a,(_rxBuf+8,x)
2379  009e 85            	popw	x
2380  009f 02            	rlwa	x,a
2381  00a0 1c0009        	addw	x,#9
2382  00a3 bf02          	ldw	_rxPackLen,x
2384  00a5 204c          	jra	L1541
2385  00a7               L7641:
2386                     ; 69 			}else if(rxLen[rxIdx] < 9){
2388  00a7 b601          	ld	a,_rxIdx
2389  00a9 5f            	clrw	x
2390  00aa 97            	ld	xl,a
2391  00ab e600          	ld	a,(_rxLen,x)
2392  00ad a109          	cp	a,#9
2393  00af 2542          	jrult	L1541
2395                     ; 72 			}else if(rxLen[rxIdx] >= rxPackLen){
2397  00b1 b601          	ld	a,_rxIdx
2398  00b3 5f            	clrw	x
2399  00b4 97            	ld	xl,a
2400  00b5 e600          	ld	a,(_rxLen,x)
2401  00b7 5f            	clrw	x
2402  00b8 97            	ld	xl,a
2403  00b9 b302          	cpw	x,_rxPackLen
2404  00bb 251b          	jrult	L7741
2405                     ; 75 				rxFlag[rxIdx] = rxLen[rxIdx];
2407  00bd b601          	ld	a,_rxIdx
2408  00bf 5f            	clrw	x
2409  00c0 97            	ld	xl,a
2410  00c1 e600          	ld	a,(_rxLen,x)
2411  00c3 e700          	ld	(_rxFlag,x),a
2412                     ; 76 				rxIdx = (++rxIdx) % RX_INDEX_COUNT;
2414  00c5 3c01          	inc	_rxIdx
2415  00c7 b601          	ld	a,_rxIdx
2416  00c9 a401          	and	a,#1
2417  00cb b701          	ld	_rxIdx,a
2418                     ; 77 				rxLen[rxIdx] = 0;
2420  00cd b601          	ld	a,_rxIdx
2421  00cf 5f            	clrw	x
2422  00d0 97            	ld	xl,a
2423  00d1 6f00          	clr	(_rxLen,x)
2424                     ; 78 				rxPackLen = 0;
2426  00d3 5f            	clrw	x
2427  00d4 bf02          	ldw	_rxPackLen,x
2429  00d6 201b          	jra	L1541
2430  00d8               L7741:
2431                     ; 80 			}else if(rxLen[rxIdx] >= RX_CMD_LEN){
2433  00d8 b601          	ld	a,_rxIdx
2434  00da 5f            	clrw	x
2435  00db 97            	ld	xl,a
2436  00dc e600          	ld	a,(_rxLen,x)
2437  00de a132          	cp	a,#50
2438  00e0 2511          	jrult	L1541
2439                     ; 82 				rxIdx = (++rxIdx) % RX_INDEX_COUNT;
2441  00e2 3c01          	inc	_rxIdx
2442  00e4 b601          	ld	a,_rxIdx
2443  00e6 a401          	and	a,#1
2444  00e8 b701          	ld	_rxIdx,a
2445                     ; 83 				rxLen[rxIdx] = 0;
2447  00ea b601          	ld	a,_rxIdx
2448  00ec 5f            	clrw	x
2449  00ed 97            	ld	xl,a
2450  00ee 6f00          	clr	(_rxLen,x)
2451                     ; 84 				rxPackLen = 0;
2453  00f0 5f            	clrw	x
2454  00f1 bf02          	ldw	_rxPackLen,x
2455  00f3               L1541:
2456                     ; 90 	return;
2459  00f3 84            	pop	a
2460  00f4 80            	iret
2462                     	bsct
2463  0005               _touch_flag:
2464  0005 00            	dc.b	0
2490                     ; 94 @far @interrupt void PortB_Ext_IRQHandler (void){
2491                     .text:	section	.text,new
2492  0000               f_PortB_Ext_IRQHandler:
2496                     ; 95 	if(!TOUCH_PIN){			// Touch Pin = Low (Finger Exist)
2498  0000 c65006        	ld	a,_PB_IDR
2499  0003 a520          	bcp	a,#32
2500  0005 260e          	jrne	L5151
2501                     ; 96 		touch_flag = true;
2503  0007 35010005      	mov	_touch_flag,#1
2504                     ; 97 		if(halt_now){			// Wake-up form halt
2506  000b 3d04          	tnz	_halt_now
2507  000d 2706          	jreq	L5151
2508                     ; 98 			halt_now = false;
2510  000f 3f04          	clr	_halt_now
2511                     ; 99 			WWDG_CR = 0x80;		// WatchDog Enable (Reset STM8)
2513  0011 358050d1      	mov	_WWDG_CR,#128
2514  0015               L5151:
2515                     ; 106 	return;
2518  0015 80            	iret
2520                     	bsct
2521  0006               _idle_flag:
2522  0006 00            	dc.b	0
2548                     ; 110 @far @interrupt void Timer2_Overflow (void){
2549                     .text:	section	.text,new
2550  0000               f_Timer2_Overflow:
2552  0000 8a            	push	cc
2553  0001 84            	pop	a
2554  0002 a4bf          	and	a,#191
2555  0004 88            	push	a
2556  0005 86            	pop	cc
2557  0006 3b0002        	push	c_x+2
2558  0009 be00          	ldw	x,c_x
2559  000b 89            	pushw	x
2560  000c 3b0002        	push	c_y+2
2561  000f be00          	ldw	x,c_y
2562  0011 89            	pushw	x
2565                     ; 111 	clrbit(TIM2_SR1, 0);		// Clear Trigger&Update Flag
2567  0012 72115304      	bres	_TIM2_SR1,#0
2568                     ; 113 	if(idle_flag){
2570  0016 3d06          	tnz	_idle_flag
2571  0018 270a          	jreq	L1351
2572                     ; 114 		deinit_all();
2574  001a cd0000        	call	_deinit_all
2576                     ; 115 		halt_now = true;
2578  001d 35010004      	mov	_halt_now,#1
2579                     ; 116 		_asm("halt\n");		// Halt Mode
2582  0021 8e            halt
2585  0022 2004          	jra	L3351
2586  0024               L1351:
2587                     ; 118 		idle_flag = true;
2589  0024 35010006      	mov	_idle_flag,#1
2590  0028               L3351:
2591                     ; 121 	return;
2594  0028 85            	popw	x
2595  0029 bf00          	ldw	c_y,x
2596  002b 320002        	pop	c_y+2
2597  002e 85            	popw	x
2598  002f bf00          	ldw	c_x,x
2599  0031 320002        	pop	c_x+2
2600  0034 80            	iret
2602                     	bsct
2603  0007               L5351_Tcount:
2604  0007 0000          	dc.w	0
2628                     ; 126 @far @interrupt void Timer4_Overflow (void){
2629                     .text:	section	.text,new
2630  0000               f_Timer4_Overflow:
2634                     ; 128 	if(Tcount < 2000)
2636  0000 be07          	ldw	x,L5351_Tcount
2637  0002 a307d0        	cpw	x,#2000
2638  0005 2409          	jruge	L7451
2639                     ; 129 		Tcount++;
2641  0007 be07          	ldw	x,L5351_Tcount
2642  0009 1c0001        	addw	x,#1
2643  000c bf07          	ldw	L5351_Tcount,x
2645  000e 2007          	jra	L1551
2646  0010               L7451:
2647                     ; 131 		revbit(PB_ODR, 5);	// Test LED rev
2649  0010 901a5005      	bcpl	_PB_ODR,#5
2650                     ; 132 		Tcount = 0;
2652  0014 5f            	clrw	x
2653  0015 bf07          	ldw	L5351_Tcount,x
2654  0017               L1551:
2655                     ; 134 	TIM4_SR = 0x00;				// Clear Trigger&Update Flag
2657  0017 725f5344      	clr	_TIM4_SR
2658                     ; 135 	return;
2661  001b 80            	iret
2663                     .const:	section	.text
2664  0000               __vectab:
2665  0000 82            	dc.b	130
2667  0001 00            	dc.b	page(__stext)
2668  0002 0000          	dc.w	__stext
2669  0004 82            	dc.b	130
2671  0005 00            	dc.b	page(f_NonHandledInterrupt)
2672  0006 0000          	dc.w	f_NonHandledInterrupt
2673  0008 82            	dc.b	130
2675  0009 00            	dc.b	page(f_NonHandledInterrupt)
2676  000a 0000          	dc.w	f_NonHandledInterrupt
2677  000c 82            	dc.b	130
2679  000d 00            	dc.b	page(f_NonHandledInterrupt)
2680  000e 0000          	dc.w	f_NonHandledInterrupt
2681  0010 82            	dc.b	130
2683  0011 00            	dc.b	page(f_NonHandledInterrupt)
2684  0012 0000          	dc.w	f_NonHandledInterrupt
2685  0014 82            	dc.b	130
2687  0015 00            	dc.b	page(f_NonHandledInterrupt)
2688  0016 0000          	dc.w	f_NonHandledInterrupt
2689  0018 82            	dc.b	130
2691  0019 00            	dc.b	page(f_PortB_Ext_IRQHandler)
2692  001a 0000          	dc.w	f_PortB_Ext_IRQHandler
2693  001c 82            	dc.b	130
2695  001d 00            	dc.b	page(f_NonHandledInterrupt)
2696  001e 0000          	dc.w	f_NonHandledInterrupt
2697  0020 82            	dc.b	130
2699  0021 00            	dc.b	page(f_NonHandledInterrupt)
2700  0022 0000          	dc.w	f_NonHandledInterrupt
2701  0024 82            	dc.b	130
2703  0025 00            	dc.b	page(f_NonHandledInterrupt)
2704  0026 0000          	dc.w	f_NonHandledInterrupt
2705  0028 82            	dc.b	130
2707  0029 00            	dc.b	page(f_NonHandledInterrupt)
2708  002a 0000          	dc.w	f_NonHandledInterrupt
2709  002c 82            	dc.b	130
2711  002d 00            	dc.b	page(f_NonHandledInterrupt)
2712  002e 0000          	dc.w	f_NonHandledInterrupt
2713  0030 82            	dc.b	130
2715  0031 00            	dc.b	page(f_NonHandledInterrupt)
2716  0032 0000          	dc.w	f_NonHandledInterrupt
2717  0034 82            	dc.b	130
2719  0035 00            	dc.b	page(f_NonHandledInterrupt)
2720  0036 0000          	dc.w	f_NonHandledInterrupt
2721  0038 82            	dc.b	130
2723  0039 00            	dc.b	page(f_NonHandledInterrupt)
2724  003a 0000          	dc.w	f_NonHandledInterrupt
2725  003c 82            	dc.b	130
2727  003d 00            	dc.b	page(f_Timer2_Overflow)
2728  003e 0000          	dc.w	f_Timer2_Overflow
2729  0040 82            	dc.b	130
2731  0041 00            	dc.b	page(f_NonHandledInterrupt)
2732  0042 0000          	dc.w	f_NonHandledInterrupt
2733  0044 82            	dc.b	130
2735  0045 00            	dc.b	page(f_NonHandledInterrupt)
2736  0046 0000          	dc.w	f_NonHandledInterrupt
2737  0048 82            	dc.b	130
2739  0049 00            	dc.b	page(f_NonHandledInterrupt)
2740  004a 0000          	dc.w	f_NonHandledInterrupt
2741  004c 82            	dc.b	130
2743  004d 00            	dc.b	page(f_NonHandledInterrupt)
2744  004e 0000          	dc.w	f_NonHandledInterrupt
2745  0050 82            	dc.b	130
2747  0051 00            	dc.b	page(f_UART1_Rx_IRQHandler)
2748  0052 0000          	dc.w	f_UART1_Rx_IRQHandler
2749  0054 82            	dc.b	130
2751  0055 00            	dc.b	page(f_NonHandledInterrupt)
2752  0056 0000          	dc.w	f_NonHandledInterrupt
2753  0058 82            	dc.b	130
2755  0059 00            	dc.b	page(f_NonHandledInterrupt)
2756  005a 0000          	dc.w	f_NonHandledInterrupt
2757  005c 82            	dc.b	130
2759  005d 00            	dc.b	page(f_NonHandledInterrupt)
2760  005e 0000          	dc.w	f_NonHandledInterrupt
2761  0060 82            	dc.b	130
2763  0061 00            	dc.b	page(f_NonHandledInterrupt)
2764  0062 0000          	dc.w	f_NonHandledInterrupt
2765  0064 82            	dc.b	130
2767  0065 00            	dc.b	page(f_Timer4_Overflow)
2768  0066 0000          	dc.w	f_Timer4_Overflow
2769  0068 82            	dc.b	130
2771  0069 00            	dc.b	page(f_NonHandledInterrupt)
2772  006a 0000          	dc.w	f_NonHandledInterrupt
2773  006c 82            	dc.b	130
2775  006d 00            	dc.b	page(f_NonHandledInterrupt)
2776  006e 0000          	dc.w	f_NonHandledInterrupt
2777  0070 82            	dc.b	130
2779  0071 00            	dc.b	page(f_NonHandledInterrupt)
2780  0072 0000          	dc.w	f_NonHandledInterrupt
2781  0074 82            	dc.b	130
2783  0075 00            	dc.b	page(f_NonHandledInterrupt)
2784  0076 0000          	dc.w	f_NonHandledInterrupt
2785  0078 82            	dc.b	130
2787  0079 00            	dc.b	page(f_NonHandledInterrupt)
2788  007a 0000          	dc.w	f_NonHandledInterrupt
2789  007c 82            	dc.b	130
2791  007d 00            	dc.b	page(f_NonHandledInterrupt)
2792  007e 0000          	dc.w	f_NonHandledInterrupt
2906                     	xdef	__vectab
2907                     	xref	__stext
2908                     	xdef	f_Timer4_Overflow
2909                     	xdef	f_Timer2_Overflow
2910                     	xdef	_idle_flag
2911                     	xdef	f_PortB_Ext_IRQHandler
2912                     	xdef	_touch_flag
2913                     	xdef	f_UART1_Rx_IRQHandler
2914                     	xdef	_halt_now
2915                     	xdef	_rxPackLen
2916                     	xdef	_rxIdx
2917                     	xdef	_rxByte
2918                     	xref	_deinit_all
2919                     	xref.b	_rxFlag
2920                     	xref.b	_rxLen
2921                     	xref.b	_rxBuf
2922                     	xdef	f_NonHandledInterrupt
2923                     	xref.b	c_x
2924                     	xref.b	c_y
2943                     	end
