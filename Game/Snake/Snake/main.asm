;constants
	.equ	right		=	0
	.equ	down		=	1
	.equ	left		=	2
	.equ	up			=	3
	.equ	SNAKEBODY	=	$0500

	.include	"SEGMENTDISP_driver_constants.asm"
	.include	"SPEAKER_driver_constants.asm"
	.include	"DAMX_driver_constants.asm"

;macros
	.macro	ld_disp_to_Z
		call	POS_TO_VRAM
		ld		r18, Z
		or		r18, r17		
		st		Z, r18
	.endmacro	

;variables
	.dseg
	.org	SRAM_START
	SNAKE_DIR:		.byte	1	;0=right, 1=down, 2=left, 3=up
	APPLE_POS_X:	.byte	1	;Apple pos on map
	APPLE_POS_Y:	.byte	1	;Apple pos on map

	.org	SNAKEBODY
	SNAKE:			.byte	128

	.include	"JS_driver_variabels.asm"
	.include	"SEGMENTDISP_driver_variables.asm"
	.include	"DAMX_driver_variabels.asm"

;codesegment
	.cseg
	.org	$0
	jmp		BEGIN
	
	;tables

;GAMECODE

BEGIN:
	ldi		r16, HIGH(RAMEND)
	out		SPH, r16
	ldi		r16, LOW(RAMEND)
	out		SPL, r16

	call	HW_INIT
	call	SW_INIT

	rjmp	TEST

HW_INIT:
	call	JOY_INIT
	call	SPEAKER_INIT
	call	SPI_MASTERINIT

	ret

SW_INIT:
	call	SOFT_START
	ret

SOFT_START:
	ldi		XL, low(SNAKEBODY)
	ldi		XH, high(SNAKEBODY)
	ldi		YL,	low(SNAKEBODY)
	ldi		YH, high(SNAKEBODY)

	
	ldi		r16, 3
	st		X+, r16
	ldi		r16, 6
	st		X+, r16
	ldi		r16, 3
	st		X+, r16
	ldi		r16, 5
	st		X+, r16
	ldi		r16, 3
	st		X+, r16
	ldi		r16, 4
	st		X, r16
	dec		XL

	
	ldi		r16, 1
	sts		APPLE_POS_X, r16
	ldi		r16, 3
	sts		APPLE_POS_Y, r16
	ret	

DISPLAY_ALL:
	call	CLEAR_VMEM
display_apple:
	lds		r16, APPLE_POS_Y
	ldi		ZL, low(DISP_R)
	ldi		ZH, high(DISP_R)
	add		ZL, r16
	clr		r16
	adc		ZH, r16
	lds		r16, APPLE_POS_X
	ld_disp_to_Z

	movw	Z, Y
display_snake_body:
	ld		r16, Z+
	push	ZL
	push	ZH
	ldi		ZL, low(DISP_G)
	ldi		ZH, high(DISP_G)
	add		ZL, r16
	clr		r16
	adc		ZH, r16
	mov		r22, ZL
	mov		r23, ZH
	pop		ZH
	pop		ZL
	ld		r16, Z+
	push	ZL
	push	ZH
	mov		ZL, r22
	mov		ZH, r23
	ld_disp_to_z
	pop		ZH
	pop		ZL
	cp		ZL, XL
	breq	display_snake_head
	rjmp	display_snake_body
display_snake_head:
	ld		r16, X+
	ldi		ZL, low(DISP_B)
	ldi		ZH, high(DISP_B)
	add		ZL, r16
	clr		r16
	adc		ZH, r16
	ld		r16, X
	dec		XL
	ld_disp_to_Z

	call	DISPLAY_DAMX
	ret

POS_TO_VRAM:
	ldi		r17, 1
pos_x_to_vram_loop:
	cpi		r16, 0
	breq	pos_to_vram_done
	lsl		r17
	dec		r16
	rjmp	pos_x_to_vram_loop
pos_to_vram_done:
	ret

TEST:
	call	SOUND
endtest:
	call	DISPLAY_ALL
	call	READ_JOY_L
	lds		r16, JOY_L_H
	lsl		r16
	lsl		r16
	lsl		r16
	lsl		r16
	lds		r17, JOY_L_V
	or		r16, r17
	push	XL					;GLÖM INTE INNAN SKÄRM!!!!!!!!!!
	push	XH
	push	ZL
	push	ZH
	call	GET_NUMBER_TO_DISPLAY
	st		X,	r16
	call	WRITE_TO_7SEG
	pop		ZH
	pop		ZL
	pop		XH
	pop		XL
	rjmp	endtest

;code includes

.include	"JS_driver.asm"
.include	"SEGMENTDISP_driver.asm"
.include	"SPEAKER_driver.asm"
.include	"DAMX_driver.asm"
.include	"GETTERS.asm"
