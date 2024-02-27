.equ ADDR_LEFT8 = $24
.equ SLA_W = (ADDR_LEFT8 << 1)|0
.equ SLA_R = (ADDR_LEFT8 << 1)|1
.equ SCL = PC5
.equ SDA = PC4


MAIN:
	call LEFT8_WRITE

LEFT8_WRITE:
	;GET_SCORE
	call TWI_SEND
