
;takes addres(ADDRES) and turns it into a twi read and write addres(SLA_R & SLA_W)
MAKE_ADDR_SLA_RW:
	lds		r17, ADDRES
	lsl		r17
	sts		SLA_W, r17
	ori		r17, 1
	sts		SLA_R, r17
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
	lds		r16, SLA_R
	sts		INFO, r16
	ret

;SLA_W to be called
MAKE_ADDR_W_INFO:
	lds		r16, SLA_W
	sts		INFO, r16
	ret

;DATA to be sent
MAKE_DATA_INFO:
	lds		r16, DATA
	sts		INFO, r16
	ret

;send INFO through TWI
SEND_INFO:
	lds		r17, INFO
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