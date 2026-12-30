; Deney 3, adim 9: LED'in saga sola gidip geldigi yuruyen isik
#include <xc.inc>
PSECT resetVec, class=CODE, delta=2
ORG 0x00

    BSF     STATUS, STATUS_RP0_POSITION
    CLRF    TRISD
    BCF     STATUS, STATUS_RP0_POSITION
    CLRF    PORTD

led_state EQU 0x20
ii        EQU 0x70
jj        EQU 0x71
kk        EQU 0x72

; Tek bir bit saga/sola kaydirilir; uca gelince 500 ms, arada 200 ms beklenir
START:
    MOVLW   0x01
    MOVWF   led_state
    MOVWF   PORTD

SHIFT_LEFT:
    MOVF    led_state, W
    SUBLW   0x80
    BTFSC   STATUS, STATUS_Z_POSITION
    GOTO    TURN_RIGHT

    CALL    Delay200ms
    BCF     STATUS, STATUS_C_POSITION
    RLF     led_state, F
    MOVF    led_state, W
    MOVWF   PORTD
    GOTO    SHIFT_LEFT

TURN_RIGHT:
    CALL    Delay500ms
    BCF     STATUS, STATUS_C_POSITION
    RRF     led_state, F
    MOVF    led_state, W
    MOVWF   PORTD

SHIFT_RIGHT:
    MOVF    led_state, W
    SUBLW   0x01
    BTFSC   STATUS, STATUS_Z_POSITION
    GOTO    TURN_LEFT

    CALL    Delay200ms
    BCF     STATUS, STATUS_C_POSITION
    RRF     led_state, F
    MOVF    led_state, W
    MOVWF   PORTD
    GOTO    SHIFT_RIGHT

TURN_LEFT:
    CALL    Delay500ms
    BCF     STATUS, STATUS_C_POSITION
    RLF     led_state, F
    MOVF    led_state, W
    MOVWF   PORTD
    GOTO    SHIFT_LEFT

; 1 x 200 x 250 x 4 cevrim = 200 000 us (4 MHz)
Delay200ms:
    MOVLW   1
    MOVWF   ii
D200_L1:
    MOVLW   200
    MOVWF   jj
D200_L2:
    MOVLW   250
    MOVWF   kk
D200_L3:
    NOP
    DECFSZ  kk, F
    GOTO    D200_L3
    DECFSZ  jj, F
    GOTO    D200_L2
    DECFSZ  ii, F
    GOTO    D200_L1
    RETURN

; 2 x 250 x 250 x 4 cevrim = 500 000 us
Delay500ms:
    MOVLW   2
    MOVWF   ii
D500_L1:
    MOVLW   250
    MOVWF   jj
D500_L2:
    MOVLW   250
    MOVWF   kk
D500_L3:
    NOP
    DECFSZ  kk, F
    GOTO    D500_L3
    DECFSZ  jj, F
    GOTO    D500_L2
    DECFSZ  ii, F
    GOTO    D500_L1
    RETURN

    END
