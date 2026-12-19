# Modül 03 – Analiz (base.md)

## 1. Amaç

Kullanıcının bir mesajı Modül 02'deki tespit motoruyla analiz edebilmesini sağlamak. Mesaj üç yoldan gelir: kullanıcı metni elle yapıştırır, telefonun paylaş menüsünden Külyutmaz'a gönderir ya da otomatik SMS koruması açıksa gelen SMS kendiliğinden analiz edilir. Riskli bir SMS geldiğinde telefonda **yerel bildirim** gösterilir. Yapılan analizler yalnızca cihazda saklanan "Son analizler" listesinde görünür.

## 2. Kapsam

Bu modülde yapılacaklar:

1. Mesaj analizi ekranı: metin yapıştırma, panodan yapıştırma ve "Analiz et".
2. Analiz sonucu ekranı: puan, risk seviyesi, öneri metni, tetiklenen kurallar ve nedenleri, mesajdaki alan adları, mesajın kendisi.
3. Son analizler ekranı: cihazda saklanan son 50 analiz, geçmişi temizleme.
4. Paylaş menüsü: başka bir uygulamada (ör. Mesajlar) paylaşılan metin Külyutmaz'da analiz edilir.
5. Otomatik SMS koruması: kullanıcı ana sayfadaki anahtarla açar. SMS ve bildirim izni istenir. Gelen her SMS cihazda analiz edilir ve son analizlere eklenir.
6. Yerel risk bildirimi: puanı 60 veya üzeri olan SMS için bildirim. Bildirime dokununca o analizin sonuç ekranı açılır.
7. Çıkışta gizlilik: kullanıcı çıkış yaptığında cihazdaki analiz geçmişi silinir ve otomatik SMS koruması kapatılır.
8. Kullanıcı ana sayfasına üç kart: "Mesaj analiz et", "Otomatik SMS koruması", "Son analizler".

## 3. Kapsam Dışı

- "İhbar Et" butonu, kişisel veri maskeleme ve sunucuya gönderme (Modül 04)
- İtiraz (Modül 05)
- Bildirim eşiğinin kullanıcı tarafından değiştirilmesi ve ayarlar ekranı (Modül 09). Bu modülde eşik sabittir: 60.
- SMS gönderen numarasının saklanması veya gösterilmesi (`pdd/base.md` Bölüm 6, ilke 7)
- Kural setinin arka planda internetten güncellenmesi. Arka planda yalnızca cihazdaki son kural seti kullanılır.
- Analist, admin ve aile üyesi rolleri için analiz. Analiz ekranları yalnızca `user` rolündedir.

## 4. Kullanılan Veriler

| Veri | Nerede | Kullanım |
|---|---|---|
| Kural seti | Modül 02 (`ruleSetProvider`, cihazda `rule_set_cache`) | Analiz |
| Analiz geçmişi | Cihaz, `shared_preferences` anahtarı `analysis_history` | Son analizler, sonuç ekranı |
| Otomatik koruma ayarı | Cihaz, `shared_preferences` anahtarı `sms_protection_enabled` | Gelen SMS'in analiz edilip edilmeyeceği |

Bu modülde veritabanına hiçbir şey yazılmaz ve mesaj metni sunucuya gönderilmez (`pdd/base.md` Bölüm 6, ilke 1).

## 5. Bu Modülde Oluşan Ekranlar

| Ekran | Route |
|---|---|
| Mesaj analizi | `/home/analyze` |
| Analiz sonucu | `/home/result/:id` |
| Son analizler | `/home/history` |

Ekranların ayrıntıları `screen.md`, iş kuralları `logic.md`, erişim kuralları `authorization.md`, modüle özel kurallar `rule.md` dosyasındadır.

## 6. Önceki Adımlarda Değişecek Dosyalar

| Dosya | Değişiklik |
|---|---|
| `pubspec.yaml` | `another_telephony: 0.4.1`, `flutter_local_notifications: 22.3.3`, `permission_handler: 13.0.2`, `receive_sharing_intent: 1.9.0` eklenir |
| `android/app/src/main/AndroidManifest.xml` | İzinler, SMS alıcısı ve paylaş menüsü ayarı (`logic.md` Bölüm 1) |
| `android/app/build.gradle.kts` | Core library desugaring (`logic.md` Bölüm 1.3) |
| `lib/app.dart` | Bildirim servisinin başlatılması, paylaşılan metin ve bildirim dokunuşlarının dinlenmesi (`logic.md` Bölüm 9). `lib/main.dart` değişmez |
| `lib/models/analysis_result.dart`, `lib/models/rule_hit.dart` | `toJson` / `fromJson` eklenir |
| `lib/core/constants/risk_constants.dart` | `notificationThreshold` eklenir |
| `lib/core/utils/validators.dart` | `Validators.messageText` eklenir |
| `lib/providers/auth_provider.dart` | Çıkışta geçmişin silinmesi ve korumanın kapatılması (`logic.md` Bölüm 10) |
| `lib/widgets/role_home_scaffold.dart` | İsteğe bağlı `children` parametresi (`screen.md` Bölüm 1) |
| `lib/screens/home/user_home_screen.dart` | Üç kart ve bekleyen işlerin karşılanması (`screen.md` Bölüm 1) |
| `lib/core/router/app_router.dart` | Üç yeni route |
| `lib/screens/detection/how_it_works_screen.dart` | Puan yazımı `formatPoints` fonksiyonuna taşınır (`screen.md` Bölüm 0). Görünüm değişmez |
| `lib/core/constants/app_strings.dart` | Bu modülün metinleri |

## 7. Elle Yapılacaklar

Veritabanı değişikliği yoktur. Modül uygulandıktan sonra:

1. Uygulama **tamamen** yeniden derlenir (`flutter run`). Manifest ve Gradle değiştiği için hot restart yetmez.
2. Xiaomi gibi bazı telefonlarda uygulama kapalıyken SMS'in yakalanması için **Ayarlar → Uygulamalar → Külyutmaz → Otomatik başlatma** açılır. Bu ayar telefonun kendisine aittir, uygulamadan açılamaz.

## 8. Kabul Kriterleri

- `flutter analyze` hata ve uyarı vermez, `flutter test` tüm testleri geçer, `flutter build apk --debug` başarılı olur.
- Test setinin 1. mesajı (`pdd/moduller/02-tespit-motoru/logic.md` Bölüm 10.3) analiz ekranına yapıştırılıp analiz edildiğinde sonuç ekranında **90**, **Yüksek risk** ve 5 kural görünür. Analiz son analizlerde listelenir.
- Mesajlar uygulamasında bir SMS **Paylaş → Külyutmaz** ile gönderildiğinde sonuç ekranı açılır ve kaynak "Paylaşıldı" görünür.
- Otomatik koruma açıkken uygulama ön plandayken gelen riskli bir SMS (puan ≥ 60) bildirim gösterir. Bildirime dokununca sonucu açılır. Puanı 60'ın altındaki SMS bildirim göstermez ama son analizlere eklenir.
- Uygulama arka plandayken gelen riskli SMS için bildirim gösterilir ("en iyi çaba": telefonun pil ve otomatik başlatma ayarlarına bağlıdır).
- Çıkış yapılıp tekrar girildiğinde son analizler boştur ve otomatik koruma kapalıdır.
