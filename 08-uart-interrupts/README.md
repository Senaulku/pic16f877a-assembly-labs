# Deney 8: UART ve Kesmeler

**Ne yaptık:** Seri porttan sürekli yazı gönderip alan programa, butona her basıldığında artan bir sayaç ekledik.

**Neden:** Beklemeli (blocking) programda işlemci bir harf beklerken başka hiçbir şey yapamaz. Kesme, işi olduğu anda haber verir.

## Nasıl çalışıyor

- Gelen her harf `RCIF` bayrağıyla kesme üretiyor ve LCD'nin ikinci satırına yazılıyor.
- Buton RB0'a bağlı ve yükselen kenarda kesme üretiyor.
- PIC16F877A'da tek bir kesme adresi (0x04) var. Kesme fonksiyonu önce hangi bayrağın geldiğine bakıyor.
- Kesme başında `W` ve `STATUS` saklanıyor, sonunda geri yükleniyor. Yoksa ana programın hesabı bozulur.
- UART haberleşme programı derste verildi. Bizim eklediğimiz satırlar `[STEP10]` ile işaretli.

## Sonuç

Üst satırda gönderilen, alt satırda gelen yazı, sağ üst köşede 0–9 arasında dönen buton sayısı görünüyor. RC6–RC7 bağlantısı çıkarılınca gönderme devam ediyor, yalnızca alma duruyor.

Kod: [`uart_with_button_counter.s`](uart_with_button_counter.s)
