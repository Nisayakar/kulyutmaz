# Modül 03 – Analiz: Kurallar (rule.md)

Bu dosyadaki kurallar `pdd/rule.md` dosyasına ek olarak bu modülde geçerlidir.

## 1. Gizlilik

- Mesaj metni **yalnızca cihazda** tutulur: analiz geçmişinde (`analysis_history`) ve ekranda. Sunucuya, log'a (`print`, `debugPrint` dahil) veya bildirim metnine yazılmaz.
- Yerel bildirimde mesajın içeriği gösterilmez. Kilit ekranında da görünebileceği için bildirim yalnızca risk seviyesini ve puanı içerir (`logic.md` Bölüm 7).
- SMS'i gönderen numara (`SmsMessage.address`) okunmaz, saklanmaz ve gösterilmez. Yalnızca `SmsMessage.body` kullanılır.
- Kullanıcı çıkış yaptığında analiz geçmişi silinir ve otomatik koruma kapatılır (`logic.md` Bölüm 10).

## 2. Mesaj Metni

- Her kaynaktan gelen metin analizden önce `prepareMessageText` ile hazırlanır (`logic.md` Bölüm 3): baştaki ve sondaki boşluklar silinir, metin 2000 karakterden uzunsa yalnızca ilk 2000 karakter kullanılır.
- Hazırlanan metin boşsa analiz yapılmaz ve geçmişe kayıt eklenmez.
- Analiz ekranındaki metin alanı en fazla 2000 karakter kabul eder ve sayaç gösterir.

## 3. Tek Analiz Yolu

- Üç kaynağın (elle, paylaş, SMS) hepsi analizi aynı sınıfla yapar: `AnalysisRunner` (`logic.md` Bölüm 5). Ekranlar veya servisler `DetectionEngine`'i doğrudan çağırmaz.
- Her analiz önce geçmişe kaydedilir, sonra sonuç ekranı kaydın `id` değeriyle açılır (`/home/result/:id`). Sonuç ekranı veriyi her zaman geçmişten okur; route'a `extra` ile nesne geçirilmez.

## 4. Arka Plan Kuralları

- Arka planda çalışan kod (`onBackgroundSms`) bir **üst düzey fonksiyondur** ve `@pragma('vm:entry-point')` ile işaretlenir. Riverpod, Supabase, `BuildContext` veya router kullanmaz.
- Arka planda internete bağlanılmaz. Kural seti yalnızca cihazdaki kayıttan (`RuleSetCache.load`) okunur. Kayıt yoksa SMS analiz edilmez.
- Arka plan kodu hata fırlatmaz: tüm hatalar yakalanır ve yok sayılır (mesaj içeriği log'a yazılmaz).

## 5. Cihazda Saklama

- Analiz geçmişi ve otomatik koruma ayarı, Modül 02'deki gibi `SharedPreferences.getInstance()` ile saklanır. Arka plan ve ön plan farklı ortamlarda çalıştığı için **okumadan önce** `await prefs.reload()` çağrılır.
- Geçmiş tek anahtar altında JSON listesi olarak tutulur. En yeni kayıt en başta, en fazla 50 kayıt. Okunamayan (bozuk) kayıt silinir ve geçmiş boş kabul edilir.

## 6. İzinler

- İzinler `permission_handler` ile istenir: SMS için `Permission.sms`, bildirim için `Permission.notification`. `another_telephony` paketinin izin isteme metotları kullanılmaz.
- İzinler yalnızca kullanıcı otomatik korumayı **açtığında** istenir; uygulama açılışında istenmez.
- Kalıcı olarak reddedilmiş izin için kullanıcıya uygulama ayarlarını açma seçeneği sunulur (`openAppSettings()`).

## 7. Sabitler

`lib/core/constants/analysis_constants.dart`:

```dart
const int maxMessageLength = 2000;
const int maxHistoryEntries = 50;
```

`lib/core/constants/risk_constants.dart` dosyasına eklenir:

```dart
const int notificationThreshold = 60;
```

## 8. Arayüz Metinleri

- Bu modüldeki tüm sabit arayüz metinleri `AppStrings` sınıfına eklenir (`screen.md` Bölüm 6).
- Kural adları, açıklamaları ve `evidence` değerleri Modül 02'den gelir, `AppStrings`'e yazılmaz.
