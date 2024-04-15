DISPLAY_DAMX:
	push	XL
	push	XH
	push	YL
	push	YH
	push	ZL
	push	ZH
	push	r16
	push	r17
	push	r18

	ldi		r16, 1
	call	GET_DISP_B
	call	GET_DISP_G
	call	GET_DISP_R
dd_loop:
	
	call	CLR_DAMX

	ld		r17, X+ ;BLÅ
	call	SPI_SEND
	
	ld		r17, Y+ ;GRÖN
	call	SPI_SEND
	
	ld		r17, Z+ ;RÖD
	call	SPI_SEND

	ldi		r17, 1	;Y-kord
	call	LSL_LOOP;
	com		r17		;
	call	SPI_SEND;

	call	CLEAR_LATCH

	inc		r16
	cpi		r16, 9
	brne	dd_loop

	call	CLR_DAMX

	pop		r18
	pop		r17
	pop		r16
	pop		ZH
	pop		ZL
	pop		YH
	pop		YL
	pop		XH
	pop		XL
	ret

GET_DISP_B:
	ldi		XL, LOW(DISP_B)
	ldi		XH, HIGH(DISP_B)
	ret

GET_DISP_G:
	ldi		YL, LOW(DISP_G)
	ldi		YH, HIGH(DISP_G)
	ret

GET_DISP_R:
	ldi		ZL, LOW(DISP_R)
	ldi		ZH, HIGH(DISP_R)
	ret

LSL_LOOP:
	mov		r18, r16
	dec		r18
inner_lsl_loop:
	breq	done_lsl_loop
	lsl		r17
	dec		r18
	jmp		inner_lsl_loop
done_lsl_loop:
	ret

CLR_DAMX:
	ldi		r17, 0x00  
	call	SPI_SEND
	ldi		r17, 0b00  
	call	SPI_SEND
	ldi		r17, 0b00
	call	SPI_SEND
	ldi		r17, 0xff   
	call	SPI_SEND
	call	WAIT_SEND
	call	CLEAR_LATCH
	ret
	
CLEAR_LATCH:
	sbi		PORTB, 2
	cbi		PORTB, 2
	call	WAIT_SEND
	ret

CLEAR_VMEM:
	push	XL
	push	XH
	push	r16
	push	r17
	ldi		XH, HIGH(DISP_B)
	ldi		XL, LOW(DISP_B)
	clr		r17
	ldi		r16, 25
inner_clr_vmem:
	dec		r16
	breq	done_clr_vmem
	st		X+, r17
	jmp		inner_clr_vmem
done_clr_vmem:
	pop		r17
	pop		r16
	pop		XH
	pop		XL
	ret

SPI_MASTERINIT:
	call	CLEAR_VMEM
	ldi		r17, (1<<PB3) | (1<<PB5) | (1<<PB2)
	out		DDRB, r17
	ldi		r17, (1<<SPE) | (1<<MSTR) | (1<<SPR0)
	out		SPCR, r17
	ret

SPI_SEND:
	out		SPDR, r17  ; Skickar ut data seriellt, bit fr bit (SPDR = SPI-data register)
WAIT_SEND:
	in		r17, SPSR   ;  ls in frn SPI-status register
	sbrs	r17, SPIF ; kolla om 7:e biten r set (en 1:a), flagga fr processens status
	rjmp	WAIT_SEND
	ret

