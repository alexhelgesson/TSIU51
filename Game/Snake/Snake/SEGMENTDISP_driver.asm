
SEG_TAB: 
	.db		$3F, $06, $5B, $4F, $66, $6D, $7D, $07, $7F, $6F, $77, $7C, $39, $5E, $79, $71 

WRITE_TO_7SEG:
	push	ZL
	push	ZH
	push	r16
	push	r17
	push	r20
	call	GET_LEFT_BYTE
	call	GET_RIGHT_BYTE
	call	DECODE
	call	RIGHT_SEG
	call	LEFT_SEG
	pop		r20
	pop		r17
	pop		r16
	pop		ZH
	pop		ZL
	ret

GET_LEFT_BYTE:
	lds		r20, NUMBER_TO_DISPLAY
	andi	r20, $F0
	lsr		r20
	lsr		r20
	lsr		r20
	lsr		r20
	sts		LEFT_VALUE, r20
	ret

GET_RIGHT_BYTE:
	lds		r20, NUMBER_TO_DISPLAY
	andi	r20, $0F
	sts		RIGHT_VALUE, r20
	ret

RIGHT_SEG:
	lds		r16, RIGHT_VALUE
	sts		DATA, r16
	ldi		r16, RIGHT_SEG_ADR
	sts		ADDRES, r16
	call	MAKE_ADDR_SLA_RW
	call	TWI_SEND
	ret

LEFT_SEG:
	lds		r16, LEFT_VALUE
	sts		DATA, r16
	ldi		r16, LEFT_SEG_ADR
	sts		ADDRES, r16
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
	lpm		r16, Z
	sts		LEFT_VALUE, r16
	;decode right value
	lds		r16, RIGHT_VALUE
	call	LOAD_SEG_POINTER
	add		ZL, r16
	clr		r16
	adc		ZH, r16
	lpm		r17, Z
	sts		RIGHT_VALUE, r17 
	ret
	
;includes

.include "TWI_BUSS_MANIP.asm"
.include "TWI_DRIVER.asm"
