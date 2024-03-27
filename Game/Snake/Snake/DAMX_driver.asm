DISPLAY_DAMX:
	call CLR_DAMX
	ldi r16, 1
	call GET_DISP_B
	call GET_DISP_R
	call GET_DISP_G
dd_loop:
	call CLR_DAMX
	mov r18, r16
	dec r18

	ld r17, X+ ; BLÅ
	call SPI_SEND
	
	ld r17, Y+ ;RÖD
	call SPI_SEND
	
	ld r17, Z+ ;GRÖN
	call SPI_SEND

	ldi r17, 1
	call LSL_LOOP
	com r17
	call SPI_SEND
	call CLEAR_LATCH
	inc r16
	cpi r16, 9
	brne dd_loop
	ret

GET_DISP_B:
	ldi XL, LOW(DISP_B)
	ldi XH, HIGH(DISP_B)
	ret

GET_DISP_R:
	ldi YL, LOW(DISP_R)
	ldi YH, HIGH(DISP_R)
	ret

GET_DISP_G:
	ldi ZL, LOW(DISP_G)
	ldi ZH, HIGH(DISP_G)
	ret

LSL_LOOP:
	mov r18, r16
inner_lsl_loop:
	lsl r17
	dec r18
	brne inner_lsl_loop
	ret

CLR_DAMX:
	ldi r17, 0x00  
	call SPI_SEND
	ldi r17, 0b00  
	call SPI_SEND
	ldi r17, 0b00
	call SPI_SEND
	ldi r17, 0xff   
	call SPI_SEND
	call WAIT_SEND
	call CLEAR_LATCH
	ret
	
CLEAR_LATCH:
	sbi PORTB, 2
	cbi PORTB, 2
	call WAIT_SEND
	ret

CLEAR_VMEM:
	ldi		XH, HIGH(DISP_B)
	ldi		XL, LOW(DISP_B)
	clr		r17
	ldi		r16, 24
inner_clr_vmem:
	dec		r16
	breq	done_clr_vmem
	st		X+, r17
	jmp		inner_clr_vmem
done_clr_vmem:
	ret

SPI_MASTERINIT:
	ldi r17, (1<<PB3) | (1<<PB5) | (1<<PB2)
	out DDRB, r17
	ldi r17, (1<<SPE) | (1<<MSTR) | (1<<SPR0)
	out SPCR, r17
	ret

SPI_SEND:
	out SPDR, r17  ; Skickar ut data seriellt, bit fr bit (SPDR = SPI-data register)
WAIT_SEND:
	in r17, SPSR   ;  ls in frn SPI-status register
	sbrs r17, SPIF ; kolla om 7:e biten r set (en 1:a), flagga fr processens status
	rjmp WAIT_SEND
	ret

