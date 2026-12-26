   1                     ; C Compiler for STM8 (COSMIC Software)
   2                     ; Parser V4.11.13 - 05 Feb 2019
   3                     ; Generator (Limited) V4.4.9 - 06 Feb 2019
  43                     ; 53 void UART1_DeInit(void)
  43                     ; 54 {
  45                     .text:	section	.text,new
  46  0000               _UART1_DeInit:
  50                     ; 57   (void)UART1->SR;
  52  0000 c65230        	ld	a,21040
  53                     ; 58   (void)UART1->DR;
  55  0003 c65231        	ld	a,21041
  56                     ; 60   UART1->BRR2 = UART1_BRR2_RESET_VALUE;  /* Set UART1_BRR2 to reset value 0x00 */
  58  0006 725f5233      	clr	21043
  59                     ; 61   UART1->BRR1 = UART1_BRR1_RESET_VALUE;  /* Set UART1_BRR1 to reset value 0x00 */
  61  000a 725f5232      	clr	21042
  62                     ; 63   UART1->CR1 = UART1_CR1_RESET_VALUE;  /* Set UART1_CR1 to reset value 0x00 */
  64  000e 725f5234      	clr	21044
  65                     ; 64   UART1->CR2 = UART1_CR2_RESET_VALUE;  /* Set UART1_CR2 to reset value 0x00 */
  67  0012 725f5235      	clr	21045
  68                     ; 65   UART1->CR3 = UART1_CR3_RESET_VALUE;  /* Set UART1_CR3 to reset value 0x00 */
  70  0016 725f5236      	clr	21046
  71                     ; 66   UART1->CR4 = UART1_CR4_RESET_VALUE;  /* Set UART1_CR4 to reset value 0x00 */
  73  001a 725f5237      	clr	21047
  74                     ; 67   UART1->CR5 = UART1_CR5_RESET_VALUE;  /* Set UART1_CR5 to reset value 0x00 */
  76  001e 725f5238      	clr	21048
  77                     ; 69   UART1->GTR = UART1_GTR_RESET_VALUE;
  79  0022 725f5239      	clr	21049
  80                     ; 70   UART1->PSCR = UART1_PSCR_RESET_VALUE;
  82  0026 725f523a      	clr	21050
  83                     ; 71 }
  86  002a 81            	ret
 390                     .const:	section	.text
 391  0000               L21:
 392  0000 00098969      	dc.l	625001
 393  0004               L25:
 394  0004 00000064      	dc.l	100
 395                     ; 90 void UART1_Init(uint32_t BaudRate, UART1_WordLength_TypeDef WordLength, 
 395                     ; 91                 UART1_StopBits_TypeDef StopBits, UART1_Parity_TypeDef Parity, 
 395                     ; 92                 UART1_SyncMode_TypeDef SyncMode, UART1_Mode_TypeDef Mode)
 395                     ; 93 {
 396                     .text:	section	.text,new
 397  0000               _UART1_Init:
 399  0000 520c          	subw	sp,#12
 400       0000000c      OFST:	set	12
 403                     ; 94   uint32_t BaudRate_Mantissa = 0, BaudRate_Mantissa100 = 0;
 407                     ; 97   assert_param(IS_UART1_BAUDRATE_OK(BaudRate));
 409  0002 96            	ldw	x,sp
 410  0003 1c000f        	addw	x,#OFST+3
 411  0006 cd0000        	call	c_ltor
 413  0009 ae0000        	ldw	x,#L21
 414  000c cd0000        	call	c_lcmp
 416  000f 2403          	jruge	L01
 417  0011 4f            	clr	a
 418  0012 2010          	jra	L41
 419  0014               L01:
 420  0014 ae0061        	ldw	x,#97
 421  0017 89            	pushw	x
 422  0018 ae0000        	ldw	x,#0
 423  001b 89            	pushw	x
 424  001c ae0008        	ldw	x,#L371
 425  001f cd0000        	call	_assert_failed
 427  0022 5b04          	addw	sp,#4
 428  0024               L41:
 429                     ; 98   assert_param(IS_UART1_WORDLENGTH_OK(WordLength));
 431  0024 0d13          	tnz	(OFST+7,sp)
 432  0026 2706          	jreq	L02
 433  0028 7b13          	ld	a,(OFST+7,sp)
 434  002a a110          	cp	a,#16
 435  002c 2603          	jrne	L61
 436  002e               L02:
 437  002e 4f            	clr	a
 438  002f 2010          	jra	L22
 439  0031               L61:
 440  0031 ae0062        	ldw	x,#98
 441  0034 89            	pushw	x
 442  0035 ae0000        	ldw	x,#0
 443  0038 89            	pushw	x
 444  0039 ae0008        	ldw	x,#L371
 445  003c cd0000        	call	_assert_failed
 447  003f 5b04          	addw	sp,#4
 448  0041               L22:
 449                     ; 99   assert_param(IS_UART1_STOPBITS_OK(StopBits));
 451  0041 0d14          	tnz	(OFST+8,sp)
 452  0043 2712          	jreq	L62
 453  0045 7b14          	ld	a,(OFST+8,sp)
 454  0047 a110          	cp	a,#16
 455  0049 270c          	jreq	L62
 456  004b 7b14          	ld	a,(OFST+8,sp)
 457  004d a120          	cp	a,#32
 458  004f 2706          	jreq	L62
 459  0051 7b14          	ld	a,(OFST+8,sp)
 460  0053 a130          	cp	a,#48
 461  0055 2603          	jrne	L42
 462  0057               L62:
 463  0057 4f            	clr	a
 464  0058 2010          	jra	L03
 465  005a               L42:
 466  005a ae0063        	ldw	x,#99
 467  005d 89            	pushw	x
 468  005e ae0000        	ldw	x,#0
 469  0061 89            	pushw	x
 470  0062 ae0008        	ldw	x,#L371
 471  0065 cd0000        	call	_assert_failed
 473  0068 5b04          	addw	sp,#4
 474  006a               L03:
 475                     ; 100   assert_param(IS_UART1_PARITY_OK(Parity));
 477  006a 0d15          	tnz	(OFST+9,sp)
 478  006c 270c          	jreq	L43
 479  006e 7b15          	ld	a,(OFST+9,sp)
 480  0070 a104          	cp	a,#4
 481  0072 2706          	jreq	L43
 482  0074 7b15          	ld	a,(OFST+9,sp)
 483  0076 a106          	cp	a,#6
 484  0078 2603          	jrne	L23
 485  007a               L43:
 486  007a 4f            	clr	a
 487  007b 2010          	jra	L63
 488  007d               L23:
 489  007d ae0064        	ldw	x,#100
 490  0080 89            	pushw	x
 491  0081 ae0000        	ldw	x,#0
 492  0084 89            	pushw	x
 493  0085 ae0008        	ldw	x,#L371
 494  0088 cd0000        	call	_assert_failed
 496  008b 5b04          	addw	sp,#4
 497  008d               L63:
 498                     ; 101   assert_param(IS_UART1_MODE_OK((uint8_t)Mode));
 500  008d 7b17          	ld	a,(OFST+11,sp)
 501  008f a108          	cp	a,#8
 502  0091 2730          	jreq	L24
 503  0093 7b17          	ld	a,(OFST+11,sp)
 504  0095 a140          	cp	a,#64
 505  0097 272a          	jreq	L24
 506  0099 7b17          	ld	a,(OFST+11,sp)
 507  009b a104          	cp	a,#4
 508  009d 2724          	jreq	L24
 509  009f 7b17          	ld	a,(OFST+11,sp)
 510  00a1 a180          	cp	a,#128
 511  00a3 271e          	jreq	L24
 512  00a5 7b17          	ld	a,(OFST+11,sp)
 513  00a7 a10c          	cp	a,#12
 514  00a9 2718          	jreq	L24
 515  00ab 7b17          	ld	a,(OFST+11,sp)
 516  00ad a10c          	cp	a,#12
 517  00af 2712          	jreq	L24
 518  00b1 7b17          	ld	a,(OFST+11,sp)
 519  00b3 a144          	cp	a,#68
 520  00b5 270c          	jreq	L24
 521  00b7 7b17          	ld	a,(OFST+11,sp)
 522  00b9 a1c0          	cp	a,#192
 523  00bb 2706          	jreq	L24
 524  00bd 7b17          	ld	a,(OFST+11,sp)
 525  00bf a188          	cp	a,#136
 526  00c1 2603          	jrne	L04
 527  00c3               L24:
 528  00c3 4f            	clr	a
 529  00c4 2010          	jra	L44
 530  00c6               L04:
 531  00c6 ae0065        	ldw	x,#101
 532  00c9 89            	pushw	x
 533  00ca ae0000        	ldw	x,#0
 534  00cd 89            	pushw	x
 535  00ce ae0008        	ldw	x,#L371
 536  00d1 cd0000        	call	_assert_failed
 538  00d4 5b04          	addw	sp,#4
 539  00d6               L44:
 540                     ; 102   assert_param(IS_UART1_SYNCMODE_OK((uint8_t)SyncMode));
 542  00d6 7b16          	ld	a,(OFST+10,sp)
 543  00d8 a488          	and	a,#136
 544  00da a188          	cp	a,#136
 545  00dc 271b          	jreq	L64
 546  00de 7b16          	ld	a,(OFST+10,sp)
 547  00e0 a444          	and	a,#68
 548  00e2 a144          	cp	a,#68
 549  00e4 2713          	jreq	L64
 550  00e6 7b16          	ld	a,(OFST+10,sp)
 551  00e8 a422          	and	a,#34
 552  00ea a122          	cp	a,#34
 553  00ec 270b          	jreq	L64
 554  00ee 7b16          	ld	a,(OFST+10,sp)
 555  00f0 a411          	and	a,#17
 556  00f2 a111          	cp	a,#17
 557  00f4 2703          	jreq	L64
 558  00f6 4f            	clr	a
 559  00f7 2010          	jra	L05
 560  00f9               L64:
 561  00f9 ae0066        	ldw	x,#102
 562  00fc 89            	pushw	x
 563  00fd ae0000        	ldw	x,#0
 564  0100 89            	pushw	x
 565  0101 ae0008        	ldw	x,#L371
 566  0104 cd0000        	call	_assert_failed
 568  0107 5b04          	addw	sp,#4
 569  0109               L05:
 570                     ; 105   UART1->CR1 &= (uint8_t)(~UART1_CR1_M);  
 572  0109 72195234      	bres	21044,#4
 573                     ; 108   UART1->CR1 |= (uint8_t)WordLength;
 575  010d c65234        	ld	a,21044
 576  0110 1a13          	or	a,(OFST+7,sp)
 577  0112 c75234        	ld	21044,a
 578                     ; 111   UART1->CR3 &= (uint8_t)(~UART1_CR3_STOP);  
 580  0115 c65236        	ld	a,21046
 581  0118 a4cf          	and	a,#207
 582  011a c75236        	ld	21046,a
 583                     ; 113   UART1->CR3 |= (uint8_t)StopBits;  
 585  011d c65236        	ld	a,21046
 586  0120 1a14          	or	a,(OFST+8,sp)
 587  0122 c75236        	ld	21046,a
 588                     ; 116   UART1->CR1 &= (uint8_t)(~(UART1_CR1_PCEN | UART1_CR1_PS  ));  
 590  0125 c65234        	ld	a,21044
 591  0128 a4f9          	and	a,#249
 592  012a c75234        	ld	21044,a
 593                     ; 118   UART1->CR1 |= (uint8_t)Parity;  
 595  012d c65234        	ld	a,21044
 596  0130 1a15          	or	a,(OFST+9,sp)
 597  0132 c75234        	ld	21044,a
 598                     ; 121   UART1->BRR1 &= (uint8_t)(~UART1_BRR1_DIVM);  
 600  0135 725f5232      	clr	21042
 601                     ; 123   UART1->BRR2 &= (uint8_t)(~UART1_BRR2_DIVM);  
 603  0139 c65233        	ld	a,21043
 604  013c a40f          	and	a,#15
 605  013e c75233        	ld	21043,a
 606                     ; 125   UART1->BRR2 &= (uint8_t)(~UART1_BRR2_DIVF);  
 608  0141 c65233        	ld	a,21043
 609  0144 a4f0          	and	a,#240
 610  0146 c75233        	ld	21043,a
 611                     ; 128   BaudRate_Mantissa    = ((uint32_t)CLK_GetClockFreq() / (BaudRate << 4));
 613  0149 96            	ldw	x,sp
 614  014a 1c000f        	addw	x,#OFST+3
 615  014d cd0000        	call	c_ltor
 617  0150 a604          	ld	a,#4
 618  0152 cd0000        	call	c_llsh
 620  0155 96            	ldw	x,sp
 621  0156 1c0001        	addw	x,#OFST-11
 622  0159 cd0000        	call	c_rtol
 625  015c cd0000        	call	_CLK_GetClockFreq
 627  015f 96            	ldw	x,sp
 628  0160 1c0001        	addw	x,#OFST-11
 629  0163 cd0000        	call	c_ludv
 631  0166 96            	ldw	x,sp
 632  0167 1c0009        	addw	x,#OFST-3
 633  016a cd0000        	call	c_rtol
 636                     ; 129   BaudRate_Mantissa100 = (((uint32_t)CLK_GetClockFreq() * 100) / (BaudRate << 4));
 638  016d 96            	ldw	x,sp
 639  016e 1c000f        	addw	x,#OFST+3
 640  0171 cd0000        	call	c_ltor
 642  0174 a604          	ld	a,#4
 643  0176 cd0000        	call	c_llsh
 645  0179 96            	ldw	x,sp
 646  017a 1c0001        	addw	x,#OFST-11
 647  017d cd0000        	call	c_rtol
 650  0180 cd0000        	call	_CLK_GetClockFreq
 652  0183 a664          	ld	a,#100
 653  0185 cd0000        	call	c_smul
 655  0188 96            	ldw	x,sp
 656  0189 1c0001        	addw	x,#OFST-11
 657  018c cd0000        	call	c_ludv
 659  018f 96            	ldw	x,sp
 660  0190 1c0005        	addw	x,#OFST-7
 661  0193 cd0000        	call	c_rtol
 664                     ; 131   UART1->BRR2 |= (uint8_t)((uint8_t)(((BaudRate_Mantissa100 - (BaudRate_Mantissa * 100)) << 4) / 100) & (uint8_t)0x0F); 
 666  0196 96            	ldw	x,sp
 667  0197 1c0009        	addw	x,#OFST-3
 668  019a cd0000        	call	c_ltor
 670  019d a664          	ld	a,#100
 671  019f cd0000        	call	c_smul
 673  01a2 96            	ldw	x,sp
 674  01a3 1c0001        	addw	x,#OFST-11
 675  01a6 cd0000        	call	c_rtol
 678  01a9 96            	ldw	x,sp
 679  01aa 1c0005        	addw	x,#OFST-7
 680  01ad cd0000        	call	c_ltor
 682  01b0 96            	ldw	x,sp
 683  01b1 1c0001        	addw	x,#OFST-11
 684  01b4 cd0000        	call	c_lsub
 686  01b7 a604          	ld	a,#4
 687  01b9 cd0000        	call	c_llsh
 689  01bc ae0004        	ldw	x,#L25
 690  01bf cd0000        	call	c_ludv
 692  01c2 b603          	ld	a,c_lreg+3
 693  01c4 a40f          	and	a,#15
 694  01c6 ca5233        	or	a,21043
 695  01c9 c75233        	ld	21043,a
 696                     ; 133   UART1->BRR2 |= (uint8_t)((BaudRate_Mantissa >> 4) & (uint8_t)0xF0); 
 698  01cc 96            	ldw	x,sp
 699  01cd 1c0009        	addw	x,#OFST-3
 700  01d0 cd0000        	call	c_ltor
 702  01d3 a604          	ld	a,#4
 703  01d5 cd0000        	call	c_lursh
 705  01d8 b603          	ld	a,c_lreg+3
 706  01da a4f0          	and	a,#240
 707  01dc b703          	ld	c_lreg+3,a
 708  01de 3f02          	clr	c_lreg+2
 709  01e0 3f01          	clr	c_lreg+1
 710  01e2 3f00          	clr	c_lreg
 711  01e4 b603          	ld	a,c_lreg+3
 712  01e6 ca5233        	or	a,21043
 713  01e9 c75233        	ld	21043,a
 714                     ; 135   UART1->BRR1 |= (uint8_t)BaudRate_Mantissa;           
 716  01ec c65232        	ld	a,21042
 717  01ef 1a0c          	or	a,(OFST+0,sp)
 718  01f1 c75232        	ld	21042,a
 719                     ; 138   UART1->CR2 &= (uint8_t)~(UART1_CR2_TEN | UART1_CR2_REN); 
 721  01f4 c65235        	ld	a,21045
 722  01f7 a4f3          	and	a,#243
 723  01f9 c75235        	ld	21045,a
 724                     ; 140   UART1->CR3 &= (uint8_t)~(UART1_CR3_CPOL | UART1_CR3_CPHA | UART1_CR3_LBCL); 
 726  01fc c65236        	ld	a,21046
 727  01ff a4f8          	and	a,#248
 728  0201 c75236        	ld	21046,a
 729                     ; 142   UART1->CR3 |= (uint8_t)((uint8_t)SyncMode & (uint8_t)(UART1_CR3_CPOL | 
 729                     ; 143                                                         UART1_CR3_CPHA | UART1_CR3_LBCL));  
 731  0204 7b16          	ld	a,(OFST+10,sp)
 732  0206 a407          	and	a,#7
 733  0208 ca5236        	or	a,21046
 734  020b c75236        	ld	21046,a
 735                     ; 145   if ((uint8_t)(Mode & UART1_MODE_TX_ENABLE))
 737  020e 7b17          	ld	a,(OFST+11,sp)
 738  0210 a504          	bcp	a,#4
 739  0212 2706          	jreq	L571
 740                     ; 148     UART1->CR2 |= (uint8_t)UART1_CR2_TEN;  
 742  0214 72165235      	bset	21045,#3
 744  0218 2004          	jra	L771
 745  021a               L571:
 746                     ; 153     UART1->CR2 &= (uint8_t)(~UART1_CR2_TEN);  
 748  021a 72175235      	bres	21045,#3
 749  021e               L771:
 750                     ; 155   if ((uint8_t)(Mode & UART1_MODE_RX_ENABLE))
 752  021e 7b17          	ld	a,(OFST+11,sp)
 753  0220 a508          	bcp	a,#8
 754  0222 2706          	jreq	L102
 755                     ; 158     UART1->CR2 |= (uint8_t)UART1_CR2_REN;  
 757  0224 72145235      	bset	21045,#2
 759  0228 2004          	jra	L302
 760  022a               L102:
 761                     ; 163     UART1->CR2 &= (uint8_t)(~UART1_CR2_REN);  
 763  022a 72155235      	bres	21045,#2
 764  022e               L302:
 765                     ; 167   if ((uint8_t)(SyncMode & UART1_SYNCMODE_CLOCK_DISABLE))
 767  022e 7b16          	ld	a,(OFST+10,sp)
 768  0230 a580          	bcp	a,#128
 769  0232 2706          	jreq	L502
 770                     ; 170     UART1->CR3 &= (uint8_t)(~UART1_CR3_CKEN); 
 772  0234 72175236      	bres	21046,#3
 774  0238 200a          	jra	L702
 775  023a               L502:
 776                     ; 174     UART1->CR3 |= (uint8_t)((uint8_t)SyncMode & UART1_CR3_CKEN);
 778  023a 7b16          	ld	a,(OFST+10,sp)
 779  023c a408          	and	a,#8
 780  023e ca5236        	or	a,21046
 781  0241 c75236        	ld	21046,a
 782  0244               L702:
 783                     ; 176 }
 786  0244 5b0c          	addw	sp,#12
 787  0246 81            	ret
 842                     ; 184 void UART1_Cmd(FunctionalState NewState)
 842                     ; 185 {
 843                     .text:	section	.text,new
 844  0000               _UART1_Cmd:
 848                     ; 186   if (NewState != DISABLE)
 850  0000 4d            	tnz	a
 851  0001 2706          	jreq	L732
 852                     ; 189     UART1->CR1 &= (uint8_t)(~UART1_CR1_UARTD); 
 854  0003 721b5234      	bres	21044,#5
 856  0007 2004          	jra	L142
 857  0009               L732:
 858                     ; 194     UART1->CR1 |= UART1_CR1_UARTD;  
 860  0009 721a5234      	bset	21044,#5
 861  000d               L142:
 862                     ; 196 }
 865  000d 81            	ret
 991                     ; 211 void UART1_ITConfig(UART1_IT_TypeDef UART1_IT, FunctionalState NewState)
 991                     ; 212 {
 992                     .text:	section	.text,new
 993  0000               _UART1_ITConfig:
 995  0000 89            	pushw	x
 996  0001 89            	pushw	x
 997       00000002      OFST:	set	2
1000                     ; 213   uint8_t uartreg = 0, itpos = 0x00;
1004                     ; 216   assert_param(IS_UART1_CONFIG_IT_OK(UART1_IT));
1006  0002 a30100        	cpw	x,#256
1007  0005 2719          	jreq	L26
1008  0007 a30277        	cpw	x,#631
1009  000a 2714          	jreq	L26
1010  000c a30266        	cpw	x,#614
1011  000f 270f          	jreq	L26
1012  0011 a30205        	cpw	x,#517
1013  0014 270a          	jreq	L26
1014  0016 a30244        	cpw	x,#580
1015  0019 2705          	jreq	L26
1016  001b a30346        	cpw	x,#838
1017  001e 2603          	jrne	L06
1018  0020               L26:
1019  0020 4f            	clr	a
1020  0021 2010          	jra	L46
1021  0023               L06:
1022  0023 ae00d8        	ldw	x,#216
1023  0026 89            	pushw	x
1024  0027 ae0000        	ldw	x,#0
1025  002a 89            	pushw	x
1026  002b ae0008        	ldw	x,#L371
1027  002e cd0000        	call	_assert_failed
1029  0031 5b04          	addw	sp,#4
1030  0033               L46:
1031                     ; 217   assert_param(IS_FUNCTIONALSTATE_OK(NewState));
1033  0033 0d07          	tnz	(OFST+5,sp)
1034  0035 2706          	jreq	L07
1035  0037 7b07          	ld	a,(OFST+5,sp)
1036  0039 a101          	cp	a,#1
1037  003b 2603          	jrne	L66
1038  003d               L07:
1039  003d 4f            	clr	a
1040  003e 2010          	jra	L27
1041  0040               L66:
1042  0040 ae00d9        	ldw	x,#217
1043  0043 89            	pushw	x
1044  0044 ae0000        	ldw	x,#0
1045  0047 89            	pushw	x
1046  0048 ae0008        	ldw	x,#L371
1047  004b cd0000        	call	_assert_failed
1049  004e 5b04          	addw	sp,#4
1050  0050               L27:
1051                     ; 220   uartreg = (uint8_t)((uint16_t)UART1_IT >> 0x08);
1053  0050 7b03          	ld	a,(OFST+1,sp)
1054  0052 6b01          	ld	(OFST-1,sp),a
1056                     ; 222   itpos = (uint8_t)((uint8_t)1 << (uint8_t)((uint8_t)UART1_IT & (uint8_t)0x0F));
1058  0054 7b04          	ld	a,(OFST+2,sp)
1059  0056 a40f          	and	a,#15
1060  0058 5f            	clrw	x
1061  0059 97            	ld	xl,a
1062  005a a601          	ld	a,#1
1063  005c 5d            	tnzw	x
1064  005d 2704          	jreq	L47
1065  005f               L67:
1066  005f 48            	sll	a
1067  0060 5a            	decw	x
1068  0061 26fc          	jrne	L67
1069  0063               L47:
1070  0063 6b02          	ld	(OFST+0,sp),a
1072                     ; 224   if (NewState != DISABLE)
1074  0065 0d07          	tnz	(OFST+5,sp)
1075  0067 272a          	jreq	L123
1076                     ; 227     if (uartreg == 0x01)
1078  0069 7b01          	ld	a,(OFST-1,sp)
1079  006b a101          	cp	a,#1
1080  006d 260a          	jrne	L323
1081                     ; 229       UART1->CR1 |= itpos;
1083  006f c65234        	ld	a,21044
1084  0072 1a02          	or	a,(OFST+0,sp)
1085  0074 c75234        	ld	21044,a
1087  0077 2045          	jra	L333
1088  0079               L323:
1089                     ; 231     else if (uartreg == 0x02)
1091  0079 7b01          	ld	a,(OFST-1,sp)
1092  007b a102          	cp	a,#2
1093  007d 260a          	jrne	L723
1094                     ; 233       UART1->CR2 |= itpos;
1096  007f c65235        	ld	a,21045
1097  0082 1a02          	or	a,(OFST+0,sp)
1098  0084 c75235        	ld	21045,a
1100  0087 2035          	jra	L333
1101  0089               L723:
1102                     ; 237       UART1->CR4 |= itpos;
1104  0089 c65237        	ld	a,21047
1105  008c 1a02          	or	a,(OFST+0,sp)
1106  008e c75237        	ld	21047,a
1107  0091 202b          	jra	L333
1108  0093               L123:
1109                     ; 243     if (uartreg == 0x01)
1111  0093 7b01          	ld	a,(OFST-1,sp)
1112  0095 a101          	cp	a,#1
1113  0097 260b          	jrne	L533
1114                     ; 245       UART1->CR1 &= (uint8_t)(~itpos);
1116  0099 7b02          	ld	a,(OFST+0,sp)
1117  009b 43            	cpl	a
1118  009c c45234        	and	a,21044
1119  009f c75234        	ld	21044,a
1121  00a2 201a          	jra	L333
1122  00a4               L533:
1123                     ; 247     else if (uartreg == 0x02)
1125  00a4 7b01          	ld	a,(OFST-1,sp)
1126  00a6 a102          	cp	a,#2
1127  00a8 260b          	jrne	L143
1128                     ; 249       UART1->CR2 &= (uint8_t)(~itpos);
1130  00aa 7b02          	ld	a,(OFST+0,sp)
1131  00ac 43            	cpl	a
1132  00ad c45235        	and	a,21045
1133  00b0 c75235        	ld	21045,a
1135  00b3 2009          	jra	L333
1136  00b5               L143:
1137                     ; 253       UART1->CR4 &= (uint8_t)(~itpos);
1139  00b5 7b02          	ld	a,(OFST+0,sp)
1140  00b7 43            	cpl	a
1141  00b8 c45237        	and	a,21047
1142  00bb c75237        	ld	21047,a
1143  00be               L333:
1144                     ; 257 }
1147  00be 5b04          	addw	sp,#4
1148  00c0 81            	ret
1185                     ; 265 void UART1_HalfDuplexCmd(FunctionalState NewState)
1185                     ; 266 {
1186                     .text:	section	.text,new
1187  0000               _UART1_HalfDuplexCmd:
1189  0000 88            	push	a
1190       00000000      OFST:	set	0
1193                     ; 267   assert_param(IS_FUNCTIONALSTATE_OK(NewState));
1195  0001 4d            	tnz	a
1196  0002 2704          	jreq	L401
1197  0004 a101          	cp	a,#1
1198  0006 2603          	jrne	L201
1199  0008               L401:
1200  0008 4f            	clr	a
1201  0009 2010          	jra	L601
1202  000b               L201:
1203  000b ae010b        	ldw	x,#267
1204  000e 89            	pushw	x
1205  000f ae0000        	ldw	x,#0
1206  0012 89            	pushw	x
1207  0013 ae0008        	ldw	x,#L371
1208  0016 cd0000        	call	_assert_failed
1210  0019 5b04          	addw	sp,#4
1211  001b               L601:
1212                     ; 269   if (NewState != DISABLE)
1214  001b 0d01          	tnz	(OFST+1,sp)
1215  001d 2706          	jreq	L363
1216                     ; 271     UART1->CR5 |= UART1_CR5_HDSEL;  /**< UART1 Half Duplex Enable  */
1218  001f 72165238      	bset	21048,#3
1220  0023 2004          	jra	L563
1221  0025               L363:
1222                     ; 275     UART1->CR5 &= (uint8_t)~UART1_CR5_HDSEL; /**< UART1 Half Duplex Disable */
1224  0025 72175238      	bres	21048,#3
1225  0029               L563:
1226                     ; 277 }
1229  0029 84            	pop	a
1230  002a 81            	ret
1288                     ; 285 void UART1_IrDAConfig(UART1_IrDAMode_TypeDef UART1_IrDAMode)
1288                     ; 286 {
1289                     .text:	section	.text,new
1290  0000               _UART1_IrDAConfig:
1292  0000 88            	push	a
1293       00000000      OFST:	set	0
1296                     ; 287   assert_param(IS_UART1_IRDAMODE_OK(UART1_IrDAMode));
1298  0001 a101          	cp	a,#1
1299  0003 2703          	jreq	L411
1300  0005 4d            	tnz	a
1301  0006 2603          	jrne	L211
1302  0008               L411:
1303  0008 4f            	clr	a
1304  0009 2010          	jra	L611
1305  000b               L211:
1306  000b ae011f        	ldw	x,#287
1307  000e 89            	pushw	x
1308  000f ae0000        	ldw	x,#0
1309  0012 89            	pushw	x
1310  0013 ae0008        	ldw	x,#L371
1311  0016 cd0000        	call	_assert_failed
1313  0019 5b04          	addw	sp,#4
1314  001b               L611:
1315                     ; 289   if (UART1_IrDAMode != UART1_IRDAMODE_NORMAL)
1317  001b 0d01          	tnz	(OFST+1,sp)
1318  001d 2706          	jreq	L514
1319                     ; 291     UART1->CR5 |= UART1_CR5_IRLP;
1321  001f 72145238      	bset	21048,#2
1323  0023 2004          	jra	L714
1324  0025               L514:
1325                     ; 295     UART1->CR5 &= ((uint8_t)~UART1_CR5_IRLP);
1327  0025 72155238      	bres	21048,#2
1328  0029               L714:
1329                     ; 297 }
1332  0029 84            	pop	a
1333  002a 81            	ret
1369                     ; 305 void UART1_IrDACmd(FunctionalState NewState)
1369                     ; 306 {
1370                     .text:	section	.text,new
1371  0000               _UART1_IrDACmd:
1373  0000 88            	push	a
1374       00000000      OFST:	set	0
1377                     ; 308   assert_param(IS_FUNCTIONALSTATE_OK(NewState));
1379  0001 4d            	tnz	a
1380  0002 2704          	jreq	L421
1381  0004 a101          	cp	a,#1
1382  0006 2603          	jrne	L221
1383  0008               L421:
1384  0008 4f            	clr	a
1385  0009 2010          	jra	L621
1386  000b               L221:
1387  000b ae0134        	ldw	x,#308
1388  000e 89            	pushw	x
1389  000f ae0000        	ldw	x,#0
1390  0012 89            	pushw	x
1391  0013 ae0008        	ldw	x,#L371
1392  0016 cd0000        	call	_assert_failed
1394  0019 5b04          	addw	sp,#4
1395  001b               L621:
1396                     ; 310   if (NewState != DISABLE)
1398  001b 0d01          	tnz	(OFST+1,sp)
1399  001d 2706          	jreq	L734
1400                     ; 313     UART1->CR5 |= UART1_CR5_IREN;
1402  001f 72125238      	bset	21048,#1
1404  0023 2004          	jra	L144
1405  0025               L734:
1406                     ; 318     UART1->CR5 &= ((uint8_t)~UART1_CR5_IREN);
1408  0025 72135238      	bres	21048,#1
1409  0029               L144:
1410                     ; 320 }
1413  0029 84            	pop	a
1414  002a 81            	ret
1474                     ; 329 void UART1_LINBreakDetectionConfig(UART1_LINBreakDetectionLength_TypeDef UART1_LINBreakDetectionLength)
1474                     ; 330 {
1475                     .text:	section	.text,new
1476  0000               _UART1_LINBreakDetectionConfig:
1478  0000 88            	push	a
1479       00000000      OFST:	set	0
1482                     ; 331   assert_param(IS_UART1_LINBREAKDETECTIONLENGTH_OK(UART1_LINBreakDetectionLength));
1484  0001 4d            	tnz	a
1485  0002 2704          	jreq	L431
1486  0004 a101          	cp	a,#1
1487  0006 2603          	jrne	L231
1488  0008               L431:
1489  0008 4f            	clr	a
1490  0009 2010          	jra	L631
1491  000b               L231:
1492  000b ae014b        	ldw	x,#331
1493  000e 89            	pushw	x
1494  000f ae0000        	ldw	x,#0
1495  0012 89            	pushw	x
1496  0013 ae0008        	ldw	x,#L371
1497  0016 cd0000        	call	_assert_failed
1499  0019 5b04          	addw	sp,#4
1500  001b               L631:
1501                     ; 333   if (UART1_LINBreakDetectionLength != UART1_LINBREAKDETECTIONLENGTH_10BITS)
1503  001b 0d01          	tnz	(OFST+1,sp)
1504  001d 2706          	jreq	L174
1505                     ; 335     UART1->CR4 |= UART1_CR4_LBDL;
1507  001f 721a5237      	bset	21047,#5
1509  0023 2004          	jra	L374
1510  0025               L174:
1511                     ; 339     UART1->CR4 &= ((uint8_t)~UART1_CR4_LBDL);
1513  0025 721b5237      	bres	21047,#5
1514  0029               L374:
1515                     ; 341 }
1518  0029 84            	pop	a
1519  002a 81            	ret
1555                     ; 349 void UART1_LINCmd(FunctionalState NewState)
1555                     ; 350 {
1556                     .text:	section	.text,new
1557  0000               _UART1_LINCmd:
1559  0000 88            	push	a
1560       00000000      OFST:	set	0
1563                     ; 351   assert_param(IS_FUNCTIONALSTATE_OK(NewState));
1565  0001 4d            	tnz	a
1566  0002 2704          	jreq	L441
1567  0004 a101          	cp	a,#1
1568  0006 2603          	jrne	L241
1569  0008               L441:
1570  0008 4f            	clr	a
1571  0009 2010          	jra	L641
1572  000b               L241:
1573  000b ae015f        	ldw	x,#351
1574  000e 89            	pushw	x
1575  000f ae0000        	ldw	x,#0
1576  0012 89            	pushw	x
1577  0013 ae0008        	ldw	x,#L371
1578  0016 cd0000        	call	_assert_failed
1580  0019 5b04          	addw	sp,#4
1581  001b               L641:
1582                     ; 353   if (NewState != DISABLE)
1584  001b 0d01          	tnz	(OFST+1,sp)
1585  001d 2706          	jreq	L315
1586                     ; 356     UART1->CR3 |= UART1_CR3_LINEN;
1588  001f 721c5236      	bset	21046,#6
1590  0023 2004          	jra	L515
1591  0025               L315:
1592                     ; 361     UART1->CR3 &= ((uint8_t)~UART1_CR3_LINEN);
1594  0025 721d5236      	bres	21046,#6
1595  0029               L515:
1596                     ; 363 }
1599  0029 84            	pop	a
1600  002a 81            	ret
1636                     ; 371 void UART1_SmartCardCmd(FunctionalState NewState)
1636                     ; 372 {
1637                     .text:	section	.text,new
1638  0000               _UART1_SmartCardCmd:
1640  0000 88            	push	a
1641       00000000      OFST:	set	0
1644                     ; 373   assert_param(IS_FUNCTIONALSTATE_OK(NewState));
1646  0001 4d            	tnz	a
1647  0002 2704          	jreq	L451
1648  0004 a101          	cp	a,#1
1649  0006 2603          	jrne	L251
1650  0008               L451:
1651  0008 4f            	clr	a
1652  0009 2010          	jra	L651
1653  000b               L251:
1654  000b ae0175        	ldw	x,#373
1655  000e 89            	pushw	x
1656  000f ae0000        	ldw	x,#0
1657  0012 89            	pushw	x
1658  0013 ae0008        	ldw	x,#L371
1659  0016 cd0000        	call	_assert_failed
1661  0019 5b04          	addw	sp,#4
1662  001b               L651:
1663                     ; 375   if (NewState != DISABLE)
1665  001b 0d01          	tnz	(OFST+1,sp)
1666  001d 2706          	jreq	L535
1667                     ; 378     UART1->CR5 |= UART1_CR5_SCEN;
1669  001f 721a5238      	bset	21048,#5
1671  0023 2004          	jra	L735
1672  0025               L535:
1673                     ; 383     UART1->CR5 &= ((uint8_t)(~UART1_CR5_SCEN));
1675  0025 721b5238      	bres	21048,#5
1676  0029               L735:
1677                     ; 385 }
1680  0029 84            	pop	a
1681  002a 81            	ret
1718                     ; 394 void UART1_SmartCardNACKCmd(FunctionalState NewState)
1718                     ; 395 {
1719                     .text:	section	.text,new
1720  0000               _UART1_SmartCardNACKCmd:
1722  0000 88            	push	a
1723       00000000      OFST:	set	0
1726                     ; 396   assert_param(IS_FUNCTIONALSTATE_OK(NewState));
1728  0001 4d            	tnz	a
1729  0002 2704          	jreq	L461
1730  0004 a101          	cp	a,#1
1731  0006 2603          	jrne	L261
1732  0008               L461:
1733  0008 4f            	clr	a
1734  0009 2010          	jra	L661
1735  000b               L261:
1736  000b ae018c        	ldw	x,#396
1737  000e 89            	pushw	x
1738  000f ae0000        	ldw	x,#0
1739  0012 89            	pushw	x
1740  0013 ae0008        	ldw	x,#L371
1741  0016 cd0000        	call	_assert_failed
1743  0019 5b04          	addw	sp,#4
1744  001b               L661:
1745                     ; 398   if (NewState != DISABLE)
1747  001b 0d01          	tnz	(OFST+1,sp)
1748  001d 2706          	jreq	L755
1749                     ; 401     UART1->CR5 |= UART1_CR5_NACK;
1751  001f 72185238      	bset	21048,#4
1753  0023 2004          	jra	L165
1754  0025               L755:
1755                     ; 406     UART1->CR5 &= ((uint8_t)~(UART1_CR5_NACK));
1757  0025 72195238      	bres	21048,#4
1758  0029               L165:
1759                     ; 408 }
1762  0029 84            	pop	a
1763  002a 81            	ret
1821                     ; 416 void UART1_WakeUpConfig(UART1_WakeUp_TypeDef UART1_WakeUp)
1821                     ; 417 {
1822                     .text:	section	.text,new
1823  0000               _UART1_WakeUpConfig:
1825  0000 88            	push	a
1826       00000000      OFST:	set	0
1829                     ; 418   assert_param(IS_UART1_WAKEUP_OK(UART1_WakeUp));
1831  0001 4d            	tnz	a
1832  0002 2704          	jreq	L471
1833  0004 a108          	cp	a,#8
1834  0006 2603          	jrne	L271
1835  0008               L471:
1836  0008 4f            	clr	a
1837  0009 2010          	jra	L671
1838  000b               L271:
1839  000b ae01a2        	ldw	x,#418
1840  000e 89            	pushw	x
1841  000f ae0000        	ldw	x,#0
1842  0012 89            	pushw	x
1843  0013 ae0008        	ldw	x,#L371
1844  0016 cd0000        	call	_assert_failed
1846  0019 5b04          	addw	sp,#4
1847  001b               L671:
1848                     ; 420   UART1->CR1 &= ((uint8_t)~UART1_CR1_WAKE);
1850  001b 72175234      	bres	21044,#3
1851                     ; 421   UART1->CR1 |= (uint8_t)UART1_WakeUp;
1853  001f c65234        	ld	a,21044
1854  0022 1a01          	or	a,(OFST+1,sp)
1855  0024 c75234        	ld	21044,a
1856                     ; 422 }
1859  0027 84            	pop	a
1860  0028 81            	ret
1897                     ; 430 void UART1_ReceiverWakeUpCmd(FunctionalState NewState)
1897                     ; 431 {
1898                     .text:	section	.text,new
1899  0000               _UART1_ReceiverWakeUpCmd:
1901  0000 88            	push	a
1902       00000000      OFST:	set	0
1905                     ; 432   assert_param(IS_FUNCTIONALSTATE_OK(NewState));
1907  0001 4d            	tnz	a
1908  0002 2704          	jreq	L402
1909  0004 a101          	cp	a,#1
1910  0006 2603          	jrne	L202
1911  0008               L402:
1912  0008 4f            	clr	a
1913  0009 2010          	jra	L602
1914  000b               L202:
1915  000b ae01b0        	ldw	x,#432
1916  000e 89            	pushw	x
1917  000f ae0000        	ldw	x,#0
1918  0012 89            	pushw	x
1919  0013 ae0008        	ldw	x,#L371
1920  0016 cd0000        	call	_assert_failed
1922  0019 5b04          	addw	sp,#4
1923  001b               L602:
1924                     ; 434   if (NewState != DISABLE)
1926  001b 0d01          	tnz	(OFST+1,sp)
1927  001d 2706          	jreq	L726
1928                     ; 437     UART1->CR2 |= UART1_CR2_RWU;
1930  001f 72125235      	bset	21045,#1
1932  0023 2004          	jra	L136
1933  0025               L726:
1934                     ; 442     UART1->CR2 &= ((uint8_t)~UART1_CR2_RWU);
1936  0025 72135235      	bres	21045,#1
1937  0029               L136:
1938                     ; 444 }
1941  0029 84            	pop	a
1942  002a 81            	ret
1965                     ; 451 uint8_t UART1_ReceiveData8(void)
1965                     ; 452 {
1966                     .text:	section	.text,new
1967  0000               _UART1_ReceiveData8:
1971                     ; 453   return ((uint8_t)UART1->DR);
1973  0000 c65231        	ld	a,21041
1976  0003 81            	ret
2010                     ; 461 uint16_t UART1_ReceiveData9(void)
2010                     ; 462 {
2011                     .text:	section	.text,new
2012  0000               _UART1_ReceiveData9:
2014  0000 89            	pushw	x
2015       00000002      OFST:	set	2
2018                     ; 463   uint16_t temp = 0;
2020                     ; 465   temp = (uint16_t)(((uint16_t)( (uint16_t)UART1->CR1 & (uint16_t)UART1_CR1_R8)) << 1);
2022  0001 c65234        	ld	a,21044
2023  0004 5f            	clrw	x
2024  0005 a480          	and	a,#128
2025  0007 5f            	clrw	x
2026  0008 02            	rlwa	x,a
2027  0009 58            	sllw	x
2028  000a 1f01          	ldw	(OFST-1,sp),x
2030                     ; 466   return (uint16_t)( (((uint16_t) UART1->DR) | temp ) & ((uint16_t)0x01FF));
2032  000c c65231        	ld	a,21041
2033  000f 5f            	clrw	x
2034  0010 97            	ld	xl,a
2035  0011 01            	rrwa	x,a
2036  0012 1a02          	or	a,(OFST+0,sp)
2037  0014 01            	rrwa	x,a
2038  0015 1a01          	or	a,(OFST-1,sp)
2039  0017 01            	rrwa	x,a
2040  0018 01            	rrwa	x,a
2041  0019 a4ff          	and	a,#255
2042  001b 01            	rrwa	x,a
2043  001c a401          	and	a,#1
2044  001e 01            	rrwa	x,a
2047  001f 5b02          	addw	sp,#2
2048  0021 81            	ret
2082                     ; 474 void UART1_SendData8(uint8_t Data)
2082                     ; 475 {
2083                     .text:	section	.text,new
2084  0000               _UART1_SendData8:
2088                     ; 477   UART1->DR = Data;
2090  0000 c75231        	ld	21041,a
2091                     ; 478 }
2094  0003 81            	ret
2128                     ; 486 void UART1_SendData9(uint16_t Data)
2128                     ; 487 {
2129                     .text:	section	.text,new
2130  0000               _UART1_SendData9:
2132  0000 89            	pushw	x
2133       00000000      OFST:	set	0
2136                     ; 489   UART1->CR1 &= ((uint8_t)~UART1_CR1_T8);
2138  0001 721d5234      	bres	21044,#6
2139                     ; 491   UART1->CR1 |= (uint8_t)(((uint8_t)(Data >> 2)) & UART1_CR1_T8);
2141  0005 54            	srlw	x
2142  0006 54            	srlw	x
2143  0007 9f            	ld	a,xl
2144  0008 a440          	and	a,#64
2145  000a ca5234        	or	a,21044
2146  000d c75234        	ld	21044,a
2147                     ; 493   UART1->DR   = (uint8_t)(Data);
2149  0010 7b02          	ld	a,(OFST+2,sp)
2150  0012 c75231        	ld	21041,a
2151                     ; 494 }
2154  0015 85            	popw	x
2155  0016 81            	ret
2178                     ; 501 void UART1_SendBreak(void)
2178                     ; 502 {
2179                     .text:	section	.text,new
2180  0000               _UART1_SendBreak:
2184                     ; 503   UART1->CR2 |= UART1_CR2_SBK;
2186  0000 72105235      	bset	21045,#0
2187                     ; 504 }
2190  0004 81            	ret
2225                     ; 511 void UART1_SetAddress(uint8_t UART1_Address)
2225                     ; 512 {
2226                     .text:	section	.text,new
2227  0000               _UART1_SetAddress:
2229  0000 88            	push	a
2230       00000000      OFST:	set	0
2233                     ; 514   assert_param(IS_UART1_ADDRESS_OK(UART1_Address));
2235  0001 a110          	cp	a,#16
2236  0003 2403          	jruge	L422
2237  0005 4f            	clr	a
2238  0006 2010          	jra	L622
2239  0008               L422:
2240  0008 ae0202        	ldw	x,#514
2241  000b 89            	pushw	x
2242  000c ae0000        	ldw	x,#0
2243  000f 89            	pushw	x
2244  0010 ae0008        	ldw	x,#L371
2245  0013 cd0000        	call	_assert_failed
2247  0016 5b04          	addw	sp,#4
2248  0018               L622:
2249                     ; 517   UART1->CR4 &= ((uint8_t)~UART1_CR4_ADD);
2251  0018 c65237        	ld	a,21047
2252  001b a4f0          	and	a,#240
2253  001d c75237        	ld	21047,a
2254                     ; 519   UART1->CR4 |= UART1_Address;
2256  0020 c65237        	ld	a,21047
2257  0023 1a01          	or	a,(OFST+1,sp)
2258  0025 c75237        	ld	21047,a
2259                     ; 520 }
2262  0028 84            	pop	a
2263  0029 81            	ret
2297                     ; 528 void UART1_SetGuardTime(uint8_t UART1_GuardTime)
2297                     ; 529 {
2298                     .text:	section	.text,new
2299  0000               _UART1_SetGuardTime:
2303                     ; 531   UART1->GTR = UART1_GuardTime;
2305  0000 c75239        	ld	21049,a
2306                     ; 532 }
2309  0003 81            	ret
2343                     ; 556 void UART1_SetPrescaler(uint8_t UART1_Prescaler)
2343                     ; 557 {
2344                     .text:	section	.text,new
2345  0000               _UART1_SetPrescaler:
2349                     ; 559   UART1->PSCR = UART1_Prescaler;
2351  0000 c7523a        	ld	21050,a
2352                     ; 560 }
2355  0003 81            	ret
2499                     ; 568 FlagStatus UART1_GetFlagStatus(UART1_Flag_TypeDef UART1_FLAG)
2499                     ; 569 {
2500                     .text:	section	.text,new
2501  0000               _UART1_GetFlagStatus:
2503  0000 89            	pushw	x
2504  0001 88            	push	a
2505       00000001      OFST:	set	1
2508                     ; 570   FlagStatus status = RESET;
2510                     ; 573   assert_param(IS_UART1_FLAG_OK(UART1_FLAG));
2512  0002 a30080        	cpw	x,#128
2513  0005 272d          	jreq	L042
2514  0007 a30040        	cpw	x,#64
2515  000a 2728          	jreq	L042
2516  000c a30020        	cpw	x,#32
2517  000f 2723          	jreq	L042
2518  0011 a30010        	cpw	x,#16
2519  0014 271e          	jreq	L042
2520  0016 a30008        	cpw	x,#8
2521  0019 2719          	jreq	L042
2522  001b a30004        	cpw	x,#4
2523  001e 2714          	jreq	L042
2524  0020 a30002        	cpw	x,#2
2525  0023 270f          	jreq	L042
2526  0025 a30001        	cpw	x,#1
2527  0028 270a          	jreq	L042
2528  002a a30101        	cpw	x,#257
2529  002d 2705          	jreq	L042
2530  002f a30210        	cpw	x,#528
2531  0032 2603          	jrne	L632
2532  0034               L042:
2533  0034 4f            	clr	a
2534  0035 2010          	jra	L242
2535  0037               L632:
2536  0037 ae023d        	ldw	x,#573
2537  003a 89            	pushw	x
2538  003b ae0000        	ldw	x,#0
2539  003e 89            	pushw	x
2540  003f ae0008        	ldw	x,#L371
2541  0042 cd0000        	call	_assert_failed
2543  0045 5b04          	addw	sp,#4
2544  0047               L242:
2545                     ; 577   if (UART1_FLAG == UART1_FLAG_LBDF)
2547  0047 1e02          	ldw	x,(OFST+1,sp)
2548  0049 a30210        	cpw	x,#528
2549  004c 2611          	jrne	L1601
2550                     ; 579     if ((UART1->CR4 & (uint8_t)UART1_FLAG) != (uint8_t)0x00)
2552  004e c65237        	ld	a,21047
2553  0051 1503          	bcp	a,(OFST+2,sp)
2554  0053 2706          	jreq	L3601
2555                     ; 582       status = SET;
2557  0055 a601          	ld	a,#1
2558  0057 6b01          	ld	(OFST+0,sp),a
2561  0059 202b          	jra	L7601
2562  005b               L3601:
2563                     ; 587       status = RESET;
2565  005b 0f01          	clr	(OFST+0,sp)
2567  005d 2027          	jra	L7601
2568  005f               L1601:
2569                     ; 590   else if (UART1_FLAG == UART1_FLAG_SBK)
2571  005f 1e02          	ldw	x,(OFST+1,sp)
2572  0061 a30101        	cpw	x,#257
2573  0064 2611          	jrne	L1701
2574                     ; 592     if ((UART1->CR2 & (uint8_t)UART1_FLAG) != (uint8_t)0x00)
2576  0066 c65235        	ld	a,21045
2577  0069 1503          	bcp	a,(OFST+2,sp)
2578  006b 2706          	jreq	L3701
2579                     ; 595       status = SET;
2581  006d a601          	ld	a,#1
2582  006f 6b01          	ld	(OFST+0,sp),a
2585  0071 2013          	jra	L7601
2586  0073               L3701:
2587                     ; 600       status = RESET;
2589  0073 0f01          	clr	(OFST+0,sp)
2591  0075 200f          	jra	L7601
2592  0077               L1701:
2593                     ; 605     if ((UART1->SR & (uint8_t)UART1_FLAG) != (uint8_t)0x00)
2595  0077 c65230        	ld	a,21040
2596  007a 1503          	bcp	a,(OFST+2,sp)
2597  007c 2706          	jreq	L1011
2598                     ; 608       status = SET;
2600  007e a601          	ld	a,#1
2601  0080 6b01          	ld	(OFST+0,sp),a
2604  0082 2002          	jra	L7601
2605  0084               L1011:
2606                     ; 613       status = RESET;
2608  0084 0f01          	clr	(OFST+0,sp)
2610  0086               L7601:
2611                     ; 617   return status;
2613  0086 7b01          	ld	a,(OFST+0,sp)
2616  0088 5b03          	addw	sp,#3
2617  008a 81            	ret
2653                     ; 646 void UART1_ClearFlag(UART1_Flag_TypeDef UART1_FLAG)
2653                     ; 647 {
2654                     .text:	section	.text,new
2655  0000               _UART1_ClearFlag:
2657  0000 89            	pushw	x
2658       00000000      OFST:	set	0
2661                     ; 648   assert_param(IS_UART1_CLEAR_FLAG_OK(UART1_FLAG));
2663  0001 a30020        	cpw	x,#32
2664  0004 2705          	jreq	L052
2665  0006 a30210        	cpw	x,#528
2666  0009 2603          	jrne	L642
2667  000b               L052:
2668  000b 4f            	clr	a
2669  000c 2010          	jra	L252
2670  000e               L642:
2671  000e ae0288        	ldw	x,#648
2672  0011 89            	pushw	x
2673  0012 ae0000        	ldw	x,#0
2674  0015 89            	pushw	x
2675  0016 ae0008        	ldw	x,#L371
2676  0019 cd0000        	call	_assert_failed
2678  001c 5b04          	addw	sp,#4
2679  001e               L252:
2680                     ; 651   if (UART1_FLAG == UART1_FLAG_RXNE)
2682  001e 1e01          	ldw	x,(OFST+1,sp)
2683  0020 a30020        	cpw	x,#32
2684  0023 2606          	jrne	L3211
2685                     ; 653     UART1->SR = (uint8_t)~(UART1_SR_RXNE);
2687  0025 35df5230      	mov	21040,#223
2689  0029 2004          	jra	L5211
2690  002b               L3211:
2691                     ; 658     UART1->CR4 &= (uint8_t)~(UART1_CR4_LBDF);
2693  002b 72195237      	bres	21047,#4
2694  002f               L5211:
2695                     ; 660 }
2698  002f 85            	popw	x
2699  0030 81            	ret
2782                     ; 675 ITStatus UART1_GetITStatus(UART1_IT_TypeDef UART1_IT)
2782                     ; 676 {
2783                     .text:	section	.text,new
2784  0000               _UART1_GetITStatus:
2786  0000 89            	pushw	x
2787  0001 89            	pushw	x
2788       00000002      OFST:	set	2
2791                     ; 677   ITStatus pendingbitstatus = RESET;
2793                     ; 678   uint8_t itpos = 0;
2795                     ; 679   uint8_t itmask1 = 0;
2797                     ; 680   uint8_t itmask2 = 0;
2799                     ; 681   uint8_t enablestatus = 0;
2801                     ; 684   assert_param(IS_UART1_GET_IT_OK(UART1_IT));
2803  0002 a30277        	cpw	x,#631
2804  0005 271e          	jreq	L062
2805  0007 a30266        	cpw	x,#614
2806  000a 2719          	jreq	L062
2807  000c a30255        	cpw	x,#597
2808  000f 2714          	jreq	L062
2809  0011 a30244        	cpw	x,#580
2810  0014 270f          	jreq	L062
2811  0016 a30235        	cpw	x,#565
2812  0019 270a          	jreq	L062
2813  001b a30346        	cpw	x,#838
2814  001e 2705          	jreq	L062
2815  0020 a30100        	cpw	x,#256
2816  0023 2603          	jrne	L652
2817  0025               L062:
2818  0025 4f            	clr	a
2819  0026 2010          	jra	L262
2820  0028               L652:
2821  0028 ae02ac        	ldw	x,#684
2822  002b 89            	pushw	x
2823  002c ae0000        	ldw	x,#0
2824  002f 89            	pushw	x
2825  0030 ae0008        	ldw	x,#L371
2826  0033 cd0000        	call	_assert_failed
2828  0036 5b04          	addw	sp,#4
2829  0038               L262:
2830                     ; 687   itpos = (uint8_t)((uint8_t)1 << (uint8_t)((uint8_t)UART1_IT & (uint8_t)0x0F));
2832  0038 7b04          	ld	a,(OFST+2,sp)
2833  003a a40f          	and	a,#15
2834  003c 5f            	clrw	x
2835  003d 97            	ld	xl,a
2836  003e a601          	ld	a,#1
2837  0040 5d            	tnzw	x
2838  0041 2704          	jreq	L462
2839  0043               L662:
2840  0043 48            	sll	a
2841  0044 5a            	decw	x
2842  0045 26fc          	jrne	L662
2843  0047               L462:
2844  0047 6b01          	ld	(OFST-1,sp),a
2846                     ; 689   itmask1 = (uint8_t)((uint8_t)UART1_IT >> (uint8_t)4);
2848  0049 7b04          	ld	a,(OFST+2,sp)
2849  004b 4e            	swap	a
2850  004c a40f          	and	a,#15
2851  004e 6b02          	ld	(OFST+0,sp),a
2853                     ; 691   itmask2 = (uint8_t)((uint8_t)1 << itmask1);
2855  0050 7b02          	ld	a,(OFST+0,sp)
2856  0052 5f            	clrw	x
2857  0053 97            	ld	xl,a
2858  0054 a601          	ld	a,#1
2859  0056 5d            	tnzw	x
2860  0057 2704          	jreq	L072
2861  0059               L272:
2862  0059 48            	sll	a
2863  005a 5a            	decw	x
2864  005b 26fc          	jrne	L272
2865  005d               L072:
2866  005d 6b02          	ld	(OFST+0,sp),a
2868                     ; 695   if (UART1_IT == UART1_IT_PE)
2870  005f 1e03          	ldw	x,(OFST+1,sp)
2871  0061 a30100        	cpw	x,#256
2872  0064 261c          	jrne	L1711
2873                     ; 698     enablestatus = (uint8_t)((uint8_t)UART1->CR1 & itmask2);
2875  0066 c65234        	ld	a,21044
2876  0069 1402          	and	a,(OFST+0,sp)
2877  006b 6b02          	ld	(OFST+0,sp),a
2879                     ; 701     if (((UART1->SR & itpos) != (uint8_t)0x00) && enablestatus)
2881  006d c65230        	ld	a,21040
2882  0070 1501          	bcp	a,(OFST-1,sp)
2883  0072 270a          	jreq	L3711
2885  0074 0d02          	tnz	(OFST+0,sp)
2886  0076 2706          	jreq	L3711
2887                     ; 704       pendingbitstatus = SET;
2889  0078 a601          	ld	a,#1
2890  007a 6b02          	ld	(OFST+0,sp),a
2893  007c 2041          	jra	L7711
2894  007e               L3711:
2895                     ; 709       pendingbitstatus = RESET;
2897  007e 0f02          	clr	(OFST+0,sp)
2899  0080 203d          	jra	L7711
2900  0082               L1711:
2901                     ; 713   else if (UART1_IT == UART1_IT_LBDF)
2903  0082 1e03          	ldw	x,(OFST+1,sp)
2904  0084 a30346        	cpw	x,#838
2905  0087 261c          	jrne	L1021
2906                     ; 716     enablestatus = (uint8_t)((uint8_t)UART1->CR4 & itmask2);
2908  0089 c65237        	ld	a,21047
2909  008c 1402          	and	a,(OFST+0,sp)
2910  008e 6b02          	ld	(OFST+0,sp),a
2912                     ; 718     if (((UART1->CR4 & itpos) != (uint8_t)0x00) && enablestatus)
2914  0090 c65237        	ld	a,21047
2915  0093 1501          	bcp	a,(OFST-1,sp)
2916  0095 270a          	jreq	L3021
2918  0097 0d02          	tnz	(OFST+0,sp)
2919  0099 2706          	jreq	L3021
2920                     ; 721       pendingbitstatus = SET;
2922  009b a601          	ld	a,#1
2923  009d 6b02          	ld	(OFST+0,sp),a
2926  009f 201e          	jra	L7711
2927  00a1               L3021:
2928                     ; 726       pendingbitstatus = RESET;
2930  00a1 0f02          	clr	(OFST+0,sp)
2932  00a3 201a          	jra	L7711
2933  00a5               L1021:
2934                     ; 732     enablestatus = (uint8_t)((uint8_t)UART1->CR2 & itmask2);
2936  00a5 c65235        	ld	a,21045
2937  00a8 1402          	and	a,(OFST+0,sp)
2938  00aa 6b02          	ld	(OFST+0,sp),a
2940                     ; 734     if (((UART1->SR & itpos) != (uint8_t)0x00) && enablestatus)
2942  00ac c65230        	ld	a,21040
2943  00af 1501          	bcp	a,(OFST-1,sp)
2944  00b1 270a          	jreq	L1121
2946  00b3 0d02          	tnz	(OFST+0,sp)
2947  00b5 2706          	jreq	L1121
2948                     ; 737       pendingbitstatus = SET;
2950  00b7 a601          	ld	a,#1
2951  00b9 6b02          	ld	(OFST+0,sp),a
2954  00bb 2002          	jra	L7711
2955  00bd               L1121:
2956                     ; 742       pendingbitstatus = RESET;
2958  00bd 0f02          	clr	(OFST+0,sp)
2960  00bf               L7711:
2961                     ; 747   return  pendingbitstatus;
2963  00bf 7b02          	ld	a,(OFST+0,sp)
2966  00c1 5b04          	addw	sp,#4
2967  00c3 81            	ret
3004                     ; 775 void UART1_ClearITPendingBit(UART1_IT_TypeDef UART1_IT)
3004                     ; 776 {
3005                     .text:	section	.text,new
3006  0000               _UART1_ClearITPendingBit:
3008  0000 89            	pushw	x
3009       00000000      OFST:	set	0
3012                     ; 777   assert_param(IS_UART1_CLEAR_IT_OK(UART1_IT));
3014  0001 a30255        	cpw	x,#597
3015  0004 2705          	jreq	L003
3016  0006 a30346        	cpw	x,#838
3017  0009 2603          	jrne	L672
3018  000b               L003:
3019  000b 4f            	clr	a
3020  000c 2010          	jra	L203
3021  000e               L672:
3022  000e ae0309        	ldw	x,#777
3023  0011 89            	pushw	x
3024  0012 ae0000        	ldw	x,#0
3025  0015 89            	pushw	x
3026  0016 ae0008        	ldw	x,#L371
3027  0019 cd0000        	call	_assert_failed
3029  001c 5b04          	addw	sp,#4
3030  001e               L203:
3031                     ; 780   if (UART1_IT == UART1_IT_RXNE)
3033  001e 1e01          	ldw	x,(OFST+1,sp)
3034  0020 a30255        	cpw	x,#597
3035  0023 2606          	jrne	L3321
3036                     ; 782     UART1->SR = (uint8_t)~(UART1_SR_RXNE);
3038  0025 35df5230      	mov	21040,#223
3040  0029 2004          	jra	L5321
3041  002b               L3321:
3042                     ; 787     UART1->CR4 &= (uint8_t)~(UART1_CR4_LBDF);
3044  002b 72195237      	bres	21047,#4
3045  002f               L5321:
3046                     ; 789 }
3049  002f 85            	popw	x
3050  0030 81            	ret
3063                     	xdef	_UART1_ClearITPendingBit
3064                     	xdef	_UART1_GetITStatus
3065                     	xdef	_UART1_ClearFlag
3066                     	xdef	_UART1_GetFlagStatus
3067                     	xdef	_UART1_SetPrescaler
3068                     	xdef	_UART1_SetGuardTime
3069                     	xdef	_UART1_SetAddress
3070                     	xdef	_UART1_SendBreak
3071                     	xdef	_UART1_SendData9
3072                     	xdef	_UART1_SendData8
3073                     	xdef	_UART1_ReceiveData9
3074                     	xdef	_UART1_ReceiveData8
3075                     	xdef	_UART1_ReceiverWakeUpCmd
3076                     	xdef	_UART1_WakeUpConfig
3077                     	xdef	_UART1_SmartCardNACKCmd
3078                     	xdef	_UART1_SmartCardCmd
3079                     	xdef	_UART1_LINCmd
3080                     	xdef	_UART1_LINBreakDetectionConfig
3081                     	xdef	_UART1_IrDACmd
3082                     	xdef	_UART1_IrDAConfig
3083                     	xdef	_UART1_HalfDuplexCmd
3084                     	xdef	_UART1_ITConfig
3085                     	xdef	_UART1_Cmd
3086                     	xdef	_UART1_Init
3087                     	xdef	_UART1_DeInit
3088                     	xref	_assert_failed
3089                     	xref	_CLK_GetClockFreq
3090                     	switch	.const
3091  0008               L371:
3092  0008 6c6962726172  	dc.b	"libraries\src\stm8"
3093  001a 735f75617274  	dc.b	"s_uart1.c",0
3094                     	xref.b	c_lreg
3095                     	xref.b	c_x
3115                     	xref	c_lursh
3116                     	xref	c_lsub
3117                     	xref	c_smul
3118                     	xref	c_ludv
3119                     	xref	c_rtol
3120                     	xref	c_llsh
3121                     	xref	c_lcmp
3122                     	xref	c_ltor
3123                     	end
