# PIC16F877A Assembly Lab Çalışmaları

> **EN:** Assembly programs for the PIC16F877A microcontroller: arithmetic, memory banks, loops, functions, 7-segment display, LCD, ADC, UART and interrupts. Introduction to Microcomputers Lab, ESOGÜ Computer Engineering, Fall 2026.

ESOGÜ Bilgisayar Mühendisliği · Introduction to Microcomputers Lab. · 2026-27 Güz · Sena Ülkü

LED yakmaktan kesmeyle çalışan seri haberleşmeye kadar sekiz deney. Programlar TEKOPIC2 deney kartı ve PICSimLab için yazıldı.

| # | Deney | Ne yapıyor |
|---|---|---|
| [1](01-arithmetic) | Aritmetik | C ifadelerini hesaplayıp sonucu LED'lerde gösterir |
| [2](02-24bit-memory-banks) | Bellek bankları | Üç ayrı bankta 24 bitlik `z = 16x + 8y` |
| [3](03-conditions-loops) | Koşullar ve döngüler | Kutu bulma, gidip gelen LED |
| [4](04-functions-indirect-addressing) | Fonksiyonlar ve dolaylı adresleme | Dizi üretir, toplar, butonla gösterir |
| [5](05-seven-segment) | 7 segment ekran | "2025" yazısı ve 0–120 sayacı |
| [6](06-lcd-button-game) | LCD ve buton | "Sayacı durdur" oyunu |
| [7](07-adc) | Analog-dijital çevirici | Potansiyometre ve sıcaklık ölçümü |
| [8](08-uart-interrupts) | UART ve kesmeler | Haberleşirken kesmeyle buton sayar |

## Derleme

1. MPLAB X'te PIC16F877A için `pic-as` derleyicili bir proje açın ve `.s` dosyasını ekleyin.
2. **pic-as Global Options → Additional options** alanına `-Wl,-presetVec=0h` yazın. Bu olmadan program 0x00 adresinden başlamaz.
3. Oluşan `.hex` dosyasını PICSimLab'e ya da karta yükleyin. Bütün gecikmeler 4 MHz saate göre hesaplandı.

5, 6 ve 8. deneylerde ekran, LCD ve UART sürücü fonksiyonları derste verilen koddan geliyor. Bizim yazdığımız kısımlar her klasörün açıklamasında belirtildi.
