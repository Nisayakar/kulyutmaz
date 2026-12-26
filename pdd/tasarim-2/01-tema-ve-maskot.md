# Adım T2.1 – Tema, Yazı Tipi ve Kül Maskotu

Genel kurallar `pdd/tasarim-2/base.md` dosyasındadır. Bu adım ekran yerleşimlerine dokunmaz; tema ve ortak widget'lar değiştiği için tüm ekranların rengi, yazısı, kart ve düğme biçimi kendiliğinden yenilenir.

## 1. Yazı Tipi

Yazı tipi Poppins yerine **Plus Jakarta Sans** olur (SIL Open Font License).

- Hazır dosyalar (repoda bulunur, üretilmez): `assets/fonts/PlusJakartaSans-Regular.ttf`, `-Medium.ttf`, `-SemiBold.ttf`, `-Bold.ttf`, `-ExtraBold.ttf` ve lisansı `assets/fonts/OFL-PlusJakartaSans.txt`.
- `assets/fonts/Poppins-*.ttf` dosyaları ve `assets/fonts/OFL.txt` silinir.
- `pubspec.yaml` içindeki `fonts:` bölümü şu hâle gelir (diğer satırlar korunur):

```yaml
  fonts:
    - family: PlusJakartaSans
      fonts:
        - asset: assets/fonts/PlusJakartaSans-Regular.ttf
        - asset: assets/fonts/PlusJakartaSans-Medium.ttf
          weight: 500
        - asset: assets/fonts/PlusJakartaSans-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/PlusJakartaSans-Bold.ttf
          weight: 700
        - asset: assets/fonts/PlusJakartaSans-ExtraBold.ttf
          weight: 800
```

## 2. Renkler (`lib/core/theme/app_colors.dart`)

`AppColors` sınıfı bu tabloyla **baştan yazılır**. Eski sabitler (`brandRose`, `brandYellow`, `heroStart`, `heroEnd` ve eski açık/koyu renkler) kaldırılır. Kodda kaldırılan bir sabiti kullanan yer kalırsa bu dokümandaki karşılığına çevrilir.

| Sabit | Açık tema | Koyu tema | Kullanım |
|---|---|---|---|
| `brandOrange` | `#E2551B` | aynı | `ColorScheme` tohum rengi, süs öğeleri (yazı zemini olarak kullanılmaz) |
| `lightPrimary` / `darkPrimary` | `#C9470F` | `#E8784B` | Ana düğmeler, seçili öğeler, karşılama kartı zemini (açık tema) |
| `lightOnPrimary` / `darkOnPrimary` | `#FFFFFF` | `#1E1916` | Ana renk üzerindeki yazı |
| `lightPrimaryContainer` / `darkPrimaryContainer` | `#FFE7D6` | `#45342B` | İkon rozeti zemini, vurgu kutuları |
| `lightOnPrimaryContainer` / `darkOnPrimaryContainer` | `#B4440F` | `#F0A07A` | Rozet ikonu, bağlantı ve "Tümü" yazıları |
| `lightBackground` / `darkBackground` | `#FBF6EF` | `#262624` | Sayfa zemini (`scaffoldBackgroundColor`, `surface`) |
| `lightCard` / `darkCard` | `#FFFFFF` | `#30302E` | Kart, metin alanı, alt menü zemini |
| `lightChip` / `darkChip` | `#F4ECE1` | `#3A3936` | Seçili olmayan etiketler, segmentli seçicinin zemini (`surfaceContainerHigh`) |
| `lightOutline` / `darkOutline` | `#EFE4D6` | `#3F3E3B` | Kart içi ayraçlar, kenarlıklar (`outlineVariant`) |
| `lightText` / `darkText` | `#1E1916` | `#F5F4EE` | Ana yazı (`onSurface`) |
| `lightMutedText` / `darkMutedText` | `#5E554C` | `#B3B0A6` | İkincil yazı (`onSurfaceVariant`) |
| `heroDark` | — | `#3A2A22` | Karşılama kartı zemini (koyu tema) |
| `heroDarkBorder` | — | `#5A3E30` | Karşılama kartı kenarlığı (koyu tema) |
| `cardShadow` | `#78481E`, `alpha: 0.12` | — | Açık temada kart gölgesi |

### 2.1 Kül renkleri (`KulPalette`)

Aynı dosyada `abstract final class KulPalette`. Maskotun renkleri iki temada da aynıdır:

| Sabit | Renk | | Sabit | Renk |
|---|---|---|---|---|
| `body` | `#4A3A31` | | `beak` | `#E2551B` |
| `wing` | `#3E2F27` | | `brow` | `#2A1F1A` |
| `belly` | `#F4E4CF` | | `cheek` | `#F28B6B` |
| `feather` | `#D9C2A5` | | `glass` | `#E6F4FF` |
| `eyeWhite` | `#FFFFFF` | | `zLight` / `zDark` | `#6E5F53` / `#B3B0A6` |
| `iris` | `#F5A524` | | `pupil` | `#1E1916` |

Hale (Kül'ün arkasındaki daire) renkleri, ruh hâline göre: `calm` `#DDF3E8`, `scan` `#FFE7D6`, `alert` `#FFF0C7`, `alarm` `#FFDCD8`, `happy` `#FFE7D6`, `sleepy` `#EFE7DD`. Koyu temada aynı renkler `alpha: 0.16` ile kullanılır. Fonksiyon: `static Color halo(KulMood mood, Brightness brightness)`.

## 3. Risk Renkleri (`lib/core/theme/risk_colors.dart`)

`RiskColors` altı alana çıkar: `low`, `medium`, `high` (yazı, ikon, halka) ve `lowContainer`, `mediumContainer`, `highContainer` (etiket ve kutu zemini). `copyWith` ve `lerp` altı alanı da kapsar.

| | `low` | `medium` | `high` | `lowContainer` | `mediumContainer` | `highContainer` |
|---|---|---|---|---|---|---|
| `RiskColors.light` | `#11643F` | `#7A5200` | `#A3231B` | `#DDF3E8` | `#FFF0C7` | `#FFDCD8` |
| `RiskColors.dark` | `#6FD49E` | `#F3C04F` | `#FF8A7A` | `#1F3B2D` | `#3D3218` | `#4A2420` |

Aynı dosyaya iki üst düzey fonksiyon eklenir (`riskLevelColor` aynen kalır):

```dart
Color riskLevelContainerColor(BuildContext context, RiskLevel level)
String riskLevelSymbol(RiskLevel level) // low → '●', medium → '▲', high → '■'
```

## 4. Hareket Ayarı (`lib/core/theme/motion.dart`)

```dart
abstract final class Motion {
  /// Testlerde sonsuz tekrar eden animasyonları kapatmak için.
  static bool debugDisableLoops = false;

  /// Tek seferlik animasyonlar (giriş, halka dolması) için.
  static bool enabled(BuildContext context) =>
      !MediaQuery.of(context).disableAnimations;

  /// Sürekli tekrar eden animasyonlar (Kül'ün süzülmesi, nabız) için.
  static bool loopsEnabled(BuildContext context) =>
      enabled(context) && !debugDisableLoops;
}
```

`test/flutter_test_config.dart` dosyası oluşturulur. Flutter bu dosyayı tüm testlerden önce kendiliğinden çalıştırır:

```dart
import 'dart:async';
import 'package:kulyutmaz/core/theme/motion.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  Motion.debugDisableLoops = true;
  await testMain();
}
```

Böylece testlerdeki `pumpAndSettle` sonsuz animasyon yüzünden zaman aşımına uğramaz. (Paket adı `pubspec.yaml`'daki `name` değeridir; farklıysa ona göre yazılır.)

## 5. Tema (`lib/core/theme/app_theme.dart`)

`AppTheme.light` ve `AppTheme.dark` aynı yardımcı metotla kurulur. `pdd/tasarim.md` Bölüm 6'daki yapı korunur, şu değerler değişir:

- `fontFamily: 'PlusJakartaSans'`.
- `colorScheme`: `ColorScheme.fromSeed(seedColor: AppColors.brandOrange, brightness: ...)` sonucu `copyWith` ile Bölüm 2'deki `primary`, `onPrimary`, `primaryContainer`, `onPrimaryContainer`, `surface` (zemin), `onSurface`, `onSurfaceVariant`, `outlineVariant`, `surfaceContainerHigh` (chip rengi) değerlerini alır.
- `extensions: [RiskColors.light]` / `[RiskColors.dark]`.
- `textTheme`: temel tema `textTheme`'i şu kalınlıklarla `copyWith` edilir: `headlineLarge`, `headlineMedium`, `headlineSmall` → `w800`, `letterSpacing: -0.4`; `titleLarge` → `w800`; `titleMedium` → `w700`; `labelLarge` → `w700`. Diğerleri aynı kalır.

| Bileşen | Ayar |
|---|---|
| `appBarTheme` | Zemin rengi, `elevation: 0`, `scrolledUnderElevation: 0`, `surfaceTintColor: Colors.transparent`, `centerTitle: false`, başlık 19 punto `w800` |
| `cardTheme` | Kart rengi, `margin: EdgeInsets.zero`, `clipBehavior: Clip.antiAlias`, kenar yuvarlaklığı 24. Açık tema: `elevation: 2`, `shadowColor: AppColors.cardShadow`, kenarlık yok. Koyu tema: `elevation: 0`, kenarlık `outlineVariant` (1 piksel) |
| `filledButtonTheme` | `minimumSize: Size(64, 54)`, `shape: StadiumBorder()`, yazı 16 punto `w700`. Genişlik temada verilmez (`LoadingButton` kendi genişliğini verir) |
| `outlinedButtonTheme` | `minimumSize: Size(64, 54)`, `StadiumBorder`, kenarlık `outlineVariant` (1.5 piksel), zemin kart rengi, yazı `onSurface`, 16 punto `w700` |
| `textButtonTheme` | `StadiumBorder`, yazı `w700` |
| `inputDecorationTheme` | `filled: true`, dolgu kart rengi, kenar yuvarlaklığı 18; `enabledBorder` `outlineVariant` 1.5 piksel, `focusedBorder` `primary` 2 piksel, `errorBorder` `colorScheme.error`; `contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 18)` |
| `listTileTheme` | `contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4)`, kenar yuvarlaklığı 24 |
| `chipTheme` | `shape: StadiumBorder()`, kenarlık `outlineVariant`, seçiliyken zemin `onSurface` ve yazı `surface` |
| `segmentedButtonTheme` | Kenar yuvarlaklığı 16, seçili parça zemini kart rengi, seçili olmayan zemin `surfaceContainerHigh` |
| `switchTheme` | Seçiliyken iz `primary`, düğme beyaz; seçili değilken iz `surfaceContainerHigh`, kenarlık yok |
| `snackBarTheme` | `floating`, kenar yuvarlaklığı 16 |
| `dialogTheme` | Kenar yuvarlaklığı 28 |
| `bottomSheetTheme` | Üst köşeler 28, `showDragHandle: true` |

## 6. Yeni Ortak Widget'lar

### 6.1 `KulMascot` (`lib/widgets/kul_mascot.dart`)

`enum KulMood { calm, scan, alert, alarm, happy, sleepy }` aynı dosyadadır (`KulPalette.halo` bu enum'u kullandığı için `app_colors.dart` bu dosyayı içe aktarır).

`KulMascot` bir `StatefulWidget`'tır. Parametreler: `KulMood mood` (zorunlu), `double size` (varsayılan 120), `bool showHalo` (varsayılan `true`), `String? semanticLabel`.

**Çizim:** `CustomPaint` + `_KulPainter extends CustomPainter`. Tüm koordinatlar 120×120'lik bir çizim alanındadır; `canvas.scale(size.width / 120)` ile ölçeklenir. Kenar düz çizgiler `strokeCap: StrokeCap.round`. Çizim sırası:

| # | Parça | Geometri (120×120) | Renk |
|---|---|---|---|
| 1 | Hale (`showHalo`) | Daire, merkez (60, 62), yarıçap 54 | `KulPalette.halo(mood, brightness)` |
| 2 | Kulaklar | Üçgen (30,30)–(36,12)–(46,26) ve (90,30)–(84,12)–(74,26) | `wing` |
| 3 | Gövde | `M60 20 C34 20 22 40 22 64 C22 92 38 108 60 108 C82 108 98 92 98 64 C98 40 86 20 60 20 Z` | `body` |
| 4 | Göğüs | `M60 58 C44 58 36 72 36 86 C36 100 46 106 60 106 C74 106 84 100 84 86 C84 72 76 58 60 58 Z` | `belly` |
| 5 | Tüy çizgileri | Kırık çizgiler (50,80)–(54,84)–(58,80); (62,80)–(66,84)–(70,80); (54,92)–(58,96)–(62,92); (58,92)–(62,96)–(66,92), kalınlık 2 | `feather` |
| 6 | Kanatlar | `M24 66 C14 74 16 90 28 96 C30 86 30 76 24 66 Z` ve `M96 66 C106 74 104 90 92 96 C90 86 90 76 96 66 Z` | `wing` |
| 7 | Gözler | Bölüm 6.1.1 | |
| 8 | Kaşlar | `alert`: düz çizgiler (30,36)–(54,42) ve (90,36)–(66,42). `alarm`: eğriler `M30 30 Q42 24 54 32` ve `M90 30 Q78 24 66 32`. Kalınlık 5 | `brow` |
| 9 | Gaga | Eşkenar dörtgen (60,60)–(54,68)–(60,76)–(66,68) | `beak` |
| 10 | Ayaklar | Çizgiler (48,107)–(46,113), (52,107)–(52,113), (68,107)–(68,113), (72,107)–(74,113), kalınlık 3 | `beak` |
| 11 | Büyüteç (`scan`) | Daire (98,84) r 12: dolgu `glass` `alpha: 0.55`, kenar `brow` 4 piksel. Sap çizgi (89,93)–(80,104), kalınlık 6, `brow` | |

#### 6.1.1 Gözler

- **`calm`, `scan`, `alert`, `alarm` (açık göz):** Beyaz daireler (43,50) ve (77,50), yarıçap 16 (`alarm`'da 18). Bakış kayması `dx`: `scan` +4, `alert` −3, diğerleri 0. İris: (43+dx, 51) ve (77+dx, 51), r 9, `iris`. Göz bebeği aynı merkezde r 4.5, `pupil`. Parıltı: (46+dx, 47) ve (80+dx, 47), r 2, beyaz.
- **`happy`:** Gülen gözler `M33 52 Q43 40 53 52` ve `M67 52 Q77 40 87 52` (beyaz, kalınlık 5). Yanaklar: (34,62) ve (86,62), r 5, `cheek` `alpha: 0.7`.
- **`sleepy`:** Kapalı gözler `M33 52 Q43 58 53 52` ve `M67 52 Q77 58 87 52` (`belly`, kalınlık 4). (92, 30) noktasında 14 punto kalın "z" harfi (`TextPainter`, açık temada `zLight`, koyu temada `zDark`).

#### 6.1.2 Hareket

Sürekli animasyonlar yalnızca `Motion.loopsEnabled(context)` doğruyken çalışır; değilse Kül duruk çizilir (göz açık, yer değiştirme 0). İki `AnimationController` vardır ve ikisi de `dispose` edilir: **hareket denetleyicisi** (süzülme ya da titreme; süresi ruh hâline göre 3200 ms veya 500 ms) ve **kırpma denetleyicisi** (4500 ms). `didChangeDependencies` ve `didUpdateWidget` içinde ayar veya ruh hâli değişirse süre güncellenir, animasyon başlatılır ya da durdurulur.

| Hareket | Ruh hâli | Ayrıntı |
|---|---|---|
| Süzülme | `alarm` dışındaki tümü | 3200 ms, `repeat(reverse: true)`, `Curves.easeInOut`; dikeyde 0 → −4 birim. Kaydırma çizimin içinde (`canvas.translate`) yapılır, widget ağacı her karede yeniden kurulmaz |
| Titreme | `alarm` | 500 ms, `repeat(reverse: true)`; (60, 110) noktası çevresinde −4° → +4° dönme (`canvas.rotate`) |
| Göz kırpma | Açık gözlü hâller | Kırpma denetleyicisi `repeat()` ile döner. Değer 0.92–1.0 arasındayken göz kapağı inip kalkar: her gözün üstüne `body` renginde, göz dairesiyle kırpılmış (`clipPath`) bir dikdörtgen çizilir; yüksekliği `sin` eğrisiyle 0 → göz çapı → 0 olur |
| "z" | `sleepy` | Süzülme değeriyle "z" harfi sağ üste 8 ve 14 birim kayar, saydamlığı 1 → 0 olur |

`_KulPainter`, `shouldRepaint` içinde `mood`, `showHalo`, `brightness` ve animasyon değerlerini karşılaştırır. Denetleyici `CustomPaint(painter: ..., )` için `repaint:` parametresiyle (`Listenable.merge`) verilir; böylece her karede widget ağacı yeniden kurulmaz.

**Erişilebilirlik:** `Semantics(image: true, label: semanticLabel ?? _defaultLabel(mood))`. Varsayılan etiketler: `calm` `Kül sakin`, `scan` `Kül mesajı inceliyor`, `alert` `Kül şüphelendi`, `alarm` `Kül alarm veriyor`, `happy` `Kül mutlu`, `sleepy` `Kül uyuyor`.

### 6.2 `RiskScoreRing` (`lib/widgets/risk_score_ring.dart`)

Parametreler: `int score` (0–100), `RiskLevel level`, `double size` (varsayılan 180).

- `CustomPainter` ile iki yay: arka iz tam daire (`riskLevelContainerColor`), ön yay `riskLevelColor`, kalınlık `size × 0.14`, uçlar yuvarlak, saat 12 yönünden başlayıp saat yönünde `score / 100` kadar döner.
- Halkanın içi kart renginde dolu bir dairedir (yarıçap: dış yarıçap − kalınlık). Ortada `Column`: puan (`size × 0.28` punto, `w800`, `onSurface`) ve altında `/100` (`size × 0.08` punto, `w600`, `onSurfaceVariant`).
- Animasyon: `TweenAnimationBuilder<double>` 0 → `score`, 1300 ms, `Curves.easeOutCubic`. Yay ve ortadaki sayı birlikte artar (sayı `value.round()`). `Motion.enabled(context)` yanlışsa süre `Duration.zero`.
- `Semantics(label: 'Risk puanı $score / 100')`, içi `ExcludeSemantics`.

### 6.3 `FadeSlideIn` (`lib/widgets/fade_slide_in.dart`)

Parametreler: `Widget child`, `int index` (varsayılan 0). İlk çizimde bir kez çalışır: `index × 70` ms bekler (en çok 5 adım), 550 ms boyunca saydamlık 0 → 1 ve dikey kayma 14 → 0 piksel (`Curves.easeOutCubic`). `Motion.enabled` yanlışsa çocuğu doğrudan gösterir. `dispose`'da zamanlayıcı ve denetleyici kapatılır; widget kaldırılmışsa (`mounted` yanlış) animasyon başlatılmaz.

### 6.4 `KulBubble` (`lib/widgets/kul_bubble.dart`)

Kül'ün konuşma balonu. Parametreler: `String text`, `KulMood mood`, `double mascotSize` (varsayılan 96).

`Row(crossAxisAlignment: end)`: `KulMascot(mood, size: mascotSize, showHalo: false)`, 10 piksel boşluk, `Flexible` içinde balon. Balon: kart rengi zemin, köşeler 18-18-18-4 (sol alt sivri), iç boşluk yatay 14 dikey 12, açık temada kart gölgesi; yazı `bodyMedium` `w600`. Balonun alt kenarı Kül'ün yüksekliğinin %20'si kadar yukarıdadır (`Padding(bottom: mascotSize × 0.2)`).

### 6.5 `PulseDot` (`lib/widgets/pulse_dot.dart`)

Parametreler: `Color color`, `double size` (varsayılan 10). Dolu daire; çevresinde 2000 ms'de bir büyüyüp kaybolan halka (`BoxShadow` yayılma 0 → 8, saydamlık 0.45 → 0). Yalnızca `Motion.loopsEnabled` doğruyken tekrar eder. Ekranda canlı bir durumu (koruma açık, yeni uyarı) gösterir.

## 7. Değişen Ortak Widget'lar

| Widget | Yeni görünüm |
|---|---|
| `RiskLevelChip` | Hap biçimi (kenar yuvarlaklığı 999), iç boşluk yatay 12 dikey 6. Zemin `riskLevelContainerColor`, yazı `'${riskLevelSymbol(level)} ${level.label}'` (`labelLarge`, `w800`, `riskLevelColor`) |
| `ScoreBadge` | `CircleAvatar` yerine `Container`: en az 52×34, kenar yuvarlaklığı 12, zemin `riskLevelContainerColor`, ortada `'${riskLevelSymbol(level)} $score'` (14 punto `w800`, `riskLevelColor`). `Semantics(label: 'Risk puanı $score, ${level.label}')` |
| `StatusChip` | Hap biçimi, iç boşluk yatay 10 dikey 5, zemin `riskLevelContainerColor(context, tone)`, yazı `labelMedium` `w800` `riskLevelColor(context, tone)` |
| `IconBadge` | 44×44, kenar yuvarlaklığı 14 (aynı). İsteğe bağlı yeni parametreler `Color? background`, `Color? foreground` (verilmezse `primaryContainer` / `onPrimaryContainer`) |
| `HeroCard` | Renk geçişi kaldırılır. Kenar yuvarlaklığı 28, iç boşluk 20, `clipBehavior: Clip.antiAlias`. Zemin: açık temada `colorScheme.primary`, koyu temada `AppColors.heroDark` ve 1 piksel `AppColors.heroDarkBorder` kenarlık. `Stack` ile sağ üst köşede süs dairesi: 190×190, sağdan −40 ve üstten −40, beyaz `alpha: 0.12`. İçindeki yazı ve ikonlar beyazdır (`DefaultTextStyle`, `IconTheme`). İsteğe bağlı yeni parametre `Widget? trailing`: verilirse sağ alt köşeye (`Positioned(right: 4, bottom: -6)`) yerleştirilir ve yazı alanının sağına `trailing` için 120 piksel boşluk bırakılır |
| `LoadingButton` | Değişmez (yükleniyorken `CircularProgressIndicator` kalır) |
| `LoadingView` | Kullanılmayan `message` parametresi kaldırılır. Ortada `Column`: `KulMascot(mood: KulMood.scan, size: 96)`, 16 piksel boşluk, 120 piksel genişliğinde, 6 piksel yüksekliğinde, köşeleri yuvarlak `LinearProgressIndicator`. `Semantics(label: 'Yükleniyor')` |
| `ErrorView` | `KulMascot(mood: KulMood.alert, size: 96)`, 16 piksel, mesaj (`bodyLarge`, ortalanmış), 16 piksel, `Tekrar dene` (`FilledButton`). Mesaj ve düğme davranışı aynı |
| `EmptyView` | `icon` parametresi kaldırılır; ikon yerine `KulMascot(mood: KulMood.sleepy, size: 96)`, 16 piksel, mesaj (`bodyLarge`, `onSurfaceVariant`, ortalanmış). `EmptyView`'u `icon:` ile çağıran her yerden bu parametre silinir |

`EmptyView` ve `ErrorView` içeriği dikeyde ortalanır ve kaydırılabilirdir (kısa ekranlarda taşmaz).

## 8. Android Açılış Rengi

`android/app/src/main/res/values/colors.xml` içindeki `splash_background` `#FBF6EF`, `values-night/colors.xml` içindeki `#262624` olur. Logo ve diğer açılış dosyaları değişmez.

### 8.1 Logo, uygulama ikonu ve bildirim ikonu

Logo ve ikonlar Kül'e göre yeniden çizilmiştir: sol üstten sağ alta `#F6894A` → `#D23F0E` turuncu renk geçişli zemin üzerinde kaşları çatık, uyanık Kül'ün yakın plan yüzü. Bildirim ikonu Kül'ün beyaz silüetidir. Dosyalar **hazırdır** ve aynı adlarla eskilerinin yerine konmuştur; kodda değişiklik gerekmez:

- `assets/branding/logo.png` (512×512), `logo.svg`, `launcher_foreground.svg`, `launcher_background.svg`, `notification_icon.svg` (beyaz, şeffaf zemin)
- `assets/branding/android/` ve `android/app/src/main/res/` altındaki `mipmap-*/ic_launcher*.png`, `drawable-*/ic_notification.png`
- `android/app/src/main/res/drawable-nodpi/splash_logo.png`

`mipmap-anydpi-v26/ic_launcher.xml` ve `AndroidManifest.xml` değişmez. Telefonda eski ikon görünmeye devam ederse uygulama kaldırılıp yeniden yüklenir (başlatıcı ikonu önbellekte tutar).

## 9. Testler

| Dosya | Senaryolar |
|---|---|
| `test/theme_test.dart` | Güncellenir: iki temada `fontFamily` `PlusJakartaSans`; `primary` değerleri Bölüm 2'deki gibi (`#C9470F`, `#E8784B`); zemin `#FBF6EF` ve `#262624`; `extension<RiskColors>()` açıkta `RiskColors.light`, koyuda `RiskColors.dark` |
| `test/risk_colors_test.dart` | Güncellenir: `riskLevelColor` ve `riskLevelContainerColor` iki temada üç seviye için Bölüm 3'teki renkler; `riskLevelSymbol` üç seviye için ● ▲ ■ |
| `test/kul_mascot_test.dart` | Altı ruh hâlinin her biri hatasız çizilir ve varsayılan anlam etiketini taşır; `semanticLabel` verilince o etiket kullanılır; `Motion.debugDisableLoops` açıkken `pumpAndSettle` zaman aşımına uğramaz |
| `test/risk_score_ring_test.dart` | `pumpAndSettle` sonrası ortada puan yazar (ör. 88); anlam etiketi `Risk puanı 88 / 100`; `MediaQuery(disableAnimations: true)` altında ilk karede puan son değerindedir |
| `test/fade_slide_in_test.dart` | Animasyon bitince çocuk tam görünür (`Opacity` 1); widget animasyon bitmeden kaldırılınca hata oluşmaz |

Var olan testler geçmeye devam eder (`pdd/tasarim-2/base.md` Bölüm 2'deki bulucu uyarlaması dışında test değiştirilmez).

## 10. Kabul Kriterleri

- `flutter analyze` hata ve uyarı vermez, `flutter test` tüm testleri geçer.
- Tüm ekranlarda yazı tipi Plus Jakarta Sans'tır; Türkçe harfler (ğ, ş, ı, İ) düzgün görünür.
- Açık tema krem zeminli, koyu tema sıcak grafittir; koyu temada lacivert ton kalmamıştır.
- Düğmeler hap biçimli, kartlar 24 piksel yuvarlak köşelidir; açık temada kartların altında yumuşak gölge vardır.
- Yükleniyor, hata ve boş durumlarında Kül görünür; boşta uyur, hatada şüphelenir, yüklenirken büyüteçle bakar ve göz kırpar.
- Risk etiketleri ve puan rozetleri sembollüdür (● ▲ ■).
- Telefonun "Animasyonları kaldır" ayarı açıkken Kül hareket etmez.
