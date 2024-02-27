;constants

	.dseg
	.org	SRAM_START

;variabels
	.include	"JS_driver_variabels.asm"	;remove include later

	.cseg
	.org	$0
	jmp		JOY_INIT


JOY_INIT:
	;JOY_LEFT vertical är kopplad till PC3(MUX3-0 = 0011), Horizontal till PC2(MUX3-0 = 0010) i ADMUX
	clr		r16
	;			  ENABLE	------------clk/32------------				
	ldi		r16, (1<<ADEN)|(1<<ADPS2)|(0<<ADPS1)|(1<<ADPS0)
	sts		ADCSRA, r16

	clr		r16
	;			  ------Vref 5v------	R-adjstd
	ldi		r16, (0<<REFS1)|(0<<REFS0)|(0<<ADLAR)
	sts		ADMUX, r16

	ret

READ_JOY_L:
	lds		r16, ADMUX
	;			  -----------------PC3-----------------
	ldi		r16, (0<<MUX3)|(0<<MUX2)|(1<<MUX1)|(1<<MUX0)
	sts		ADMUX, r16
	call	START_ADC
	lds		r16, ADCH
	call	GET_JOY_L_V
	st		X, r16

	lds		r16, ADMUX
	;			  -----------------PC2-----------------
	ldi		r16, (0<<MUX3)|(0<<MUX2)|(1<<MUX1)|(0<<MUX0)
	sts		ADMUX, r16
	call	START_ADC
	lds		r16, ADCH
	call	GET_JOY_L_H
	st		X, r16


START_ADC:
	lds		r16, ADCSRA
	sbr		r16, ADSC
	sts		ADCSRA, r16
waitforconv:
	lds		r16, ADCSRA
	sbrc	r16, 6 ; ADSC
	breq	waitforconv
	ret

GET_JOY_L_V:
	ldi		XL, LOW(JOY_L_V)
	ldi		XL, HIGH(JOY_L_V)
	ret

GET_JOY_L_H:
	ldi		XL, LOW(JOY_L_H)
	ldi		XL, HIGH(JOY_L_H)
	ret
