# Deney 4: Fonksiyonlar ve Dolaylı Adresleme

**Ne yaptık:** Verilen C programını assembly'ye çevirdik: sayı üreten, toplayan ve sonucu butonla gösteren dört fonksiyon.

**Neden:** C'deki fonksiyon parametreleri ve dizi göstericileri donanımda nasıl çalışıyor, bunu görmek için.

## Nasıl çalışıyor

- `Multiply`: çarpma komutu olmadığı için kaydır-topla yöntemi. Sekiz turda 16 bitlik sonuç veriyor.
- `GenerateNumbers`: dizi `FSR` ve `INDF` ile dolduruluyor. `FSR` gösterici, `INDF` gösterdiği yerdeki değer.
- `AddNumbers`: dizi aynı yolla gezilip toplanıyor.
- `DisplayNumbers`: önce toplamı, sonra ilk beş sayıyı gösteriyor. Geçiş için RB3 bekleniyor.

## Sonuç

| x, y, N | Toplam | İlk 5 sayı |
|---|---|---|
| 112, 100, 125 | 129 | 70, 77, 72, 194, 73 |
| 200, 177, 213 | 56 | 26, 40, 53, 42, 92 |
| 224, 211, 235 | 109 | 248, 60, 232, 61, 227 |
| 7, 11, 23 | 56 | 6, 196, 7, 16, 8 |

Kod: [`number_generator.s`](number_generator.s)
