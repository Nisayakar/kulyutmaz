# Külyutmaz – Tasarım Adımı (tasarim.md)

Bu adım uygulamanın görsel kimliğini kurar: logo, uygulama ikonu, bildirim ikonu, açılış ekranı, renkler, yazı tipi, açık ve koyu tema. Modül 02'den sonra, Modül 03'ten önce uygulanır. Bu adımdan sonraki tüm ekranlar buradaki kurallara uyar.

> **Güncelleme (Adım T2):** Yazı tipi, renkler, tema, ortak widget görünümleri ve açılış zemin rengi `pdd/tasarim-2/` klasöründeki yeni tasarımla değişmiştir. Logo, uygulama ikonu ve bildirim ikonu da Kül'e göre yeniden çizilmiştir (`pdd/tasarim-2/01-tema-ve-maskot.md` Bölüm 8.1); dosya adları ve bu dosyadaki Android ayarları (Bölüm 2–3 ve 4'teki logo satırı) geçerliliğini korur; Bölüm 1'deki yazı tipi ve renk geçişi, Bölüm 4'teki `fonts:` bölümü, Bölüm 3.2'deki açılış renkleri ve Bölüm 5–8 için `pdd/tasarim-2/` geçerlidir.

## 1. Görsel Kimlik

- **Logo:** Turuncu renk geçişli, köşeleri yuvarlatılmış kare içinde kaşları çatık, uyanık bir baykuş. Baykuş, uygulamanın adındaki "kül yutmaz" (kolay kandırılamaz) anlamını temsil eder.
- **Marka renk geçişi:** sol üstten sağ alta `#F43F5E` (gül) → `#F97316` (turuncu) → `#FACC15` (sarı).
- **Yazı tipi:** Poppins (Regular 400, Medium 500, Bold 700). Lisansı `assets/fonts/OFL.txt`.

## 2. Hazır Dosyalar

Aşağıdaki dosyalar repoda **hazırdır**. Bu adımda yeniden çizilmez, üretilmez veya değiştirilmez; yalnızca kullanılır ve kopyalanır.

| Dosya | Açıklama |
|---|---|
| `assets/branding/logo.svg`, `assets/branding/logo.png` (512×512) | Logo. Uygulama içinde PNG kullanılır |
| `assets/branding/launcher_foreground.svg`, `launcher_background.svg` | Android uyarlanabilir ikonun ön ve arka katmanının kaynak dosyaları |
| `assets/branding/notification_icon.svg` | Bildirim ikonunun kaynağı (beyaz, şeffaf zemin) |
| `assets/branding/android/mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/` | `ic_launcher.png`, `ic_launcher_foreground.png`, `ic_launcher_background.png` |
| `assets/branding/android/drawable-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/` | `ic_notification.png` |
| `assets/fonts/Poppins-Regular.ttf`, `Poppins-Medium.ttf`, `Poppins-Bold.ttf`, `OFL.txt` | Yazı tipi ve lisansı |

## 3. Android Ayarları

### 3.1 İkonlar

1. `assets/branding/android/` altındaki tüm klasörler, aynı adlarla `android/app/src/main/res/` altına kopyalanır. Var olan `ic_launcher.png` dosyalarının üzerine yazılır.
2. `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml` dosyası oluşturulur:

```xml
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
</adaptive-icon>
```

3. `AndroidManifest.xml` içindeki `android:icon="@mipmap/ic_launcher"` ve `android:label="Külyutmaz"` değişmez.

### 3.2 Açılış (launch) ekranı

Uygulama açılırken Flutter yüklenene kadar, temaya uygun zemin üzerinde logo görünür.

`android/app/src/main/res/values/colors.xml`:

```xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="splash_background">#FFF8F3</color>
</resources>
```

`android/app/src/main/res/values-night/colors.xml`: aynı içerik, renk `#0B1020`.

`assets/branding/logo.png` dosyası `android/app/src/main/res/drawable-nodpi/splash_logo.png` adıyla kopyalanır. Açılış ekranında `@mipmap/ic_launcher` kullanılmaz: Android 8 ve sonrasında bu ikon uyarlanabilir (XML) ikondur ve `<bitmap>` içinde kullanılırsa uygulama açılırken çöker.

`android/app/src/main/res/drawable/launch_background.xml` ve `drawable-v21/launch_background.xml` (ikisi aynı):

```xml
<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:drawable="@color/splash_background" />
    <item>
        <bitmap android:gravity="center" android:src="@drawable/splash_logo" />
    </item>
</layer-list>
```

Android 12 ve sonrası için `android/app/src/main/res/values-v31/styles.xml`:

```xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="LaunchTheme" parent="@android:style/Theme.Light.NoTitleBar">
        <item name="android:windowBackground">@drawable/launch_background</item>
        <item name="android:windowSplashScreenBackground">@color/splash_background</item>
    </style>
    <style name="NormalTheme" parent="@android:style/Theme.Light.NoTitleBar">
        <item name="android:windowBackground">?android:colorBackground</item>
    </style>
</resources>
```

`android/app/src/main/res/values-night-v31/styles.xml`: aynı içerik, iki `parent` değeri `@android:style/Theme.Black.NoTitleBar`.

Var olan `values/styles.xml` ve `values-night/styles.xml` dosyaları değişmez.

## 4. `pubspec.yaml`

`flutter:` bölümüne eklenir (`.env` asset satırı korunur):

```yaml
  assets:
    - .env
    - assets/branding/logo.png
  fonts:
    - family: Poppins
      fonts:
        - asset: assets/fonts/Poppins-Regular.ttf
        - asset: assets/fonts/Poppins-Medium.ttf
          weight: 500
        - asset: assets/fonts/Poppins-Bold.ttf
          weight: 700
```

## 5. Renkler (`lib/core/theme/app_colors.dart`)

`AppColors` sınıfındaki renkler bu tabloyla **değiştirilir**. Eski `primary`, `riskLow`, `riskMedium`, `riskHigh` sabitleri kaldırılır. Ekranlarda renk kodu doğrudan yazılmaz; renkler temadan (`Theme.of(context).colorScheme`) veya `riskLevelColor` fonksiyonundan alınır.

| Sabit | Açık tema | Koyu tema | Kullanım |
|---|---|---|---|
| `brandRose`, `brandOrange`, `brandYellow` | `#F43F5E`, `#F97316`, `#FACC15` | aynı | Marka renk geçişi, `ColorScheme` tohum rengi (`brandOrange`) |
| `heroStart`, `heroEnd` | `#E11D48`, `#C2410C` | aynı | Karşılama kartının renk geçişi (beyaz yazıyla okunur) |
| `lightPrimary` / `darkPrimary` | `#C2410C` | `#FB923C` | Ana renk: butonlar, seçili öğeler |
| `lightOnPrimary` / `darkOnPrimary` | `#FFFFFF` | `#1C1917` | Ana renk üzerindeki yazı |
| `lightPrimaryContainer` / `darkPrimaryContainer` | `#FFEDD5` | `#431407` | İkon rozetlerinin zemini |
| `lightOnPrimaryContainer` / `darkOnPrimaryContainer` | `#9A3412` | `#FED7AA` | İkon rozetlerindeki ikon |
| `lightSecondary` / `darkSecondary` | `#BE123C` | `#FB7185` | İkincil vurgu |
| `lightBackground` / `darkBackground` | `#FFF8F3` | `#0B1020` | Sayfa zemini (`scaffoldBackgroundColor`, `surface`) |
| `lightCard` / `darkCard` | `#FFFFFF` | `#171B2E` | Kart ve metin alanı zemini |
| `lightOutline` / `darkOutline` | `#F1E4DA` | `#2A3050` | Kart kenarlığı (`outlineVariant`) |
| `lightText` / `darkText` | `#1C1917` | `#F1F5F9` | Ana yazı (`onSurface`) |
| `lightMutedText` / `darkMutedText` | `#78716C` | `#A3AEC2` | İkincil yazı (`onSurfaceVariant`) |

### 5.1 Risk renkleri

Risk renkleri temaya göre değişir. `lib/core/theme/risk_colors.dart` dosyasında `RiskColors extends ThemeExtension<RiskColors>` tanımlanır: `Color low`, `Color medium`, `Color high`, `copyWith`, `lerp` ve iki sabit örnek:

| | `low` | `medium` | `high` |
|---|---|---|---|
| `RiskColors.light` | `#15803D` | `#A16207` | `#B91C1C` |
| `RiskColors.dark` | `#4ADE80` | `#FACC15` | `#F87171` |

Aynı dosyada üst düzey fonksiyon:

```dart
Color riskLevelColor(BuildContext context, RiskLevel level)
```

`Theme.of(context).extension<RiskColors>()!` üzerinden `low`, `medium` veya `high` döndürür. Uygulamadaki tüm risk renkleri bu fonksiyondan alınır.

## 6. Tema (`lib/core/theme/app_theme.dart`)

`AppTheme` sınıfında `static ThemeData get light` ve `static ThemeData get dark` bulunur. İkisi de aynı yardımcı metotla kurulur, yalnızca Bölüm 5'teki renkler farklıdır:

- `useMaterial3: true`, `fontFamily: 'Poppins'`, `brightness`.
- `colorScheme`: `ColorScheme.fromSeed(seedColor: AppColors.brandOrange, brightness: ...)` sonucu `copyWith` ile Bölüm 5'teki `primary`, `onPrimary`, `primaryContainer`, `onPrimaryContainer`, `secondary`, `surface` (zemin), `onSurface`, `onSurfaceVariant`, `outlineVariant` değerleriyle güncellenir.
- `scaffoldBackgroundColor`: zemin rengi.
- `extensions: [RiskColors.light]` veya `[RiskColors.dark]`.
- Bileşen temaları:

| Bileşen | Ayar |
|---|---|
| `appBarTheme` | Zemin rengi, `elevation: 0`, `scrolledUnderElevation: 0`, `surfaceTintColor: Colors.transparent`, `centerTitle: false`, başlık 20 punto Bold |
| `cardTheme` | Kart rengi, `elevation: 0`, `margin: EdgeInsets.zero`, kenar yuvarlaklığı 20, kenarlık `outlineVariant` (1 piksel) |
| `filledButtonTheme` | `minimumSize: Size(64, 52)`, kenar yuvarlaklığı 16, yazı 16 punto Medium. Genişlik temada verilmez; böylece onay pencerelerindeki butonlar yan yana durur. Tam genişlik gereken yerde (`LoadingButton`) buton `SizedBox(width: double.infinity)` içine alınır |
| `outlinedButtonTheme`, `textButtonTheme` | Kenar yuvarlaklığı 16 |
| `inputDecorationTheme` | `filled: true`, dolgu kart rengi, `OutlineInputBorder` kenar yuvarlaklığı 14, `contentPadding: EdgeInsets.all(16)` |
| `listTileTheme` | `contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4)`, kenar yuvarlaklığı 20 |
| `snackBarTheme` | `behavior: SnackBarBehavior.floating`, kenar yuvarlaklığı 12 |
| `dialogTheme` | Kenar yuvarlaklığı 24 |
| `chipTheme` | Kenar yuvarlaklığı 12 |

`lib/app.dart` içindeki `MaterialApp.router`: `theme: AppTheme.light`, `darkTheme: AppTheme.dark`, `themeMode: ref.watch(themeModeProvider)`. Varsayılan `ThemeMode.system`'dir (telefonun açık/koyu mod ayarı izlenir); kullanıcı Ayarlar ekranında (Modül 09) açık veya koyu temayı seçebilir.

## 7. Ortak Widget'lar

| Widget | Dosya | Görevi |
|---|---|---|
| `AppLogo` | `lib/widgets/app_logo.dart` | `double size` (varsayılan 96) alır. `Image.asset('assets/branding/logo.png', width: size, height: size)`. Ekranda açıklama olarak `semanticLabel: 'Külyutmaz logosu'` |
| `IconBadge` | `lib/widgets/icon_badge.dart` | `IconData icon` alır. 44×44, kenar yuvarlaklığı 14, zemin `primaryContainer`, ortada 24 boyutlu ikon (`onPrimaryContainer`). Kartlardaki `ListTile`'ların `leading` alanında kullanılır |
| `HeroCard` | `lib/widgets/hero_card.dart` | `Widget child` alır. `Container`: kenar yuvarlaklığı 24, iç boşluk 20, sol üstten sağ alta `AppColors.heroStart` → `AppColors.heroEnd` renk geçişi. İçindeki yazı ve ikonlar beyazdır (`DefaultTextStyle` ve `IconTheme` ile) |

## 8. Var Olan Ekranlarda Değişiklikler

| Dosya | Değişiklik |
|---|---|
| `lib/widgets/app_brand_header.dart` | `double logoSize` parametresi (varsayılan 96). `Icons.shield_outlined` yerine `AppLogo(size: logoSize)`. Uygulama adı `headlineMedium` Bold, alt başlık `bodyMedium` ve `onSurfaceVariant` renginde |
| `lib/screens/auth/splash_screen.dart` | `AppBrandHeader(logoSize: 120)` |
| `lib/widgets/loading_button.dart` | `FilledButton`, `SizedBox(width: double.infinity)` içine alınır |
| `lib/widgets/email_field.dart`, `password_field.dart`, `lib/screens/auth/register_screen.dart`, `forgot_password_screen.dart` | Alanlardaki `border: OutlineInputBorder()` satırları kaldırılır; kenarlık ve 14 piksel yuvarlaklık temadan gelir |
| `lib/widgets/role_home_scaffold.dart` | Karşılama kartı `Card` yerine `HeroCard` olur. İçerik aynıdır: `Merhaba, {fullName}` (`titleLarge` Bold), rol ve şehir satırları (beyaz, `alpha: 0.9`). "Tespit nasıl çalışır?" kartının `leading` ikonu `IconBadge(icon: Icons.fact_check_outlined)` olur |
| `lib/widgets/risk_level_chip.dart` | Renkler `riskLevelColor(context, level)` ile alınır |
| `lib/screens/detection/how_it_works_screen.dart` | Puan renkleri `riskLevelColor(context, RiskLevel.high)` (pozitif) ve `riskLevelColor(context, RiskLevel.low)` (negatif). Giriş kartındaki ikon `AppLogo(size: 40)` olur |
| `lib/screens/auth/suspended_screen.dart` | İkon rengi `riskLevelColor(context, RiskLevel.high)` |

Kodda `AppColors.primary`, `AppColors.riskLow`, `AppColors.riskMedium` veya `AppColors.riskHigh` kullanan başka yer varsa aynı kurala göre düzeltilir.

## 9. Testler

| Dosya | Senaryolar |
|---|---|
| `test/theme_test.dart` | `AppTheme.light.brightness` açık, `AppTheme.dark.brightness` koyu; iki temada da `fontFamily` Poppins; `extension<RiskColors>()` açık temada `RiskColors.light`, koyu temada `RiskColors.dark`; `primary` renkleri Bölüm 5'teki değerler |
| `test/risk_colors_test.dart` | Widget testi: açık ve koyu `Theme` altında `riskLevelColor` üç seviye için Bölüm 5.1'deki renkleri döndürür |

Var olan testler geçmeye devam eder.

## 10. Kabul Kriterleri

- `flutter analyze` hata ve uyarı vermez, `flutter test` tüm testleri geçer.
- Telefonun ana ekranında ve uygulama listesinde baykuş ikonu ve "Külyutmaz" adı görünür.
- Uygulama açılırken temaya uygun zemin üzerinde logo görünür.
- Giriş, kayıt ve şifre sıfırlama ekranlarında logo ve Poppins yazı tipi görünür.
- Telefon koyu moda alındığında uygulama koyu temaya geçer; tüm yazılar ve risk renkleri okunur.
- Ana sayfadaki karşılama kartı renk geçişli görünür.
