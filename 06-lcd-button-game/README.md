# Deney 6: LCD ve Buton Oyunu

**Ne yaptık:** Hızla dönen bir sayacı butonla durdurma oyunu yaptık. Sayı 25 ile 75 arasındaysa oyuncu kazanıyor.

**Neden:** LCD'ye komut ve karakter göndermeyi, butonu okumayı aynı programda birleştirmek için.

## Nasıl çalışıyor

- Sayaç 0–99 arasında yaklaşık 5 ms'de bir artıyor, bu yüzden sayıyı gözle yakalamak zor.
- Butona basıldığı andaki değer saklanıyor, onlar ve birler basamağına ayrılıp ASCII'ye çevriliyor.
- Aralık kontrolü iki çıkarmayla yapılıyor. 25 ve 75 de kazandırıyor.
- Buton bırakılmadan yeni tur başlamıyor.
- LCD başlatma ve karakter gönderme fonksiyonları derste verildi. Oyun döngüsü, basamak ayırma ve sonuç ekranı bize ait.

## Sonuç

```
GAME:Push button      GAME:Push button
Your#57 YOU WON       Your#13 YOU LOST
```

Kod: [`stop_the_counter.s`](stop_the_counter.s)
