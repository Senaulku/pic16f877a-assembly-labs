# Deney 3: Koşullar ve Döngüler

**Ne yaptık:** İki program yazdık: bir noktanın hangi kutuda olduğunu bulan ve LED'i sağa sola yürüten.

**Neden:** Assembly'de `if` ve `for` yok. Karşılaştırma, bayraklar ve atlama komutlarıyla kurulur.

## Nasıl çalışıyor

- **[`box_finder.s`](box_finder.s):** `SUBLW` ile çıkarma yapılıp elde bayrağına bakılıyor: bayrak 1 ise `x <= sınır`. Koordinat negatifse ya da alanın dışındaysa sonuç 0xFF.
- **[`led_ping_pong.s`](led_ping_pong.s):** Tek bir bit `RLF` ve `RRF` ile kaydırılıyor. Uçlarda 500 ms, arada 200 ms bekleniyor.
- Gecikmeler iç içe döngülerle üretildi. 4 MHz'te bir komut 1 mikrosaniye sürdüğü için süre döngü sayılarından hesaplanabiliyor.

## Sonuç

`x = 5`, `y = 6` için kutu 4 bulunuyor. LED bir ucundan diğerine yaklaşık 1,4 saniyede gidiyor.
