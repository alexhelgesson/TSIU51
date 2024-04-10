;constants
	.equ	right		=	0
	.equ	down		=	1
	.equ	left		=	2
	.equ	up			=	3
	.equ	SNAKEBODY	=	$0200
	.equ	F_CPU		=   16000000

	.include	"SEGMENTDISP_driver_constants.asm"
	.include	"SPEAKER_driver_constants.asm"
	.include	"DAMX_driver_constants.asm"

;macros
	.macro	inc_seed
		push	r16
		push	r17
		lds		r16, SEED
		ldi		r17, $31
		add		r16, r17
		sts		SEED, r16
		pop		r17
		pop		r16
	.endmacro

	.macro	set_collide
		push	r16
		ldi		r16, 1
		sts		COLLIDE, r16
		pop		r16
	.endmacro
		
	.macro	clr_collide
		push	r16
		ldi		r16, 0
		sts		COLLIDE, r16
		pop		r16
	.endmacro
		
	.macro	inc_tail
		adiw	Y, 2
		andi	YL, $7F
	.endmacro
		

;variables
	.dseg
	.org	SRAM_START
	SNAKE_DIR:		.byte	1	;0=right, 1=down, 2=left, 3=up
	APPLE_POS_X:	.byte	1	;Apple pos on map
	APPLE_POS_Y:	.byte	1	;Apple pos on map
	SEED:			.byte	1	;apple spawn
	COLLIDE:		.byte	1	;01 if snake has already collided, 00 else
	.include	"JS_driver_variabels.asm"
	.include	"SEGMENTDISP_driver_variables.asm"
	.include	"DAMX_driver_variabels.asm"
	.org	SNAKEBODY
	SNAKE:			.byte	128

;codesegment
	.cseg
	.org	$0
	jmp		BEGIN
	.org	OVF2addr
	jmp		INTR_SEED
	.org	OVF1addr
	jmp		INTR_FRAME
	
	;tables

;GAMECODE

BEGIN:
	ldi		r16, HIGH(RAMEND)
	out		SPH, r16
	ldi		r16, LOW(RAMEND)
	out		SPL, r16

	call	HW_INIT
	call	SW_INIT

	rjmp	GAME_LOOP

	rjmp	TEST

HW_INIT:
	
	call	JOY_INIT
	call	SPEAKER_INIT
	call	SPI_MASTERINIT

	ret

SW_INIT:
	call	SOFT_START
	call	INTERUPT_INIT
	ret

SOFT_START:
	ldi		XL, low(SNAKEBODY)
	ldi		XH, high(SNAKEBODY)
	ldi		YL,	low(SNAKEBODY)
	ldi		YH, high(SNAKEBODY)
	
	ldi		r16, 3
	st		X+, r16
	ldi		r16, 6
	st		X+, r16
	ldi		r16, 3
	st		X+, r16
	ldi		r16, 5
	st		X+, r16
	ldi		r16, 3
	st		X+, r16
	ldi		r16, 4
	st		X, r16
	dec		XL

	ldi		r16, 1
	sts		APPLE_POS_X, r16
	ldi		r16, 3
	sts		APPLE_POS_Y, r16

	ldi		r16, right
	sts		SNAKE_DIR, r16
	ret	

INTR_FRAME:
	push	r16
	lds		r16, sreg
	push	r16
	push	ZL
	push	ZH
	push	r22
	push	r23
	push	r18
	push	r17

	call	DISPLAY_ALL
	inc_seed
	ldi		r16, $12
	sts		TCNT1L, r16
	ldi		r16, $7A
	sts		TCNT1H, r16
	ldi		r16, (1 << TOIE1)	//måste man enabla igen????
	sts		TIMSK1, r16

	pop		r17
	pop		r18
	pop		r23
	pop		r22
	pop		ZH
	pop		ZL
	pop		r16
	sts		sreg, r16
	pop		r16
	reti

INTR_SEED:
	push	r16
	lds		r16, sreg
	push	r16
	push	r17

	inc_seed
	ldi		r16, $12
	sts		TCNT2, r16
	ldi		r16, (1 << TOIE2)	//måste man enabla igen????
	sts		TIMSK2, r16

	pop		r17
	pop		r16
	sts		sreg, r16
	pop		r16
	reti

GAME_LOOP:
	//CHECK IF SNAKE LENGHT 64, if so reset
	call	SET_DIR
	call	MOVE_SNAKE_HEAD
	movw	Z, X
	ld		r16, Z
	lds		r17, APPLE_POS_Y
	cp		r16, r17
	brne	no_same
y_same:
	ldd		r16, Z + 1
	lds		r17, APPLE_POS_X
	breq	no_same
x_same:
	call	NEW_APPLE	//remove apple spawn new apple
	//call	INC_SCORE	//+1 score
	call	SOUND
	rjmp	check_done
no_same:
	//call	NEW_APPLE	//remove apple spawn new apple
	call	MOVE_SNAKE_TAIL
check_done:
	//call	DISPLAY_SCORE
	call	GAME_DELAY	//wait rutine so game dont go brrrrr
	call	GAME_DELAY
	call	GAME_DELAY
	call	GAME_DELAY
	call	GAME_DELAY  
	call	GAME_DELAY
	call	GAME_DELAY
	call	GAME_DELAY
	call	GAME_DELAY 
	rjmp	GAME_LOOP

DISPLAY_ALL:
	call	CLEAR_VMEM
display_apple:
	lds		r16, APPLE_POS_Y
	ldi		ZL, low(DISP_R)
	ldi		ZH, high(DISP_R)
	add		ZL, r16
	clr		r16
	adc		ZH, r16
	lds		r16, APPLE_POS_X
	call	LD_DISP_TO_Z

	movw	Z, Y
display_snake_body:
	ld		r16, Z+
	push	ZL
	push	ZH
	ldi		ZL, low(DISP_G)
	ldi		ZH, high(DISP_G)
	add		ZL, r16
	clr		r16
	adc		ZH, r16
	mov		r22, ZL
	mov		r23, ZH
	pop		ZH
	pop		ZL
	ld		r16, Z+
	push	ZL
	push	ZH
	mov		ZL, r22
	mov		ZH, r23
	call	LD_DISP_TO_Z
	pop		ZH
	pop		ZL
	andi	ZL, $7F
	cp		ZL, XL
	breq	display_snake_head
	rjmp	display_snake_body
display_snake_head:
	ld		r16, X
	ldi		ZL, low(DISP_B)
	ldi		ZH, high(DISP_B)
	add		ZL, r16
	clr		r16
	adc		ZH, r16
	
	push	YL
	push	YH
	movw	Y, X
	ldd		r16, Y + 1	//kan ite göra displacement med X pekare :(
	pop		YH
	pop		YL

	call	LD_DISP_TO_Z

	call	DISPLAY_DAMX
	ret

LD_DISP_TO_Z:
	call	POS_TO_VRAM
	ld		r18, Z
	or		r18, r17		
	st		Z, r18
	ret

POS_TO_VRAM:
	ldi		r17, 1
pos_x_to_vram_loop:
	cpi		r16, 0
	breq	pos_to_vram_done
	lsl		r17
	dec		r16
	rjmp	pos_x_to_vram_loop
pos_to_vram_done:
	ret

SET_DIR:
	call	READ_JOY_L
	lds		r16, JOY_L_H
	lds		r17, JOY_L_V
horizontal:
	cpi		r16, $00
	breq	set_dir_left
	cpi		r16, $03
	breq	set_dir_right
	cpi		r17, $00
	breq	set_dir_down
	cpi		r17, $03
	breq	set_dir_up
	rjmp	return
set_dir_left:
	ldi		r18, left
	rjmp	store_dir
set_dir_right:
	ldi		r18, right
	rjmp	store_dir
set_dir_down:
	ldi		r18, down
	rjmp	store_dir
set_dir_up:
	ldi		r18, up
store_dir:
	sts		SNAKE_DIR, r18
return:
	ret

MOVE_SNAKE_HEAD:
	movw	Z, X
	ld		r16, Z
	ldd		r17, Z + 1
new_head_pos:
	lds		r18, SNAKE_DIR
	cpi		r18, up
	breq	head_up
	cpi		r18, down
	breq	head_down
	cpi		r18, left
	breq	head_left
head_right:
	cpi		r17, 0
	breq	head_at_wall
	dec		r17
	rjmp	head_moved
head_up:
	cpi		r16, 0
	breq	head_at_wall
	dec		r16
	rjmp	head_moved
head_down:
	cpi		r16, 7
	breq	head_at_wall
	inc		r16
	rjmp	head_moved
head_left:
	cpi		r17, 7
	breq	head_at_wall
	inc		r17
head_moved:
	adiw	X, 2
	andi	XL, $7F
	movw	Z, X
	st		Z, r16
	std		Z + 1, r17
	ret
head_at_wall:
	ret

MOVE_SNAKE_TAIL:
	movw	Z, X
	ld		r16, Z
	ldd		r17, Z + 1
	lds		r18, SNAKE_DIR
	lds		r19, COLLIDE
check_head_stop:
check_right:
	cpi		r17, 0		//right bounds
	breq	right_bounds
check_up:
	cpi		r16, 0		//up bounds
	breq	up_bounds
check_down:
	cpi		r16, 7		//down bounds
	breq	down_bounds
check_left:	
	cpi		r17, 7		//left bounds
	breq	left_bounds

new_tail_pos:
	clr_collide
	inc_tail
	rjmp	tail_moved
right_bounds:
	cpi		r18, right
	brne	check_up
	cpi		r19, 0
	brne	tail_moved
	rjmp	first_collide	
up_bounds:
	cpi		r18, up
	brne	check_down
	cpi		r19, 0
	brne	tail_moved
	rjmp	first_collide	
down_bounds:
	cpi		r18, down
	brne	check_left
	cpi		r19, 0
	brne	tail_moved
	rjmp	first_collide	
left_bounds:
	cpi		r18, left
	brne	new_tail_pos
	cpi		r19, 0
	brne	tail_moved
	rjmp	first_collide
first_collide:
	set_collide
	inc_tail		
tail_moved:
	ret

NEW_APPLE:
	lds		r16, SEED
	andi	r16, $07
	sts		APPLE_POS_X, r16 
	lds		r17, SEED
	andi	r17, $70
	lsr		r17
	lsr		r17
	lsr		r17
	lsr		r17
	sts		APPLE_POS_Y, r17
	movw	Z, Y
check_apple_spawn:
	ld		r18, Z+
	cp		r18, r17
	breq	NEW_APPLE
	ld		r18, Z+
	cp		r18, r16
	breq	NEW_APPLE
	andi	ZL, $7F
	mov		r19, ZL
	subi	r19, 2
	andi	r19, $7F
	cp		r19, XL
	brne	check_apple_spawn
	ret

GAME_DELAY:
	ldi		r18, $FF
    ldi		r19, $FF
game_delay_inner:
    dec		r19 
    brne	game_delay_inner 
    dec		r18
    brne	game_delay_inner
    ret 
	
INTERUPT_INIT:
	;skärm interuppt
	ldi		r16, $12
	sts		TCNT1L, r16
	ldi		r16, $7A
	sts		TCNT1H, r16
	ldi		r16, (0 << CS10) | (1 << CS11) | (0 << CS12);
	sts		TCCR1B, r16
	clr		r16
	sts		TCCR1A, r16
	ldi		r16, (1 << TOIE1)
	sts		TIMSK1, r16
	;seed interupt
	ldi		r16, $12
	sts		TCNT2, r16
	ldi		r16, (1 << CS20) | (0 << CS21) | (0 << CS22);
	sts		TCCR2B, r16
	clr		r16
	sts		TCCR2A, r16
	ldi		r16, (1 << TOIE2)
	sts		TIMSK1, r16
	sei
	ret  

TEST:
	call	SOUND
endtest:
	call	DISPLAY_ALL
	call	READ_JOY_L
	lds		r16, JOY_L_H
	lsl		r16
	lsl		r16
	lsl		r16
	lsl		r16
	lds		r17, JOY_L_V
	or		r16, r17
	push	XL					;GLÖM INTE INNAN SKÄRM!!!!!!!!!!
	push	XH
	push	ZL
	push	ZH
	call	GET_NUMBER_TO_DISPLAY
	st		X,	r16
	call	WRITE_TO_7SEG
	pop		ZH
	pop		ZL
	pop		XH
	pop		XL
	rjmp	endtest

;code includes

.include	"JS_driver.asm"
.include	"SEGMENTDISP_driver.asm"
.include	"SPEAKER_driver.asm"
.include	"DAMX_driver.asm"
.include	"GETTERS.asm"
