; Deney 8, adim 10: UART haberlesmesi surerken RB0 kesmesiyle buton sayar.
; [STEP10] etiketli satirlar foydeki UART programina eklenen kisimdir.
#include <xc.inc>

    config FOSC = XT         ; Oscillator Selection: XT oscillator (XT_OSC)
    config WDTE = OFF        ; Watchdog Timer Enable: WDT disabled (WDT_OFF)
    config PWRTE = ON        ; Power-up Timer Enable: PWRT enabled (PWRTE_ON)
    config BOREN = ON        ; Brown-out Reset Enable: BOR enabled (BODEN_ON)
    config LVP = OFF         ; Low-Voltage Programming: LVP disabled (LVP_OFF)
    config CPD = OFF         ; Data EEPROM Code Protection: CPD disabled (CPD_OFF)
    config CP = OFF          ; Code Protection: Program memory code protection disabled (CP_OFF)
    config WRT = OFF         ; Flash Program Memory Write Protection: Write protection disabled (WRT_ENABLE_OFF)
    config DEBUG = OFF       ; In-Circuit Debugger: Debugger disabled (DEBUG_OFF)

    PSECT resetVec, class=CODE, delta=2
    ORG 0x00

    ;--------------------------------------------------

    delay5ms_temp0 EQU 0x25
    delay250ms_count1 EQU 0x27

    delay250ms_count2 EQU 0x28
    delay250ms_count3 EQU 0x29
    delay125us_temp1 EQU 0x30
    buttonNumber EQU 0x31
    buttonCount EQU 0x32
    number EQU 0x70
    number4Digit EQU 0x33 ; (HIGH: 0x33, LOW: 0x34)
    THOUSANDS EQU 0x35
    HUNDREDS EQU 0x36
    TENS EQU 0x37
    ONES EQU 0x38
    RES_LOW EQU 0x39
    number3Digit EQU 0x40

    UART_RV EQU 0x41
    UART_TX EQU 0x42

    TEXT EQU 0x43 ;[0x43 - 0x51]
    SIZE1 EQU 0x52
    SIZE2 EQU 0x53
    DISP1 EQU 0x54
    DISP2 EQU 0x55
    COUNT EQU 0x56              ; [STEP10] buton sayaci (0..9)

    _w EQU 0x73
    _status EQU 0x74

    #define RS          PORTE,0
    #define RW          PORTE,1
    #define EN          PORTE,2

; Reset vector
   ORG 0x00
   GOTO MAIN

 ; Interrupt vector
 ORG 0x04
 GOTO ISR         ; Interrupt service routine. Recall that PIC16F877A has only one ISR handler
                                ; Therefore, inside the ISR, we must check which interrupt has occured

;--------------------------------------------------
; main(){
MAIN:
    CALL init

    CLRF COUNT                          ; [STEP10] sayac = 0

    ;Interrupt enable
    BANKSEL INTCON
    BSF INTCON, INTCON_GIE_POSITION          ; Enable Global Interrupt Enable bit
    BSF INTCON, INTCON_PEIE_POSITION         ; Enable Peripheral Interrupt Enable bit
    BCF INTCON, 1                       ; [STEP10] INTF (INTCON<1>) = 0 : eski bayragi temizle
    BSF INTCON, 4                       ; [STEP10] INTE (INTCON<4>) = 1 : RB0/INT kesmesi acik

      BANKSEL PIE1
      BSF PIE1, PIE1_RCIE_POSITION           ; Enable USART Receive Interrupt Enable bit
      BSF OPTION_REG, 6                    ; [STEP10] INTEDG (OPTION_REG<6>) = 1 : yukselen kenar
      BCF STATUS,STATUS_RP0_POSITION         ;Select BANK0

      CALL delay250ms
      CALL clearLCD   ;Clear LCD
      ; Write the following text at Line 1
      MOVLW 'T'
      CALL sendChar
      MOVLW 'X'
      CALL sendChar
      MOVLW ':'
      CALL sendChar

      BCF RS                            ; [STEP10] RS = 0 -> komut
      BCF RW                            ; [STEP10]
      MOVLW 0x8F                        ; [STEP10] DDRAM 0x0F: 1. satir 16. sutun (sag ust)
      MOVWF PORTD                       ; [STEP10]
      CALL triggerLCD                   ; [STEP10]
      MOVLW '0'                         ; [STEP10] sayacin ilk degeri
      CALL sendChar                     ; [STEP10]

      BCF RS
      BCF RW
      MOVLW 0xC0          ;DISPLAY INSTRUCTION - Set DDRAM address:
      MOVWF PORTD         ;1100 0000 Set display start address 0x40
                    ;, which is the second line
      CALL triggerLCD

      MOVLW 'R'
      CALL sendChar
      MOVLW 'C'
      CALL sendChar
      MOVLW ':'
      CALL sendChar

      ;Text for transmit
      MOVLW 'E'
      MOVWF TEXT
      MOVLW 'x'
      MOVWF TEXT+1
      MOVLW 'p'
      MOVWF TEXT+2
      MOVLW 'e'
      MOVWF TEXT+3
      MOVLW 'r'
      MOVWF TEXT+4
      MOVLW 'i'
      MOVWF TEXT+5
      MOVLW 'm'
      MOVWF TEXT+6
      MOVLW 'e'
      MOVWF TEXT+7
      MOVLW 'n'
      MOVWF TEXT+8
      MOVLW 't'
      MOVWF TEXT+9

LOOP:
    MOVLW 10
    MOVWF SIZE1
    MOVLW 0x83

    MOVWF DISP1
    MOVLW TEXT
    MOVWF FSR

CLRSCR:
    BCF RS
    BCF RW
    INCF DISP1                  ;DISPLAY INSTRUCTION - Set DDRAM address
    MOVF DISP1,W
    MOVWF PORTD
    CALL triggerLCD
    CALL delay5ms
    MOVLW ' '
    CALL sendChar
    DECFSZ SIZE1
    GOTO CLRSCR

    MOVLW 10
    MOVWF SIZE1
    MOVLW 0x83
    MOVWF DISP1

SEND_AND_RECEIVE_ONE_CHAR:

    BCF RS
    BCF RW
    INCF DISP1                  ;DISPLAY INSTRUCTION - Set DDRAM address
    MOVF DISP1,W
    MOVWF PORTD
    CALL triggerLCD
    CALL delay5ms

    MOVF INDF, W ;Send the data 7 to UART
    MOVWF UART_TX
    CALL sendChar
    CALL transmitUART

    CALL delay250ms

    ; ---------------- [STEP10] sayaci goster ----------------
    BCF RS                              ; [STEP10] RS = 0 -> komut
    BCF RW                              ; [STEP10]
    MOVLW 0x8F                          ; [STEP10] sag ust kose (DDRAM 0x0F)
    MOVWF PORTD                         ; [STEP10]
    CALL triggerLCD                     ; [STEP10]
    MOVF COUNT, W                       ; [STEP10]
    MOVWF number                        ; [STEP10]
    CALL convertDecimalToASCII          ; [STEP10] 0..9 -> '0'..'9'
    CALL sendChar                       ; [STEP10]

    INCF FSR, F     ; address of the next character in text
    DECFSZ SIZE1
    GOTO SEND_AND_RECEIVE_ONE_CHAR
    GOTO LOOP

;}
;--------------------------------------------------

;--------------------------------------------------
; void init(){
init:
    BSF STATUS,STATUS_RP0_POSITION ;Select BANK1
    MOVLW 00000011B               ;Use ADCON1 value that forces RE0, RE1, and RE2 to digital mode.
    MOVWF ADCON1

      MOVLW 0xFF
      MOVWF TRISB                         ; Set all pins of PORTB as inputs for buttons
      MOVLW 0x00
      MOVWF TRISD                         ;Set all pins of PORTD as outputs
      MOVWF TRISE                         ;Set all pins of PORTE as outputs

      ; initialize UART
      BCF PIE1, PIE1_RCIE_POSITION           ; Disable interrupt for UART receive
      BCF PIE1, PIE1_TXIE_POSITION           ; Disable interrupt for UART transmit

      MOVLW 25
      MOVWF SPBRG                         ; Set baud rate to 9600 Hz (FOSC=4Mhz)
      MOVLW 00100100B
      MOVWF TXSTA                          ; (Bit6) Set 8-bit transmission (0)
                                     ; (Bit5) Set Transmit enable (1)
                                     ; (Bit4) Set Asynchronous mode (0)
                                     ; (Bit2) Set high-boud rate (BRGH=1)
                                     ; (Bit1) Set transmit shift register status (0)
                                     ; (Bit0) 9th bit of Transmit Data, can be Parity bit (0)
      BCF TRISC, 6            ; Set RC6/TX to output
      BSF TRISC, 7            ; Set RC7/RC to input
      BCF STATUS,STATUS_RP0_POSITION ; Select BANK0
      MOVLW 10010000B
      MOVWF RCSTA                   ; (Bit7) Set serial port enable (1)
                              ; (Bit6) Set 8-bit transmission (0)
                              ; (Bit4) Set Continuous receive enable bit (1)
                              ; (Bit3) Set address detect disabled (0)
                              ; (Bit2) Set flaming error to no (0)
                              ; (Bit1) Set overrun error to no (0)
                              ; (Bit0) 9th bit of Transmit Data, can be Parity bit (0)

      CALL startLCD                  ; Initialize the LCD
      RETURN
;}
;--------------------------------------------------

;--------------------------------------------------
; int8_t convertDecimalToASCII(int8_t number){
convertDecimalToASCII:
    ; if(number < 0 && number > 9) return '-'
    MOVLW 0
    SUBWF number, w
    BTFSS STATUS, STATUS_C_POSITION
    RETLW '-'                     ; if(number<0)
    MOVF number, w
    SUBLW 9
    BTFSS STATUS, STATUS_C_POSITION
    RETLW '-'                     ; if(number>9)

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
;}
;--------------------------------------------------

;--------------------------------------------------
; void startLCD(){
startLCD:
    BCF     RW          ; Clear RW to write to LCD
    BCF     EN          ; Clear EN to enable LCD
    BCF     RS          ; Clear RS

    CALL delay125us             ;Delay for 125 microseconds

    MOVLW 0x38          ;DISPLAY INSTRUCTION - FUNCTION SET:
                  ;Set interface data length (DL) = 8-bit
                  ;Set number of display line (N) = 2-lines
                  ;Set character font (F) = 5x7 dot char
    MOVWF PORTD         ;0011 1000
    CALL triggerLCD     ;triggers the LCD controller HD44780U
                  ;to start processing the currently sent command/data.
    MOVLW 0x0C          ;DISPLAY INSTRUCTION - DISPLAY ON/OFF CONTROL:
                  ;Set on/off of all display (D)=1 (ON)
                  ;Set cursor on/off (C) = 0 (OFF)
                  ;Set blink of cursor position character (B) = 0 (OFF).
    MOVWF PORTD         ;0000 1100
    CALL triggerLCD

    MOVLW 0x01                  ;DISPLAY INSTRUCTION - CLEAR DISPLAY:
    MOVWF PORTD                 ;0000 0001
    CALL triggerLCD

    CALL delay5ms ;Delay for 5ms
    RETURN
;}
;--------------------------------------------------

;--------------------------------------------------
; void Binary2Digit8bit(int10_t number3Digit, int8_t &HUNDREDS,
;                     int8_t &TENS, int8_t &ONES){
Binary2Digit8bit:

    CLRF HUNDREDS
    CLRF TENS
    CLRF ONES

label_HUNDREDS_8bit:
    ;8-bit if(A<B)
    BCF     STATUS, STATUS_C_POSITION              ; Clear Carry Flag

    ; Subtract the Low Bytes (A - B)
    MOVLW   100               ; W = B
    SUBWF   number3Digit, W     ; W = A - W
                        ; C flag is updated to reflect borrow for the next step.
    ; Check the final Carry Flag
    ; A < B if the subtraction required a borrow, meaning C=0.
    BTFSC   STATUS, STATUS_C_POSITION       ; Bit Test File Skip if Clear: Skip the next instruction if C=0 (A < B).
    GOTO    DIGIT_HUNDREDS_8bit   ; Jumps here if C=1 (A >= B).

label_TENS_8bit:
    ;8-bit if(A<B)
    BCF     STATUS, STATUS_C_POSITION       ; Clear Carry Flag
    ; Subtract the Low Bytes (A - B)
    MOVLW   10                ; W = B
    SUBWF   number3Digit, W   ; W = A - W
                        ; C flag is updated to reflect borrow for the next step.

    ; Check the final Carry Flag
    ; A < B if the subtraction required a borrow, meaning C=0.
    BTFSC   STATUS, STATUS_C_POSITION       ; Bit Test File Skip if Clear: Skip the next instruction if C=0 (A < B).
    GOTO    DIGIT_TENS_8bit   ; Jumps here if C=1 (A >= B).

    MOVF number3Digit, W
    MOVWF ONES

    RETURN

DIGIT_HUNDREDS_8bit:
    INCF HUNDREDS, F
    MOVWF number3Digit
    GOTO label_HUNDREDS_8bit

DIGIT_TENS_8bit:
    INCF TENS, F
    MOVWF number3Digit
    GOTO label_TENS_8bit
;}
;--------------------------------------------------

;--------------------------------------------------
; void triggerLCD(){
triggerLCD:
    BSF     EN          ; Set EN to enable LCD
    NOP                 ; Delay for 5 microseconds
    BCF     EN          ; Clear EN to enable LCD
    CALL delay125us     ; Delay for 125 microseconds
    RETURN
;}
;--------------------------------------------------

;--------------------------------------------------
; void delay125us(){
delay125us:
    MOVLW 0x2A

    MOVWF delay125us_temp1
delay125us_Loop:
    DECFSZ delay125us_temp1,f
    GOTO delay125us_Loop
    RETURN
;}
;--------------------------------------------------

;--------------------------------------------------
; void delay5ms(){
delay5ms:
    MOVLW 0x29
    MOVWF delay5ms_temp0
delay5ms_Loop1:
    CALL delay125us
    DECFSZ delay5ms_temp0,f
    GOTO delay5ms_Loop1
    RETURN            ; It took 5ms, time to return

;}
;--------------------------------------------------

;--------------------------------------------------
; void delay250ms(){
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
;}
;--------------------------------------------------

;--------------------------------------------------
; void clearLCD(){
clearLCD:
    BCF     RW          ; Clear RW to write to LCD
    BCF     EN          ; Clear EN to enable LCD
    BCF     RS          ; Clear RS
    CALL delay125us     ; Delay for 125 microseconds
    MOVLW 0x01          ;DISPLAY INSTRUCTION - CLEAR DISPLAY:
    MOVWF PORTD         ;0000 0001
    CALL triggerLCD
    CALL delay5ms ;Delay for 5ms
    RETURN
;}
;--------------------------------------------------

;--------------------------------------------------
; void sendChar(char CHAR) : CHAR will be in WREG
sendChar:
    MOVWF PORTD         ; Send to LCD
    BCF     RW          ; Clear RW to write to LCD
    BSF     RS          ; Set RS
    CALL triggerLCD
    RETURN
;}
;--------------------------------------------------

;--------------------------------------------------
; void transmitUART(char UART_TX){
transmitUART:
    BANKSEL PIR1
    BTFSS PIR1, PIR1_TXIF_POSITION
    GOTO transmitUART             ;Wait until TXREG becomes empty
    BCF PIR1, PIR1_TXIF_POSITION
    BCF STATUS,STATUS_RP0_POSITION      ;Select BANK0
    MOVF UART_TX, W
    MOVWF TXREG                   ;Start transmission of data
    RETURN
;}
;--------------------------------------------------

;--------------------------------------------------
; void receiveUART(char &UART_RV){
receiveUART:
    BANKSEL PIR1
    BTFSS PIR1, PIR1_RCIF_POSITION
    GOTO receiveUART              ;Wait until TXREG becomes empty
    BCF PIR1, PIR1_RCIF_POSITION
    BCF STATUS,STATUS_RP0_POSITION      ;Select BANK0
    MOVF RCREG, W
    MOVWF UART_RV           ;Start transmission of data
    RETURN
;}
;--------------------------------------------------

ISR:
    MOVWF      _w              ; _w = WREG
    MOVF       STATUS, W       ; WREG = STATUS
    MOVWF      _status         ; _status = WREG
    CLRF       STATUS          ; Go to Bank 0

    ;<ISR CODE HERE>

    ; ---------------- [STEP10] RB0/INT kesmesi ----------------
    BTFSS INTCON, 1                     ; [STEP10] INTF = 1 mi? (RB0'da yukselen kenar)
    GOTO RX_CHECK                       ; [STEP10] hayir -> UART kontrolune gec
    BCF INTCON, 1                       ; [STEP10] INTF = 0 (yazilimla temizlenmeli)
    INCF COUNT, F                       ; [STEP10] sayac++
    MOVF COUNT, W                       ; [STEP10]
    SUBLW 9                             ; [STEP10] W = 9 - COUNT ; C = 0 ise COUNT > 9
    BTFSS STATUS, STATUS_C_POSITION     ; [STEP10]
    CLRF COUNT                          ; [STEP10] 10 olduysa -> 0
RX_CHECK:                               ; [STEP10] (foydeki UART kontrolu buradan devam eder)

    BANKSEL PIR1
    BTFSS PIR1, PIR1_RCIF_POSITION
    GOTO ISR_END
    BCF STATUS,STATUS_RP0_POSITION                ;Select BANK0

    MOVF SIZE2, W
    BTFSS STATUS, STATUS_Z_POSITION

    GOTO NOTZERO

    MOVLW 10
    MOVWF SIZE2
    MOVLW 0xC3
    MOVWF DISP2

ISR_CLRSCR:
    BCF RS
    BCF RW
    INCF DISP2                  ;DISPLAY INSTRUCTION - Set DDRAM address
    MOVF DISP2,W
    MOVWF PORTD
    CALL triggerLCD
    CALL delay5ms
    MOVLW ' '
    CALL sendChar
    DECFSZ SIZE2
    GOTO ISR_CLRSCR

    MOVLW 10
    MOVWF SIZE2
    MOVLW 0xC3
    MOVWF DISP2

NOTZERO:
    BCF RS
    BCF RW
    INCF DISP2                  ;DISPLAY INSTRUCTION - Set DDRAM address
    MOVF DISP2,W
    MOVWF PORTD
    CALL triggerLCD

    CALL receiveUART                     ;Receive the data from UART
    MOVF UART_RV, W
    CALL sendChar
    DECF SIZE2, F

ISR_END:

    MOVF       _status, W ; WREG = _status
    MOVWF      STATUS     ; STATUS = _status
    MOVF       _w, W      ; WREG = _w

    RETFIE                   ; Return from the ISR

    END
