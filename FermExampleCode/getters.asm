/*
 * getters.asm
 *
 *  Created: 2024-01-31 16:06:27
 *   Author: alefe134
 */ 

GET_ADDRES:
	ldi		XL,	LOW(ADDRES)
	ldi		XH,	HIGH(ADDRES)
	ret

GET_SLA_W:
	ldi		XL,	LOW(SLA_W)
	ldi		XH,	HIGH(SLA_W)
	ret

GET_SLA_R:
	ldi		XL,	LOW(SLA_R)
	ldi		XH,	HIGH(SLA_R)
	ret

GET_SWITCH_STATE:
	ldi		XL,	LOW(SWITCH_STATE)
	ldi		XH,	HIGH(SWITCH_STATE)
	ret

GET_YELLOW:
	call	GET_DATA
	ldi		r16, YELLOW
	st		X, r16
	ret

GET_FF_VAL:
	call	GET_DATA
	ldi		r16, FF_VAL
	st		X, r16
	ret

GET_GREEN:
	call	GET_DATA
	ldi		r16, GREEN
	st		X, r16
	ret

GET_RED:
	call	GET_DATA
	ldi		r16, RED
	st		X, r16
	ret

GET_OFF:
	call	GET_DATA
	ldi		r16, OFF
	st		X, r16
	ret

GET_Y7SEG:
	call	GET_DATA
	ldi		r16, Y7SEG
	st		X, r16
	ret

GET_O7SEG:
	call	GET_DATA
	ldi		r16, O7SEG
	st		X, r16
	ret

GET_DATA:
	ldi		XL,	LOW(DATA)
	ldi		XH,	HIGH(DATA)
	ret

GET_INFO:
	ldi		XL,	LOW(INFO)
	ldi		XH,	HIGH(INFO)
	ret