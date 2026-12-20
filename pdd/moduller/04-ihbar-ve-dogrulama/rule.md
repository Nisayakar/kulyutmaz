# Modül 04 – İhbar ve Doğrulama: Kurallar (rule.md)

Bu dosyadaki kurallar `pdd/rule.md` dosyasına ek olarak bu modülde geçerlidir.

## 1. Gizlilik

- Mesaj sunucuya **yalnızca** kullanıcı ihbar önizleme ekranında "Gönder" düğmesine bastığında ve **yalnızca maskelenmiş** hâliyle gönderilir (`pdd/base.md` Bölüm 6, ilke 1 ve 2).
- Maskeleme ve şablon çıkarma **cihazda** yapılır. Maskelenmemiş metin hiçbir istek parametresinde yer almaz.
- Kullanıcı gönderilecek metnin tamamını önizleme ekranında görür. Ekranda görünen metin ile gönderilen metin aynı fonksiyonla (`maskPersonalData`) üretilir.
- SMS gönderen numara gönderilmez; zaten Modül 03'te hiç okunmaz.
- Maskelenmiş metin de log'a (`print`, `debugPrint`) yazılmaz.

## 2. Maskeleme

- Maskelenen bilgiler ve yerlerine yazılan işaretler sabittir: `[IBAN]`, `[KART]`, `[TCKN]`, `[TELEFON]`, `[İSİM]` (`logic.md` Bölüm 2).
- Linkler (`extractLinks` ile bulunan) **maskelenmez**: alan adı, kampanyayı tanımanın ve tespitin temelidir.
- Hitap kalıbından ("Sayın", "Sn.", "Değerli") sonraki kelime maskelenir. Bu kelimeden hemen sonra büyük harfle başlayan **en fazla iki** kelime daha geliyorsa (ikinci ad, soyadı) onlar da aynı `[İSİM]` işaretine dahil edilir: "Sayın Ahmet Can Yılmaz" ve "Sayın Müşterimiz Ahmet Yılmaz" → "Sayın [İSİM]". Böylece soyadı açıkta kalmaz ve şablon kişiye özel olmaz.
- Maskeleme kişisel veri sızdırmamak için **fazla maskelemeyi** kabul eder: telefon numarasına benzeyen bir sipariş numarası `[TELEFON]`, hitaptan sonra gelen büyük harfli kelimeler isim olmasalar da `[İSİM]` olabilir ("Değerli Müşterimiz PTT Kargonuz" → "Değerli [İSİM]"). Hitaptan sonra dörtten fazla kelimelik bir ad gelirse sonrakiler açık kalır; bu bilinen bir sınırdır.

## 3. Şablon ve Kampanya

- Şablon (skeleton) **maskelenmiş** metinden çıkarılır ve deterministiktir: aynı maskelenmiş metin her zaman aynı şablonu ve aynı özeti verir. Kural setine bağlı değildir.
- Özet (fingerprint hash), şablonun UTF-8 baytlarının SHA-256 özetidir; 64 karakter, küçük harf onaltılık (`crypto` paketi).
- Sunucu özeti şablondan **yeniden hesaplar** ve gönderilenle eşleşmezse ihbarı reddeder (`invalid_fingerprint`).
- Aynı özete sahip ihbarlar aynı kampanyaya bağlanır. Kampanyanın şablonu, alan adı, markası ve kategorisi ilk ihbardan gelir; sonraki ihbarlar yalnızca boş olan alanları doldurur.

## 4. İhbar Kuralları

- Yalnızca aktif `user` rolü ihbar edebilir. Kontrol veritabanı fonksiyonunda yapılır.
- Yalnızca risk puanı **40 ve üzeri** (orta ve yüksek risk) mesajlar ihbar edilebilir. Sunucu, `risk_level` değerinin puana uygun olduğunu da kontrol eder (40–69 `medium`, 70–100 `high`).
- Bir kullanıcı bir kampanyayı **bir kez** ihbar edebilir (`reports` tablosundaki `unique (reporter_id, campaign_id)`).
- Bir kullanıcı son 24 saatte en fazla **20** ihbar gönderebilir.
- Risk puanı ve tetiklenen kurallar cihazdaki tespit motorundan gelir; sunucu bunları **yeniden hesaplamaz**. Puanla oynayan tek bir kullanıcı bir kampanyayı doğrulatamaz, çünkü doğrulama için en az üç farklı hesap gerekir ve günlük ihbar sınırı vardır.
- Sunucu, `p_rule_hits` içindeki kural `id`'lerinden `detection_rules` tablosunda bulunmayanları ve puanı −100 ile 100 aralığı dışındakileri yok sayar. `p_brand_id` aktif bir markaya ait değilse `null` kabul edilir; marka varsa kategori **markanın kategorisinden** alınır, gönderilen kategori yok sayılır.

## 5. Topluluk Doğrulaması

- Kampanya `pending` durumundayken, ihbar eden **farklı kullanıcı sayısı en az 3** ve **ortalama risk puanı en az 50** olduğunda kampanya `verified` olur, `verified_by = 'community'` ve `verified_at = now()` yazılır.
- Doğrulama anında kampanyayı ihbar etmiş **her kullanıcıya** bir uygulama içi bildirim (`notifications`, tür `report_result`) eklenir.
- `verified` veya `safe` durumundaki bir kampanyaya yeni ihbar eklenebilir; sayaçlar güncellenir ama durum değişmez. Analistin `safe` kararı topluluk ihbarlarıyla geri alınmaz.
- Eşikler `004_reports.sql` içindeki fonksiyonda sabittir ve uygulama kodunda tekrar edilmez.

## 6. Hatalar

`submit_report` fonksiyonu hataları `raise exception '<kod>'` ile döndürür. Uygulama bunları `mapReportError` ile çevirir (`logic.md` Bölüm 6.2):

| Kod | Gösterilen mesaj | Hata sınıfı |
|---|---|---|
| `already_reported` | `Bu mesajı zaten ihbar ettin.` | `AlreadyReportedException` |
| `rate_limited` | `Bugün çok fazla ihbar gönderdin. Yarın tekrar dene.` | `AppException` |
| `not_allowed` | `Bu işlem için yetkin yok.` | `AppException` |
| `invalid_input`, `invalid_fingerprint`, diğer | `AppStrings.genericError` | `AppException` |
| İnternet yok | `AppStrings.noInternet` | `AppException` |

`AlreadyReportedException`, `lib/core/errors/app_exception.dart` dosyasında `AppException`'ın alt sınıfıdır (Modül 01'deki `EmailNotConfirmedException` gibi).

## 7. Arayüz Metinleri

- Bu modüldeki tüm sabit arayüz metinleri `AppStrings` sınıfına eklenir.
- Uygulama içi bildirimin başlığı ve metni veritabanı fonksiyonunda yazılır (`logic.md` Bölüm 1), `AppStrings`'e eklenmez.
- Kural adları veritabanından (`detection_rules.name`) gelir.
