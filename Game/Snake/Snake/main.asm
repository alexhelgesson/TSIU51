	;constants

	;variables
	.dseg
	.org	SRAM_START

	SNAKE_POS:	.byte	8
	APPLE_POS:	.byte	8

	.include	"JS_driver_variabels.asm"
	;codesegment
	.cseg
	.org	$0
	jmp		START
	
	;tables

;GAMECODE

START:
	ldi		r16, HIGH(RAMEND)
	out		SPH, r16
	ldi		r16, LOW(RAMEND)
	out		SPL, r16

	call	HW_INIT
	call	SW_INIT

HW_INIT:
	call	JOY_INIT

	ret

SW_INIT:
	
	ret

;code includes

.include	"JS_driver.asm"
