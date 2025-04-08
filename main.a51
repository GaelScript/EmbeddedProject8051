	org 0H

BACK: 
	SETB P0.0 // red light
 	ACALL DELAY
	ACALL DELAY
	clr P0.0 // set red port bit on for a while, then turned off with clr
	ACALL DELAY
	ACALL DELAY
	//listen here
	
	SETB P0.1 // green light
	ACALL DELAY
	ACALL DELAY
	clr P0.1 // green light off
	ACALL DELAY 
	ACALL DELAY
	// listen here
	
	SETB P0.2 // yellow light on
	ACALL DELAY
	ACALL DELAY 
	clr P0.2 //yellow light off
	ACALL DELAY
	ACALL DELAY //loop repeats
	// listen here
	
	SJMP BACK

	org 30H
DELAY:
	mov R0, #255
L1:	mov R1, #255
L2:	mov R3, #255
L3:	DJNZ R3, L3
	DJNZ R1, L2
	DJNZ R0, L1
	RET