# Modül 02 – Tespit Motoru (base.md)

## 1. Amaç

Bir mesaj metnini **cihaz üzerinde**, veritabanından indirilen kurallarla inceleyip 0–100 arası bir risk puanı, risk seviyesi ve tetiklenen her kuralın Türkçe açıklamasını üretmek. Motor kural tabanlı ve deterministiktir: aynı mesaj ve aynı kural seti her zaman aynı sonucu verir (`pdd/base.md` Bölüm 6, ilke 3 ve 4).

## 2. Kapsam

Bu modülde yapılacaklar:

1. Tespit kurallarının veritabanına eklenmesi (`003_detection_rules.sql`, 10 kural).
2. Metin normalleştirme: Türkçe küçük harfe çevirme, Türkçe karakterleri sadeleştirme, anahtar kelime arama.
3. Link çıkarma: mesajdaki linklerin alan adlarının bulunması.
4. Tespit motoru (`DetectionEngine`): kuralların uygulanması, puan, seviye ve tespit edilen marka.
5. Kural setinin Supabase'den indirilmesi ve cihazda saklanması. İnternet yokken son indirilen kural seti kullanılır.
6. "Tespit nasıl çalışır?" ekranı: etkin kuralları, puanlarını ve risk seviyelerini gösterir.
7. Risk seviyesini renkli gösteren ortak widget (`RiskLevelChip`). Bu modülde "Tespit nasıl çalışır?" ekranında, Modül 03'te analiz sonucunda kullanılır.
8. Tespit motorunun test seti (`logic.md` Bölüm 10.3): 27 örnek mesaj ve beklenen sonuçları.

## 3. Kapsam Dışı

- Mesajın kullanıcı tarafından girilmesi, paylaş menüsü ve SMS dinleme (Modül 03)
- Analiz sonucunun gösterildiği ekran ve yerel bildirim (Modül 03)
- Kişisel veri maskeleme, şablon (fingerprint) çıkarma ve ihbar (Modül 04)
- Kuralların, markaların ve alan adlarının uygulama içinden düzenlenmesi (Modül 07)
- Yapay zeka veya makine öğrenmesi, harici alan adı sorgulama servisleri (`pdd/base.md` Bölüm 7)

## 4. Kullanılan Tablolar

| Tablo | Kullanım |
|---|---|
| `detection_rules` | Kuralların kodu, adı, açıklaması, puanı ve parametreleri |
| `brands` | Taklit edilen kurumlar ve onları tanımak için anahtar kelimeler |
| `brand_domains` | Kurumların resmi alan adları |
| `rule_set_versions` | Kural setinin güncel sürüm numarası; cihaz yeni sürüm varsa kuralları yeniden indirir |

Bu modülde hiçbir tabloya uygulamadan yazılmaz. Mesaj metni sunucuya gönderilmez.

## 5. Bu Modülde Oluşan Ekranlar

| Ekran | Route |
|---|---|
| Tespit nasıl çalışır? | `/how-it-works` |

Ayrıca dört rol ana sayfasına (`RoleHomeScaffold`) bu ekrana giden bir kart eklenir.

Ekranların ayrıntıları `screen.md`, iş kuralları `logic.md`, erişim kuralları `authorization.md`, modüle özel kurallar `rule.md` dosyasındadır.

## 6. Önceki Adımlarda Değişecek Dosyalar

| Dosya | Değişiklik |
|---|---|
| `pubspec.yaml` | `shared_preferences: 2.5.6` eklenir (`pdd/base.md` Bölüm 3.2) |
| `lib/core/router/app_router.dart` | `/how-it-works` route'u eklenir |
| `lib/core/router/redirect_rules.dart` | Ortak yollar listesi eklenir (`logic.md` Bölüm 9) |
| `lib/widgets/role_home_scaffold.dart` | Karşılama kartının altına "Tespit nasıl çalışır?" kartı eklenir (`screen.md` Bölüm 2) |
| `lib/core/constants/app_strings.dart` | Bu modülün metinleri eklenir |
| `lib/repositories/city_repository.dart` | Hata çevirme işi `mapDatabaseError` fonksiyonuna taşınır (`rule.md` Bölüm 4) |
| `test/redirect_rules_test.dart` | Ortak yol senaryoları eklenir |

## 7. Elle Yapılacaklar

1. Modül uygulandıktan sonra `supabase/migrations/003_detection_rules.sql` dosyasının içeriği Supabase **SQL Editor**'de bir kez çalıştırılır.
2. Beklenen sonuç: `detection_rules` tablosunda 10 satır, `rule_set_versions` tablosunda sürüm 2 (not: `detection_rules insert`), `audit_logs` tablosunda 10 yeni satır. SQL Editor'den çalıştırıldığı için bu kayıtlarda `actor_id` boştur, bu beklenen bir durumdur.

## 8. Kabul Kriterleri

- `flutter analyze` hata ve uyarı vermez, `flutter test` tüm testleri geçer.
- Test setindeki 27 mesajın hepsi `logic.md` Bölüm 10.3'teki puanı, seviyeyi ve kural kodlarını üretir.
- Ana sayfadaki "Tespit nasıl çalışır?" kartı ekranı açar. Ekranda 10 kural, puanları ve "Kural seti sürümü: 2" görünür.
- Kural seti bir kez indirildikten sonra internet bağlantısı koparsa "Tespit nasıl çalışır?" ekranı (yenilendiğinde de) son indirilen kuralları gösterir. Uygulamanın internetsiz **açılması** bu modülün kapsamında değildir: Modül 01'e göre rol her açılışta veritabanından okunur.
- Hiçbir dosyada kural puanı veya anahtar kelime elle yazılmaz (testlerdeki yardımcı dosya hariç, `rule.md` Bölüm 2).
