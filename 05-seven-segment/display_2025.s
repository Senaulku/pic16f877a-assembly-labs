; =====================================================================
; EXPERIMENT 5 - Code 1 (DUZELTILMIS)  : 7-segment ekranda "2025" gosterir
; Duzeltilen hatalar [HATA-x] etiketiyle isaretlendi
; =====================================================================
#include <xc.inc>

PSECT resetVec, class=CODE, delta=2
ORG 0x00
;--------------------------------------------------
;VARIABLES
DigitNum        EQU 0x20    ; hangi hane guncellenecek (1=birler ... 4=binler)
DigitOnes       EQU 0x21    ; birler hanesindeki rakam
DigitTens       EQU 0x22    ; onlar hanesindeki rakam
DigitHundreds   EQU 0x23    ; yuzler hanesindeki rakam
DigitThousands  EQU 0x24    ; binler hanesindeki rakam
delay5ms_temp0  EQU 0x25
delay5ms_temp1  EQU 0x26
number          EQU 0x27    ; getDisplayNumber'in parametresi

;------------------------------------
; main(){
;------------------------------------
MAIN:
    CALL init
LOOP:
    ; Let display 2025
    ; Update Digit Ones
    MOVLW 5
    MOVWF DigitOnes             ; [HATA-1] eskisi: MOVWF number
    MOVLW 1
    MOVWF DigitNum
    CALL updateDisplay
    CALL delay5ms

    ; Update Digit Tens
    MOVLW 2
    MOVWF DigitTens             ; [HATA-1]
    MOVLW 2
    MOVWF DigitNum
    CALL updateDisplay
    CALL delay5ms

    ; Update Digit Hundreds
    MOVLW 0
    MOVWF DigitHundreds         ; [HATA-1]
    MOVLW 3
    MOVWF DigitNum
    CALL updateDisplay
    CALL delay5ms

    ; Update Digit Thousands
    MOVLW 2
    MOVWF DigitThousands        ; [HATA-1]
    MOVLW 4
    MOVWF DigitNum
    CALL updateDisplay
    CALL delay5ms

    GOTO LOOP                   ; [HATA-2] eksikti: ekran surekli tazelenmeli
;}

;------------------------------------
; void init(){
;------------------------------------
init:
    BSF   STATUS,STATUS_RP0_POSITION ;Select BANK1
    MOVLW 0x00
    MOVWF TRISD                     ;[HATA-3] eskisi MOVLW TRISD. PORTD tum pinler cikis (segmentler)
    MOVLW 0x0F
    MOVWF TRISB                     ;[HATA-3] RB7:RB4 cikis (hane secimi), RB3:RB0 giris
    BCF   STATUS,STATUS_RP0_POSITION ;Select BANK0
    MOVLW 0x00                      ;[HATA-4] eskisi MOVWF 0x00 (INDF'ye yazar!)
    MOVWF PORTB                     ;Set PORTB to 0 (tum haneler kapali)
    MOVWF PORTD                     ;Set PORTD to 0 (tum segmentler sonuk)

    MOVLW 1
    MOVWF DigitNum
    RETURN
;}

;------------------------------------
; void delay5ms(){     4 MHz'te ~4.95 ms
;------------------------------------
delay5ms:
    CLRWDT                   ;[HATA-5] watchdog: kod hic CLRWDT icermiyordu
    MOVLW 13
    MOVWF delay5ms_temp1
delay5ms_Loop1:
    DECFSZ delay5ms_temp1,f
    GOTO delay5ms_Loop2
    RETURN                   ; It took 5ms, time to return
delay5ms_Loop2:
    MOVLW 135
    MOVWF delay5ms_temp0
delay5ms_Loop3:
    DECFSZ delay5ms_temp0,f
    GOTO delay5ms_Loop3
    NOP
    GOTO delay5ms_Loop1
;}

;------------------------------------
; int8_t getDisplayNumber(int8_t number)   giris: W   cikis: W (segment kodu)
;------------------------------------
getDisplayNumber:
    MOVWF number            ;[HATA-6] W'de gelen rakam number'a hic yazilmiyordu
    ; if(number < 0 || number > 15) return 0
    MOVLW 0
    SUBWF number, w         ; number - 0 : isaretsizde hic borrow olmaz (bu kontrol etkisiz)
    BTFSS STATUS, STATUS_C_POSITION
    RETLW 0                 ; if(number<0)
    MOVF number, w
    SUBLW 15                ; W = 15 - number ; C=0 ise number > 15
    BTFSS STATUS, STATUS_C_POSITION
    RETLW 0                 ; if(number>15) -> tum segmentler sonuk

    ; else
    MOVF number, W
    ADDWF PCL,F             ; computed goto: PC = PC + number

    RETLW 11111100B             ; 0      bit sirasi: a b c d e f g dp
    RETLW 01100000B             ; 1                  (RD7 ............ RD0)
    RETLW 11011010B             ; 2
    RETLW 11110010B             ; 3
    RETLW 01100110B             ; 4
    RETLW 10110110B             ; 5
    RETLW 10111110B             ; 6
    RETLW 11100000B             ; 7
    RETLW 11111110B             ; 8
    RETLW 11110110B             ; 9
    RETLW 11101110B             ; A
    RETLW 00111110B             ; B (b)
    RETLW 10011100B             ; C
    RETLW 01111010B             ; D (d)
    RETLW 10011110B             ; E
    RETLW 10001110B             ; F
;}

;------------------------------------
; void updateDisplay(int8_t DigitNum)
;------------------------------------
updateDisplay:
    MOVF DigitNum, W              ;Digit to update
    ADDWF PCL,f
    NOP
    GOTO updateDisplay_ONES       ;Update ones
    GOTO updateDisplay_TENS       ;Update tens
    GOTO updateDisplay_HUNDREDS   ;[HATA-7] sonunda fazladan nokta vardi
    GOTO updateDisplay_THOUSANDS  ;Update thousands
updateDisplay_ONES:
    MOVLW 0
    MOVWF PORTB             ;Reset digit
    MOVF DigitOnes, W
    CALL getDisplayNumber   ;Get the diplay number
    MOVWF PORTD             ;Set the display number
    MOVLW 00010000B
    MOVWF PORTB             ;Select ones digit (RB4 = D4)
    GOTO updateDisplay_END
updateDisplay_TENS:
    MOVLW 0
    MOVWF PORTB             ;Reset digit
    MOVF DigitTens, W
    CALL getDisplayNumber   ;Get the diplay number
    MOVWF PORTD             ;Set the display number
    MOVLW 00100000B
    MOVWF PORTB             ;Select tens digit (RB5 = D3)
    GOTO updateDisplay_END
updateDisplay_HUNDREDS:
    MOVLW 0
    MOVWF PORTB             ;Reset digit
    MOVF DigitHundreds, W
    CALL getDisplayNumber   ;Get the diplay number
    MOVWF PORTD             ;Set the display number
    MOVLW 01000000B
    MOVWF PORTB             ;Select hundreds digit (RB6 = D2)
    GOTO updateDisplay_END
updateDisplay_THOUSANDS:
    MOVLW 0
    MOVWF PORTB             ;Reset digit
    MOVF DigitThousands, W
    CALL getDisplayNumber   ;Get the diplay number
    MOVWF PORTD             ;Set the display number
    MOVLW 10000000B
    MOVWF PORTB             ;Select thousands digit (RB7 = D1)
    GOTO updateDisplay_END
updateDisplay_END:
    RETURN
;}

    END
