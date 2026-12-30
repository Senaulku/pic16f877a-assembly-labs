; Deney 2: z = 16*x + 8*y (24 bit)
; x Bank 1'de, y Bank 2'de, z Bank 3'te tutulur; z'nin en yuksek byte'i PORTD'ye yazilir.
#include <xc.inc>

; Ornek 24 bitlik degerler (derste ogrenci numarasinin son 6 hanesi kullanildi)
X_VALUE EQU 123456
Y_VALUE EQU 654321

; Bank 1
x0 EQU 0xA0
x1 EQU 0xA1
x2 EQU 0xA2

; Bank 2
y0 EQU 0x110
y1 EQU 0x111
y2 EQU 0x112

; Bank 3
z0 EQU 0x190
z1 EQU 0x191
z2 EQU 0x192

; Common RAM
t0 EQU 0x70
t1 EQU 0x71
t2 EQU 0x72

PSECT resetVec, class=CODE, delta=2
ORG 0x00

    ; PORTD output
    BSF  STATUS, STATUS_RP0_POSITION
    CLRF TRISD

    ; x in Bank 1
    MOVLW X_VALUE & 0xFF
    MOVWF x0
    MOVLW (X_VALUE >> 8) & 0xFF
    MOVWF x1
    MOVLW (X_VALUE >> 16) & 0xFF
    MOVWF x2

    ; x = x * 16
    BCF STATUS, STATUS_C_POSITION
    RLF x0,F
    RLF x1,F
    RLF x2,F
    BCF STATUS, STATUS_C_POSITION
    RLF x0,F
    RLF x1,F
    RLF x2,F
    BCF STATUS, STATUS_C_POSITION
    RLF x0,F
    RLF x1,F
    RLF x2,F
    BCF STATUS, STATUS_C_POSITION
    RLF x0,F
    RLF x1,F
    RLF x2,F

    MOVF x0,W
    MOVWF t0
    MOVF x1,W
    MOVWF t1
    MOVF x2,W
    MOVWF t2

    ; z = 16 * x in Bank 3
    BSF STATUS, STATUS_RP1_POSITION
    MOVF t0,W
    MOVWF z0
    MOVF t1,W
    MOVWF z1
    MOVF t2,W
    MOVWF z2

    ; y in Bank 2
    BCF STATUS, STATUS_RP0_POSITION
    MOVLW Y_VALUE & 0xFF
    MOVWF y0
    MOVLW (Y_VALUE >> 8) & 0xFF
    MOVWF y1
    MOVLW (Y_VALUE >> 16) & 0xFF
    MOVWF y2

    ; y = y * 8
    BCF STATUS, STATUS_C_POSITION
    RLF y0,F
    RLF y1,F
    RLF y2,F
    BCF STATUS, STATUS_C_POSITION
    RLF y0,F
    RLF y1,F
    RLF y2,F
    BCF STATUS, STATUS_C_POSITION
    RLF y0,F
    RLF y1,F
    RLF y2,F

    MOVF y0,W
    MOVWF t0
    MOVF y1,W
    MOVWF t1
    MOVF y2,W
    MOVWF t2

    ; z = z + 8 * y
    BSF STATUS, STATUS_RP0_POSITION
    MOVF t0,W
    ADDWF z0,F
    MOVF t1,W
    BTFSC STATUS, STATUS_C_POSITION
    INCFSZ t1,W
    ADDWF z1,F
    MOVF t2,W
    BTFSC STATUS, STATUS_C_POSITION
    INCFSZ t2,W
    ADDWF z2,F

    ; Show the most significant byte
    MOVF z2,W                           ; read z2 while still in Bank 3
    BCF STATUS, STATUS_RP1_POSITION     ; then switch to Bank 0
    BCF STATUS, STATUS_RP0_POSITION
    MOVWF PORTD

loop:
    GOTO loop
    END
