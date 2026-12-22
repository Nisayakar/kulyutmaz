# Modül 06 – Doğrulanmış Akış: Ekranlar (screen.md)

Bu modülün ekranları `lib/screens/feed/` klasöründedir. Genel arayüz kuralları `pdd/rule.md` Bölüm 6'da, renkler ve ortak parçalar (`riskLevelColor(context, level)`, `IconBadge`) `pdd/tasarim.md` dosyasındadır. Önceki modüllerden `ScoreBadge`, `formatPoints` (Modül 03), `MaskedText` (Modül 04), `StatusChip` ve `SectionTitle` (Modül 05) kullanılır.

---

## 1. Ana Sayfa Kartı

Aynı kart iki ana sayfada kullanılır: `lib/screens/feed/feed_home_card.dart` dosyasındaki `FeedHomeCard` (`ConsumerWidget`, parametre `String basePath`: `/home` veya `/family`).

- `Card` içinde `ListTile`: `leading` `IconBadge(icon: Icons.gpp_bad_outlined)`, `title` `Doğrulanmış dolandırıcılıklar`, `subtitle` `recentVerifiedCountProvider` verisiyle `recentVerifiedSubtitle(count)`; yüklenirken ve hatada `subtitle` `Topluluğun doğruladığı mesajları incele` olur. `trailing` `Icons.chevron_right`.
- `onTap`: `await context.push('$basePath/feed');` ardından widget hâlâ ekrandaysa `ref.invalidate(recentVerifiedCountProvider)`.

Yerleşim:

- `UserHomeScreen`: kartların **sonuna** (Modül 04'teki İhbarlarım kartından sonra) `FeedHomeCard(basePath: '/home')`.
- `FamilyHomeScreen`: `RoleHomeScaffold(title: 'Aile Ekranı', children: [FeedHomeCard(basePath: '/family')])`.

---

## 2. Akış Ekranı

- **Route:** `/home/feed` ve `/family/feed` · **Sınıf:** `FeedScreen` (`ConsumerStatefulWidget`, parametre `String basePath`) · **Dosya:** `lib/screens/feed/feed_screen.dart`
- **AppBar:** `Doğrulanmış dolandırıcılıklar`, geri butonu. `actions`: `PopupMenuButton<FeedSort>` (`icon: Icon(Icons.sort)`, `tooltip: 'Sırala'`), her `FeedSort` için `CheckedPopupMenuItem` (`checked` = seçili sıralama, yazı `sort.label`); seçim → `setSort`.
- **Veri:** `feedControllerProvider`, `feedFilterProvider`, `feedCategoriesProvider`.

### 2.1 Yerleşim

`SafeArea` içinde `Column`:

1. **Arama kutusu** (16 piksel kenar boşluğu, altta 0): `TextField` (`TextEditingController` state'te tutulur), `prefixIcon: Icon(Icons.search)`, `hintText: 'Kurum, alan adı veya kelime ara'`, `maxLength: 100` (sayaç gizli: `counterText: ''`), `textInputAction: TextInputAction.search`. Metin doluyken `suffixIcon`: `IconButton` (`Icons.clear`, ipucu `Temizle`): kutu temizlenir, bekleyen zamanlayıcı iptal edilir, `setQuery('')` hemen çağrılır.
   - `onChanged`: 400 ms'lik `Timer` yeniden başlatılır; süre dolunca `setQuery(text)`. `onSubmitted`: zamanlayıcı iptal edilir, `setQuery(text)` hemen çağrılır. Zamanlayıcı `dispose` içinde iptal edilir.
2. 8 piksel boşluk, **kategori satırı:** `feedCategoriesProvider` verisi varsa `SingleChildScrollView` (`scrollDirection: Axis.horizontal`, yatayda 16 piksel iç boşluk) içinde `Row`: önce `Tümü`, sonra her kategori için bir `ChoiceChip`; çipler arasında 8 piksel. Seçili olan `filter.categoryId` ile eşleşen (`Tümü` için `null`). Seçim → `setCategory(id)`. Kategoriler yüklenirken veya hatada satır **gösterilmez** (8 piksel boşluk da).
3. 8 piksel boşluk, **zaman satırı:** aynı yapıda üç `ChoiceChip`: `Tüm zamanlar` (`null`), `Son 7 gün` (7), `Son 30 gün` (30). Seçim → `setDays(days)`.
4. 8 piksel boşluk, `Expanded` içinde **sonuç alanı** (Bölüm 2.2).

Arama kutusu ve çipler sonuç yüklenirken de görünür ve kullanılabilir.

### 2.2 Sonuç alanı durumları

| Durum | Gösterilen |
|---|---|
| Yükleniyor (ilk açılış ve filtre değişince) | `LoadingView` |
| Hata | `ErrorView`, mesaj `errorMessage(error)`, `onRetry` → `ref.invalidate(feedControllerProvider)` |
| Boş, `filter.isFiltered` doğru | `EmptyView(message: 'Aramana uygun doğrulanmış dolandırıcılık bulunamadı.', icon: Icons.search_off)` |
| Boş, filtre yok | `EmptyView(message: 'Henüz doğrulanmış dolandırıcılık yok.', icon: Icons.verified_user_outlined)` |
| Veri | Bölüm 2.3 |

### 2.3 Liste

- `RefreshIndicator` (`onRefresh` → `ref.refresh(feedControllerProvider.future)`) içinde `ListView.builder`: `controller` state'teki `ScrollController`, `physics: const AlwaysScrollableScrollPhysics()`, kenar boşluğu yatayda 16, altta 16 piksel.
- Öğe sayısı `items.length + (hasMore ? 1 : 0)`. Her kampanya için `FeedCampaignCard` (Bölüm 2.5), kartlar arasında 12 piksel. Son öğe liste sonu göstergesidir (Bölüm 2.4).
- **Sonraki sayfa:** `ScrollController` dinleyicisi, `position.pixels >= position.maxScrollExtent - 300` olduğunda `ref.read(feedControllerProvider.notifier).loadMore()` çağırır. `loadMore` aynı anda yalnızca bir istek gönderir (`logic.md` Bölüm 7.1).

### 2.4 Liste sonu göstergesi (`hasMore` doğruyken)

- `isLoadingMore` → 16 piksel boşlukla ortada `CircularProgressIndicator`.
- `loadMoreError` dolu → ortada `Column`: `errorMessage(loadMoreError)` (`bodySmall`, ortalanmış), 8 piksel boşluk, `TextButton.icon` (`Icons.refresh`, `Tekrar dene`) → `loadMore()`.
- Diğer durumda 16 piksel yüksekliğinde boş alan (`SizedBox(height: 16)`).

### 2.5 `FeedCampaignCard` (`lib/screens/feed/feed_campaign_card.dart`)

`FeedCampaign campaign` ve `VoidCallback onTap` alır. `Card` içinde `InkWell` (`onTap`), 16 piksel iç boşluk, `Column` (sola hizalı):

1. `Row`: `ScoreBadge(score: campaign.score, level: campaign.level)`, 12 piksel, `Expanded` içinde `Column` (`brandName ?? 'Bilinmeyen kurum'` `titleMedium`, tek satır `…`; `categoryName` doluysa altında `bodySmall`), 8 piksel, `StatusChip(label: feedVerifiedByLabel(verifiedBy), tone: RiskLevel.high)`.
2. 12 piksel boşluk, `sampleText ?? 'Örnek mesaj yok.'` (`bodyMedium`, en fazla 3 satır, `…`).
3. 12 piksel boşluk, `Row`: `Icon(Icons.link, size: 16)` (`onSurfaceVariant`), 4 piksel, `Expanded` içinde `primaryDomain ?? 'Link yok'` (`bodySmall`, tek satır `…`).
4. 4 piksel boşluk, `'${uniqueReporterCount} kişi ihbar etti · Son görülme: ${formatDateTime(lastSeenAt)}'` (`bodySmall`, `onSurfaceVariant`).

Akış ekranında `onTap` → `context.push('$basePath/feed/${campaign.id}')`.

---

## 3. Kampanya Ayrıntısı Ekranı

- **Route:** `/home/feed/:id` ve `/family/feed/:id` · **Sınıf:** `FeedDetailScreen` (parametre `String id`) · **Dosya:** `lib/screens/feed/feed_detail_screen.dart`
- **AppBar:** `Kampanya ayrıntısı`, geri butonu.
- **Veri:** `feedDetailProvider(id)`.

### 3.1 Durumlar

| Durum | Gösterilen |
|---|---|
| Yükleniyor | `LoadingView` |
| Hata | `ErrorView`, `onRetry` → `ref.invalidate(feedDetailProvider(id))` |
| `null` | `EmptyView(message: 'Bu kampanya artık doğrulanmış listede değil.', icon: Icons.search_off)` |

### 3.2 İçerik

`RefreshIndicator` (`onRefresh` → `ref.refresh(feedDetailProvider(id).future)`) içinde `ListView` (16 piksel kenar boşluğu):

1. **Özet kartı** (`Card`, 16 piksel iç boşluk, `Column` sola hizalı):
   - `Row`: `Expanded` içinde `Align(alignment: Alignment.centerLeft, child: StatusChip(label: 'Doğrulanmış dolandırıcılık', tone: RiskLevel.high))`, 12 piksel, `ScoreBadge(score, level)`. `Spacer` ve `Flexible` kullanılmaz: etiket tüm boş genişliği alır ve 360 dp ekranda da tek satırda kalır.
   - 12 piksel boşluk, `brandName ?? 'Bilinmeyen kurum'` (`titleLarge`); `categoryName` doluysa altında `bodyMedium`.
   - 12 piksel boşluk, `feedVerificationText(verifiedBy, uniqueReporterCount)` (`bodyMedium`).
   - 8 piksel boşluk, alt alta `bodySmall` satırlar: `'${uniqueReporterCount} kişi ihbar etti (${reportCount} ihbar)'`, `'İlk görülme: ${formatDateTime(firstSeenAt)}'`, `'Son görülme: ${formatDateTime(lastSeenAt)}'`, `verifiedAt` doluysa `'Doğrulanma: ${formatDateTime(verifiedAt)}'`.
2. `SectionTitle('Örnek mesaj')`, `Card` (16 piksel iç boşluk) içinde `sampleText` doluysa `MaskedText(text: sampleText)`, değilse `Örnek mesaj yok.` (`bodyMedium`). Kartın altında 4 piksel boşluk ve `Kişisel bilgiler gizlenmiştir.` (`bodySmall`, `onSurfaceVariant`).
3. `primaryDomain` doluysa `SectionTitle('Sahte alan adı')`, `Card` içinde `ListTile`: `leading` `Icon(Icons.link_off)` (`riskLevelColor(context, RiskLevel.high)`), `title` `primaryDomain`, `subtitle` `Bu adrese girme ve bilgi verme.`
4. `officialDomains` boş değilse `SectionTitle('Kurumun resmi adresi')`, `Card` içinde her alan adı için `ListTile`: `leading` `Icon(Icons.verified_outlined)` (`riskLevelColor(context, RiskLevel.low)`), `title` alan adı.
5. `rules` boş değilse `SectionTitle('Neden dolandırıcılık?')`, `Card` içinde her kural için `ListTile`: `title` kural adı, `subtitle` açıklama, `trailing` `formatPoints(points)` (`titleSmall`, kalın; pozitif `riskLevelColor(context, RiskLevel.high)`, negatif `riskLevelColor(context, RiskLevel.low)`).
6. `SectionTitle('Ne yapmalısın?')`, `Card` (16 piksel iç boşluk) içinde dört satır; her satır `Row`: `Icon(Icons.check_circle_outline, size: 20)` (`riskLevelColor(context, RiskLevel.low)`), 12 piksel, `Expanded` içinde metin (`bodyMedium`); satırlar arasında 8 piksel:
   - `Linke tıklama, mesajdaki numarayı arama.`
   - `Kart bilgisi, şifre veya doğrulama kodu paylaşma.`
   - `Borç, ceza veya kargo iddiasını kurumun resmi uygulamasından ya da sitesinden kontrol et.`
   - `Bu mesajı aldıysan sil; yakınların da almış olabilir, onları uyar.`
7. Liste sonunda 16 piksel boşluk.

---

## 4. Analiz Sonucu Ekranı Değişikliği (`/home/result/:id`)

Modül 03'teki özet kartından **hemen sonra**, Modül 04'teki ihbar bölümünden **önce** eklenir (`record` = gösterilen kayıt):

- `final match = ref.watch(verifiedMatchProvider(recordFingerprint(record)));`
- `match` verisi `null` olmayan bir `VerifiedMatch` ise: 16 piksel boşluk ve `Card` içinde `ListTile`:
  - `leading`: `Icon(Icons.gpp_bad_outlined)` (`riskLevelColor(context, RiskLevel.high)`)
  - `title`: `Bu mesaj doğrulanmış bir dolandırıcılık` (`titleMedium`, kalın)
  - `subtitle`: `verifiedMatchSubtitle(match)`
  - `trailing`: `Icons.chevron_right`; `onTap` → `context.push('/home/feed/${match.id}')`
- Yükleniyor, hata veya `null` → hiçbir şey eklenmez (boşluk da eklenmez). Hata mesajı gösterilmez (`rule.md` Bölüm 5).

Ekranın geri kalanı değişmez.

---

## 5. Route'lar ve Metinler

`lib/core/router/app_router.dart` dosyasına mevcut route'larla aynı biçimde eklenir:

| Route | Ekran |
|---|---|
| `/home/feed` | `FeedScreen(basePath: '/home')` |
| `/home/feed/:id` | `FeedDetailScreen(id: state.pathParameters['id']!)` |
| `/family/feed` | `FeedScreen(basePath: '/family')` |
| `/family/feed/:id` | `FeedDetailScreen(id: state.pathParameters['id']!)` |

`resolveRedirect` değişmez: her rol yalnızca kendi ana yolunun alt yollarına girebildiği için `/home/feed` yalnızca `user`, `/family/feed` yalnızca `family_viewer` rolüne açıktır.

Bu dosyadaki, `logic.md` ve `rule.md` dosyalarındaki tüm sabit metinler `AppStrings` sınıfına açıklayıcı İngilizce adlarla eklenir (ör. `AppStrings.feedTitle`, `AppStrings.feedEmptyFiltered`).
