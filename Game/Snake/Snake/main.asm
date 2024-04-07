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
		lds		r16, SEED
		ldi		r17, $31
		add		r16, r17
		sts		SEED, r16
	.endmacro
		

;variables
	.dseg
	.org	SRAM_START
	SNAKE_DIR:		.byte	1	;0=right, 1=down, 2=left, 3=up
	APPLE_POS_X:	.byte	1	;Apple pos on map
	APPLE_POS_Y:	.byte	1	;Apple pos on map
	SEED:			.byte	1	;apple spawn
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
	call	INTERUPT_INIT

	call	DISPLAY_ALL
	rjmp	GAME_LOOP

	rjmp	TEST

HW_INIT:
	
	call	JOY_INIT
	call	SPEAKER_INIT
	call	SPI_MASTERINIT

	ret

SW_INIT:
	call	SOFT_START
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
	call	DISPLAY_ALL
	inc_seed
	ldi		r16, $12
	sts		TCNT1L, r16
	ldi		r16, $7A
	sts		TCNT1H, r16
	ldi		r16, (1 << TOIE1)
	sts		TIMSK1, r16
	reti

INTR_SEED:
	inc_seed
	ldi		r16, $12
	sts		TCNT2, r16
	ldi		r16, (1 << TOIE2)
	sts		TIMSK2, r16
	reti

GAME_LOOP:
	//CHECK IF SNAKE LENGHT 64, if so reset
	call	SET_DIR
	call	MOVE_SNAKE_HEAD
	/*ld		r16, X+
	lds		r17, APPLE_POS_Y
	cp		r16, r17
	brne	no_same
y_same:
	ld		r16, X
	lds		r17, APPLE_POS_X
	breq	no_same
x_same:
	//call	NEW_APPLE	//remove apple spawn new apple
	//call	INC_SCORE	//+1 score
	call	SOUND
	rjmp	check_done*/
no_same:
	call	NEW_APPLE	//remove apple spawn new apple
	call	MOVE_SNAKE_TAIL
check_done:
	//dec		XL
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
	ld		r16, X+
	ldi		ZL, low(DISP_B)
	ldi		ZH, high(DISP_B)
	add		ZL, r16
	clr		r16
	adc		ZH, r16
	ld		r16, X
	dec		XL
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
	ld		r16, X+
	ld		r17, X+
	andi	XL, $7F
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
	breq	head_moved
	dec		r17
	rjmp	head_moved
head_up:
	cpi		r16, 0
	breq	head_moved
	dec		r16
	rjmp	head_moved
head_down:
	cpi		r16, 7
	breq	head_moved
	inc		r16
	rjmp	head_moved
head_left:
	cpi		r17, 7
	breq	head_moved
	inc		r17
head_moved:
	st		X+, r16
	st		X, r17
	dec		XL
	ret

MOVE_SNAKE_TAIL:
	ld		r16, X+
	ld		r17, X
	lds		r18, SNAKE_DIR
	dec		XL
check_head_stop:
	cpi		r17, 0		//right bounds
	breq	right_bounds
	cpi		r16, 0		//up bounds
	breq	up_bounds
	cpi		r16, 7		//down bounds
	breq	down_bounds
	cpi		r17, 7		//left bounds
	breq	left_bounds
move_tail:
	andi	YL, $7F
new_tail_pos:
	inc		YL
	inc		YL
	rjmp	tail_moved
right_bounds:
	cpi		r18, right
	brne	new_tail_pos
	rjmp	tail_moved	
up_bounds:
	cpi		r18, up
	brne	new_tail_pos
	rjmp	tail_moved	
down_bounds:
	cpi		r18, down
	brne	new_tail_pos
	rjmp	tail_moved	
left_bounds:
	cpi		r18, left
	brne	new_tail_pos
	rjmp	tail_moved	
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
	ldi		r18, $FF//$03	//<60fps
    ldi		r19, $FF//$20	//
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
