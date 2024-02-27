
	.equ N = 50
	ldi			r16, HIGH(RAMEND)	;Initierar stacken
	out			SPH, r16
	ldi			r16, LOW(RAMEND)
	out			SPL, r16
	

MAIN:
	call HW_INIT
	call SOUND
	clr r16
	call END

END:
	rcall END

SOUND:
	ldi r20, 3*N
SOUND_LOOP:
	call CYCLE
	dec r20
	brne SOUND_LOOP
	ret

CYCLE:
	sbi PORTB, 1
	call DELAY
	cbi PORTB, 1
	call DELAY
	ret

DELAY:
	ldi r19, N
DELAY_OUTER:
	ldi r21, 2*N
DELAY_INNER:
	dec r21
	brne DELAY_INNER
	dec r19
	brne DELAY_OUTER
	ret

HW_INIT:
	ldi r16, $FF
	out DDRB, r16
	ret

	




	

































