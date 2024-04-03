
SEG_TAB: 
	.db		$3F, $06, $5B, $4F, $66, $6D, $7D, $07, $7F, $6F, $77, $7C, $39, $5E, $79, $71 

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
	andi	r20, $0F
	call	GET_RIGHT_VALUE
	st		X, r20
	ret

GET_NUMBER_TO_DISPLAY:
	ldi		XL,	LOW(NUMBER_TO_DISPLAY)
	ldi		XH,	HIGH(NUMBER_TO_DISPLAY)
	ret

GET_LEFT_VALUE:
	ldi		XL,	LOW(LEFT_VALUE)
	ldi		XH,	HIGH(LEFT_VALUE)
	ret

GET_RIGHT_VALUE:
	ldi		XL,	LOW(RIGHT_VALUE)
	ldi		XH,	HIGH(RIGHT_VALUE)
	ret


RIGHT_SEG:
	call	GET_DATA
	lds		r16, RIGHT_VALUE
	st		x, r16
	call	GET_ADDRES
	ldi		r16, RIGHT_SEG_ADR
	st		X, r16
	call	MAKE_ADDR_SLA_RW
	call	TWI_SEND
	ret

LEFT_SEG:
	call	GET_DATA
	lds		r16, LEFT_VALUE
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
	;decodes left value
	lds		r16, LEFT_VALUE
	call	LOAD_SEG_POINTER
	add		ZL, r16
	clr		r16
	adc		ZH, r16
	call	GET_LEFT_VALUE
	lpm		r16, Z
	st		x, r16
	;decode right value
	lds		r16, RIGHT_VALUE
	call	LOAD_SEG_POINTER
	add		ZL, r16
	clr		r16
	adc		ZH, r16
	call	GET_RIGHT_VALUE
	lpm		r17, z
	st		x, r17 
	ret
	
;includes

.include "TWI_BUSS_MANIP.asm"
.include "TWI_DRIVER.asm"
.include "TWI_GETTERS.asm"
