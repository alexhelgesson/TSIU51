;constants

	.dseg
	.org	SRAM_START

;variabels
JOY_L_V:	.byte	1	;stores last mesured vertical state of left joystick
JOY_L_H:	.byte	1	;stores last mesured horizontal state of left joystick

	.cseg
	.org	$0
	jmp		JOY_INIT


JOY_INIT:
	call	SW_INIT
	;JOY_LEFT vertical är kopplad till PC3(MUX3-0 = 0011), Horizontal till PC2(MUX3-0 = 0010) i ADMUX
	clr		r16
	;			  ENABLE	------------clk/32------------				
	ldi		r16, (1<<ADEN)|(1<<ADPS2)|(0<<ADPS1)|(1<<ADPS0)
	out		ADCSRA, r16

	clr		r16
	;			  ------Vref 5v------	R-adjstd
	ldi		r16, (0<<REFS1)|(0<<REFS0)|(0<<ADLAR)
	out		

	ret

SW_INIT:
	ldi		r16, HIGH(RAMEND)
	out		SPH, r16
	ldi		r16, LOW(RAMEND)
	out		SPL, r16

	ret

READ_JOY_L:
	ld		r16, ADMUX
	;			  -----------------PC3-----------------
	ldi		r16, (0<<MUX3)|(0<<MUX2)|(1<<MUX1)|(1<<MUX0)
	out		ADMUX, r16
	call	START_ADC
	in		r16, ADCH
	call	GET_JOY_L_V
	st		X, r16

	ld		r16, ADMUX
	;			  -----------------PC2-----------------
	ldi		r16, (0<<MUX3)|(0<<MUX2)|(1<<MUX1)|(0<<MUX0)
	out		ADMUX, r16
	call	START_ADC
	in		r16, ADCH
	call	GET_JOY_L_H
	st		X, r16


START_ADC:
	sbi		ADCSRA, ADSC
waitforconv:
	sbic	ADCSRA, ADSC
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
