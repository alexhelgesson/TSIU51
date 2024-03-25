.equ SCK = PB5
.equ MOSI = PB3
.equ SS = PB2
.equ DD_MOSI = DDB3
.equ DD_SCK = DDB5

INIT:
	ldi r16, HIGH(RAMEND)
	out SPH, r16
	ldi r16, LOW(RAMEND)
	out SPL, r16
	call SPI_MASTERINIT
MAIN:
	call DISPLAY_PLAYER
;	ldi r16, 0xFF
;	call DELAY
	rjmp MAIN	

DISPLAY_PLAYER:
; TÖM ANDRA DISPLAY
	ldi r16, 0x00  
	call SPI_SEND
	ldi r16, 0b00  
	call SPI_SEND
	ldi r16, 0b00
	call SPI_SEND
	ldi r16, 0xff   
	call SPI_SEND
	call WAIT_SEND
;	ldi r16, 100
;	call DELAY
; SPELAR KODEN - pixeln
	ldi r16, 0x01 ; BLÅ
	call SPI_SEND
	ldi r16, 0x00  ; GRÖN
	call SPI_SEND		
	ldi r16, 0x00  ; RÖD
	call SPI_SEND
	ldi r16, $F7 ; VÄLJ VILKEN ELLER VILKA RADER SOM SKA VARA AV/PÅ
	call SPI_SEND
	sbi PORTB, 2
	cbi PORTB, 2
	call WAIT_SEND
;	ldi r16, 100
;	call DELAY   
	ret

SPI_MASTERINIT:
	ldi r17, (1<<PB3) | (1<<PB5) | (1<<PB2)
	out DDRB, r17
	ldi r17, (1<<SPE) | (1<<MSTR) | (1<<SPR0)
	out SPCR, r17
	ret
SPI_SEND:
	out SPDR, r16  ; Skickar ut data seriellt, bit fr bit (SPDR = SPI-data register)
WAIT_SEND:
	in r16, SPSR   ;  ls in frn SPI-status register
	sbrs r16, SPIF ; kolla om 7:e biten r set (en 1:a), flagga fr processens status
	rjmp WAIT_SEND
	ret

DELAY:
    ldi r17, 0xFF  
    ldi r18, 0xFF  
DELAY_LOOP:
    dec r18        
    brne DELAY_LOOP
    dec r17        
    brne DELAY_LOOP
    dec r16        
    brne DELAY_LOOP
    ret
