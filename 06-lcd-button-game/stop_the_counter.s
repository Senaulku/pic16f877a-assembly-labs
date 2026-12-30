; Deney 6, adim 6: sayac 0-99 arasinda doner. Butona basildigi andaki sayi
; 25-75 araligindaysa LCD'de "YOU WON", degilse "YOU LOST" yazar.

#include <xc.inc>

config FOSC = XT         ; Oscillator Selection: XT oscillator (XT_OSC)
config WDTE = OFF        ; Watchdog Timer Enable: WDT disabled (WDT_OFF)
config PWRTE = ON        ; Power-up Timer Enable: PWRT enabled (PWRTE_ON)
config BOREN = ON        ; Brown-out Reset Enable: BOR enabled (BODEN_ON)
config LVP = OFF         ; Low-Voltage Programming: LVP disabled (LVP_OFF)
config CPD = OFF         ; Data EEPROM Code Protection: CPD disabled (CPD_OFF)
config CP = OFF          ; Code Protection: disabled (CP_OFF)
config WRT = OFF         ; Flash Write Protection: disabled (WRT_ENABLE_OFF)
config DEBUG = OFF       ; In-Circuit Debugger: Debugger disabled (DEBUG_OFF)

PSECT resetVec, class=CODE, delta=2
ORG 0x00

;--------------------------------------------------
delay5ms_temp0      EQU 0x25
delay250ms_count1   EQU 0x27
delay250ms_count2   EQU 0x28
delay250ms_count3   EQU 0x29
delay125us_temp1    EQU 0x30
counter             EQU 0x33    ; oyun sayaci (0..99)
savedNumber         EQU 0x34    ; butona basildigi andaki sayi
tens                EQU 0x35    ; onlar basamagi
ones                EQU 0x36    ; birler basamagi
number              EQU 0x70    ; convertDecimalToASCII parametresi

#define RS          PORTE,0
#define RW          PORTE,1
#define EN          PORTE,2

    GOTO MAIN

convertDecimalToASCII:
    ; if(number < 0 || number > 9) return '-'
    MOVLW 0
    SUBWF number, w
    BTFSS STATUS, STATUS_C_POSITION
    RETLW '-'           ; if(number<0)
    MOVF number, w
    SUBLW 9
    BTFSS STATUS, STATUS_C_POSITION
    RETLW '-'           ; if(number>9)

    ; else
    MOVF number, W
    ADDWF PCL,F

    RETLW '0'
    RETLW '1'
    RETLW '2'
    RETLW '3'
    RETLW '4'
    RETLW '5'
    RETLW '6'
    RETLW '7'
    RETLW '8'
    RETLW '9'

MAIN:
    CALL init
    CALL delay250ms
    CALL clearLCD

    MOVLW 'G'
    CALL sendChar
    MOVLW 'A'
    CALL sendChar
    MOVLW 'M'
    CALL sendChar
    MOVLW 'E'
    CALL sendChar
    MOVLW ':'
    CALL sendChar
    MOVLW 'P'
    CALL sendChar
    MOVLW 'u'
    CALL sendChar
    MOVLW 's'
    CALL sendChar
    MOVLW 'h'
    CALL sendChar
    MOVLW ' '
    CALL sendChar
    MOVLW 'b'
    CALL sendChar
    MOVLW 'u'
    CALL sendChar
    MOVLW 't'
    CALL sendChar
    MOVLW 't'
    CALL sendChar
    MOVLW 'o'
    CALL sendChar
    MOVLW 'n'
    CALL sendChar

    CLRF counter

GAME_LOOP:
    INCF counter, F
    MOVF counter, W
    SUBLW 99
    BTFSS STATUS, STATUS_C_POSITION
    CLRF counter

    CALL delay5ms

    MOVF PORTB, W
    BTFSC STATUS, STATUS_Z_POSITION
    GOTO GAME_LOOP

    MOVF counter, W
    MOVWF savedNumber
    CALL showResult

WAIT_RELEASE:
    MOVF PORTB, W
    BTFSS STATUS, STATUS_Z_POSITION
    GOTO WAIT_RELEASE
    CALL delay250ms
    GOTO GAME_LOOP

showResult:
    BCF RS
    BCF RW
    MOVLW 0xC0
    MOVWF PORTD
    CALL triggerLCD

    MOVLW 'Y'
    CALL sendChar
    MOVLW 'o'
    CALL sendChar
    MOVLW 'u'
    CALL sendChar
    MOVLW 'r'
    CALL sendChar
    MOVLW '#'
    CALL sendChar

    MOVF savedNumber, W
    MOVWF ones
    CLRF tens
split10:
    MOVLW 10
    SUBWF ones, W
    BTFSS STATUS, STATUS_C_POSITION
    GOTO split_done
    MOVWF ones
    INCF tens, F
    GOTO split10
split_done:
    MOVF tens, W
    MOVWF number
    CALL convertDecimalToASCII
    CALL sendChar
    MOVF ones, W
    MOVWF number
    CALL convertDecimalToASCII
    CALL sendChar

    MOVLW ' '
    CALL sendChar

    MOVLW 25
    SUBWF savedNumber, W
    BTFSS STATUS, STATUS_C_POSITION
    GOTO showLost
    MOVF savedNumber, W
    SUBLW 75
    BTFSS STATUS, STATUS_C_POSITION
    GOTO showLost

    MOVLW 'Y'
    CALL sendChar
    MOVLW 'O'
    CALL sendChar
    MOVLW 'U'
    CALL sendChar
    MOVLW ' '
    CALL sendChar
    MOVLW 'W'
    CALL sendChar
    MOVLW 'O'
    CALL sendChar
    MOVLW 'N'
    CALL sendChar
    MOVLW ' '
    CALL sendChar
    RETURN

showLost:
    MOVLW 'Y'
    CALL sendChar
    MOVLW 'O'
    CALL sendChar
    MOVLW 'U'
    CALL sendChar
    MOVLW ' '
    CALL sendChar
    MOVLW 'L'
    CALL sendChar
    MOVLW 'O'
    CALL sendChar
    MOVLW 'S'
    CALL sendChar
    MOVLW 'T'
    CALL sendChar
    RETURN

init:
    BSF STATUS,STATUS_RP0_POSITION ;Select BANK1
    MOVLW 00000011B     ;ADCON1: RE0, RE1, RE2 dijital olsun
    MOVWF ADCON1
    MOVLW 0xFF
    MOVWF TRISB         ;Set all pins of PORTB as inputs for buttons
    MOVLW 0x00
    MOVWF TRISD         ;Set all pins of PORTD as outputs
    MOVWF TRISE         ;Set all pins of PORTE as outputs
    BCF STATUS,STATUS_RP0_POSITION ;Select BANK0

    CALL startLCD       ; Initialize the LCD
    RETURN

startLCD:
    BCF     RW          ; Clear RW to write to LCD
    BCF     EN          ; Clear EN
    BCF     RS          ; Clear RS

    CALL delay125us     ;Delay for 125 microseconds

    MOVLW 0x38          ;FUNCTION SET: DL=8-bit, N=2 lines, F=5x7
    MOVWF PORTD         ;0011 1000
    CALL  triggerLCD
    MOVLW 0x0F          ;DISPLAY ON/OFF: D=1 display on, C=1 cursor on, B=1 blink on
    MOVWF PORTD         ;0000 1111
    CALL triggerLCD

    MOVLW 0x01          ;CLEAR DISPLAY
    MOVWF PORTD         ;0000 0001
    CALL triggerLCD

    CALL delay5ms       ;Delay for 5ms
    RETURN

triggerLCD:
    BSF     EN          ; EN = 1
    NOP
    BCF     EN          ; EN = 0  -> LCD komutu/veriyi bu kenarda alir
    CALL delay125us     ; Delay for 125 microseconds
    RETURN

delay125us:
    MOVLW 0x2A
    MOVWF delay125us_temp1
delay125us_Loop:
    DECFSZ delay125us_temp1,f
    GOTO delay125us_Loop
    RETURN

delay5ms:
    MOVLW 0x29
    MOVWF delay5ms_temp0
delay5ms_Loop1:
    CALL delay125us
    DECFSZ delay5ms_temp0,f
    GOTO delay5ms_Loop1
    RETURN

delay250ms:
    MOVLW 2
    MOVWF delay250ms_count1
    MOVLW 70
    MOVWF delay250ms_count2
    MOVLW 167
    MOVWF delay250ms_count3
dloop1:
    DECFSZ delay250ms_count3,f
    GOTO dloop1
    DECFSZ delay250ms_count2,f
    GOTO dloop1
    DECFSZ delay250ms_count1,f
    GOTO dloop1
    RETURN

clearLCD:
    BCF     RW
    BCF     EN
    BCF     RS
    CALL delay125us
    MOVLW 0x01          ;CLEAR DISPLAY
    MOVWF PORTD
    CALL triggerLCD
    CALL delay5ms
    RETURN

sendChar:
    MOVWF PORTD         ; Send to LCD
    BCF     RW          ; Clear RW to write to LCD
    BSF     RS          ; RS = 1 -> veri (karakter)
    CALL triggerLCD
    RETURN

    END
