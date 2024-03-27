;constants
	.equ	right		=	0
	.equ	down		=	1
	.equ	left		=	2
	.equ	up			=	3
	.equ	SNAKEBODY	=	$0500
	;pointers
	.def	TAILL		=	r22
	.def	TAILH		=	r23
	.def	HEADL		=	r24
	.def	HEADH		=	r25



	.include	"SEGMENTDISP_driver_constants.asm"
	.include	"SPEAKER_driver_constants.asm"
	.include	"DAMX_driver_constants.asm"

;macros
	.macro		ldihead
		ldi		HEADL, LOW(@0)
		ldi		HEADH, HIGH(@0)
	.endmacro

	.macro		lditail
		ldi		TAILL, LOW(@0)
		ldi		TAILH, HIGH(@0)
	.endmacro



;variables
	.dseg
	.org	SRAM_START
	SNAKE_DIR:		.byte	1	;0=right, 1=down, 2=left, 3=up
	APPLE_POS:		.byte	8	;Apple pos on map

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
	ldihead	SNAKEBODY + 2
	lditail	SNAKEBODY
	call	SOFT_START
	ret

SOFT_START:

	ret	

TEST:
	call	SOUND
	ldi		r16, $01
	sts		DISP_B, r16
	ldi		r16, $02
	sts		DISP_B + 3, r16
	ldi		r16, $80
	sts		DISP_B + 6, r16
	ldi		r16, $01
	sts		DISP_R + 3, r16
	ldi		r16, $01
	sts		DISP_G + 4, r16
endtest:
	call	DISPLAY_DAMX
	call	READ_JOY_L
	lds		r16, JOY_L_H
	lsl		r16
	lsl		r16
	lsl		r16
	lsl		r16
	lds		r17, JOY_L_V
	or		r16, r17
	call	GET_NUMBER_TO_DISPLAY
	st		X,	r16
	call	WRITE_TO_7SEG
	rjmp	endtest

;code includes

.include	"JS_driver.asm"
.include	"SEGMENTDISP_driver.asm"
.include	"SPEAKER_driver.asm"
.include	"DAMX_driver.asm"
.include	"GETTERS.asm"
