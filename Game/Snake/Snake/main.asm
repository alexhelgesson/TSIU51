	;constants
	
	.include	"SEGMENTDISP_driver_constants.asm"
	.include	"SPEAKER_driver_constants.asm"

	;variables
	.dseg
	.org	SRAM_START

	SNAKE_POS:	.byte	8
	APPLE_POS:	.byte	8

	.include	"JS_driver_variabels.asm"
	.include	"SEGMENTDISP_driver_variables.asm"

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

	ret

SW_INIT:
	
	ret

TEST:
	call	SOUND
endtest:
	call	READ_JOY_L
	call	GET_JOY_L_V
	ld		r16, X
	call	GET_NUMBER_TO_DISPLAY
	st		X,	r16
	call	WRITE_TO_7SEG
	rjmp	endtest

;code includes

.include	"JS_driver.asm"
.include	"SEGMENTDISP_driver.asm"
.include	"SPEAKER_driver.asm"
