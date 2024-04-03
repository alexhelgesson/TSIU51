GET_ADDRES:
	ldi		XL,	LOW(ADDRES)
	ldi		XH,	HIGH(ADDRES)
	ret

GET_SLA_W:
	ldi		XL,	LOW(SLA_W)
	ldi		XH,	HIGH(SLA_W)
	ret

GET_SLA_R:
	ldi		XL,	LOW(SLA_R)
	ldi		XH,	HIGH(SLA_R)
	ret

GET_SWITCH_STATE:
	ldi		XL,	LOW(SWITCH_STATE)
	ldi		XH,	HIGH(SWITCH_STATE)
	ret

GET_DATA:
	ldi		XL,	LOW(DATA)
	ldi		XH,	HIGH(DATA)
	ret

GET_INFO:
	ldi		XL,	LOW(INFO)
	ldi		XH,	HIGH(INFO)
	ret