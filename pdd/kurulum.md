# Külyutmaz – Adım 0: Kurulum (kurulum.md)

> Bu adım uygulamanın iskeletini kurar: Flutter projesi, temel klasör yapısı, tema, yönlendirici, Supabase bağlantısı, ortak widget'lar ve veritabanı şeması dosyası. Bu adımda kullanıcıya yönelik hiçbir özellik (giriş, analiz vb.) yapılmaz.

---

## 1. Ön Koşullar (geliştirici tarafından yapılır)

1. Bilgisayarda Flutter 3.41.9 kuruludur.
2. supabase.com üzerinde `kulyutmaz` adlı bir proje oluşturulmuştur.
3. Proje kök klasöründe `.env` dosyası oluşturulmuş ve Supabase panelindeki değerlerle doldurulmuştur:
   ```
   SUPABASE_URL=https://xxxx.supabase.co
   SUPABASE_ANON_KEY=xxxx
   ```

---

## 2. Flutter Projesinin Oluşturulması

1. Flutter projesi, repo kök klasöründe (mevcut `README.md`, `.gitignore` ve `pdd/` klasörü korunarak) şu komutla oluşturulur:
   ```
   flutter create --org com.kulyutmaz --project-name kulyutmaz --platforms android .
   ```
2. `android/app/build.gradle.kts` dosyasında:
   - `applicationId` değeri `"com.kulyutmaz.app"` yapılır.
   - `minSdk` değeri `24` yapılır.
   - `namespace` değeri değiştirilmez.
3. `android/app/src/main/AndroidManifest.xml` dosyasında:
   - `android:label` değeri `"Külyutmaz"` yapılır.
   - `<application>` etiketinden önce `<uses-permission android:name="android.permission.INTERNET" />` satırı eklenir (release APK'nın sunucuya bağlanabilmesi için).
4. `.gitignore` dosyasında:
   - Sonuna `.env`, `.idea/` ve `*.iml` satırları eklenir.
   - `*.lock` satırı varsa altına `!pubspec.lock` satırı eklenir. `pubspec.lock` dosyası repoya dahil edilir, böylece paketlerin tam sürümleri sabitlenir.

---

## 3. Paketler

`pubspec.yaml` dosyasındaki şablon yorum satırları silinir ve `description` değeri `"SMS Dolandırıcılık Tespit ve Uyarı Sistemi"` yapılır.

Bu adımda `pubspec.yaml` dosyasına **yalnızca** aşağıdaki paketler, `pdd/base.md` dosyasındaki sürümlerle ve önünde `^` olmadan eklenir:

- `supabase_flutter`
- `flutter_riverpod`
- `go_router`
- `flutter_dotenv`
- `intl`

`base.md` dosyasındaki diğer paketler, ilk kullanıldıkları modülde eklenir.

`pubspec.yaml` dosyasının `flutter:` bölümüne `.env` dosyası asset olarak eklenir:
```yaml
flutter:
  uses-material-design: true
  assets:
    - .env
```

Kök klasöre değerleri boş bir `.env.example` dosyası eklenir:
```
SUPABASE_URL=
SUPABASE_ANON_KEY=
```

---

## 4. Oluşturulacak Dosyalar

`flutter create` komutunun oluşturduğu `test/widget_test.dart` dosyası silinir, `lib/main.dart` dosyasının içeriği tamamen değiştirilir ve aşağıdaki yapı kurulur.

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── config/env.dart
│   ├── constants/app_strings.dart
│   ├── errors/app_exception.dart
│   ├── router/app_router.dart
│   ├── theme/app_colors.dart
│   ├── theme/app_theme.dart
│   └── utils/date_formatter.dart
├── providers/connection_provider.dart
├── repositories/health_repository.dart
├── screens/startup/startup_screen.dart
└── widgets/
    ├── empty_view.dart
    ├── error_view.dart
    └── loading_view.dart
test/
└── date_formatter_test.dart
supabase/
└── migrations/001_schema.sql
```

### 4.1 `lib/main.dart`
Sırasıyla:
1. `WidgetsFlutterBinding.ensureInitialized()` çağrılır.
2. `.env` dosyası `flutter_dotenv` ile yüklenir.
3. `intl` paketinin `initializeDateFormatting('tr_TR')` fonksiyonu çağrılır.
4. `Supabase.initialize` fonksiyonu `url: Env.supabaseUrl` ve `publishableKey: Env.supabaseAnonKey` parametreleriyle çağrılır. (`anonKey` parametresi kullanımdan kaldırıldığı için kullanılmaz. `.env` dosyasındaki `SUPABASE_ANON_KEY` değeri, Supabase panelindeki **Publishable key**'dir.)
5. `runApp(const ProviderScope(child: KulyutmazApp()))` çalıştırılır.

### 4.2 `lib/app.dart`
- `KulyutmazApp` adında bir `ConsumerWidget` tanımlanır.
- `MaterialApp.router` döndürür: `title: 'Külyutmaz'`, `debugShowCheckedModeBanner: false`, `theme: AppTheme.light`, `routerConfig` olarak `appRouterProvider` kullanılır.

### 4.3 `lib/core/config/env.dart`
- `Env` adında, örneği oluşturulamayan (private constructor) bir sınıf.
- `static String get supabaseUrl` ve `static String get supabaseAnonKey` alanları `dotenv.env` içinden okunur. Değer yoksa veya boşsa `StateError('SUPABASE_URL .env dosyasında tanımlı değil')` (ve anahtar için aynısı) fırlatılır.

### 4.4 `lib/core/constants/app_strings.dart`
`AppStrings` sınıfı, şu sabit metinleri içerir:

| Sabit | Değer |
|---|---|
| `appName` | `Külyutmaz` |
| `appSubtitle` | `SMS Dolandırıcılık Tespit ve Uyarı Sistemi` |
| `genericError` | `Bir sorun oluştu. Lütfen tekrar dene.` |
| `noInternet` | `İnternet bağlantısı yok. Lütfen bağlantını kontrol et.` |
| `retry` | `Tekrar dene` |
| `checkingConnection` | `Sunucu bağlantısı kontrol ediliyor…` |
| `connectionOk` | `Sunucu bağlantısı başarılı` |

### 4.5 `lib/core/errors/app_exception.dart`
- `AppException` sınıfı `Exception` arayüzünü uygular ve tek alanı vardır: `final String message` (kullanıcıya gösterilecek Türkçe mesaj).
- `toString()` metodu `message` döndürür.

### 4.6 `lib/core/theme/app_colors.dart` ve `app_theme.dart`
- `AppColors` sınıfı `pdd/rule.md` Bölüm 6.1'deki dört rengi `static const Color` olarak tanımlar: `primary`, `riskLow`, `riskMedium`, `riskHigh`.
- `AppTheme` sınıfının `static ThemeData get light` alanı: `useMaterial3: true`, `colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary)`. Başka tema ayarı yapılmaz.

### 4.7 `lib/core/utils/date_formatter.dart`
- Tek bir üst düzey fonksiyon: `String formatDateTime(DateTime value)`.
- `DateFormat('d MMMM y HH:mm', 'tr_TR')` ile biçimlendirir ve değeri yerel saate (`toLocal()`) çevirerek kullanır.

### 4.8 `lib/repositories/health_repository.dart`
- `HealthRepository` sınıfı, yapıcıda `SupabaseClient` alır.
- `Future<void> checkConnection()` metodu `cities` tablosundan `id` kolonunu `limit(1)` ile okur. (Giriş yapılmamışken RLS boş liste döndürür; istek hatasız tamamlanırsa bağlantı başarılıdır.)
- `SocketException` yakalanırsa `AppException(AppStrings.noInternet)`, diğer tüm hatalarda `AppException(AppStrings.genericError)` fırlatılır.

### 4.9 `lib/providers/connection_provider.dart`
- `supabaseClientProvider`: `Provider<SupabaseClient>`, `Supabase.instance.client` döndürür.
- `healthRepositoryProvider`: `Provider<HealthRepository>`.
- `connectionCheckProvider`: `FutureProvider<void>`, `healthRepositoryProvider` üzerinden `checkConnection()` çağırır. Riverpod'un otomatik yeniden deneme özelliği bu provider için kapatılır (`retry: (retryCount, error) => null`); yeniden deneme yalnızca "Tekrar dene" butonuyla yapılır.

### 4.10 `lib/core/router/app_router.dart`
- `appRouterProvider`: `Provider<GoRouter>`.
- Tek route: `/` → `StartupScreen`. Başlangıç konumu `/`.

### 4.11 Ortak widget'lar (`lib/widgets/`)
- `LoadingView`: ortada `CircularProgressIndicator`. İsteğe bağlı `String? message` alır; verilirse göstergenin altında gösterir.
- `ErrorView`: zorunlu `String message` ve isteğe bağlı `VoidCallback? onRetry` alır. Ortada `Icons.error_outline` ikonu (48 boyut, temanın `error` rengi), altında mesaj; `onRetry` verilmişse altında `AppStrings.retry` yazan bir `FilledButton`.
- `EmptyView`: zorunlu `String message` ve isteğe bağlı `IconData icon` (varsayılan `Icons.inbox_outlined`) alır. Ortada ikon (48 boyut, temanın `outline` rengi) ve altında mesaj.
- Üçü de `Center` içinde, 24 piksel iç boşlukla gösterilir ve metinleri ortalanır.

### 4.12 `lib/screens/startup/startup_screen.dart`
Geçici başlangıç ekranıdır; Modül 01'de değiştirilecektir.
- `StartupScreen` bir `ConsumerWidget`'tır. `Scaffold` içinde, `SafeArea` ile:
  - Ortada `Icons.shield_outlined` ikonu (72 boyut, `AppColors.primary`)
  - Altında `AppStrings.appName` (`headlineMedium`, kalın)
  - Altında `AppStrings.appSubtitle` (`bodyMedium`)
  - Altında `connectionCheckProvider` sonucu:
    - Yükleniyor: `LoadingView(message: AppStrings.checkingConnection)`. "Tekrar dene"ye basıldığında da yükleniyor durumu gösterilir (`skipLoadingOnRefresh: false`).
    - Başarılı: `Icons.check_circle` ikonu (`AppColors.riskLow`) ve `AppStrings.connectionOk`
    - Hata: `ErrorView`; `onRetry` ile `connectionCheckProvider` yenilenir (`ref.invalidate`).

### 4.13 `test/date_formatter_test.dart`
- `setUpAll` içinde `initializeDateFormatting('tr_TR')` çağrılır.
- Test: `formatDateTime(DateTime(2026, 12, 14, 17, 30))` sonucu `'14 Aralık 2026 17:30'` olmalıdır.

### 4.14 `supabase/migrations/001_schema.sql`
- `pdd/veritabani.md` dosyasının 5. bölümündeki SQL bloğu, içeriği değiştirilmeden bu dosyaya kopyalanır.

---

## 5. Bu Adımda Yapılmayacaklar

- Giriş, kayıt veya herhangi bir kullanıcı özelliği
- `base.md` dosyasında olup bu adımda listelenmeyen paketlerin eklenmesi
- Android izinlerinin (SMS, bildirim) eklenmesi

---

## 6. Kabul Kriterleri

1. `flutter pub get` hatasız çalışır.
2. `flutter analyze` hiçbir hata, uyarı veya bilgi mesajı vermez. Kod `dart format` ile biçimlendirilmiştir.
3. `flutter test` çalışır ve tarih biçimlendirme testi geçer.
4. Uygulama Android emülatöründe açılır, "Külyutmaz" başlığı ve "Sunucu bağlantısı başarılı" mesajı görünür.
5. `.env`, `.idea/` ve `*.iml` dosyaları `git status` çıktısında görünmez; `pubspec.lock` görünür.

---

## 7. Geliştiricinin Adım Sonrası Yapacakları

1. Supabase panelinde **SQL Editor** açılır, `supabase/migrations/001_schema.sql` dosyasının içeriği yapıştırılıp çalıştırılır.
2. **Table Editor** bölümünde 20 tablonun oluştuğu kontrol edilir.
