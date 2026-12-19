# Modül 02 – Tespit Motoru: Kurallar (rule.md)

Bu dosyadaki kurallar `pdd/rule.md` dosyasına ek olarak bu modülde geçerlidir.

## 1. Motorun Saflığı

- `DetectionEngine` (`lib/services/detection_engine.dart`), `lib/core/utils/text_normalizer.dart` ve `lib/core/utils/link_extractor.dart` **saf Dart** kodudur: Flutter, Supabase, `shared_preferences` veya başka bir paket import etmez.
- Motor ağa bağlanmaz, dosya okumaz, `DateTime.now()` ve rastgele sayı kullanmaz. Sonuç yalnızca mesaj metnine ve verilen kural setine bağlıdır.
- Motor mesaj metnini hiçbir yere yazmaz: log'a (`debugPrint` dahil), cihaz depolamasına veya sunucuya gönderilmez.
- Motor hata fırlatmaz. Boş veya yalnızca boşluktan oluşan metin için puanı 0, kural listesi boş bir sonuç döndürür.

## 2. Kurallar Veritabanından Gelir

- Kural puanları (`weight`), anahtar kelimeler, link kısaltıcı alan adları ve şüpheli uzantılar **yalnızca** `detection_rules` tablosundan okunur. Markalar ve resmi alan adları `brands` ve `brand_domains` tablolarından okunur.
- Motor kodunda puan veya anahtar kelime yazılmaz. Böylece admin bir kuralı değiştirdiğinde (Modül 07) motor yeni değeri kullanır.
- Kodda yalnızca kural **kodları** sabit olarak bulunur (`lib/core/constants/rule_codes.dart`). Her kural kodunun nasıl değerlendirileceği `logic.md` Bölüm 5'te tanımlıdır.
- Kural setinde bulunmayan, `is_active = false` olan veya motorun tanımadığı koda sahip kurallar uygulanmaz.
- `parameters` alanında beklenen liste yoksa ya da liste boşsa o kural hiçbir mesajda tetiklenmez.
- İstisna: `test/helpers/test_rule_set.dart` dosyası, testlerin internetsiz çalışması için `003_detection_rules.sql` ile **birebir aynı** kural setini kodda oluşturur.

## 3. Metin Kuralları

- Anahtar kelime aramaları her zaman `foldText` ile sadeleştirilmiş metin üzerinde yapılır (`logic.md` Bölüm 3). Dart'ın `toLowerCase()` fonksiyonu Türkçe "İ" ve "I" harflerini doğru çevirmediği için doğrudan kullanılmaz.
- Linkler sadeleştirilmiş metinden değil, **orijinal** metinden çıkarılır. Alan adı yalnızca ASCII küçük harfe çevrilir.
- Anahtar kelime bir kelimenin **başında** geçmelidir, kelimenin ortasında geçmesi sayılmaz. Kelimenin sonu serbesttir, böylece Türkçe ekler de yakalanır ("ödeme" → "ödemezseniz").

## 4. Hata Çevirme

- Veritabanı işlemlerindeki hatalar `lib/core/utils/database_error_mapper.dart` dosyasındaki `AppException mapDatabaseError(Object error)` fonksiyonuyla Türkçe mesaja çevrilir:

| Durum | Nasıl anlaşılır | Mesaj |
|---|---|---|
| Hata zaten `AppException` | `error is AppException` | Aynı hata döndürülür |
| İnternet yok | `error is SocketException` ya da `error.toString()` içinde `SocketException` veya `Failed host lookup` geçiyor | `AppStrings.noInternet` |
| Diğer (`PostgrestException` dahil) | – | `AppStrings.genericError` |

- `CityRepository` de hatalarını bu fonksiyonla çevirir. Modül 01'de bu iş için başka bir yardımcı yazıldıysa kaldırılır ve yerine bu fonksiyon kullanılır. Davranış değişmez.

## 5. Cihazda Saklama

- Kural seti cihazda `shared_preferences` ile **tek bir anahtar** altında JSON metni olarak saklanır: `rule_set_cache`.
- Saklanan veri yalnızca kural setidir (kurallar, markalar, resmi alan adları, sürüm, indirme zamanı). Mesaj veya kullanıcı bilgisi saklanmaz.
- Saklanan JSON okunamazsa (bozuk veya eski biçim) anahtar silinir ve kayıt yokmuş gibi davranılır. Uygulama bu yüzden hata vermez.

## 6. Arayüz Metinleri

- Bu modüldeki tüm arayüz metinleri `AppStrings` sınıfına eklenir (`screen.md` Bölüm 4).
- Kural adları ve açıklamaları arayüze veritabanından gelir, `AppStrings`'e yazılmaz.
- Puanlar işaretiyle gösterilir: pozitif puanlar `+40`, negatif puanlar `−30` biçimindedir (eksi işareti olarak `−` karakteri, U+2212).
