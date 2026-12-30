; Deney 1: C'deki aritmetik ifadelerin PIC16F877A assembly karsiligi
;   r1 = 5x - 2y + z - 3
;   r2 = (x + 5)*4 - 3y + z
;   r3 = x/2 + y/2 + z/4
;   r4 = (3x - y - 3z)*2 - 30
;   r  = 3*r1 + 2*r2 - r3/2 - r4      -> PORTD'deki LED'ler
; Carpma komutu yok: ardisik toplama. Bolme (2'nin kuvveti): saga kaydirma.
#include <xc.inc>

PSECT resetVec, class=CODE, delta=2
ORG 0x00

x       EQU 0x20
y       EQU 0x21
z       EQU 0x22
r1      EQU 0x23
r2      EQU 0x24
r3      EQU 0x25
r4      EQU 0x26
r       EQU 0x27
temp    EQU 0x28

; ---------- Portlar ----------
    BSF     STATUS, STATUS_RP0_POSITION ; Bank 1 (TRIS registerlari)
    CLRF    TRISB
    CLRF    TRISD                       ; PORTD cikis
    BCF     STATUS, STATUS_RP0_POSITION ; Bank 0
    CLRF    PORTB
    CLRF    PORTD

; ---------- Test degerleri ----------
    MOVLW   8
    MOVWF   x
    MOVLW   9
    MOVWF   y
    MOVLW   10
    MOVWF   z

; ---------- r1 = 5x - 2y + z - 3 ----------
    MOVF    x, W
    ADDWF   x, W                        ; 2x
    ADDWF   x, W                        ; 3x
    ADDWF   x, W                        ; 4x
    ADDWF   x, W                        ; 5x
    MOVWF   r1
    MOVF    y, W
    ADDWF   y, W                        ; 2y
    SUBWF   r1, F                       ; r1 = 5x - 2y
    MOVF    z, W
    ADDWF   r1, F
    MOVLW   3
    SUBWF   r1, F

; ---------- r2 = (x + 5)*4 - 3y + z ----------
    MOVLW   5
    ADDWF   x, W
    MOVWF   temp
    ADDWF   temp, W                     ; 2(x+5)
    MOVWF   temp
    ADDWF   temp, W                     ; 4(x+5)
    MOVWF   r2
    MOVF    y, W
    ADDWF   y, W
    ADDWF   y, W                        ; 3y
    SUBWF   r2, F
    MOVF    z, W
    ADDWF   r2, F

; ---------- r3 = x/2 + y/2 + z/4 ----------
; RRF, C bayragini da kaydirdigi icin her kaydirmadan once C temizlenir
    BCF     STATUS, STATUS_C_POSITION
    RRF     x, W
    MOVWF   r3
    BCF     STATUS, STATUS_C_POSITION
    RRF     y, W
    ADDWF   r3, F
    BCF     STATUS, STATUS_C_POSITION
    RRF     z, W
    MOVWF   temp                        ; z/2
    BCF     STATUS, STATUS_C_POSITION
    RRF     temp, W                     ; z/4
    ADDWF   r3, F

; ---------- r4 = (3x - y - 3z)*2 - 30 ----------
; Ara sonuc negatif olabilir; 8 bitlik ikiye tumleyen aritmetik bunu tasir
    MOVF    x, W
    ADDWF   x, W
    ADDWF   x, W                        ; 3x
    MOVWF   r4
    MOVF    y, W
    SUBWF   r4, F
    MOVF    z, W
    ADDWF   z, W
    ADDWF   z, W                        ; 3z
    SUBWF   r4, F
    MOVF    r4, W
    ADDWF   r4, F                       ; x2
    MOVLW   30
    SUBWF   r4, F

; ---------- r = 3*r1 + 2*r2 - r3/2 - r4 ----------
    MOVF    r1, W
    ADDWF   r1, W
    ADDWF   r1, W
    MOVWF   r
    MOVF    r2, W
    ADDWF   r2, W
    ADDWF   r, F
    BCF     STATUS, STATUS_C_POSITION
    RRF     r3, W
    SUBWF   r, F
    MOVF    r4, W
    SUBWF   r, F

    MOVF    r, W
    MOVWF   PORTD                       ; sonuc LED'lerde

LOOP:
    GOTO    LOOP
    END
