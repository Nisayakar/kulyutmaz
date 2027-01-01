# Modül 11 – Kül'ün Gece Nöbeti: Ekranlar (screen.md)

Oyun ekranı `lib/screens/game/`, admin ekranları `lib/screens/admin/` klasöründedir. Genel kurallar `pdd/rule.md` Bölüm 6'da, görünüm `pdd/tasarim-2/` dosyalarındadır (Plus Jakarta Sans, Kül maskotu). Önceki adımlardan `KulMascot`, `IconBadge`, `LoadingView`, `ErrorView`, `EmptyView`, `LoadingButton`, `showAppSnackBar`, `errorMessage`, `SectionTitle`, `AdminRefreshList`, `StatusChip`, `HomeNavTile` ve `HomeNavGrid` kullanılır. Tüm metinler `AppStrings`'tedir.

## 0. Oyun Renkleri (`lib/core/theme/game_colors.dart`)

Oyun **her iki temada da** gece sahnesidir; renkler sabittir ve tasarımın koyu tema tonlarından alınmıştır:

| Sabit | Renk | Kullanım |
|---|---|---|
| `sky` | `#262624` | Gökyüzü, ekran zemini |
| `skyline` | `#30302E` | Şehir silüeti, açıklama kartı zemini |
| `ground` | `#3A2A22` | Zemin, ayın halesi |
| `branch` | `#5A3E30` | Kül'ün dalı |
| `moon` | `#F4E4CF` | Ay (üstünde `#D9C2A5` iki krater) |
| `window` | `#F5A524` | Pencere ışıkları (`alpha` 0,5–0,7) |
| `star` | `#F5F4EE` | Yıldızlar |
| `chip` | `#3A3936` | Üst çubuk etiketleri |
| `cardBorder` | `#3F3E3B` | Açıklama kartı kenarı |
| `text` / `mutedText` | `#F5F4EE` / `#B3B0A6` | Yazılar |
| `domainCard` / `domainText` | `#FFFFFF` / `#1E1916` | Düşen adres kartı |
| `domainShadow` | `#1A1917` | Adres kartının altındaki düz gölge |
| `badge` / `badgeIcon` | `#FFE7D6` / `#B4440F` | Adres kartının ikon rozeti |
| `trickBg` / `trickText` | `#FFDCD8` / `#A3231B` | Büyüteçte hileli kısım |
| `accent` / `accentDark` | `#E8784B` / `#B4440F` | Ana düğme ve altındaki düz gölge |
| `magnifierBg` / `magnifierIcon` | `#45342B` / `#F0A07A` | Büyüteç düğmesi |
| `good` / `bad` / `score` | `#6FD49E` / `#FF8A7A` / `#F3C04F` | `+10`, can, puan |
| `dangerBadge` | `#4A2420` | Açıklama kartının ikon rozeti zemini |

Gölgeler bulanık değildir: kartların ve düğmelerin altına aynı biçimde, 5–6 piksel aşağı kaydırılmış düz renk konur (oyun düğmesi hissi). Basılınca kart 3 piksel aşağı iner, gölge 2 piksele düşer (80 ms).

## 1. Gece Nöbeti (`/home/oyun`, `/family/oyun`)

- **Sınıf:** `GameScreen` (`ConsumerStatefulWidget`, `SingleTickerProviderStateMixin`), parametre `String basePath` · **Dosya:** `lib/screens/game/game_screen.dart`
- `Scaffold(backgroundColor: GameColors.sky)`, AppBar **yoktur**; içerik `SafeArea` içinde. Durum çubuğu ikonları açık renk (`SystemUiOverlayStyle.light`).
- Ekranın tamamı `Theme(data: AppTheme.dark, child: ...)` içindedir: uygulama açık temadayken de `LoadingView`, `ErrorView`, pencereler ve yazılar gece zemininde okunur.
- Ekran `gameDeckProvider` ve `gameBestScoreProvider`'ı izler.

### 1.1 Katmanlar (`Stack`, alttan üste)

1. **Sahne** (`NightScenePainter`, `lib/screens/game/night_scene_painter.dart`): ekranın üstte kalan %80'i gökyüzü; sağ üstte ay (ekran genişliğinin %10'u yarıçap, etrafında 1,4 kat `ground` hale), altta şehir silüeti (düz dikdörtgen bloklar, birinin üstü üçgen çatı) ve 5 pencere ışığı, en altta 110 piksel `ground` zemin ve üstünde hafif kavisli `branch` dal. Sahne bir kez çizilir (`isComplex: true`, `RepaintBoundary`).
2. **Yıldızlar:** üst %60'ta 34 nokta (1–3 piksel), konumları sabit tohumlu `Random(7)` ile. Her biri 2–5 s'de 1 ↔ 0,35 opaklıkta yanıp söner (`Motion.loopsEnabled` kapalıysa sabit).
3. **Düşen adresler:** alanın üst kenarı, üst çubuğun alt kenarından 8 piksel aşağıdadır (`GameConstants.hudGap`); alan `ClipRect` içindedir, adresler hiçbir zaman can, gece ve puan etiketlerinin arkasından geçmez. Alan yüksekliği bu kenardan ölçülür. Her `FallingDomain` için `GameDomainChip` (Bölüm 1.4). Yatay konum: `left = x × (alanGenişliği − kartGenişliği − 20) + 10`; kart genişliği `TextPainter` ile ölçülür.
4. **Kül** (Bölüm 1.5).
5. **Üst çubuk (HUD):** 14 piksel kenarlardan, üç etiket (`chip` zemin, tam yuvarlak, 12 punto `w600`): solda üç kalp (`Icons.favorite_rounded`, `bad`; kaybedilenler 0,25 opak), ortada `Icons.nightlight_round` + `Gece {n}` (`magnifierIcon` rengi), sağda `Icons.star_rounded` + puan (`score`). Sol üstte etiketlerden önce 40 piksel geri düğmesi (`Icons.arrow_back_rounded`, `text`) → duraklatma (Bölüm 1.7).
6. **Büyüteç düğmesi:** sağ altta, 14 piksel kenarlardan, 56×56, köşe 18, `magnifierBg`, ikon `Icons.manage_search_rounded` 26 (`magnifierIcon`), altında 4 piksel düz gölge. Sağ üst köşesinde 20 piksellik daire rozet (`accent` zemin, `domainText` yazı, sayı). Büyüteç yoksa 0,45 opak ve dokununca bir şey olmaz. Açıkken etrafında 5 saniyede dolan ince halka (`CircularProgressIndicator`, `accent`). `Semantics(label: 'Büyüteç, {n} tane. Zamanı yavaşlatır ve ipuçlarını gösterir.')`
7. **Gece bandı:** yeni gece olunca ekranın üçte birinde ortada 700 ms `Gece {n}` yazısı (28 punto `w800`, `text`), 200 ms'de belirip kaybolur.
8. **`+10` efekti:** yakalanan kartın yerinde `+10` (`good`, 18 punto `w800`) 900 ms'de 46 piksel yukarı çıkıp 1,2 kat büyüyerek kaybolur.
9. **Açıklama kartı** (Bölüm 1.6), **başlangıç / sonuç katmanı** (Bölüm 1.3, 1.8).

### 1.2 Yükleniyor, hata, boş

- Yükleniyor: ortada `LoadingView` (gece zemini üstünde; yazı rengi `text`).
- Hata: `ErrorView(message: errorMessage(error), onRetry: () => ref.invalidate(gameDeckProvider))`.
- Deste oynanamazsa (`!isPlayable`): `EmptyView(message: 'Kül nöbete hazırlanıyor. Biraz sonra tekrar dene.')`.

### 1.3 Başlangıç katmanı (`ready`)

Tüm ekranı kaplayan `sky` 0,94 opak zemin; ortada `Column` (28 piksel kenar, 14 piksel aralık):

- 64×64, köşe 20, `magnifierBg` kutu içinde `Icons.nights_stay_rounded` 32 (`magnifierIcon`).
- `Kül'ün gece nöbeti` (24 punto `w800`, `text`).
- `Gece boyunca telefona adresler düşüyor. Sahtelere dokun, gerçekleri geçir. Zorlanırsan büyüteci kullan.` (14 punto, `mutedText`, ortalanmış).
- En iyi puan 0'dan büyükse: `En iyi: {n}` (`score` rengi, 13 punto `w700`).
- `GameButton('Nöbete başla')` → `start()` ve hafif titreşim.

`GameButton` (`lib/screens/game/game_button.dart`): 48 piksel yükseklik, yatay 26 piksel iç boşluk, köşe 14, zemin `accent`, yazı `domainText` 15 punto `w800`, altında 5 piksel `accentDark` düz gölge; basılınca 3 piksel iner. `secondary: true` ise zemin `chip`, yazı `text`, gölge `domainShadow`.

Kül bu sırada aşağıda uyur (`sleepy`).

### 1.4 Adres kartı (`GameDomainChip`)

- `Semantics(button: true, label: '{adres}')`, dokunma alanı en az 48 piksel yükseklik.
- Görünüm: `domainCard` zemin, köşe 16, iç boşluk sol 9 sağ 14 dikey 9, altında 6 piksel `domainShadow`. İçinde `Row`: 24×24 köşe 8 rozet (`badge` zemin, `Icons.public` 14 `badgeIcon`), 8 piksel, adres (`domainText`, 13 punto `w700`, tek satır).
- Büyüteç açıkken ve kart sahteyse adresin `trick` kısmı `trickBg` zemin (köşe 4, yatay 2 piksel), `trickText` renkte gösterilir (ilk geçtiği yer). Geçiş 200 ms.
- Dokununca `tap(key)`: sahteyse `HapticFeedback.lightImpact()`, gerçekse `HapticFeedback.mediumImpact()`.

### 1.5 Kül

- Alt ortada, zeminden 72 piksel yukarıda `KulMascot(size: 120, showHalo: false)`; `Motion.loopsEnabled` ise 3 s'de 5 piksel yukarı aşağı süzülür.
- İfade `rule.md` Bölüm 5'e göre. Oyun başlarken bir kez `waving: true`.
- Kül'ün üstünde konuşma balonu: `domainCard` zemin, köşe 14, yatay 12 dikey 7 piksel, `domainText` 12 punto `w700`, tek satır. Söz yoksa balon görünmez. Söz değişince 150 ms'de geçer.
- Kül dokunulabilir değildir (`IgnorePointer`).

### 1.6 Açıklama kartı (`explaining`)

Ekranın üstünden 120 piksel aşağıda, 14 piksel kenarlarla; arkası karartılmaz, oyun durmuştur.

- Kart: `skyline` zemin, 1 piksel `cardBorder` kenar, köşe 22, 16 piksel iç boşluk; alttan 12 piksel kayarak 200 ms'de girer.
- Üst satır: 38×38 köşe 12 rozet (`dangerBadge` zemin, `Icons.warning_amber_rounded` 20 `bad`), 10 piksel, başlık (`rule.md` Bölüm 4, 15 punto `w800`, `text`).
- 10 piksel; adres kutusu: `sky` zemin, köşe 12, 10×12 piksel; adres 14 punto `w700`; sahte adreste `trick` kısmı Bölüm 1.4'teki gibi vurgulu.
- 10 piksel; açıklama (13 punto, `mutedText`, satır yüksekliği 1,55).
- 14 piksel; tam genişlikte `GameButton('Nöbete devam')` → `resumeAfterExplanation()`. Can bittiyse düğme yazısı `Sonucu gör`.
- Kart açılınca düğmeye odaklanılır (erişilebilirlik).

### 1.7 Duraklatma

- Geri tuşu ya da HUD'daki geri düğmesi, `playing` iken: `pause()` ve pencere: başlık `Nöbete ara mı?`, metin `İstersen kaldığın yerden devam edebilirsin.`, düğmeler `Ana sayfaya dön` (oyunu bitirmeden çıkar, puan kaydedilmez) ve `Devam et` (`resume()`). Pencere oyun renklerinde (`skyline` zemin). `ready`, `explaining` ya da `over` iken geri tuşu doğrudan çıkar.
- Uygulama arka plana geçince (`AppLifecycleState.paused` / `inactive`) `playing` ise `pause()` ve aynı pencere açılır.
- `PopScope(canPop: false)` ile yönetilir; çıkış `context.pop()`, olmazsa `context.go(basePath)`.

### 1.8 Sonuç katmanı (`over`)

Başlangıç katmanıyla aynı zemin; `SingleChildScrollView` içinde ortalanmış `Column`:

- Yeni rekorsa: `Yeni rekor!` etiketi (`score` zemin, `domainText`, tam yuvarlak, 12 punto `w800`).
- `Nöbet bitti` (20 punto `w800`), altında puan (48 punto `w800`, `score`), `En iyi: {n}` (13 punto, `mutedText`).
- Yorum (`rule.md` Bölüm 6), 14 punto, `mutedText`.
- Kaçırdıkların: `SectionTitle` yerine `Kaçırdıkların` (13 punto `w800`, `text`, sola hizalı); en fazla 3 küçük kart (`skyline` zemin, köşe 14, 12 piksel): adres (13 punto `w700`, sahteyse `trick` vurgulu), altında açıklama (12 punto, `mutedText`).
- `GameButton('Tekrar oyna')` → `start()`; 10 piksel; `GameButton('Ana sayfaya dön', secondary: true)` → çıkış.
- Kül aşağıda `happy` ya da `calm` (`rule.md` Bölüm 5).

### 1.9 Kare döngüsü

`initState`'te `createTicker` ile `Ticker` kurulur; her karede önceki kareyle arasındaki süre `tick(dt)` olarak verilir. Ticker yalnızca `playing` iken çalışır, diğer durumlarda durdurulur (pil). Alan yüksekliği `LayoutBuilder` ile alınıp `setFieldHeight` ile bildirilir.

## 2. Ana Sayfa Kartı (`GameHomeCard`)

- **Dosya:** `lib/screens/game/game_home_card.dart`, sınıf `GameHomeCard` (`ConsumerStatefulWidget`, `SingleTickerProviderStateMixin`), parametre `String basePath` (`/home` veya `/family`).
- **Yeri:** kullanıcı ve aile üyesi ana sayfalarının en altında (`pdd/tasarim-2/02-kullanici-akisi.md` Bölüm 4.2, `03-diger-ekranlar.md` Bölüm 3.3).
- `gameBestScoreProvider` yüklenirken veya hatada en iyi puan 0 sayılır.

### 2.1 Renkler

Kart temaya uyar (oyun ekranı ise her zaman gece kalır): koyu temada gece, açık temada sıcak alacakaranlık. Renkler `lib/core/theme/game_colors.dart` içinde `GameCardColors.light` ve `GameCardColors.dark` olarak tutulur ve `Theme.of(context).brightness`'a göre seçilir:

| Parça | Açık tema | Koyu tema |
|---|---|---|
| Kart zemini | `#FFE7D6` | `#30302E` |
| Yıldız | `#E8784B`, 3 piksel | `#F5F4EE`, 2 piksel |
| Ay halesi / ay | `#FFD2B5` / `#FFF8F0` | `#3A2A22` / `#F4E4CF` |
| Mini adres gölgesi | `#F0C3A5` | `#1A1917` |
| Başlık / alt yazı | `#1E1916` / `#5E554C` | `#F5F4EE` / `#B3B0A6` |
| Oyna düğmesi zemin / yazı / gölge | `#C9470F` / `#FFFFFF` / `#8F300A` | `#E8784B` / `#1E1916` / `#B4440F` |
| En iyi puan etiketi zemin / yazı | `#FFFFFF` / `#7A5200` | `#3A3936` / `#F3C04F` |

Mini adres kartının zemini ve yazısı iki temada da `GameColors.domainCard` / `GameColors.domainText`'tir (`#FFFFFF` / `#1E1916`).

### 2.2 Yerleşim

- Tam genişlikte, **120 piksel** yüksekliğinde (büyük yazı ölçeğinde içeriğe göre uzar), köşeleri 22 piksel yuvarlak; kenarlık ve gölge yoktur. `Material` + `InkWell` (köşelere kırpılmış); tüm kart dokunulabilir → `context.push('$basePath/oyun')`.
- İçerik `Stack` (`clipBehavior: Clip.hardEdge`), alttan üste:
  1. **Yıldızlar** (`CustomPaint`): 4 nokta, konumlar (%45, %18), (%70, %55), (%58, %80), (%86, %62); her biri 2,5 saniyede 1 ↔ 0,3 opaklıkta yanıp söner, başlangıçları 0, 0,7, 1,2 ve 0 saniye kaydırılmıştır.
  2. **Ay:** sağ üstte, kenarlardan 14 piksel; 30 piksellik hale dairesi içinde 20 piksellik ay.
  3. **Sağ sütun:** soldan 100, sağdan 14, üstten 14, alttan 12 piksel boşlukla `Column` (sola hizalı):
     - **Mini adres şeridi** (22 piksel yükseklik): tek mini kart (Bölüm 2.3).
     - 6 piksel; `Kül'ün gece nöbeti` (16 punto `w800`, satır yüksekliği 1,1, harf aralığı −0,3, başlık rengi). Tek satırdır; sığmazsa kesilmez, küçülür (`FittedBox(fit: BoxFit.scaleDown)`).
     - 8 piksel; `Wrap` (8 piksel aralık, satırlar arası 6): **Oyna** düğmesi ve en iyi puan etiketi. Dar ekranda büyük yazıyla etiket alt satıra iner.
       - **Oyna:** `GameButton`'ın küçük hâli (`compact: true`): en az 36 piksel yükseklik, yatay 16 piksel iç boşluk, köşe 12, 4 piksel düz gölge; içinde `Icons.play_arrow_rounded` 18 + `Oyna` (13 punto `w800`). Dokununca kartla aynı yere gider.
       - **En iyi puan** (yalnızca > 0 ise): tam yuvarlak, yatay 9 dikey 5 piksel; `Icons.star_rounded` 14 + puan (11 punto `w700`).
  4. **Kül:** sol altta, soldan 6 piksel, alttan −4 piksel (biraz taşar ve kırpılır); `KulMascot(mood: KulMood.scan, size: 88, showHalo: false)`. 3 saniyede 4 piksel yukarı aşağı süzülür. Ana sayfanın sağ altındaki `KulBuddy` ile çakışmasın diye soldadır.
- Alt yazı (`Sahte adresleri yakala!`) kartta görünmez; yalnızca erişilebilirlik etiketinde geçer.

### 2.3 Mini adres

- Mini kart: `domainCard` zemin, köşe 10, yatay 8 dikey 4 piksel iç boşluk, 3 piksel düz gölge; yazı 11 punto `w800`, satır yüksekliği 1,2, `domainText`, tek satır, `…` ile kesilir. Süs öğesi olduğu ve şeride sığması gerektiği için telefonun yazı boyutuyla büyümez (`TextScaler.noScaling`).
- 4 saniyelik döngüde döngünün ilk %15'inde 8 piksel yukarıdan kayarak belirir, ortada durur, son %15'inde kaybolur; her döngüde `GameConstants.cardDomains` listesindeki sonraki adrese geçer: `ptt-kargo-takip.com`, `turkiye.gov.tr`, `yurticikarqo.com`, `isbank.com.tr`. Kart veritabanına bağlı değildir; internet yokken de aynı görünür.
- Dokunulabilir değildir (`IgnorePointer`).

### 2.4 Hareket ve erişilebilirlik

- Tüm döngüler tek bir `AnimationController` (`repeat`, 240 saniye: yıldız, Kül ve adres döngülerinin tam katı, sıra atlamasın diye) üzerinden yürür; kart ekrandan çıkınca durur (`TickerMode` varsayılanı).
- `Motion.loopsEnabled(context)` kapalıysa: yıldızlar sabit (0,8 opak), mini adres ilk adresle tam opak ve sabit durur, Kül süzülmez.
- `Semantics(button: true, label: AppStrings.gameCardLabel(best), excludeSemantics: true)`: `Kül'ün gece nöbeti. Sahte adresleri yakala. Oyna.` ve en iyi puan > 0 ise ` En iyi puan {n}.`

## 3. Yönlendirme (`app_router.dart`)

| Route | Ekran |
|---|---|
| `/home/oyun` | `GameScreen(basePath: '/home')` |
| `/family/oyun` | `GameScreen(basePath: '/family')` |
| `/admin/oyun` | `AdminGameFakesScreen` |
| `/admin/oyun/:id` | `AdminGameFakeEditScreen(id: ...)` (`new` ile ekleme) |

`resolveRedirect` değişmez.

## 4. Admin Ana Sayfası

`AdminHomeScreen`'deki `HomeNavGrid`'e **sekizinci** kutu eklenir: başlık `Gece nöbeti adresleri`, alt yazı `adminGameFakesProvider` verisiyle `{n} sahte adres` (yüklenirken `…`, hatada boş), ikon `Icons.nights_stay_outlined` (zemin `primaryContainer`, ikon `primary`) → `context.push('/admin/oyun')`; dönünce sayı yenilenir.

## 5. Admin: Gece Nöbeti Adresleri (`/admin/oyun`)

- **Sınıf:** `AdminGameFakesScreen` · **Dosya:** `lib/screens/admin/admin_game_fakes_screen.dart` · **AppBar:** `Gece nöbeti adresleri`
- **FAB:** `FloatingActionButton.extended(icon: Icon(Icons.add), label: Text('Yeni adres'))` → `/admin/oyun/new`; dönünce liste yenilenir.
- **Veri:** `adminGameFakesProvider`; yükleniyor / hata / boş (`EmptyView(message: 'Henüz sahte adres yok.')`) Modül 07 kuralı. Liste `AdminRefreshList` içinde.
- En üstte bilgi kartı (`Card`, 16 piksel, `bodyMedium`, `onSurfaceVariant`): `Gerçek adresler Markalar ekranındaki resmi alan adlarından gelir. Burada yalnızca oyunda düşecek sahte adresler ve açıklamaları var.`
- Tek `Card` içinde satırlar (`Divider(height: 1)`): `ListTile`: `leading` `IconBadge(icon: Icons.public)`; `title` adres (`w700`), hileli kısmı `RiskColors` `highContainer` zemin ve `high` yazıyla vurgulu; `subtitle` marka adı (yoksa `Marka yok`) · açıklamanın ilk satırı (`…`); pasifse `trailing` `StatusChip(label: 'Kapalı', tone: RiskLevel.medium)`, değilse `Icons.chevron_right`. Dokununca düzenleme.

## 6. Admin: Adres Ekle / Düzenle (`/admin/oyun/new`, `/admin/oyun/:id`)

- **Sınıf:** `AdminGameFakeEditScreen`, parametre `String id` · **Dosya:** `lib/screens/admin/admin_game_fake_edit_screen.dart`. Modül 10'daki cevap düzenleme ekranıyla aynı kalıp (ekleme/düzenleme kipi, silme düğmesi, bulunamadı durumu, form bir kez doldurulur).
- **AppBar:** `Yeni sahte adres` / `Sahte adresi düzenle`.
- **Form** (20 piksel, alanlar arası 12):
  1. `TextFormField` **Adres** (`keyboardType: url`, otomatik düzeltme kapalı, `validator: Validators.gameDomain`; resmi adres listesi `ruleSetProvider`'dan).
  2. `TextFormField` **Hileli kısım** (`helperText: 'Büyüteç bu kısmı kırmızıyla gösterir.'`, `validator: Validators.gameTrick`).
  3. `TextFormField` **Açıklama** (`minLines: 2`, `maxLines: 4`, `maxLength: 160`, `helperText: 'Kül, adres kaçınca bunu söyler.'`).
  4. `DropdownButtonFormField<int?>` **Taklit edilen marka**: `Yok` ve `adminBrandsProvider` (Modül 07) markaları.
  5. **Önizleme:** `SectionTitle('Oyunda böyle görünür')` + `GameColors.sky` zeminli 16 piksel köşeli kutu içinde, büyüteç açıkmış gibi `GameDomainChip` (adres ve hileli kısım alanlarından, anlık).
  6. `SwitchListTile` **Etkin**.
  7. `LoadingButton('Kaydet')` → doğrulama → `saveFake`; başarıda `Adres kaydedildi.`, liste yenilenir ve geri dönülür; hatada `errorMessage(error)`.
- Silme: onay penceresi (`rule.md` Bölüm 7) → `deleteFake`; başarıda `Adres silindi.` ve geri.
