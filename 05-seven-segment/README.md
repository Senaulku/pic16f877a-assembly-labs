# Deney 5: 7 Segment Ekran

**Ne yaptık:** Dört haneli ekranda önce sabit "2025" yazdırdık, sonra 0'dan 120'ye saniyede bir sayan sayaç yaptık.

**Neden:** Dört hanenin segment uçları ortak. Hepsini aynı anda farklı rakamla yakmak mümkün değil, bu yüzden tarama (multiplexing) gerekiyor.

## Nasıl çalışıyor

- Haneler sırayla 5 ms yakılıyor. Göz bunu sürekli yanıyor gibi görüyor.
- Rakamın segment kodu tablodan `ADDWF PCL` ile okunuyor.
- **[`display_2025.s`](display_2025.s):** Derste verilen kodun düzeltilmiş hali. Düzeltmeler `[HATA-1]`–`[HATA-7]` etiketleriyle işaretli, örneğin `TRISD`'ye değer yazılmıyordu ve döngü eksikti.
- **[`counter_0_120.s`](counter_0_120.s):** Bizim yazdığımız kısım. `splitDigits` sayıyı hanelerine ayırıp baştaki sıfırları söndürüyor, `refreshDisplay` 50 kez çalışarak yaklaşık bir saniye tutuyor.

## Sonuç

Sayaç 0, 1, … 119, 120 diye ilerleyip başa dönüyor.
