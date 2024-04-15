SOUND:
	ldi r20, 3*SOUND_INTERVALL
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