

HW_INIT:
	.equ	SOUND_INTERVALL = 50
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
	ldi r20, SOUND_INTERVALL*2
SOUND_LOOP:
	call SOUND_CYCLE
	dec r20
	brne SOUND_LOOP
	ret

SOUND_CYCLE:
	sbi PORTB, 1
	call SOUND_DELAY
	cbi PORTB, 1
	call SOUND_DELAY
	ret

SOUND_DELAY:
	ldi r19, SOUND_INTERVALL
sound_delay_outer:
	ldi r21, 2*SOUND_INTERVALL
sound_delay_inner:
	dec r21
	brne sound_delay_inner
	dec r19
	brne sound_delay_outer
	ret

SPEAKER_INIT:
	ldi r16, $FF
	out DDRB, r16
	ret

	




	

































