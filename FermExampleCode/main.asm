	;constants
	.equ	ADDR_LEFT8	= $24
	.equ	ADDR_RIGHT8 = $25
	.equ	LIGHTDIODE	= $26
	.equ	ADDR_PUSHB	= $27

	.equ	SCL			= PC5
	.equ	SDA			= PC4

	.equ	TIME		= $0A

	.equ	YELLOW		= $00
	.equ	RED			= $01
	.equ	GREEN		= $02
	.equ	OFF			= $03

	.equ	Y7SEG		= $66
	.equ	O7SEG		= $3F
	
	.equ	FF_VAL		= $FF


	.dseg
	.org	SRAM_START

;variables
DATA:			.byte	1
ADDRES:			.byte	1
SLA_R:			.byte	1
SLA_W:			.byte	1
INFO:			.byte	1

SWITCH_STATE:	.byte	1

	;codesegment
	.cseg
	.org 	$0
	jmp		SW_INIT

	;tables
numbers:	
		.db $3F, $06, $5B, $4F, $66, $6D, $7D, $07, $7F, $6F, $77, $7C, $39, $5E, $79, $71, $FF, $00

SW_INIT:
	ldi		r16, HIGH(RAMEND)
	out		SPH, r16
	ldi		r16, LOW(RAMEND)
	out		SPL, r16
	rjmp	MAIN

MAIN:		;calls : COUNT_IF_PUSHED/ROOTLED_BOTH/ROOTLED_GREEN/ROOTLED_RED/ROOTLED_OFF/LEFT8_WRITE/RIGHT8_WRITE/ROTATE_NUMBERS/READ_SWITCHES
	;call	ROTATE_NUMBERS
	;call	ROOTLED_GREEN
	;call	ROOTLED_RED
END:
	call	READ_SWITCHES
	call	COUNT_IF_PUSHED
	;call	RIGHT8_WRITE
	rjmp	END

.include	"mainFunctions.asm"

.include	"getters.asm"

.include	"twi_buss_manip.asm"

MAKE_ADDR_SLA_RW:
	call	GET_ADDRES
	ld		r17, X
	lsl		r17
	call	GET_SLA_W
	st		X, r17
	ori		r17, 1
	call	GET_SLA_R
	st		X, r17
	ret

CHOOSE_DATA:
	call	Z_POINT_NUMBERS	;data we want to send--------------------------------------x
	ret

Z_POINT_NUMBERS:
	ldi		ZH, HIGH(numbers * 2)
	ldi		ZL, LOW(numbers * 2)
	ret

CHOOSE_ELEMENT_PI:
	lpm		r16, Z+
	cpi		r16, 0
	brne	pi_next
	call	Z_POINT_NUMBERS
	lpm		r16, Z
pi_next:
	call	GET_DATA
	st		X, r16
	ret

TWI_READ:
	call	START

	call	MAKE_ADDR_R_INFO
	call	SEND_INFO

	call	SWITCHES
	
	call	STOP
	ret

SWITCHES:
	clr		r16
	ldi		r18, 8
read:
	call	SCP_B
	in		r17, PINC
	call	SCP_S
	BST		r17, SDA
	BLD		r16, 0
	dec		r18
	breq	stop_read
	lsl		r16
	jmp		read
stop_read:
	call	SDL ; send ack
	call	GET_SWITCH_STATE
	st		X, r16
	ret

;CODE:
	
;END:

TWI_SEND:
	call	START

	call	MAKE_ADDR_W_INFO
	call	SEND_INFO

	call	MAKE_DATA_INFO
	call	SEND_INFO
	
	call	STOP
	ret	

MAKE_ADDR_R_INFO:
	call	GET_SLA_R
	ld		r16, X
	call	GET_INFO
	st		X, r16
	ret

MAKE_ADDR_W_INFO:
	call	GET_SLA_W
	ld		r16, X
	call	GET_INFO
	st		X, r16
	ret

MAKE_DATA_INFO:
	call	GET_DATA	
	ld		r16, X
	call	GET_INFO
	st		X, r16
	ret

SEND_INFO:
	call	GET_INFO
	ld		r17, X
	ldi		r18, 8
send:
	lsl		r17
	brcc	send_low
send_high:
	call	SDH
	rjmp	send_cont
send_low:
	call	SDL
send_cont:
	dec		r18
	brne	send

	call	SDH	;ack
	ret

WAIT:				;O(TIME^2)
	push	r17
	push	r18
	
	ldi		r17, TIME
wait_oloop:
	ldi		r18, TIME
wait_iloop:
	dec		r18
	brne	wait_iloop
	
	dec		r17
	brne	wait_oloop

	pop		r18
	pop		r17
	ret