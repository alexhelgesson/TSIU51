/*
 * mainFunctions.asm
 *
 *  Created: 2024-01-31 16:04:24
 *   Author: alefe134
 */ 
 ROOTLED_BOTH:
	call	GET_ADDRES
	ldi		r16, LIGHTDIODE
	st		X,	r16
	call	MAKE_ADDR_SLA_RW
	call	GET_YELLOW
	call	TWI_SEND
	ret

ROOTLED_GREEN:
	call	GET_ADDRES
	ldi		r16, LIGHTDIODE
	st		X,	r16
	call	MAKE_ADDR_SLA_RW
	call	GET_GREEN
	call	TWI_SEND
	ret

ROOTLED_RED:
	call	GET_ADDRES
	ldi		r16, LIGHTDIODE
	st		X,	r16
	call	MAKE_ADDR_SLA_RW
	call	GET_RED
	call	TWI_SEND
	ret

ROOTLED_OFF:
	call	GET_ADDRES
	ldi		r16, LIGHTDIODE
	st		X,	r16
	call	MAKE_ADDR_SLA_RW
	call	GET_OFF
	call	TWI_SEND
	ret

RIGHT8_WRITE:
	call	GET_ADDRES
	ldi		r16, ADDR_RIGHT8
	st		X,	r16
	call	MAKE_ADDR_SLA_RW
	;call	GET_O7SEG
	call	GET_SWITCH_STATE
	ld		r16, X
	call	GET_DATA
	st		X, r16
	call	TWI_SEND
	ret

LEFT8_WRITE:
	call	GET_ADDRES
	ldi		r16, ADDR_LEFT8
	st		X,	r16
	call	MAKE_ADDR_SLA_RW
	call	GET_Y7SEG
	call	TWI_SEND
	ret

ROTATE_NUMBERS:
	call	GET_ADDRES
	ldi		r16, ADDR_LEFT8
	st		X,	r16
	call	MAKE_ADDR_SLA_RW
	call	CHOOSE_DATA
loop:
	call	CHOOSE_ELEMENT_PI
	call	TWI_SEND
	call	WAIT
	rjmp	loop
	ret

READ_SWITCHES:
	call	GET_ADDRES
	ldi		r16, ADDR_PUSHB
	st		X, r16
	call	MAKE_ADDR_SLA_RW
	call	GET_FF_VAL
	call	TWI_SEND
	call	TWI_READ
	ret

COUNT_IF_PUSHED:
	call	GET_SWITCH_STATE
	ld		r20, X
	cpi		r20, $FB
	breq	light_red
	call	ROOTLED_OFF
	jmp		light_cont
light_red:
	call	ROOTLED_RED
light_cont:
	cpi		r20, $F7
	breq	light_green
	jmp		light_conti
light_green:
	call	ROOTLED_GREEN
light_conti:
	cpi		r20, $F3
	breq	light_yellow
	jmp		light_end
light_yellow:
	call	ROOTLED_BOTH
light_end:
	ret