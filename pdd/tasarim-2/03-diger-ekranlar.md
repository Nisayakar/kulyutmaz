# Adım T2.3 – Akış, Aile, Hesap ve Ekip Ekranları

Genel kurallar `pdd/tasarim-2/base.md`, widget'lar `01-tema-ve-maskot.md`, ortak parçalar (`RoleHomeScaffold`, `UserBottomNav`, `RoundIconButton`, `initialsOf`) `02-kullanici-akisi.md` dosyasındadır. `02-kullanici-akisi.md` Bölüm 0'daki ortak kurallar bu adımda da geçerlidir. Ekranların veri kaynağı, durumları, düğmelerin yaptığı işler ve metinler ilgili modül dokümanındaki gibi kalır; yeni metinler tırnak içinde verilmiştir.

## 0. T2.2'den Kalan Düzeltmeler

1. **Koyu temada Kül:** Gövde rengi koyu zeminde kayboluyor. `_KulPainter`, koyu temada (`brightness == Brightness.dark`) kulakları, gövdeyi ve kanatları çizdikten sonra aynı yolları 2.5 birim kalınlığında `KulPalette.rimDark` (`#7A6253`, `app_colors.dart`'a eklenir) renkli bir kenar çizgisiyle bir kez daha çizer. Açık temada kenar çizgisi yoktur.
2. **Ana sayfa başlığı:** `Merhaba {ilk ad}` yazısı büyük yazı ölçeğinde kesilmesin diye `FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft)` içine alınır (tek satır kalır, sığmazsa küçülür).

3. **Mesaj analizi ekranında Temizle düğmesi** (`AnalyzeScreen`): `Panodan yapıştır` düğmesinin yanına, aynı satıra 10 piksel arayla `OutlinedButton.icon(icon: Icon(Icons.backspace_outlined), label: Text('Temizle'))` eklenir (iki düğme `Wrap` içinde, 360 dp ekranda sığmazsa alt satıra geçer). Mesaj alanı boşken veya analiz sürerken devre dışıdır (alanın değişimi `controller` dinlenerek izlenir). Dokununca alan boşaltılır ve alana odaklanılır; onay penceresi ve SnackBar yoktur.

`test/kul_mascot_test.dart`'a koyu temada altı ruh hâlinin de hatasız çizildiği senaryo eklenir. `test/analyze_clear_test.dart`: alan boşken `Temizle` devre dışıdır; metin yazılınca etkinleşir; dokununca alan boşalır.

## 1. Ortak Parçalar

### 1.1 `HeroCard` tonu

`HeroCard`'a isteğe bağlı `HeroTone tone` parametresi eklenir (`enum HeroTone { brand, ink }`, aynı dosyada; varsayılan `brand`). `brand` T2.1'deki görünümdür. `ink`: açık temada zemin `AppColors.lightText` (`#1E1916`), koyu temada `AppColors.heroDark` ve kenarlığı; süs dairesi ve beyaz yazı aynı. Tehlike anlatan kartlarda (kampanya özeti) kullanılır.

### 1.1.1 `HeroCard` süs boşluğu

`HeroCard`'a isteğe bağlı `double trailingSpace` (varsayılan 140) eklenir: `trailing` verildiğinde içeriğin sağında bırakılan genişlik. Aile ekranının sakin kartında 104, kampanya özet kartında 110 kullanılır (uzun kelimeler büyük yazıda ortadan bölünmesin diye).

### 1.1.2 Küçük yardımcılar

| Parça | Dosya | Görevi |
|---|---|---|
| `QuoteBox` | `lib/widgets/quote_box.dart` | Alıntılanan mesaj veya not için sohbet balonu kutusu: zemin `surfaceContainerHigh`, köşeler sol üst 6 diğerleri 16, iç boşluk 12 |
| `InitialsAvatar` | `lib/widgets/initials_avatar.dart` | `name`, `size` (44), `fontSize` (14), `background`, `foreground` alır; `initialsOf(name)` gösteren daire (varsayılan `primaryContainer` / `onPrimaryContainer`). Ad yanında yazdığı için `ExcludeSemantics` |
| `toTurkishUpperCase` | `lib/core/utils/turkish_case.dart` | Türkçe büyük harf (`i` → `İ`). `SectionTitle` başlıkları bununla büyütür; ekran okuyucu için `semanticsLabel` özgün metindir |
| `AdminRefreshList` | (var olan) | İsteğe bağlı `EdgeInsets padding` (varsayılan 16) ve `double spacing` (varsayılan 8) parametreleri eklenir; aile ve bildirim listeleri 20 piksel kenar ve 12 piksel aralık kullanır |

### 1.2 `HomeNavTile` (`lib/widgets/home_nav_tile.dart`)

Ana sayfalardaki kare kart. Parametreler: `IconData icon`, `String title`, `String? subtitle`, `VoidCallback onTap`, `Color? iconBackground`, `Color? iconForeground`.

`Card` içinde `InkWell`, iç boşluk 16, `Column` (sola hizalı, `mainAxisSize: min`): `IconBadge(icon, background, foreground)`, 12 piksel, `title` (`titleSmall` `w800`, en fazla 2 satır), 4 piksel, `subtitle` varsa (`bodySmall`, `onSurfaceVariant`, en fazla 3 satır, `…`). En az yükseklik 132. `Semantics(button: true)`.

İki sütunlu yerleşim için `HomeNavGrid` (aynı dosya): `List<Widget> tiles` alır; ikişerli `Row` (`IntrinsicHeight`, aralarında 12 piksel, her öğe `Expanded`) ve satırlar arasında 12 piksel. Tek sayıda öğe varsa sonuncusu tam genişlikte durur.

### 1.3 `notificationGroupLabel` (`lib/core/utils/date_formatter.dart`)

`String notificationGroupLabel(DateTime createdAt, DateTime now)`: aynı takvim günü → `"Bugün"`; dün → `"Dün"`; son 7 gün içinde → `"Bu hafta"`; daha eski → `"Daha eski"`. Karşılaştırma yerel saatle ve gün başlangıcına göre yapılır.

## 2. Doğrulanmış Akış (Modül 06)

### 2.1 `FeedScreen`

- AppBar ve sıralama menüsü aynı.
- Arama kutusu hap biçimindedir (kenar yuvarlaklığı 999, yükseklik 52).
- Kategori ve zaman çipleri tema görünümünü alır (seçili çip koyu zemin, açık yazı).
- `basePath` `/home` ise `UserBottomNav(current: UserTab.feed)` ve listenin altında 110 piksel boşluk (`02-kullanici-akisi.md` Bölüm 1.4). `/family` ise alt menü yoktur.
- İlk 6 kart `FadeSlideIn`.

### 2.2 `FeedCampaignCard`

İçerik ve sıra aynı; görünüm:
1. Üst satır: `ScoreBadge`, 12 piksel, `Expanded` başlık sütunu (`titleMedium` `w800`, kategori `bodySmall`), `StatusChip` (aynı).
2. Örnek mesaj, sohbet balonu biçiminde bir kutu içinde: zemin `surfaceContainerHigh`, köşeler sol üst 6 diğerleri 16, iç boşluk 12; metin `bodyMedium`, en fazla 3 satır.
3. Alt satır `Wrap` (yatay aralık 12, dikey 4): `Icons.link` (16) + alan adı, `Icons.flag_outlined` (16) + `'${uniqueReporterCount} kişi ihbar etti'`, `Icons.schedule` (16) + `formatDateTime(lastSeenAt)`. Hepsi `bodySmall` `w600` `onSurfaceVariant`. (Eski `... · Son görülme: ...` satırı bu üç parçaya bölünür; her parçanın anlam etiketi tam metindir: `Son görülme: {tarih}`.)

### 2.3 `FeedDetailScreen`

- **Özet kartı** yerine `HeroCard(tone: HeroTone.ink, trailing: KulMascot(alert, 116, showHalo: false))`: üst satır `StatusChip` ve `ScoreBadge` (`Wrap`, aralık 8); 12 piksel, kurum adı (`headlineSmall` `w800`, beyaz); kategori (beyaz `alpha: 0.85`); 10 piksel, doğrulama metni; 12 piksel, tarih satırları (`bodySmall`, beyaz `alpha: 0.85`). Kart içinde `StatusChip` ve `ScoreBadge` kendi renklerini korur.
- **Örnek mesaj:** kart yerine sohbet balonu (köşeler sol üst 6, diğerleri 20).
- **Sahte alan adı** kartı: zemin `riskLevelContainerColor(high)`.
- **Ne yapmalısın?** satırlarında onay ikonu yerine 28×28 numaralı daire (`primaryContainer` zemin, `onPrimaryContainer` 13 punto `w800` rakam).
- **Ailemi uyar** düğmesi (Modül 08) yükseklik 54, aynı yerde.

## 3. Aile (Modül 08)

### 3.1 `FamilyScreen` (`/home/family`)

- `UserBottomNav(current: UserTab.family)`, listenin altında 110 piksel.
- **Bilgi kartı** yerine `KulBubble(mood: KulMood.happy, mascotSize: 88, text: <aynı bilgi metni>)`.
- **Aile üyeleri:** `leading` `IconBadge` yerine 44×44 daire: `primaryContainer` zemin, `initialsOf(ad)` (`onPrimaryContainer`, 14 punto `w800`).
- **Davet kodları:** her kod ayrı bir kutu (kart yerine): zemin `primaryContainer`, köşe 24, iç boşluk 18:
  - `"DAVET KODUN"` (12 punto `w800`, harf aralığı 0.7, `onPrimaryContainer`); sağ üstte silme `IconButton` (aynı onay).
  - 6 piksel, kod: 30 punto `w800`, `fontFamily: 'monospace'`, `letterSpacing: 6`, `SelectableText`.
  - 4 piksel, `inviteExpiryText(...)` (`bodySmall`).
  - 12 piksel, süresi dolmamışsa `Row`: `Expanded(FilledButton.icon(Icons.share_outlined, 'Paylaş'))`, 10 piksel, `Expanded(OutlinedButton.icon(Icons.copy, 'Kopyala'))`. Yükseklik 48. Davranış aynı.
  - Kutular arasında 12 piksel. Liste boşsa var olan metin düz yazı olarak kalır.
- `Davet kodu oluştur` düğmesi ve 5 üye sınırı aynı.
- **Gönderdiğim uyarılar** ve **Davet kodun mu var?** satırları tek kart içinde iki satır olur.

### 3.2 `SentFamilyAlertsScreen`, `JoinFamilyScreen`, alt sayfa

| Ekran | Değişiklik |
|---|---|
| `SentFamilyAlertsScreen` | Satırlarda `leading` olarak alıcının baş harfleri (Bölüm 3.1'deki daire). Not satırı sohbet balonu kutusunda (2.2'deki kutu). Durum etiketleri yeni `StatusChip` |
| `JoinFamilyScreen` | Açıklama `KulBubble(mood: KulMood.calm, mascotSize: 88, text: <aynı açıklama>)`. Kod alanı ortalanmış, 20 punto `w800`, `letterSpacing: 4` |
| `SendFamilyAlertSheet` | Başlık satırının soluna `KulMascot(alert, 48, showHalo: false)`. Onay kutuları yuvarlak köşeli (`CheckboxListTile` `shape` köşe 16); diğer her şey aynı |

### 3.3 Aile üyesi ekranları (`FamilyHomeScreen`, `FamilyAlertsScreen`)

Bu iki ekranı kullananlar çoğunlukla yaşça büyük yakınlardır. Bu yüzden ikisinin de gövdesi `MediaQuery.withClampedTextScaling(minScaleFactor: 1.15, child: ...)` içine alınır: telefonun yazı boyutu küçük olsa bile yazılar en az %15 büyük çizilir.

**`FamilyHomeScreen`:**

```
RoleHomeScaffold(
  title: 'Aile Ekranı',
  hero: FamilyAlertsHomeCard(),
  overlay: KulBuddy(basePath: '/family'),
  showHowItWorks: false,
  children: [
    HomeNavGrid(tiles: [
      FeedHomeCard(basePath: '/family'),
      FamilyLinksCard(),          // HomeNavTile görünümünde
      HowItWorksHomeTile(),       // tek sayıda olduğu için tam genişlikte
    ]),
    GameHomeCard(basePath: '/family'),   // Modül 11 screen.md Bölüm 2
  ],
)
```

`KulBuddy` ve `GameHomeCard` satırları Modül 10 ve 11'de eklenir. Kutuların görünümü `02-kullanici-akisi.md` Bölüm 4.2'deki gibidir. `FamilyLinksCard` kutusu: ikon `Icons.family_restroom`, zemin `riskLevelContainerColor(low)` / `riskLevelColor(low)`, başlık `Bağlı olduğun yakınların`, alt yazı Modül 08'deki gibi (`familyLinksSubtitle`, en fazla 3 satır); yol ve dönüş davranışı Modül 08'deki gibi.

`FamilyAlertsHomeCard` görünümü karşılama kartı olur (veri, alt yazı ve yol aynı; iki durumda da kartın tamamı dokunulabilir):
- `unreadFamilyAlertCountProvider` > 0 iken: kart rengi zemin, 3 piksel `riskLevelColor(high)` kenarlık, köşe 30, iç boşluk 20, kırmızımsı gölge (`riskLevelColor(high)` `alpha: 0.18`, bulanıklık 30, aşağı 14). İçerik: `Row` (`PulseDot(riskLevelColor(high), 12)`, 10 piksel, `Yakınlarından gelen uyarılar` 16 punto `w800` `riskLevelColor(high)`); 12 piksel; `Row` (`KulMascot(alarm, 84, showHalo: false)`, 12 piksel, `Expanded` `familyAlertsSubtitle(n)` 20 punto `w800`); 14 piksel; tam genişlikte, 60 piksel yüksekliğinde `FilledButton` `"Uyarıları gör"` (zemin `onSurface`, yazı `surface`, 18 punto) → aynı yol.
- 0 iken veya yüklenirken / hatada: `HeroCard(trailing: KulMascot(happy, 120, showHalo: false))` içinde `Yakınlarından gelen uyarılar` (`titleLarge` `w800`) ve `"Şu an yeni uyarı yok. Bir şey olursa sana hemen haber veririm."` (beyaz, 16 punto); dokununca aynı yol.

**`FamilyAlertsScreen`:** okunmamış uyarının kartı 2 piksel `riskLevelColor(high)` kenarlıklıdır ve `leading` `IconBadge` zemini `riskLevelContainerColor(high)`; okunmamış nokta yerine `PulseDot(riskLevelColor(high))`. Not satırı sohbet balonu kutusunda (18 punto). Davranış aynı.

## 4. Hesap (Modül 09)

### 4.1 `NotificationsScreen`

- Bildirimler `notificationGroupLabel(createdAt, DateTime.now())` ile gruplanır. Sıra korunur (liste zaten yeniden eskiye sıralıdır); her grubun önünde başlık (`labelLarge` `w800`, harf aralığı 0.7, büyük harf, `onSurfaceVariant`; üstte 16 altta 8 piksel). Bir gruptaki bildirimler tek `Card` içinde, aralarında `Divider(height: 1)`.
- `IconBadge` renkleri türe göre: `familyAlert` → `riskLevelContainerColor(high)` / `riskLevelColor(high)`; `reportResult` ve `suggestionResult` → `riskLevelContainerColor(low)` / `riskLevelColor(low)`; diğerleri varsayılan.
- Okunmamış işareti 9 piksel `primary` daire (aynı yerde). "Bu hafta" 2–6 gün önceki bildirimleri kapsar.
- Listenin sonunda (liste boş değilse) ortalı `Row`: `KulMascot(sleepy, 56, showHalo: false)`, 10 piksel, `"Daha eskisi yok."` (`bodySmall`).
- AppBar'daki "Tümünü okundu yap" düğmesi aynı.

### 4.2 `ProfileScreen`

**Hesap kartı:** `Row`: 64×64 daire (`KulPalette.iris` zemin, `initialsOf(ad)` 22 punto `w800` `KulPalette.pupil`), 14 piksel, `Column`: ad (`titleLarge` `w800`), e-posta (`bodyMedium` `onSurfaceVariant`), 6 piksel, rol adı hap etiket içinde (`primaryContainer` zemin, `onPrimaryContainer` 11 punto `w800`). Form ve alt satırlar aynı.

### 4.3 `SettingsScreen` ve `ChangePasswordScreen`

Yapı aynı. Tema seçicinin üç etiketi sığmazsa alt satıra bölünmek yerine küçülür (`FittedBox(fit: BoxFit.scaleDown)`); kartın yan boşluğu 12 piksel. Davet kodu kutusundaki Paylaş ve Kopyala düğmelerinin yatay iç boşluğu 8 pikseldir. Bölüm başlıkları (`SectionTitle`) `labelLarge` `w800`, büyük harf, harf aralığı 0.7, `onSurfaceVariant` olur (`SectionTitle` widget'ı değişir, bu görünüm her ekrana yansır). `ListTile` `leading` ikonları `IconBadge(background: surfaceContainerHigh, foreground: onSurface)`. `SegmentedButton` tema görünümünü alır. `ChangePasswordScreen`'in açıklaması `KulBubble(mood: KulMood.calm, mascotSize: 72, text: <aynı açıklama>)`.

## 5. Analist ve Admin (Modül 05, 07)

### 5.1 `AnalystHomeScreen`

`RoleHomeScaffold(title: 'Analist Paneli', children: [HomeNavGrid(tiles: [...]), <Alan adı önerilerim kartı>])`:
- `HomeNavGrid` iki kutu: **İnceleme kuyruğu** (`Icons.inbox_outlined`; `iconBackground` `riskLevelContainerColor(high)`, `iconForeground` `riskLevelColor(high)`) ve **İtirazlar** (`Icons.feedback_outlined`; `mediumContainer` / `medium`). Başlık, alt yazı, yükleniyor/hata kuralı ve yollar Modül 05 Bölüm 4'teki gibi.
- **Alan adı önerilerim** `Card` + `ListTile` olarak kalır.

### 5.2 `AdminHomeScreen`

Altı `AdminNavCard`, `HomeNavGrid` içinde iki sütunlu kutular olur: `AdminNavCard` görünümü `HomeNavTile`'a geçer (başlık, ikon, alt yazı, yol ve dönüşte sayıların yenilenmesi aynı). İkon renkleri: Kullanıcılar `primaryContainer`; Alan adı önerileri `mediumContainer` / `medium`; Tespit kuralları ve Kategoriler `surfaceContainerHigh` / `onSurface`; Markalar `lowContainer` / `low`; Denetim kayıtları `surfaceContainerHigh` / `onSurface`.

### 5.3 Diğer analist ve admin ekranları

Kuyruk, inceleme, itiraz, öneri, kullanıcı, kural, marka, kategori ve denetim ekranlarının yerleşimi değişmez; tema, `StatusChip`, `ScoreBadge`, `RiskLevelChip`, `LoadingView`, `ErrorView` ve `EmptyView` değiştiği için görünümleri kendiliğinden yenilenir. Bu ekranlarda başka değişiklik yapılmaz.

## 6. Testler

| Dosya | Senaryolar |
|---|---|
| `test/notification_group_test.dart` | Aynı gün → `Bugün`; dünün 23:59'u → `Dün`; 5 gün önce → `Bu hafta`; 10 gün önce → `Daha eski`; gece yarısı sınırı doğru işlenir |
| `test/home_nav_grid_test.dart` | 6 kutu üç satırda, 3 kutu iki satırda (sonuncusu tam genişlik) dizilir; kutuya dokununca `onTap` çağrılır |
| `test/family_alerts_home_card_test.dart` | Okunmamış sayısı 2 iken `Uyarıları gör` düğmesi ve alarm hâlindeki Kül görünür; 0 iken `Şu an yeni uyarı yok...` metni görünür; ikisinde de dokununca `/family/alerts` açılır |
| `test/family_home_layout_test.dart` | Aile ana sayfasında 3 kutu (üçüncüsü tam genişlikte) ve oyun kartı; ayrı "Tespit nasıl çalışır?" kartı yok |

Var olan testler geçmeye devam eder (bulucu uyarlaması `base.md` Bölüm 2'deki kurala göre).

## 7. Kabul Kriterleri

- `flutter analyze` hata ve uyarı vermez, `flutter test` tüm testleri geçer.
- Akışta kartlar sırayla gelir; kampanya ayrıntısında koyu özet kartında şüpheli Kül görünür.
- Ailem ekranında davet kodu iri ve okunaklıdır; Paylaş ve Kopyala aynı çalışır.
- Aile üyesi hesabında yeni uyarı varken ana sayfada kırmızı çerçeveli alarm kartı, yokken mutlu Kül görünür; yazılar diğer rollerden büyüktür.
- Bildirimler Bugün / Dün / Bu hafta / Daha eski olarak gruplanır.
- Analist ve admin ana sayfaları iki sütunlu kutulardan oluşur; tüm yollar aynı çalışır.
- 360 dp genişlikte ve iki temada da taşma ve okunmayan yazı yoktur.
