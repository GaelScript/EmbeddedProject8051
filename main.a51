            ORG 0000H       ; Program start address
            ;-------------------------------------------------
            ; Initialization: Port mapping for traffic lights
            ; - North:  Port 1 (P1.0: Green, P1.1: Yellow, P1.2: Red)
            ; - East:   Port 2 (P2.0: Green, P2.1: Yellow, P2.2: Red)
            ;           Use P2.7 for pedestrian button input.
            ; - South:  Port 3 (P3.0: Green, P3.1: Yellow, P3.2: Red)
            ; - West:   Port 0 (P0.0: Green, P0.1: Yellow, P0.2: Red)
            ;-------------------------------------------------
            MOV SP, #70H    ; Initialize Stack Pointer

MAIN:       ; Main loop – fixed sequence for traffic signals
            ACALL NORTH     ; North direction cycle
            ACALL WEST      ; West direction cycle
            ACALL SOUTH     ; South direction cycle
            ACALL EAST      ; East direction cycle
            SJMP MAIN     ; Repeat indefinitely

;-------------------------------------------------
; North Direction Routine (Port 1)
;-------------------------------------------------
NORTH:
            MOV P1, #01H      ; Green ON (Bit0)
            ACALL DELAY       ; Delay for green phase
            MOV P1, #02H      ; Yellow ON (Bit1)
            ACALL DELAY       ; Delay for yellow phase
            MOV P1, #04H      ; Red ON (Bit2)
            ACALL DELAY       ; Delay for red phase

            ; Check pedestrian button on P2.7 (if pressed, bit=1)
            JB  P2.7, PED_CROSS
            RET

;-------------------------------------------------
; West Direction Routine (Port 0)
;-------------------------------------------------
WEST:
            MOV P0, #01H      ; Green ON
            ACALL DELAY
            MOV P0, #02H      ; Yellow ON
            ACALL DELAY
            MOV P0, #04H      ; Red ON
            ACALL DELAY

            JB  P2.7, PED_CROSS
            RET

;-------------------------------------------------
; South Direction Routine (Port 3)
;-------------------------------------------------
SOUTH:
            MOV P3, #01H      ; Green ON
            ACALL DELAY
            MOV P3, #02H      ; Yellow ON
            ACALL DELAY
            MOV P3, #04H      ; Red ON
            ACALL DELAY

            JB  P2.7, PED_CROSS
            RET

;-------------------------------------------------
; East Direction Routine (Port 2, preserving P2.7)
;-------------------------------------------------
EAST:
            MOV A, P2
            ANL A, #80H       ; Clear lower 7 bits, preserve P2.7 (pedestrian)
            ORL A, #01H       ; Set Green ON (Bit0)
            MOV P2, A
            ACALL DELAY

            MOV A, P2
            ANL A, #80H       
            ORL A, #02H       ; Set Yellow ON (Bit1)
            MOV P2, A
            ACALL DELAY

            MOV A, P2
            ANL A, #80H       
            ORL A, #04H       ; Set Red ON (Bit2)
            MOV P2, A
            ACALL DELAY

            JB  P2.7, PED_CROSS
            RET

;-------------------------------------------------
; Pedestrian Crossing Routine
;-------------------------------------------------
PED_CROSS:
            ; Force all directions to Red
            MOV P1, #04H      ; North Red
            MOV A, P2
            ANL A, #80H       ; Preserve pedestrian button input
            ORL A, #04H       ; East Red
            MOV P2, A
            MOV P3, #04H      ; South Red
            MOV P0, #04H      ; West Red

            ACALL DELAY       ; Delay for pedestrian crossing duration
			ACALL DELAY
			
			CLR P2.7		  ; Unset bit after delay
			RET
			
;WAIT_RELEASE:
  ;          JB  P2.7, WAIT_RELEASE   ; Wait until the pedestrian button is released
 ;           RET

;-------------------------------------------------
; Universal Delay Routine (Triple Nested Loop)
;-------------------------------------------------
DELAY:
            MOV R0, #255
L1:         MOV R1, #255
L2:         MOV R3, #255
L3:         DJNZ R3, L3
            DJNZ R1, L2
            DJNZ R0, L1
            RET

            END
