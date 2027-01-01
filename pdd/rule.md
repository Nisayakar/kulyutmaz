# Külyutmaz – Genel Kurallar (rule.md)

> Bu dosyadaki kurallar projedeki tüm kod ve tüm modüller için geçerlidir. Bir modülün `rule.md` dosyası bu kurallara ek kural getirebilir, ancak bu kuralları geçersiz kılamaz. Teknolojiler ve sürümler `pdd/base.md`, tablolar `pdd/veritabani.md` dosyasında tanımlıdır.

---

## 1. Çalışma Şekli

1. Her adımda önce `pdd/base.md`, `pdd/rule.md` ve `pdd/veritabani.md`, ardından o adımın modül klasöründeki tüm dosyalar okunur.
2. Yalnızca o adımda tanımlanan işler yapılır. Sonraki modüllere ait ekran, özellik veya kod önceden eklenmez.
3. Önceki modüllerin dosyaları yalnızca modül dokümanı açıkça istediğinde değiştirilir. İstisna: yeni ekranların yönlendirmesi için `lib/core/router/app_router.dart` dosyasına route eklenir.
4. Dokümanlarda tanımlanmayan bir karar gerekirse en basit çözüm uygulanır ve iş sonunda **"Varsayımlar"** başlığı altında listelenir.
5. `pdd/` klasöründeki dosyalar değiştirilmez.
6. Git işlemleri (commit, push) yapılmaz. Bu işlemler geliştirici tarafından yapılır.
7. Her adımın sonunda şu özet verilir:
   - Oluşturulan ve değiştirilen dosyaların listesi
   - Varsayımlar
   - Adımın nasıl test edileceği

---

## 2. Klasör Yapısı

```
lib/
├── main.dart                 → uygulamanın başlangıcı (Supabase ve .env başlatma, ProviderScope)
├── app.dart                  → MaterialApp.router, tema, yönlendirici
├── core/
│   ├── config/               → ortam değişkenlerinin okunması (env.dart)
│   ├── constants/            → sabit değerler ve ortak metinler (app_strings.dart)
│   ├── router/               → app_router.dart (tüm route'lar ve yönlendirme kuralları)
│   ├── theme/                → app_theme.dart, app_colors.dart
│   └── utils/                → yardımcı fonksiyonlar (tarih biçimlendirme vb.)
├── models/                   → veri modelleri (veritabanı tablolarının Dart karşılıkları)
├── services/                 → cihaz özellikleri ve saf iş mantığı (SMS, yerel bildirim, izinler, paylaşım, yerel depolama, tespit motoru)
├── repositories/             → Supabase ile veri alışverişi yapan sınıflar
├── providers/                → Riverpod provider'ları
├── screens/                  → ekranlar, her modül kendi alt klasöründe
│   ├── auth/
│   ├── analysis/
│   └── ...
└── widgets/                  → birden fazla ekranda kullanılan ortak widget'lar
test/                         → birim testleri
```

### 2.1 Katman kuralları

Veri akışı her zaman şu yöndedir:

```
screens  →  providers  →  repositories  →  Supabase
                       →  services      →  cihaz özellikleri
```

- **Ekranlar** Supabase'e ve servislere doğrudan erişmez, yalnızca provider'ları kullanır.
- **Repository'ler** Supabase dışında bir şey bilmez, arayüz kodu içermez.
- **Servisler** Supabase'e erişmez.
- **Modeller** yalnızca veri tutar: alanlar, `fromJson`, `toJson` ve gerekiyorsa `copyWith`.

---

## 3. İsimlendirme

Koddaki tüm isimler **İngilizce** yazılır. Kullanıcıya görünen tüm metinler **Türkçedir**.

| Öğe | Kural | Örnek |
|---|---|---|
| Dosya | `snake_case` | `login_screen.dart` |
| Sınıf | `PascalCase` | `LoginScreen` |
| Değişken, fonksiyon | `camelCase` | `riskScore`, `analyzeMessage()` |
| Sabit | `camelCase`, `const` | `const defaultRiskThreshold = 60;` |
| Ekran sınıfı | `...Screen` ile biter | `ReportDetailScreen` |
| Provider | `...Provider` ile biter | `currentUserProvider` |
| Repository | `...Repository` ile biter | `ReportRepository` |
| Servis | `...Service` ile biter | `SmsListenerService` |
| Model | Tekil isim | `Report`, `Campaign` |
| Veritabanı tablosu | `snake_case`, çoğul | `reports`, `detection_rules` |
| Veritabanı kolonu | `snake_case` | `risk_score`, `created_at` |
| Route yolu | küçük harf, tire ile | `/reports/:id`, `/admin/rules` |

Bir dosyada yalnızca bir genel (public) sınıf bulunur ve dosya adı sınıf adıyla eşleşir (`LoginScreen` → `login_screen.dart`).

---

## 4. Durum Yönetimi (Riverpod)

- `flutter_riverpod` 3.3.2 kullanılır. Kod üretimi (`riverpod_generator`, `build_runner`) **kullanılmaz**.
- Eski API'ler (`StateProvider`, `StateNotifierProvider`, `ChangeNotifierProvider`) **kullanılmaz**.
- Kullanılacak provider türleri:
  - Değişmeyen bağımlılıklar (repository, servis): `Provider`
  - Tek seferlik veri okuma: `FutureProvider` (parametre gerekiyorsa `FutureProvider.family`)
  - Değişen durum ve işlemler: `Notifier` / `AsyncNotifier` ile `NotifierProvider` / `AsyncNotifierProvider`
  - Sürekli akan veri (oturum durumu): `StreamProvider`
- Ekranlar provider'ları `ConsumerWidget` veya `ConsumerStatefulWidget` ile kullanır.
- Asenkron veri ekranda her zaman `AsyncValue.when(data:, loading:, error:)` ile gösterilir.

---

## 5. Yönlendirme (go_router)

- Tüm route'lar tek bir dosyada tanımlanır: `lib/core/router/app_router.dart`.
- Her modülün `screen.md` dosyası kendi route yollarını belirtir.
- Oturum açmamış kullanıcı yalnızca giriş, kayıt ve şifre sıfırlama ekranlarına erişebilir.
- Kullanıcının rolüne uygun olmayan bir route'a gidilmek istenirse kullanıcı kendi rolünün ana sayfasına yönlendirilir.
- Bu kontroller `GoRouter`'ın `redirect` fonksiyonunda yapılır. Yetki kontrolü ayrıca veritabanında RLS ile de uygulanır (bkz. Bölüm 9).

---

## 6. Arayüz

### 6.1 Tema ve Görsel Kimlik

- Logo, uygulama ikonu ve bildirim ikonu `pdd/tasarim.md` dosyasında; renkler, yazı tipi, açık/koyu tema, Kül maskotu ve ekran görünümleri `pdd/tasarim-2/` klasöründe (Adım T2) tanımlıdır. Tasarım adımlarından sonraki tüm ekranlar bu kurallara uyar.
- Material 3 kullanılır. Uygulama telefonun açık/koyu mod ayarını izler (`ThemeMode.system`). Her ekran iki temada da okunur olmalıdır.
- Ekranlarda renk kodu doğrudan yazılmaz. Renkler `Theme.of(context).colorScheme` üzerinden, risk renkleri `riskLevelColor(context, level)` fonksiyonuyla alınır. Marka renkleri `lib/core/theme/app_colors.dart` dosyasındadır.
- Yazı tipi Plus Jakarta Sans'tır (`assets/fonts/`, Adım T2.1). Başka yazı tipi eklenmez.
- Kartlardaki `ListTile`'ların sol ikonu `IconBadge` ile gösterilir.

### 6.2 Ekran durumları

Veri yükleyen her ekran üç durumu gösterir. Bunun için `lib/widgets/` altındaki ortak widget'lar kullanılır:

| Durum | Widget | Görünüm |
|---|---|---|
| Yükleniyor | `LoadingView` | Büyüteçli Kül ve ince ilerleme çubuğu (Adım T2.1) |
| Hata | `ErrorView` | Şüphelenen Kül, Türkçe hata mesajı, "Tekrar dene" butonu |
| Boş | `EmptyView` | Uyuyan Kül ve ekrana özel Türkçe mesaj (ör. "Henüz ihbarın yok") |

### 6.3 Formlar

- Alan hataları alanın altında Türkçe olarak gösterilir (`TextFormField` `validator`).
- Gönderme sırasında buton devre dışı kalır ve içinde küçük bir yükleniyor göstergesi görünür.
- İşlem sonucu `SnackBar` ile Türkçe olarak bildirilir.

### 6.4 Ekran boyutları

- Sabit genişlik ve yükseklik verilmez. Yerleşim `Column`, `Row`, `Expanded`, `Flexible` ile yapılır.
- Tüm ekranlar `SafeArea` içindedir. Formlar ve uzun içerikler kaydırılabilir.
- Arayüz 360 dp genişliğindeki ekranlarda taşmadan çalışır.

### 6.5 Tarih ve saat

- `intl` paketi ve `tr_TR` yerel ayarı kullanılır.
- Biçim: `d MMMM y HH:mm` (ör. "14 Aralık 2026 17:30"). Biçimlendirme `lib/core/utils/date_formatter.dart` içindeki tek fonksiyonla yapılır.

---

## 7. Hata Yönetimi

- Repository'ler Supabase hatalarını yakalar ve kullanıcıya gösterilebilir Türkçe mesaj taşıyan tek bir hata sınıfına (`AppException`) çevirir.
- Kullanıcıya hiçbir zaman ham hata mesajı (exception metni, stack trace) gösterilmez.
- Bilinmeyen hatalarda gösterilecek mesaj: "Bir sorun oluştu. Lütfen tekrar dene."
- İnternet yoksa gösterilecek mesaj: "İnternet bağlantısı yok. Lütfen bağlantını kontrol et."
- Uygulama hiçbir durumda yakalanmamış bir hata ile kapanmaz.
- `print` kullanılmaz. Geliştirme sırasında yalnızca `debugPrint` kullanılır.

---

## 8. Güvenlik ve Gizlilik

- Supabase adresi ve anahtarı `.env` dosyasında tutulur:
  ```
  SUPABASE_URL=...
  SUPABASE_ANON_KEY=...
  ```
- `.env` dosyası `.gitignore` dosyasına eklenir ve repoya gönderilmez. Repoda değerleri boş bırakılmış bir `.env.example` dosyası bulunur.
- Uygulamada yalnızca `anon` anahtarı kullanılır. `service_role` anahtarı hiçbir dosyada yer almaz.
- SMS içeriği hiçbir zaman log'a yazılmaz ve kullanıcı "İhbar Et" demeden sunucuya gönderilmez.
- Sunucuya gönderilen mesaj içeriği her zaman maskelenmiştir.

---

## 9. Yetkilendirme

- Her işlem iki katmanda kontrol edilir:
  1. **Arayüz:** Kullanıcı yetkisi olmayan ekranı, menüyü ve butonu görmez.
  2. **Veritabanı:** Supabase Row Level Security (RLS) politikaları yetkisiz okuma ve yazmayı engeller.
- Arayüzdeki gizleme tek başına yeterli kabul edilmez. Her tabloda RLS açıktır ve politikaları `pdd/veritabani.md` dosyasında tanımlıdır.
- Kullanıcının rolü her zaman veritabanından okunur. Uygulama içinde rol bilgisi değiştirilemez.

---

## 10. Test

- Saf iş mantığı içeren sınıflar (tespit motoru, maskeleme, şablon çıkarma) için `test/` klasöründe birim testleri yazılır.
- Her modülün `logic.md` dosyası o modülün test senaryolarını listeler. Bu senaryoların her biri için en az bir test yazılır.
- Testler `flutter test` komutuyla hatasız çalışır.
- Testler Flutter'ın kendi `flutter_test` paketiyle yazılır; birim testleri `test()`, ekran testleri `testWidgets()` kullanır. Testler Supabase'e, internete ya da gerçek cihaz servislerine bağlanmaz: repository'ler ve servisler sahte sınıflarla ya da provider geçersiz kılınarak (`overrideWith`, `overrideWithValue`) değiştirilir; `SharedPreferences.setMockInitialValues` kullanılır.
- Test adları Türkçe yazılır ve denenen davranışı söyler (ör. `'gerçek adrese dokunmak can götürür ve açıklama açar'`).

---

## 11. Kod Kalitesi

- Statik analiz `flutter_lints` 6.0.0 ile yapılır (`analysis_options.yaml`: `include: package:flutter_lints/flutter.yaml`). Her adımın sonunda `flutter analyze` **hiç hata ve uyarı vermez**; uyarıyı susturmak için `// ignore` yazılmaz (paketin kendi API değişikliği gibi gerekçesi dokümanda yazılı istisnalar dışında).
- Kod `dart format` biçimindedir.
- Bir metot tek bir iş yapar. Uzayan `build` metotları, ekranın bölümlerini çizen özel metotlara (`_header()`, `_content()` gibi) ya da ayrı widget sınıflarına bölünür; iş mantığı ekran dosyasında değil, provider, servis ya da repository'dedir (Bölüm 2.1).
- Sabit değerler (süreler, sınırlar, puanlar) kodun içine dağıtılmaz; `lib/core/constants/` altındaki sabit sınıflarında tutulur. Kullanıcıya görünen metinler `AppStrings`'tedir.
- Değişmeyen widget'lar `const` ile oluşturulur.
- `AnimationController`, `Timer`, `StreamSubscription`, `TextEditingController` gibi kaynaklar `dispose` içinde kapatılır.

---

## 12. Yasaklar

- `pdd/base.md` dosyasında listelenmeyen paket eklenmez.
- Uygulamada sahte (mock) veya sabit kodlanmış veri gösterilmez. Tüm veriler Supabase'den veya cihazdan gelir. Demo verisi yalnızca veritabanına eklenir.
- Kullanılmayan dosya, import, değişken veya yorum satırına alınmış kod bırakılmaz.
- Yeni bir ekran, tablo veya özellik, ilgili modül dokümanında tanımlanmadıkça eklenmez.
