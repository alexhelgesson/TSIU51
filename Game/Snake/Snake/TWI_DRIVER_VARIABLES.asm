;variables
	DATA:			.byte	1	;what to be read by twi-device
	ADDRES:			.byte	1	;addres to be accessed by twi
	SLA_R:			.byte	1	;read
	SLA_W:			.byte	1	;write
	INFO:			.byte	1	;what will be sent next through twi, either data or an addres
	SWITCH_STATE:	.byte	1