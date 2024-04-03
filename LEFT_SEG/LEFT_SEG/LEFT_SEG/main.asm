
.include "TWI_DRIVER_CONSTANTS.asm"
.def temp = r16



.dseg
.org SRAM_START
.include "TWI_DRIVER_VARIABLES.asm"


NUMBER_TO_DISPLAY: .byte 1
seg_input: .byte 1
left_value: .byte 1
right_value: .byte 1

.cseg
.org $0
jmp HW_INIT




SEG_TAB:.db		$3F, $06, $5B, $4F, $66, $6D, $7D, $07, $7F, $6F, $77, $7C, $39, $5E, $79, $71 
	

HW_INIT:
	ldi		r16, HIGH(RAMEND)
	out		SPH, r16
	ldi		r16, LOW(RAMEND)
	out		SPL, r16
	jmp		TESTER



.include "TWI_BUSS_MANIP.asm"
.include "TWI_DRIVER.asm"
.include "TWI_GETTERS.asm"


TESTER:
	call	GET_NUMBER_TO_DISPLAY
	ldi		r16, $3F
	st		X, r16
	call	WRITE_TO_7SEG
end:
	rjmp	end



WRITE_TO_7SEG:
	call	GET_LEFT_BYTE
	call	GET_RIGHT_BYTE
	call	DECODE
	call	RIGHT_SEG
	call	LEFT_SEG
	ret
	

GET_LEFT_BYTE:
	lds		r20, NUMBER_TO_DISPLAY
	andi	r20, $F0
	lsr		r20
	lsr		r20
	lsr		r20
	lsr		r20
	call	GET_LEFT_VALUE
	st		X, r20
	ret

GET_RIGHT_BYTE:
	lds		r20, NUMBER_TO_DISPLAY
	andi	r20, $F0
	call	GET_RIGHT_VALUE
	st		X, r20
	ret

GET_NUMBER_TO_DISPLAY:
	ldi		XL,	LOW(NUMBER_TO_DISPLAY)
	ldi		XH,	HIGH(NUMBER_TO_DISPLAY)
	ret

GET_LEFT_VALUE:
	ldi		XL,	LOW(left_value)
	ldi		XH,	HIGH(left_value)
	ret

GET_RIGHT_VALUE:
	ldi		XL,	LOW(right_value)
	ldi		XH,	HIGH(right_value)
	ret


RIGHT_SEG:
	call	GET_DATA
	lds		r16, right_value
	st		x, r16
	call	GET_ADDRES
	ldi		r16, RIGHT_SEG_ADR
	st		X, r16
	call	MAKE_ADDR_SLA_RW
	call	TWI_SEND
	ret

LEFT_SEG:
	call	GET_DATA
	lds		r16, left_value
	st		x, r16
	call	GET_ADDRES
	ldi		r16, LEFT_SEG_ADR
	st		X, r16
	call	MAKE_ADDR_SLA_RW
	call	TWI_SEND
	ret


LOAD_SEG_POINTER:
	ldi		ZL, LOW(SEG_TAB*2)
	ldi		ZH, HIGH(SEG_TAB*2) 
	ret
	
DECODE:
	lds		r22, left_value
	call	LOAD_SEG_POINTER
decodefirst:
	adiw	ZL, 1
	dec		r22
	brne	decodefirst
	call	GET_LEFT_VALUE
	ld		r16, z
	st		x, r16 
	lds		r22, right_value
decodesecond:
	adiw	ZL, 1
	dec		r22
	brne	decodesecond
	call	GET_RIGHT_VALUE
	ld		r16, z
	st		x, r16 
	ret
	




