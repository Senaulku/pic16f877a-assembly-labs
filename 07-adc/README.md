# Deney 7: Analog-Dijital Çevirici

**Ne yaptık:** Hazır verilen iki programı derleyip kartta çalıştırdık ve ölçümleri gözlemledik. Bu deneyde kendi yazdığımız kod yok, bu yüzden klasörde yalnızca açıklama var.

**Neden:** Sensörler gerilim üretir, işlemci sayı ister. ADC bu ikisini birleştirir.

## Nasıl çalışıyor

- **Potansiyometre:** RA3'teki 0–5 V gerilim LCD'de 0–1023 arası bir sayı olarak görünüyor. 2,56 V için `2,56 / 5 × 1024 ≈ 524`.
- **LM35 sıcaklık sensörü:** Potansiyometre 2,56 V'a ayarlanıp üst referans gerilimi olarak kullanılıyor. Böylece sonucun üst 8 bitinde bir adım `2,56 V / 256 = 10 mV` oluyor.
- LM35 her derece için 10 mV ürettiğinden okunan sayı doğrudan sıcaklığı veriyor, ayrıca bölme yapmaya gerek kalmıyor.

## Sonuç

Referans gerilimini doğru seçmek, dönüşüm hesabını tamamen ortadan kaldırabiliyor.
