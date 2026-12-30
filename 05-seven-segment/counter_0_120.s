; =====================================================================
; EXPERIMENT 5 - STEP 6 : 0'dan 120'ye saniyede bir sayan sayac
; 0 1 2 ... 119 120 0 1 2 ... (7-segment, 4 hane, multiplexing)
; Code 1'in (duzeltilmis) fonksiyonlari aynen kullanildi; yeni: main, refreshDisplay, splitDigits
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
counter         EQU 0x28    ; sayac degeri (0..120)
temp            EQU 0x29    ; hanelere ayirirken kalan
refreshCnt      EQU 0x2A    ; 1 saniye icin ekran tazeleme sayaci

BLANK           EQU 16      ; 15'ten buyuk -> getDisplayNumber 0 dondurur -> hane SONUK

;------------------------------------
; main(){
;   counter = 0;
;   while(1){
;     splitDigits(counter);                 // sayiyi hanelere ayir
;     for(i=0;i<50;i++) refreshDisplay();   // 50 x ~20 ms = ~1 s goster
;     counter++; if(counter > 120) counter = 0;
;   }
; }
;------------------------------------
MAIN:
    CALL init
    CLRF counter                ; counter = 0
MAIN_LOOP:
    CALL splitDigits            ; counter -> DigitHundreds/Tens/Ones
    MOVLW 50
    MOVWF refreshCnt            ; 50 tur tazeleme ~ 1 saniye
SECOND_LOOP:
    CALL refreshDisplay         ; 4 haneyi birer kez yak (~20 ms)
    DECFSZ refreshCnt, f
    GOTO SECOND_LOOP
                                ; ---- 1 saniye doldu ----
    INCF counter, f             ; counter++
    MOVF counter, W
    SUBLW 120                   ; W = 120 - counter ; C=0 (borrow) ise counter > 120
    BTFSS STATUS, STATUS_C_POSITION
    CLRF counter                ; counter 121 olduysa -> 0
    GOTO MAIN_LOOP
;}

;------------------------------------
; void refreshDisplay(){  4 haneyi sirayla yakar, her biri ~5 ms
;------------------------------------
refreshDisplay:
    MOVLW 1
    MOVWF DigitNum
    CALL updateDisplay          ; birler
    CALL delay5ms
    MOVLW 2
    MOVWF DigitNum
    CALL updateDisplay          ; onlar
    CALL delay5ms
    MOVLW 3
    MOVWF DigitNum
    CALL updateDisplay          ; yuzler
    CALL delay5ms
    MOVLW 4
    MOVWF DigitNum
    CALL updateDisplay          ; binler
    CALL delay5ms
    RETURN
;}

;------------------------------------
; void splitDigits(){  counter'i yuzler/onlar/birler rakamlarina ayirir
;   ardisik cikarma: 100'ler, sonra 10'lar, kalan = birler
;   bastaki sifirlar sondurulur (ornek: 7 -> "   7", 45 -> "  45")
;------------------------------------
splitDigits:
    MOVF counter, W
    MOVWF temp                  ; temp = counter
    CLRF DigitHundreds          ; yuzler = 0
split_H:
    MOVLW 100
    SUBWF temp, W               ; W = temp - 100 ; C=1 ise temp >= 100
    BTFSS STATUS, STATUS_C_POSITION
    GOTO split_T0               ; temp < 100 -> yuzler bitti
    MOVWF temp                  ; temp = temp - 100
    INCF DigitHundreds, f       ; yuzler++
    GOTO split_H
split_T0:
    CLRF DigitTens              ; onlar = 0
split_T:
    MOVLW 10
    SUBWF temp, W               ; W = temp - 10 ; C=1 ise temp >= 10
    BTFSS STATUS, STATUS_C_POSITION
    GOTO split_O
    MOVWF temp                  ; temp = temp - 10
    INCF DigitTens, f           ; onlar++
    GOTO split_T
split_O:
    MOVF temp, W
    MOVWF DigitOnes             ; kalan = birler

    ; ---- bastaki sifirlari sondur ----
    MOVLW BLANK
    MOVWF DigitThousands        ; binler hep sonuk (sayi en fazla 120)
    MOVF DigitHundreds, f       ; Z=1 ise yuzler = 0
    BTFSS STATUS, STATUS_Z_POSITION
    GOTO split_END              ; yuzler != 0 -> gerisi gosterilir
    MOVLW BLANK
    MOVWF DigitHundreds         ; yuzler = 0 -> sondur
    MOVF DigitTens, f
    BTFSS STATUS, STATUS_Z_POSITION
    GOTO split_END              ; onlar != 0 -> goster
    MOVLW BLANK
    MOVWF DigitTens             ; onlar da 0 -> sondur (birler HER ZAMAN gosterilir)
split_END:
    RETURN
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
