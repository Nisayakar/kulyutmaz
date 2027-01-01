# Adım T2.2 – Kullanıcı Akışı Ekranları

Genel kurallar `pdd/tasarim-2/base.md`, widget'lar `pdd/tasarim-2/01-tema-ve-maskot.md` dosyasındadır. Bu adımda yalnızca aşağıda adı geçen ekran ve widget'ların **görünümü** değişir. Her ekranın veri kaynağı, durumları (yükleniyor, hata, boş), düğmelerin yaptığı işler ve SnackBar metinleri ilgili modül dokümanındaki gibi kalır. Yeni metinler bu dokümanda tırnak içinde verilmiştir; yazılmayan metin değişmez.

## 0. Ortak Kurallar

- Ekran kenar boşluğu yatayda **20** piksel (önceden 16). Kartlar arasında 12 piksel.
- Bölüm başlıkları `titleMedium` `w800`. Bir başlığın sağında "Tümü" bağlantısı varsa `TextButton` (`onPrimaryContainer` rengi) olarak durur.
- Liste ekranlarında ilk 6 öğe `FadeSlideIn(index: i)` ile sırayla gelir; 6'dan sonrakiler doğrudan gösterilir.
- Kart içinde birden fazla satır varsa satırlar tek bir `Card` içinde, aralarında `Divider(height: 1)` ile durur.

## 1. Ortak Parçalar

### 1.1 `formatHomeDate` (`lib/core/utils/date_formatter.dart`)

`String formatHomeDate(DateTime date)` → `'Cumartesi, 26 Aralık'` biçimi. Gün ve ay adları dosyadaki iki sabit listeden alınır (`intl` yerel verisi gerekmez):

- Günler (`weekday` 1–7): `Pazartesi, Salı, Çarşamba, Perşembe, Cuma, Cumartesi, Pazar`
- Aylar (1–12): `Ocak, Şubat, Mart, Nisan, Mayıs, Haziran, Temmuz, Ağustos, Eylül, Ekim, Kasım, Aralık`

### 1.2 `String initialsOf(String fullName)` (aynı klasörde `lib/core/utils/name_utils.dart`)

Boşluklara göre ayrılan ilk ve son kelimenin baş harfleri, Türkçe büyük harfle (`i` → `İ`). Tek kelimede yalnızca ilk harf; boş metinde `'?'`.

### 1.3 `RoundIconButton` (`lib/widgets/round_icon_button.dart`)

48×48 yuvarlak düğme: zemin kart rengi, açık temada kart gölgesi, ortada 22 boyutlu ikon (`onSurface`). Parametreler: `IconData icon`, `String tooltip`, `VoidCallback? onPressed`, `Widget? badge` (sağ üst köşede `Positioned(top: 4, right: 4)`). İçeride `IconButton` kullanılır; `tooltip` aynı zamanda erişilebilirlik etiketidir.

### 1.3.1 Küçük ortak parçalar

| Parça | Dosya | Görevi |
|---|---|---|
| `DecorCircle` | `lib/widgets/decor_circle.dart` | `double size`, `Color color` alır; arka plan süsü olarak dolu daire. `IgnorePointer` ve `ExcludeSemantics` içindedir |
| `MessageBubbleCard` | `lib/widgets/message_bubble_card.dart` | `Widget child` alır; sohbet balonu biçimli kart (köşeler sol üst 6, diğerleri 20, iç boşluk 16). Mesaj metinlerinin gösterildiği her yerde kullanılır |

### 1.4 `UserBottomNav` (`lib/widgets/user_bottom_nav.dart`)

Yalnızca `user` rolünün dört ekranında görünen alt menü. `enum UserTab { home, history, feed, family }` aynı dosyadadır. `ConsumerWidget`, parametre `UserTab current`.

- **Görünüm:** ekranın altından 14 piksel yukarıda, yanlardan 14 piksel içeride yüzen kutu: yükseklik 72, kenar yuvarlaklığı 26, zemin kart rengi, gölge (açık tema) veya `outlineVariant` kenarlık (koyu tema). `SafeArea(top: false)` içindedir.
- **Öğeler** (soldan sağa, eşit aralıklı):

| Öğe | İkon (seçili / değil) | Etiket | Yol |
|---|---|---|---|
| `home` | `Icons.home_rounded` / `Icons.home_outlined` | `Ana sayfa` | `/home` |
| `history` | `Icons.history_rounded` / `Icons.history` | `Geçmiş` | `/home/history` |
| ortada | `Icons.document_scanner_outlined` (26, beyaz) | — | `/home/analyze` |
| `feed` | `Icons.shield_rounded` / `Icons.shield_outlined` | `Akış` | `/home/feed` |
| `family` | `Icons.family_restroom` | `Ailem` | `/home/family` |

- Sıradan öğe: en az 56×56 dokunma alanı, `Column`: ikon (22), 3 piksel, etiket (11 punto; seçiliyse `w800` ve `onPrimaryContainer`, değilse `w600` ve `onSurfaceVariant`), seçiliyse altında 4×4 `primary` nokta. `Semantics(selected: ...)`.
- Orta düğme: 60×60 daire, `primary` zemin, 4 piksel zemin renginde kenarlık, `primary` renkli gölge (`alpha: 0.4`, bulanıklık 22, aşağı 10). Kutunun üstünden 24 piksel taşar; taşan kısım dahil tamamı dokunulabilirdir (`Transform.translate` kullanılmaz, çünkü taşan kısım dokunuşu almaz). `tooltip` ve anlam etiketi `Mesaj analiz et`. Dokununca `context.push('/home/analyze')`.
- Seçili öğeye dokunulunca bir şey olmaz. Diğer öğelere dokunulunca önce ana sayfanın sayılarını tazelemek için `analysisHistoryProvider`, `recentVerifiedCountProvider`, `familyMembersProvider` ve `unreadNotificationCountProvider` geçersiz kılınır, sonra `context.go(yol)`.
- Alt menünün bulunduğu ekranlar içeriklerinin altına 110 piksel boşluk bırakır; böylece son öğe menünün altında kalmaz.

**Sekme koruyucusu (`UserTabGuard`, `lib/widgets/user_tab_guard.dart`):** `context.go` ile açılan sekmede ana sayfa yığında olmayabilir. Bu durumda (`ModalRoute.isFirst`):
- Telefonun geri tuşu uygulamadan çıkmaz, ana sayfaya döner (`PopScope(canPop: false)` → `context.go('/home')`).
- `pendingSharedTextProvider` veya `pendingResultIdProvider` dolarsa ana sayfaya geçilir; bekleyen işi Modül 03'teki gibi ana sayfa karşılar. Dinleme `ProviderScope.containerOf(context, listen: false).listen(...)` ile yapılır (üstte başka ekran açıkken de çalışsın diye) ve `dispose`'da kapatılır.

`UserBottomNav` kendi içinde `UserTabGuard` kullanır; böylece alt menüsü olan her sekme bu davranışı kendiliğinden alır.

Alt menü şu ekranlarda `Scaffold(extendBody: true, bottomNavigationBar: UserBottomNav(current: ...))` olarak verilir: `UserHomeScreen` (`home`), `AnalysisHistoryScreen` (`history`), `FeedScreen` yalnızca `basePath` `/home` iken (`feed`), `FamilyScreen` (`family`). Diğer rollerin ekranlarında alt menü yoktur.

## 2. Giriş Öncesi Ekranlar (Modül 01)

### 2.1 `AppBrandHeader`

`logoSize` parametresi kaldırılır; yerine `KulMood mood` (varsayılan `calm`) ve `double mascotSize` (varsayılan 120). Logo yerine `KulMascot(mood: mood, size: mascotSize)`. Altındaki uygulama adı (`headlineMedium` `w800`) ve alt başlık (`bodyMedium`, `onSurfaceVariant`) kalır. `AppLogo` widget'ı silinmez (Tespit nasıl çalışır? ekranında kullanılır).

### 2.2 Açılış (`SplashScreen`)

Ortada `AppBrandHeader(mood: KulMood.happy, mascotSize: 150)`, 32 piksel, ardından var olan `LoadingView` / `ErrorView`. Arka planda süs: sağ üstte 360×360 `primaryContainer` daire (sağdan −120, üstten −80) ve solda 220×220 `lightChip`/`darkChip` rengi daire (soldan −110, üstten 260). Süsler `IgnorePointer` ve `ExcludeSemantics` içindedir.

### 2.3 Giriş (`LoginScreen`)

- Arka plan süsü: üstte ortalı 420×420 `primaryContainer` daire, üstten −230.
- İçerik sırası: `KulMascot(calm, 140, showHalo: false)`, 14 piksel, `"Tekrar hoş geldin"` (`headlineMedium` `w800`, ortalı), 6 piksel, `"Kül nöbette. Kaldığın yerden devam et."` (`bodyLarge`, `onSurfaceVariant`, ortalı), 28 piksel, e-posta ve şifre alanları, `Şifremi unuttum`, 16 piksel, `Giriş yap` (`LoadingButton`), 8 piksel, `Hesabın yok mu? Kayıt ol` satırı.
- `AppBrandHeader` ve `Giriş yap` başlığı (`titleLarge`) bu ekrandan kaldırılır; düğmenin `Giriş yap` yazısı kalır.

### 2.4 Kayıt, e-posta doğrulama, şifre sıfırlama

| Ekran | En üste eklenen | Değişen |
|---|---|---|
| `RegisterScreen` | `KulMascot(happy, 104, showHalo: false)`, 12 piksel, `"Aramıza hoş geldin"` (`headlineSmall` `w800`, ortalı), 4 piksel, `"Birkaç bilgiyle hesabını oluştur."` (`bodyMedium`, `onSurfaceVariant`), 20 piksel | Alanlar ve düğmeler aynı sırada |
| `VerifyEmailScreen` | — | `Icons.mark_email_unread_outlined` yerine `KulMascot(happy, 110)` |
| `ForgotPasswordScreen` | — | İki aşamadaki açıklama metni düz yazı yerine `KulBubble(mood: KulMood.calm, mascotSize: 80, text: <aynı açıklama>)` olarak gösterilir |
| `SuspendedScreen` | — | Uyarı ikonu yerine `KulMascot(alert, 120)` |

## 3. `RoleHomeScaffold` (tüm roller)

Üst çubuk (`AppBar`) kaldırılır; ekran `SafeArea` içinde kaydırılabilir bir `ListView` olur (yatay 20, üst 14 piksel; alt boşluk `bottomNavigationBar` verilmişse 110, değilse 24). Veri durumundaki sıra:

1. **Başlık satırı** (`Row`, yükseklik en az 52):
   - `Expanded` `Column`: `formatHomeDate(DateTime.now())` (`bodySmall` `w600`, `onSurfaceVariant`) ve `Merhaba {ilk ad}` (`headlineSmall` `w800`; ilk ad `fullName`'in ilk kelimesi; tek satır, taşarsa `…`). Rol adı bu satırda gösterilmez. Erişilebilirlik için başlık `Semantics(header: true)` içindedir ve okunan metin `'$title. Merhaba {ilk ad}'`dir (`title` parametresi böylece korunur).
   - Çıkış düğmesi profil yüklenirken ve hatada da görünür (üst çubuk olmadığı için kullanıcı başka türlü çıkış yapamaz); zil ve profil düğmeleri yalnızca rol yüklendiyse görünür.
   - Rol yüklendiyse: `NotificationBellButton` (görünümü `RoundIconButton(icon: Icons.notifications_outlined)`; okunmamış sayısı `badge` olarak: 18 piksel yüksekliğinde hap, `primary` zemin, `onPrimary` 11 punto `w800` yazı, `unreadBadgeLabel(count)`), 8 piksel, **profil düğmesi** (48×48 daire, zemin `KulPalette.iris`, ortada `initialsOf(fullName)` 15 punto `w800` `KulPalette.pupil`; `tooltip` `Profil`, aynı yola gider), 8 piksel, **çıkış** `RoundIconButton(icon: Icons.logout, tooltip: 'Çıkış yap')` (aynı onay penceresi).
2. 16 piksel, **karşılama alanı:** `hero` parametresi verilmişse o widget; verilmemişse `HeroCard(trailing: KulMascot(calm, 120, showHalo: false))` içinde rol adı (`titleLarge` `w800`) ve şehir varsa `Icons.location_on_outlined` + şehir adı (beyaz, `alpha: 0.9`).
3. `children` (her birinden önce 12 piksel; her biri `FadeSlideIn(index: i + 1)` içinde).
4. 12 piksel, Modül 02'deki **Tespit nasıl çalışır?** kartı.

Yeni parametreler: `Widget? hero`, `Widget? bottomNavigationBar`. `title` ve `children` kalır. Yükleniyor ve hata durumları aynıdır (ekranın ortasında).

## 4. Kullanıcı Ana Sayfası (`UserHomeScreen`)

```
RoleHomeScaffold(
  title: 'Külyutmaz',
  hero: SmsProtectionCard(),
  bottomNavigationBar: UserBottomNav(current: UserTab.home),
  overlay: KulBuddy(basePath: '/home'),     // Modül 10 screen.md Bölüm 2
  showHowItWorks: false,                    // Tespit nasıl çalışır? ızgaradadır
  children: [
    RecentAnalysesSection(),
    HomeNavGrid(tiles: [
      MyReportsHomeTile(),                  // İhbarlarım
      FeedHomeCard(basePath: '/home'),      // Doğrulanmış dolandırıcılıklar
      FamilyHomeCard(),                     // Ailem
      HowItWorksHomeTile(),                 // Tespit nasıl çalışır?
    ]),
    GameHomeCard(basePath: '/home'),        // Modül 11 screen.md Bölüm 2
  ],
)
```

Bekleyen işlerin karşılanması (Modül 03 Bölüm 1.3) aynen kalır. `overlay: KulBuddy(...)` satırı Modül 10'da, `GameHomeCard` satırı Modül 11'de eklenir; bu adımda yazılmaz.

Ekranda **üç Kül** vardır ve her birinin bir görevi vardır: koruma kartında (korumanın durumu), oyun kartında (büyüteçli, sol altta), köşede (`KulBuddy`, `Kül'e sor`; varsayılan yeri sağ alt olduğu için oyun kartındaki Kül'le çakışmaz). Başka yerde Kül kullanılmaz; örneğin **Son kontroller**'in boş hâli Kül yerine ipucu kartıdır.

### 4.1 `SmsProtectionCard` → karşılama kartı

Sınıf ve dosya adı, `smsProtectionProvider` kullanımı, `enable()`/`disable()` çağrıları ve Modül 03 Bölüm 1.4'teki sonuç mesajları **aynen** kalır. Yalnızca görünüm `HeroCard` olur:

- **Yerleşim:** Üst kısımda `Row`: solda `Expanded` yazı sütunu (üst satır ve büyük metin), sağda Kül: koruma açıksa `KulMascot(calm, 112, showHalo: false)`, kapalıysa `KulMascot(sleepy, 112, showHalo: false)`. Koyu temada Kül'ün arkasında 130×130 `AppColors.heroDarkBorder` renkli daire bulunur. Düğme ve anahtar satırı bunun **altında**, kartın tam genişliğindedir (yazı sütununun yanına sığmıyordu). `HeroCard`'ın `trailing` parametresi bu kartta kullanılmaz.
- Üst satır: `PulseDot` (açıksa `RiskColors.dark.low`, kapalıysa beyaz `alpha: 0.6`; kapalıyken nabız atmaz), 8 piksel, `"SMS KORUMASI AÇIK"` / `"SMS KORUMASI KAPALI"` (12 punto `w800`, harf aralığı 0.7).
- 6 piksel, büyük metin (21 punto `w800`, beyaz): açıksa `"Gelen mesajlara ben bakıyorum."`, kapalıysa `"Koruma kapalı. Gelen SMS'ler taranmıyor."`.
- 14 piksel, `Row`: `Expanded(Align(centerLeft))` içinde **`Mesaj analiz et`** düğmesi (`FilledButton.icon`, `Icons.document_scanner_outlined`; açık temada zemin beyaz ve yazı `primary`, koyu temada zemin `primary` ve yazı `onPrimary`; yükseklik 46) → `context.push('/home/analyze')`; 8 piksel; `Switch` (değer, devre dışı olma ve `onChanged` önceki `SwitchListTile` ile aynı; anlam etiketi `Otomatik SMS koruması`). Açık temada anahtarın izi seçiliyken beyaz `alpha: 0.35`, düğmesi beyazdır (tema rengi kart zemini ile aynı olduğu için).
- Eski "Mesaj analiz et" kartı kaldırılır (yerini bu düğme ve alt menünün orta düğmesi alır).

### 4.2 Kartlar (`children`)

1. **Son kontroller** (`lib/screens/analysis/recent_analyses_section.dart`, `RecentAnalysesSection`, `ConsumerWidget`):
   - Başlık satırı: `"Son kontroller"` ve altında `analysisHistoryProvider` verisiyle `{n} analiz` ya da `Henüz analiz yok` (`bodySmall`); sağda `TextButton` `"Tümü"` → `context.push('/home/history')`.
   - 8 piksel, veri doluysa en yeni 3 kayıt tek `Card` içinde: her satır `ListTile` (`leading` 40×40 `IconBadge(icon: Icons.sms_outlined, background: surfaceContainerHigh, foreground: onSurfaceVariant)`, `title` mesaj tek satır `…`, `subtitle` `'${source.label} · ${formatDateTime(analyzedAt)}'`, `trailing` `ScoreBadge`) → `context.push('/home/result/$id')`.
   - Yüklenirken 3 satırlık gri iskelet (`surfaceContainerHigh`, 64 piksel yükseklik, köşe 16); hatada başlık satırı kalır, liste gösterilmez.
   - **Boş hâl:** `Card` içinde `InkWell` → `context.push('/home/analyze')`; iç boşluk yatay 16, dikey 12.
     - `Row`: `IconBadge(icon: Icons.manage_search_rounded)` (40×40), 12 piksel, `Expanded` metin `Henüz bir mesaja bakmadık. Şüphelendiğin ilk mesajı göster.` (`bodyMedium`, `onSurfaceVariant`, en fazla 2 satır), `Icons.chevron_right` (`onSurfaceVariant`).
     - Metin `AppStrings.recentChecksEmpty`; `Semantics(button: true)`.
2. **Kısayol ızgarası** (`HomeNavGrid`, iki sütun):

Dört kutu da `HomeNavTile`'dır (`tasarim-2/03-diger-ekranlar.md` Bölüm 1.2) ve `HomeNavGrid` içinde iki sütun hâlinde durur. Gidilen yollar, dönüşte geçersiz kılınan provider'lar ve yükleniyor ya da hata durumundaki alt yazılar ilgili modüllerdeki gibidir.

| Kutu | Sınıf / dosya | İkon | İkon zemini / rengi | Başlık | Alt yazı |
|---|---|---|---|---|---|
| İhbarlarım | `MyReportsHomeTile` (`lib/screens/report/my_reports_home_tile.dart`) | `Icons.flag_outlined` | `primaryContainer` / `primary` | `İhbarlarım` | `İhbarların, itirazların ve durumları` |
| Doğrulanmış dolandırıcılıklar | `FeedHomeCard` | `Icons.gpp_bad_outlined` | `riskLevelContainerColor(high)` / `riskLevelColor(high)` | `Doğrulanmış dolandırıcılıklar` | Modül 06'daki gibi (`recentVerifiedSubtitle`) |
| Ailem | `FamilyHomeCard` | `Icons.family_restroom` | `riskLevelContainerColor(low)` / `riskLevelColor(low)` | `Ailem` | Modül 08'deki gibi (`familyHomeSubtitle`) |
| Tespit nasıl çalışır? | `HowItWorksHomeTile` (`lib/screens/detection/how_it_works_home_tile.dart`) | `Icons.fact_check_outlined` | `surfaceContainerHigh` / `onSurface` | `Tespit nasıl çalışır?` | `Kuralları ve risk seviyelerini incele` |

`RoleHomeScaffold`'un `bool showHowItWorks = true` parametresi `true` iken listenin sonuna **Tespit nasıl çalışır?** kartı eklenir (analist ve admin ana sayfaları); kullanıcı ve aile üyesi ana sayfaları `false` verir.

3. **Oyun kartı** (`GameHomeCard`, son çocuk): görünümü ve davranışı `moduller/11-gece-nobeti/screen.md` Bölüm 2'dedir.

## 5. Mesaj Analizi (`AnalyzeScreen`)

- AppBar aynı (`Mesaj analizi`).
- İçerik sırası (`SingleChildScrollView`, 20 piksel):
  1. `KulBubble(mood: KulMood.scan, mascotSize: 100, text: "Mesajı buraya yapıştır, ben bir koklayayım.")`
  2. 12 piksel, var olan açıklama (`Şüpheli bulduğun SMS'i aşağıya yapıştır. Mesaj yalnızca cihazında incelenir.`, `bodySmall`).
  3. 12 piksel, **Mesaj** alanı (özellikleri aynı). Alana odaklanınca kenarlığın çevresinde 5 piksel `primary` `alpha: 0.12` halka belirir. Halka alanın kendi kenarlığıyla (özel bir `InputBorder`) çizilir; böylece sayaç ve hata yazısını sarmaz.
  4. Panodan yapıştır: sağa hizalı `TextButton` yerine `OutlinedButton.icon` (yükseklik 44, sola hizalı).
  5. 16 piksel, **"Kül neye bakar?"** kutusu: `primaryContainer` zemin, köşe 22, iç boşluk 14/16; başlık `"Kül neye bakar?"` (13 punto `w800`, `onPrimaryContainer`), 8 piksel, `Wrap` (aralık 6) içinde kart renginde hap etiketler: `"Kısa linkler"`, `"Aciliyet dili"`, `"Kurum taklidi"`, `"Para ya da kod isteği"`, `"Bilinen kampanyalar"`.
- `LoadingButton` (`Analiz et`) kaydırılan içerikten çıkarılıp ekranın altına sabitlenir: `Scaffold.bottomNavigationBar` içinde `SafeArea` ve `Padding(fromLTRB(20, 8, 20, 16))`. Klavye açıkken klavyenin üstünde durur. Davranışı aynı.

## 6. Analiz Sonucu (`AnalysisResultScreen`)

Durumlar ve veri aynıdır. Veri durumunda:

- `AppBar` zemini ve ekranın üst bölümü seviyenin kap rengidir (`riskLevelContainerColor`). Başlık `Analiz sonucu` kalır.
- **Özet bölümü** (eski özet kartının yerine; kart değil, `Container`: zemin kap rengi, alt köşeler 40, iç boşluk 20/8/20/24, `ListView`'un en üstünde kenar boşluksuz):
  1. `Row(mainAxisAlignment: center)`: `RiskScoreRing(score, level, size: 170)` (halkanın iç kısmında kart renginde bir daire bulunur; halkanın boş kısmı zeminle aynı renkte olduğu için aksi hâlde görünmezdi) ve `Transform.translate(offset: Offset(-24, 34))` içinde `KulMascot(size: 104, showHalo: false)`; ruh hâli `low` → `happy`, `medium` → `alert`, `high` → `alarm`.
  2. 10 piksel, `RiskLevelChip(level)`.
  3. 10 piksel, seviyenin öneri metni (Modül 03'teki üç metin; `titleMedium` `w800`, ortalı).
  4. 10 piksel, `'${source.label} · ${formatDateTime(analyzedAt)}'` (`bodySmall`, ortalı).
- Özet bölümünden sonraki her şey 20 piksel yatay boşlukla ve aynı sırayla gelir: doğrulanmış eşleşme kartı (Modül 06), ihbar bölümü (Modül 04), itiraz bölümü (Modül 05), `Neden bu sonuç?`, alan adları, `Mesaj`, kural seti sürümü.
- **Doğrulanmış eşleşme kartı:** kart zemini `riskLevelContainerColor(context, RiskLevel.high)`, ikon ve başlık `riskLevelColor(context, RiskLevel.high)`.
- **`İhbar Et` düğmesi:** tam genişlik, yükseklik 54, `FilledButton.icon` (aynı).
- **`RuleHitTile`:** `leading` 36×36, köşe 10 kutu: puan pozitifse `riskLevelContainerColor(high)` zemin ve `Icons.warning_amber_rounded` (`riskLevelColor(high)`), sıfır veya negatifse `lowContainer` ve `Icons.check_rounded`. Başlık `titleSmall` `w700`, alt yazı aynı. Puan sağda (`titleMedium` `w800`, renk kuralı aynı). Kartlar arası 8 piksel.
- **Mesaj kartı:** sohbet balonu biçimi: köşeler sol üst 6, diğerleri 20; `SelectableText` aynı.
- Kayıt yoksa `EmptyView` (aynı mesaj).

## 7. Son Analizler (`AnalysisHistoryScreen`)

AppBar, geçmişi temizle, yenileme ve satır içerikleri aynı. Satırlar yeni `ScoreBadge` ile; ilk 6 satır `FadeSlideIn`. `UserBottomNav(current: UserTab.history)` eklenir. Boş durum `EmptyView` (Kül uyur).

## 8. İhbar (Modül 04)

### 8.1 `ReportPreviewScreen`

İçerik ve sıra aynı. Ek olarak:
- Maskelenmiş mesajın gösterildiği kart sohbet balonu biçimindedir (Bölüm 6'daki Mesaj kartı gibi), sağ üstünde `ScoreBadge`.
- Gönder düğmesinin **hemen üstüne**, 16 piksel boşlukla `KulBubble(mood: KulMood.alert, mascotSize: 64, text: "İhbarın analistlere gider. Onaylanırsa akışa düşer ve herkesi korur.")`.

### 8.2 `MyReportsScreen`

Sekmeler (`TabBar`) hap biçimli segment görünümüne geçer: `TabBar` `indicator` olarak kart renginde, köşesi 999 bir `BoxDecoration`, `indicatorSize: TabBarIndicatorSize.tab`, `dividerColor: Colors.transparent`; `TabBar` zemini `surfaceContainerHigh`, köşe 999, dış boşluk 20/8. Kartlar ve durum etiketleri yeni `StatusChip` ile. İçerik ve davranış aynı.

## 9. Testler

| Dosya | Senaryolar |
|---|---|
| `test/home_date_test.dart` | `formatHomeDate(DateTime(2026, 12, 26))` → `Cumartesi, 26 Aralık`; Pazartesi ve Ocak için birer örnek |
| `test/name_utils_test.dart` | `initialsOf('Elif Kavurga')` → `EK`; `initialsOf('ilknur su ışık')` → `İI`; `initialsOf('Huri')` → `H`; boş metin → `?` |
| `test/user_bottom_nav_test.dart` | Beş dokunma hedefi vardır; `current` öğesi seçili olarak işaretlidir; orta düğmenin anlam etiketi `Mesaj analiz et`'tir |
| `test/recent_analyses_section_test.dart` | Kayıt yokken Kül balonu yerine ipucu kartı görünür, dokununca `/home/analyze`; 5 kayıt varken yalnızca 3 satır ve `5 analiz` yazısı görünür |
| `test/user_home_layout_test.dart` | `HomeNavGrid` içinde 4 `HomeNavTile` (İhbarlarım, Doğrulanmış dolandırıcılıklar, Ailem, Tespit nasıl çalışır?); ızgaranın dışında ayrı bir "Tespit nasıl çalışır?" kartı yok; oyun kartı son çocuk; her kutu doğru yola gider; `RoleHomeScaffold` varsayılan hâlinde "Tespit nasıl çalışır?" kartı hâlâ görünür (analist ve admin için) |

Var olan testler geçmeye devam eder (bulucu uyarlaması `base.md` Bölüm 2'deki kurala göre).

## 10. Kabul Kriterleri

- `flutter analyze` hata ve uyarı vermez, `flutter test` tüm testleri geçer.
- Açılış, giriş ve kayıt ekranlarında Kül görünür ve hareket eder.
- Kullanıcı ana sayfasında karşılama kartı korumanın durumunu gösterir; anahtar korumayı açıp kapatır ve Modül 03'teki tüm mesajlar aynı çıkar.
- Alt menüyle ana sayfa, geçmiş, akış ve Ailem arasında geçilir; orta düğme mesaj analizini açar; telefonun geri tuşu ana sayfaya döner.
- Analiz sonucunda halka puana kadar dolar; Kül seviyeye göre mutlu, şüpheli ya da alarmdadır.
- 360 dp genişlikte hiçbir ekranda taşma yoktur; iki temada da yazılar okunur.
