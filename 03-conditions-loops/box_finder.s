; Deney 3, adim 5: (x, y) noktasinin hangi kutuya dustugunu bulur.
; Kutu numarasi PORTD'de; alan disinda 0xFF (-1).
#include <xc.inc>

    PSECT resetVec, class=CODE, delta=2
    ORG 0x00

    ; This part is needed to display the data at PORTD on LEDs
    ; ---------- Initialization --------------------------------------------
    BSF     STATUS, STATUS_RP0_POSITION ; Select Bank1
    MOVLW 0xff
    MOVWF TRISB          ; Set all pins of PORTB as input
    CLRF  TRISD          ; Set all pins of PORTD as output
    BCF   STATUS, STATUS_RP0_POSITION ; Select Bank0
    CLRF  PORTD          ; Turn off all LEDs connected to PORTD
    ; -----------------------------------------------------------------------

    ; ---------- Your code starts here --------------------------
    ; Define variables
    x EQU 0x20
    y EQU 0x21
    box EQU 0x22 ; Store box value

    ; Initialize variables
    MOVLW 0x05
    MOVWF x ; Now x = 5

    MOVLW 0x06
    MOVWF y ; Now y = 6

LOOP:
    ; We need to check whether x or y is negative
    BTFSC x, 7 ; skip if 0
    GOTO INVALID

    BTFSC y, 7
    GOTO INVALID

    ; now lets set the valid intervals
    ; x > 11 ?
    MOVF x, W
    SUBLW 0x0B ; 11 - x
    BTFSS STATUS, STATUS_C_POSITION
    GOTO INVALID

    ; y > 10
    MOVF y, w
    SUBLW 0x0A ; 10 - y
    BTFSS STATUS, STATUS_C_POSITION
    GOTO INVALID
    ; Now coordinates are in between
    ; 0 <= x <= 11 and 0 <= y <= 10

    ; lets pick columns first
    ; x <= 3 ?
    MOVF x, W
    SUBLW 0x03
    BTFSS STATUS, STATUS_C_POSITION
    GOTO CHECK_MIDDLE

    ; Left Column Code
    ; Here, x <= 3

    ; y <= 1 ?
    MOVF    y, W
    SUBLW   0x01
    BTFSS   STATUS, STATUS_C_POSITION
    GOTO    LEFT_CHECK_4

    MOVLW   0x03         ; box = 3
    MOVWF   box
    GOTO    DISPLAY

LEFT_CHECK_4:
    ; Here, y > 1
    ; y <= 4 ?
    MOVF    y, W
    SUBLW   0x04
    BTFSS   STATUS, STATUS_C_POSITION
    GOTO    LEFT_TOP

    MOVLW   0x02         ; box = 2
    MOVWF   box
    GOTO    DISPLAY

LEFT_TOP:
    ; Here, y > 4
    MOVLW   0x01         ; box = 1
    MOVWF   box
    GOTO    DISPLAY

    ; Middle Column Code
CHECK_MIDDLE:
    ; x <= 7 ?
    MOVF    x, W
    SUBLW   0x07
    BTFSS   STATUS, STATUS_C_POSITION
    GOTO    RIGHT_COLUMN

    ; Middle column: 3 < x <= 7
    ; y <= 5 ?
    MOVF    y, W
    SUBLW   0x05
    BTFSS   STATUS, STATUS_C_POSITION
    GOTO    MIDDLE_TOP

    MOVLW   0x05         ; box = 5
    MOVWF   box
    GOTO    DISPLAY

MIDDLE_TOP:
    MOVLW   0x04         ; box = 4
    MOVWF   box
    GOTO    DISPLAY

    ; Right column

RIGHT_COLUMN:
    ; y <= 2 ?
    MOVF    y, W
    SUBLW   0x02
    BTFSS   STATUS, STATUS_C_POSITION
    GOTO    RIGHT_CHECK_6

    MOVLW   0x09
    MOVWF   box
    GOTO    DISPLAY

RIGHT_CHECK_6:
    ; y <= 6 ?
    MOVF    y, W
    SUBLW   0x06
    BTFSS   STATUS, STATUS_C_POSITION
    GOTO    RIGHT_CHECK_8

    MOVLW   0x08
    MOVWF   box
    GOTO    DISPLAY

RIGHT_CHECK_8:
    ; y <= 8 ?
    MOVF    y, W
    SUBLW   0x08
    BTFSS   STATUS, STATUS_C_POSITION
    GOTO    RIGHT_TOP

    MOVLW   0x07
    MOVWF   box
    GOTO    DISPLAY

RIGHT_TOP:
    MOVLW   0x06
    MOVWF   box
    GOTO    DISPLAY

; INVALID and DISPLAY
INVALID:
    ; Coordinates are out of the shape
    MOVLW   0xFF
    MOVWF   box          ; box = 255 (-1)
    GOTO    DISPLAY

DISPLAY:
    MOVF    box, W       ; get the box number in W
    MOVWF   PORTD        ; Send to leds
    GOTO    LOOP         ; Re-calculate

    END
