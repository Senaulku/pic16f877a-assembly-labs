; Deney 4: C kodundaki fonksiyonlarin (Multiply, GenerateNumbers, AddNumbers,
; DisplayNumbers) CALL/RETURN ve FSR/INDF ile yazilmis hali

#include <xc.inc>

PSECT resetVec, class=CODE, delta=2
ORG 0x00

; 70h-7Fh : her banktan erisilebilen ortak GPR alani -> fonksiyon
;           argumanlari ve gecici degiskenler buraya (Code 1'deki gibi)
mul_x       EQU 0x70    ; Multiply arg1 (x)
mul_y       EQU 0x71    ; Multiply arg2 (y)
mul_lo      EQU 0x72    ; z'nin dusuk byte'i  -> p[0]
mul_hi      EQU 0x73    ; z'nin yuksek byte'i -> p[1]
mul_cnt     EQU 0x74    ; carpma dongu sayaci (8 bit)

delay_j     EQU 0x75    ; gecikme dis dongu sayaci
delay_k     EQU 0x76    ; gecikme ic dongu sayaci

gen_A       EQU 0x77    ; GenerateNumbers arg1: dizinin baslangic ADRESI (pointer)
gen_x       EQU 0x78    ; arg2: x
gen_y       EQU 0x79    ; arg3: y
gen_N       EQU 0x7A    ; arg4: N
gen_count   EQU 0x7B    ; yerel: count
gen_tmp     EQU 0x7C    ; yerel: tmp = x+y (8 bit)
gen_q       EQU 0x7D    ; yerel: tmp/3 bolum

; Bank0 GPR (20h-7Fh arasi) -> diger fonksiyonlar ve main
add_A       EQU 0x25    ; AddNumbers arg1: dizi adresi
add_count   EQU 0x26    ; AddNumbers arg2: eleman sayisi
add_sum     EQU 0x27    ; AddNumbers yerel: sum

disp_sum    EQU 0x28    ; DisplayNumbers arg1: sum
disp_A      EQU 0x29    ; DisplayNumbers arg2: dizi adresi
disp_i      EQU 0x2A    ; DisplayNumbers dongu sayaci (5'ten geri sayar)

main_x      EQU 0x20
main_y      EQU 0x21
main_N      EQU 0x22
main_noEl   EQU 0x23    ; noElements
main_sum    EQU 0x24

A_ARRAY     EQU 0x30    ; uint8_t A[40] -> 30h..57h (40 byte, Bank0)

    GOTO main

; =====================================================================
; uint8_t Multiply(uint8_t x, uint8_t y)
;   z = x*y (16 bit) ; return 2*p[0] + p[1]  (p[0]=dusuk, p[1]=yuksek byte)
; PIC16'da carpma komutu yok -> kaydir-topla (shift-and-add) yontemi
; Giris : mul_x, mul_y     Cikis : W
; =====================================================================
Multiply:
    MOVF  mul_y, W
    MOVWF mul_lo                    ; mul_lo = y (carpan, sagdan bit bit okunacak)
    CLRF  mul_hi                    ; mul_hi = 0 (kismi toplam)
    MOVLW 8
    MOVWF mul_cnt                   ; 8 bitlik carpan -> 8 tur
    MOVF  mul_x, W                  ; W = x (carpilan), dongu boyunca W'de kalir
    BCF   STATUS, STATUS_C_POSITION ; C = 0
    RRF   mul_lo, F                 ; y'nin bit0'i C'ye gecer
Mul_Loop:
    BTFSC STATUS, STATUS_C_POSITION ; carpan biti 1 mi?
    ADDWF mul_hi, F                 ;   evet -> hi = hi + x (tasma C'ye)
    RRF   mul_hi, F                 ; hi:lo ikilisini 1 bit saga kaydir
    RRF   mul_lo, F                 ; (C->hi7, hi0->lo7, siradaki carpan biti->C)
    DECFSZ mul_cnt, F
    GOTO  Mul_Loop
                                    ; burada mul_hi:mul_lo = x*y (16 bit)
    BCF   STATUS, STATUS_C_POSITION ; C = 0 (RLF'e 0 girsin)
    RLF   mul_lo, W                 ; W = 2*p[0]  (8 bit, tasma atilir)
    ADDWF mul_hi, W                 ; W = 2*p[0] + p[1]  (8 bit)
    RETURN

; =====================================================================
; uint8_t GenerateNumbers(uint8_t A[], uint8_t x, uint8_t y, uint8_t N)
; Giris : gen_A (dizinin adresi), gen_x, gen_y, gen_N     Cikis : W = count
; A[count++] = ...  -> FSR/INDF ile dolayli adresleme
; =====================================================================
GenerateNumbers:
    CLRF  gen_count                 ; count = 0
    MOVF  gen_A, W
    MOVWF FSR                       ; FSR = &A[0]  (pointer)
    BCF   STATUS, 7                 ; IRP (STATUS<7>) = 0 -> Bank0/1 dolayli erisim

Gen_While:                          ; while ((x < N) || (y < N))
    MOVF  gen_N, W
    SUBWF gen_x, W                  ; W = x - N ; C=0 (borrow) ise x < N
    BTFSS STATUS, STATUS_C_POSITION
    GOTO  Gen_Body                  ; x < N -> kosul dogru (|| kisa devre)
    MOVF  gen_N, W
    SUBWF gen_y, W                  ; W = y - N ; C=0 ise y < N
    BTFSC STATUS, STATUS_C_POSITION
    GOTO  Gen_End                   ; x >= N VE y >= N -> donguden cik

Gen_Body:
    MOVF  gen_x, W
    ADDWF gen_y, W                  ; W = x + y (dusuk 8 bit)
    MOVWF gen_tmp                   ; tmp = x + y (uint8_t tmp)
    BTFSS gen_tmp, 0                ; (x+y)%2 == 1 ?  -> bit0 = 1 ise tek
    GOTO  Gen_Else                  ; cift -> else

    ; ---- if: A[count++] = Multiply(x, y); x = x + 1;
    MOVF  gen_x, W
    MOVWF mul_x                     ; Multiply arg1 = x
    MOVF  gen_y, W
    MOVWF mul_y                     ; Multiply arg2 = y
    CALL  Multiply                  ; W = Multiply(x, y)
    MOVWF INDF                      ; A[count] = W  (FSR'nin gosterdigi yere yaz)
    INCF  FSR, F                    ; pointer -> bir sonraki eleman
    INCF  gen_count, F              ; count++
    INCF  gen_x, F                  ; x = x + 1
    GOTO  Gen_While

Gen_Else:
    ; ---- else: A[count++] = tmp / 3; y = y + 3;
    ; bolme komutu yok -> ardisik cikarma: tmp >= 3 oldukca tmp -= 3, q++
    CLRF  gen_q                     ; q = 0
Div3_Loop:
    MOVLW 3
    SUBWF gen_tmp, W                ; W = tmp - 3 ; C=1 ise tmp >= 3
    BTFSS STATUS, STATUS_C_POSITION
    GOTO  Div3_End                  ; tmp < 3 -> bolme bitti
    MOVWF gen_tmp                   ; tmp = tmp - 3
    INCF  gen_q, F                  ; q++
    GOTO  Div3_Loop
Div3_End:
    MOVF  gen_q, W
    MOVWF INDF                      ; A[count] = tmp / 3
    INCF  FSR, F
    INCF  gen_count, F              ; count++
    MOVLW 3
    ADDWF gen_y, F                  ; y = y + 3
    GOTO  Gen_While

Gen_End:
    MOVF  gen_count, W              ; return count
    RETURN

; =====================================================================
; uint8_t AddNumbers(uint8_t A[], uint8_t count)
; Giris : add_A (adres), add_count     Cikis : W = sum (8 bit)
; =====================================================================
AddNumbers:
    CLRF  add_sum                   ; sum = 0
    MOVF  add_A, W
    MOVWF FSR                       ; FSR = &A[0]
    BCF   STATUS, 7                 ; IRP = 0
    MOVF  add_count, F              ; count'u kendine tasi -> sadece Z bayragi etkilenir
    BTFSC STATUS, STATUS_Z_POSITION ; count == 0 ise dongu hic donmez
    GOTO  Add_End
Add_Loop:
    MOVF  INDF, W                   ; W = A[i]
    ADDWF add_sum, F                ; sum += A[i]
    INCF  FSR, F                    ; i++ (pointer ilerler)
    DECFSZ add_count, F             ; kalan eleman sayisi--, 0 olunca atla
    GOTO  Add_Loop
Add_End:
    MOVF  add_sum, W                ; return sum
    RETURN

; =====================================================================
; void Delay250ms()   (C koddaki DelayMs(250))
; Code 1'deki delayOneSecond ile ayni yapi, dis dongu (delay_i=4) kaldirildi
; ~250*250*4 = 250 000 komut cevrimi
; =====================================================================
Delay250ms:
    MOVLW 250
    MOVWF delay_j                   ; delay_j = 250
D250_Loop1:
    MOVLW 250
    MOVWF delay_k                   ; delay_k = 250
D250_Loop2:
    NOP                             ; 1 cevrim
    DECFSZ delay_k, F               ; 1 cevrim
    GOTO  D250_Loop2                ; 2 cevrim
    CLRWDT                          ; watchdog reset olmasin
    DECFSZ delay_j, F
    GOTO  D250_Loop1
    RETURN

; =====================================================================
; void DisplayNumbers(uint8_t sum, uint8_t A[])
; Giris : disp_sum, disp_A (dizi adresi)
; =====================================================================
DisplayNumbers:
    BSF   STATUS, STATUS_RP0_POSITION ; Bank1 sec (TRIS registerlari burada)
    CLRF  TRISD                       ; PORTD tum pinler cikis
    MOVLW 0xFF
    MOVWF TRISB                       ; PORTB tum pinler giris
    BCF   STATUS, STATUS_RP0_POSITION ; Bank0'a don

    MOVF  disp_sum, W
    MOVWF PORTD                       ; PORTD = sum
Disp_Wait0:                           ; while (PORTB3 == 1);
    CLRWDT
    BTFSC PORTB, 3                    ; RB3 = 0 ise atla (basildi)
    GOTO  Disp_Wait0

    MOVF  disp_A, W
    MOVWF FSR                         ; FSR = &A[0]
    BCF   STATUS, 7                   ; IRP = 0
    MOVLW 5
    MOVWF disp_i                      ; for (i = 0; i < 5; i++) -> 5 tur
Disp_Loop:
    MOVF  INDF, W
    MOVWF PORTD                       ; PORTD = A[i]
    CALL  Delay250ms                  ; DelayMs(250)
Disp_Wait1:                           ; while (PORTB3 == 1);
    CLRWDT
    BTFSC PORTB, 3
    GOTO  Disp_Wait1
    INCF  FSR, F                      ; bir sonraki eleman
    DECFSZ disp_i, F
    GOTO  Disp_Loop
    RETURN

; =====================================================================
; MAIN
; =====================================================================
main:
    MOVLW 112
    MOVWF main_x                    ; x = 112
    MOVLW 100
    MOVWF main_y                    ; y = 100
    MOVLW 125
    MOVWF main_N                    ; N = 125

    ; noElements = GenerateNumbers(A, x, y, N);
    MOVLW A_ARRAY
    MOVWF gen_A                     ; arg1 = A'nin ADRESI (dizi = pointer)
    MOVF  main_x, W
    MOVWF gen_x                     ; arg2 = x
    MOVF  main_y, W
    MOVWF gen_y                     ; arg3 = y
    MOVF  main_N, W
    MOVWF gen_N                     ; arg4 = N
    CALL  GenerateNumbers
    MOVWF main_noEl                 ; noElements = W

    ; sum = AddNumbers(A, noElements);
    MOVLW A_ARRAY
    MOVWF add_A
    MOVF  main_noEl, W
    MOVWF add_count
    CALL  AddNumbers
    MOVWF main_sum                  ; sum = W

    ; DisplayNumbers(sum, A);
    MOVF  main_sum, W
    MOVWF disp_sum
    MOVLW A_ARRAY
    MOVWF disp_A
    CALL  DisplayNumbers

Main_End:                           ; while (1);
    CLRWDT
    GOTO  Main_End

    END
