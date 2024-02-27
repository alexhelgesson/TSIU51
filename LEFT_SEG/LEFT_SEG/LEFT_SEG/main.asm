.include "TWI_BUSS_MANIP.asm"
.include "TWI_DRIVER.asm"
.include "TWI_DRIVER_CONSTANTS.asm"
.include "TWI_DRIVER_VARIABLES.asm"
.include "TWI_GETTERS.asm"

.byte 7_seg_input, 1


LEFT_SEG:
	call MAKE_ADDR_SLA_RW
	call TWI_SEND

