;JS_driver_variabels.asm needed in main file!

JOY_INIT:
	;JOY_LEFT vertical är kopplad till PC3(MUX3-0 = 0011), Horizontal till PC2(MUX3-0 = 0010) i ADMUX
	clr		r16
	;			  ENABLE	------------clk/32------------				
	ldi		r16, (1<<ADEN)|(1<<ADPS2)|(0<<ADPS1)|(1<<ADPS0)
	sts		ADCSRA, r16

	clr		r16
	;			  ------Vref 5v------	R-adjstd
	ldi		r16, (0<<REFS1)|(1<<REFS0)|(0<<ADLAR)
	sts		ADMUX, r16

	ret

READ_JOY_L:
	push	r16

	lds		r16, ADMUX
	andi	r16, 0xf0
	;			  -----------------PC2-----------------
	ori		r16, (0<<MUX3)|(0<<MUX2)|(1<<MUX1)|(0<<MUX0)
	sts		ADMUX, r16
	call	START_ADC
	lds		r16, ADCH
	sts		JOY_L_H, r16

	lds		r16, ADMUX
	andi	r16, 0xf0
	;			  -----------------PC3-----------------
	ori		r16, (0<<MUX3)|(0<<MUX2)|(1<<MUX1)|(1<<MUX0)
	sts		ADMUX, r16
	call	START_ADC
	lds		r16, ADCH
	sts		JOY_L_V, r16

	pop		r16
	ret

START_ADC:
	lds		r16, ADCSRA
	ori		r16, (1<<ADSC)
	sts		ADCSRA, r16
waitforconv:
	lds		r16, ADCSRA
	sbrc	r16, ADSC
	rjmp	waitforconv
	ret
