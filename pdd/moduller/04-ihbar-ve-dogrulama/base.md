# Modül 04 – İhbar ve Doğrulama (base.md)

## 1. Amaç

Kullanıcının riskli bulunan bir mesajı sisteme **ihbar edebilmesini** sağlamak. Mesaj sunucuya gönderilmeden önce cihazda **maskelenir** (IBAN, kart, TC kimlik, telefon, isim gizlenir) ve kullanıcı gönderilecek hâli görüp onaylar. Maskelenmiş mesajdan bir **şablon** (fingerprint) çıkarılır; aynı şablona sahip ihbarlar aynı **kampanyada** toplanır. Bir kampanya yeterli sayıda farklı kullanıcı tarafından ihbar edildiğinde sistem onu **otomatik olarak doğrular** (topluluk doğrulaması).

## 2. Kapsam

Bu modülde yapılacaklar:

1. Kişisel veri maskeleme (cihazda, `logic.md` Bölüm 2).
2. Şablon (skeleton) çıkarma ve SHA-256 özeti (cihazda, `logic.md` Bölüm 3).
3. `submit_report` veritabanı fonksiyonu: kampanya oluşturma veya bulma, ihbarı kaydetme, sayaçlar, tekrar ve günlük sınır kontrolü, topluluk doğrulaması, ihbarcılara uygulama içi bildirim (`004_reports.sql`, `logic.md` Bölüm 1).
4. Analiz sonucu ekranına "İhbar Et" düğmesi (yalnızca orta ve yüksek risk) ve "İhbar edildi" durumu.
5. İhbar önizleme ekranı: maskelenmiş metin, gizlenen bilgilerin özeti, "Gönder".
6. İhbarlarım ekranı: kullanıcının gönderdiği ihbarlar, kampanya durumu (Bekliyor / Doğrulandı / Güvenli), kaç kişinin ihbar ettiği, ihbar ayrıntısı.
7. Kullanıcı ana sayfasına "İhbarlarım" kartı.
8. Cihazdaki analiz kaydına "ihbar edildi" bilgisinin eklenmesi.

## 3. Kapsam Dışı

- Analistin bekleyen kampanyaları incelemesi, "güvenli" kararı ve itiraz (Modül 05)
- Doğrulanmış kampanyaların herkese açık listesi (Modül 06)
- Uygulama içi bildirimler ekranı (Modül 09). Bu modül bildirim kaydını yalnızca **oluşturur**; listelenmesi Modül 09'dadır.
- Düşük riskli (0–39) mesajların ihbarı. Bu mesajlarda "İhbar Et" düğmesi yoktur.
- Risk puanının sunucuda yeniden hesaplanması (`rule.md` Bölüm 4)
- SMS gönderen numarasının gönderilmesi (`pdd/base.md` Bölüm 6, ilke 7)

## 4. Kullanılan Veriler

| Veri | Nerede | Kullanım |
|---|---|---|
| Analiz kaydı | Cihaz (`analysis_history`, Modül 03) | İhbar edilecek metin ve sonuç; ihbar edildi bilgisi |
| `campaigns` | Veritabanı | Kampanya, sayaçlar, durum |
| `reports` | Veritabanı | Maskelenmiş ihbar |
| `report_rule_hits` | Veritabanı | İhbardaki tetiklenen kurallar |
| `notifications` | Veritabanı | Kampanya doğrulandığında ihbarcılara bildirim (yalnızca ekleme) |
| `detection_rules`, `brands` | Veritabanı | İhbar ayrıntısında kural adları; marka ve kategori kontrolü |

Yeni tablo veya kolon **eklenmez**. Tüm tablolar `pdd/veritabani.md` dosyasında Adım 0'da oluşturulmuştur.

## 5. Bu Modülde Oluşan Ekranlar

| Ekran | Route |
|---|---|
| İhbar önizleme | `/home/report/:id` (`id` = analiz kaydının `id` değeri) |
| İhbarlarım | `/home/reports` |

Bu modülden sonra uygulamadaki ekran sayısı 16'dır.

Ekranların ayrıntıları `screen.md`, iş kuralları `logic.md`, erişim kuralları `authorization.md`, modüle özel kurallar `rule.md` dosyasındadır.

## 6. Önceki Adımlarda Değişecek Dosyalar

| Dosya | Değişiklik |
|---|---|
| `pubspec.yaml` | `crypto: 3.0.8` eklenir (`pdd/base.md` Bölüm 3.2'de listelidir, bu modülde ilk kez kullanılır) |
| `lib/core/utils/link_extractor.dart` | `ExtractedLink` sınıfına `int start` ve `int end` alanları eklenir (`logic.md` Bölüm 2.1). Başka davranış değişmez |
| `lib/core/errors/app_exception.dart` | `AlreadyReportedException` alt sınıfı eklenir (`rule.md` Bölüm 6) |
| `lib/models/analysis_record.dart` | İsteğe bağlı `DateTime? reportedAt` alanı (`logic.md` Bölüm 5.1) |
| `lib/services/analysis_history_store.dart` | `markReported` metodu ve `markRecordReported` yardımcı fonksiyonu (`logic.md` Bölüm 5.2) |
| `lib/screens/analysis/analysis_result_screen.dart` | "İhbar Et" düğmesi veya "İhbar edildi" kartı (`screen.md` Bölüm 2) |
| `lib/screens/home/user_home_screen.dart` | "İhbarlarım" kartı (`screen.md` Bölüm 1) |
| `lib/core/router/app_router.dart` | İki yeni route |
| `lib/core/constants/app_strings.dart` | Bu modülün metinleri |

## 7. Elle Yapılacaklar

1. Modül uygulandıktan sonra `supabase/migrations/004_reports.sql` dosyasının içeriği Supabase **SQL Editor**'de bir kez çalıştırılır.
2. Topluluk doğrulamasını denemek için `user` rolünde **üç** hesap gerekir. `kullanici@kulyutmaz.test` hesabına ek olarak `kullanici2@kulyutmaz.test` ve `kullanici3@kulyutmaz.test` uygulamadan kayıt olunarak oluşturulur ve `pdd/veritabani.md` Bölüm 7'deki SQL ile e-postaları doğrulanır.

## 8. Kabul Kriterleri

- `flutter analyze` hata ve uyarı vermez, `flutter test` tüm testleri geçer, `flutter build apk --debug` başarılı olur.
- Düşük riskli bir mesajın (test setinin 24. mesajı) sonuç ekranında "İhbar Et" düğmesi görünmez.
- `logic.md` Bölüm 9.1'deki **Demo A** mesajı analiz edilip "İhbar Et"e basıldığında önizleme ekranında isim ve telefon `[İSİM]` ve `[TELEFON]` olarak görünür ve "2 kişisel bilgi gizlendi" yazar; link olduğu gibi kalır.
- Demo A ihbar edildiğinde SnackBar "İhbarın gönderildi. Teşekkürler!" görünür, sonuç ekranında "İhbar edildi" kartı çıkar ve İhbarlarım ekranında ihbar **Bekliyor** durumunda, "1 kişi ihbar etti" bilgisiyle listelenir.
- Aynı hesapla **Demo B** (farklı isim, telefon ve saat; aynı kampanya) ihbar edilmek istendiğinde "Bu mesajı zaten ihbar ettin." mesajı görünür ve Demo B'nin sonuç ekranında da "İhbar edildi" kartı çıkar.
- Demo A, B ve C üç farklı `user` hesabından birer kez ihbar edildiğinde üçüncü ihbarda SnackBar "İhbarın gönderildi. Bu kampanya artık doğrulanmış bir dolandırıcılık." görünür; üç hesabın İhbarlarım ekranında durum **Doğrulandı** olur ve `notifications` tablosuna her biri için bir `report_result` kaydı eklenir.
- İnternet yokken "Gönder" düğmesine basıldığında "İnternet bağlantısı yok. Lütfen bağlantını kontrol et." mesajı görünür; analiz kaydı ihbar edilmiş olarak işaretlenmez.
- `analyst`, `admin` ve `family_viewer` hesapları `submit_report` fonksiyonunu çağıramaz (`authorization.md` Bölüm 2).
