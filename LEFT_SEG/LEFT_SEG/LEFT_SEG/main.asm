.include "TWI_BUSS_MANIP.asm"
.include "TWI_DRIVER.asm"
.include "TWI_DRIVER_CONSTANTS.asm"
.include "TWI_DRIVER_VARIABLES.asm"
.include "TWI_GETTERS.asm"

.byte 7_seg_input, 1
.def temp = r16


LEFT_SEG:
	call LOAD_SEG_POINTER
	call LEFT_SEG_LOAD
	call TWI_SEND

LOAD_SEG_POINTER:
	ldi XL, LOW(7_seg_input) ;Ladda lägre adress med 7_seg_input
	ldi XH, HIGH(7_seg_input) ; Ladda högre adress med 7_seg_input
	ldi ZL, LOW(SEG_TAB*2)	; Beräkna tabellstart
	ldi ZH, HIGH(SEG_TAB*2) ; --''--
	ret
	
LEFT_SEG_LOAD:
	ld temp, X ; Ladda r16 med data från Z
	ret
MOVE_LEFTSEG_TO_DATA:
	call GET_DATA
	ld r17, X

SEG_TAB:.db $0, $1, $2, $3, $4, $5, $6, $7, $8, $9
	

	