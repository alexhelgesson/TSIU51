/*
 * twi_buss_manip.asm
 *
 *  Created: 2024-01-31 16:09:37
 *   Author: alefe134
 */ 

START:
	sbi		DDRC, SDA
	call	WAIT
	sbi		DDRC, SCL
	call	WAIT
	ret

STOP:
	sbi		DDRC, SDA
	call	WAIT
	cbi		DDRC, SCL
	call	WAIT
	cbi		DDRC, SDA
	call	WAIT
	ret	

SDL:
	sbi		DDRC, SDA
	call	WAIT
	cbi		DDRC, SCL
	call	WAIT
	sbi		DDRC, SCL
	call	WAIT
	ret	

SDH:
	cbi		DDRC, SDA
	call	WAIT
	cbi		DDRC, SCL
	call	WAIT
	sbi		DDRC, SCL
	call	WAIT
	ret	

SCP_B:
	call	WAIT
	cbi		DDRC, SCL
	call	WAIT
	ret

SCP_S:
	sbi		DDRC, SCL
	call	WAIT
	ret