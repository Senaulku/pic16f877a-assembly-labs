# Deney 1: Aritmetik

**Ne yaptık:** Dört ara ifadeyi ve bunları birleştiren `r = 3*r1 + 2*r2 - r3/2 - r4` işlemini assembly ile hesapladık.

**Neden:** PIC16F877A'da çarpma ve bölme komutu yok. C'de tek satır olan işlemin arkada nelere dönüştüğünü görmek için.

## Nasıl çalışıyor

- Çarpma, sayının kendisiyle tekrar tekrar toplanmasıyla yapıldı.
- 2'ye bölme, `RRF` ile bir bit sağa kaydırma demek. `RRF` elde bayrağını da kaydırdığı için her seferinde önce bayrak temizleniyor.
- `r4` negatif çıkıyor. İkiye tümleyen sayesinde 8 bitlik toplama ve çıkarma yine doğru sonuç veriyor.

## Sonuç

| x, y, z | r |
|---|---|
| 5, 6, 7 | 160 |
| 6, 7, 8 | 177 |
| 7, 8, 9 | 195 |
| 8, 9, 10 | 212 |
| 9, 10, 11 | 230 |
| 10, 11, 12 | 247 |

Kod: [`arithmetic.s`](arithmetic.s)
