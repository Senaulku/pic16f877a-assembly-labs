# Deney 2: Bellek Bankları ve 24 Bitlik İşlem

**Ne yaptık:** 24 bitlik iki sayıyla `z = 16x + 8y` işlemini yaptık. `x` Bank 1'de, `y` Bank 2'de, `z` Bank 3'te duruyor.

**Neden:** İşlemci bir seferde 8 bit işler ve belleğe banklar üzerinden erişir. Büyük sayılarla çalışmak için ikisini de elle yönetmek gerekir.

## Nasıl çalışıyor

- Bank, `STATUS` registerındaki `RP0` ve `RP1` bitleriyle seçiliyor.
- 16 ile çarpmak 4, 8 ile çarpmak 3 bit sola kaydırmak demek. Kaydırma düşük bayttan yükseğe doğru yapılıyor, taşan bit elde bayrağıyla bir sonraki bayta geçiyor.
- Banklar arası taşımada 0x70–0x7F alanı kullanıldı, çünkü bu alan her banktan görünüyor.
- Toplamada elde `INCFSZ` ile bir üst bayta ekleniyor.

## Sonuç

Örnek değerler `x = 123456`, `y = 654321` için `z = 7209864`. En yüksek bayt olan `0x6E` LED'lerde görünür.

Kod: [`multiply_add_24bit.s`](multiply_add_24bit.s)
