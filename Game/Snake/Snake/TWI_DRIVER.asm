
;takes addres(ADDRES) and turns it into a twi read and write addres(SLA_R & SLA_W)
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
;---------------------------------------------------------------
;rutine for reading from twi device 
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
;---------------------------------------------------------------
;rutine for sending whats in (DATA) to device on (SLA_W)
TWI_SEND:
	call	START

	call	MAKE_ADDR_W_INFO
	call	SEND_INFO

	call	MAKE_DATA_INFO
	call	SEND_INFO
	
	call	STOP
	ret	

;SLA_R to be called
MAKE_ADDR_R_INFO:
	call	GET_SLA_R
	ld		r16, X
	call	GET_INFO
	st		X, r16
	ret

;SLA_W to be called
MAKE_ADDR_W_INFO:
	call	GET_SLA_W
	ld		r16, X
	call	GET_INFO
	st		X, r16
	ret

;DATA to be sent
MAKE_DATA_INFO:
	call	GET_DATA	
	ld		r16, X
	call	GET_INFO
	st		X, r16
	ret

;send INFO through TWI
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

WAIT:				;O(TIME^2)	||	should prob. be renamed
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