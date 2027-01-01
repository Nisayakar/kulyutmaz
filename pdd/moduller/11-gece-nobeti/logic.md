# Modül 11 – Kül'ün Gece Nöbeti: İş Mantığı (logic.md)

## 1. Veritabanı (`supabase/migrations/013_game.sql`)

Dosya **hazır gelir**; Claude Code oluşturmaz ve değiştirmez. Modül uygulandıktan sonra Supabase SQL Editor'de elle çalıştırılır.

- **`game_fake_domains`** (24. tablo): `id integer identity pk`, `domain text unique` (4–80 karakter, `^[a-z0-9][a-z0-9.-]*[a-z0-9]$`), `trick text` (1–40, `domain` içinde geçmeli), `reason text` (10–160), `brand_id integer → brands on delete set null` (boş olabilir), `is_active boolean default true`, `created_at`.
- **RLS:** `game_fake_domains_select`: admin her satırı; `user` ve `family_viewer` yalnızca `is_active` satırları okur; analist hiçbirini görmez. `game_fake_domains_admin_write`: ekleme, güncelleme, silme yalnızca admin.
- **`game_fake_domains_audit`** tetikleyicisi (`write_audit_log`), başlangıç adreslerinden **sonra** eklenir.
- 23 başlangıç adresi, her biri bir markaya bağlı.

Yerel PostgreSQL'de denendi: 23 satır eklenir, hiçbiri resmi alan adlarıyla çakışmaz; `trick` adreste geçmezse, büyük harf ya da tireyle biten adres reddedilir; kullanıcı ve aile üyesi etkin satırları görür ve yazamaz; analist 0 satır görür; admin yazar ve yazdığı denetim kaydına düşer.

Gerçek adresler için yeni tablo yoktur: `brand_domains` ve `brands` zaten herkese okunabilir ve kural setiyle telefonda saklanır (Modül 02 `logic.md` Bölüm 8).

## 2. Modeller

`lib/models/game_fake_domain.dart`:

```dart
class GameFakeDomain {
  final int id;
  final String domain;
  final String trick;
  final String reason;
  final int? brandId;
  final bool isActive;
  // fromJson / toJson (anahtarlar: id, domain, trick, reason, brand_id, is_active)
}
```

`lib/models/game_fake_domain_input.dart`: `domain`, `trick`, `reason`, `brandId`, `isActive`; `toJson()` (yalnızca bu beş alan).

`lib/models/game_state.dart` (değişmez sınıflar, `copyWith` ile):

```dart
enum GamePhase { ready, playing, paused, explaining, over }

class FallingDomain {
  final int key;          // ekranda kimlik (artan sayı)
  final String domain;
  final bool isFake;
  final String? trick;    // sahteyse büyüteçte kırmızı kısım
  final String explanation; // açıklama kartı metni (rule.md Bölüm 4)
  final double x;         // 0–1: alan genişliğine oranla yatay konum
  final double y;         // mantıksal piksel, üst kenardan
}

class GameMistake { final String domain; final bool wasFake; final String explanation; }

class GameState {
  final GamePhase phase;
  final int lives, score, night, magnifiers, spawned;
  final List<FallingDomain> items;
  final Duration magnifierLeft;      // 0 ise büyüteç kapalı
  final GameMistake? currentMistake; // açıklama kartında gösterilen
  final List<GameMistake> mistakes;  // oyun boyunca, sonuç ekranı için
  final int bestScore;               // oyun başında okunan
  final bool isNewRecord;
  final Duration elapsed;            // yalnızca playing iken ilerleyen oyun süresi
  final Duration sinceSpawn;         // son üretimden beri (yavaşlamayla çarpılmış)
  final Duration happyUntil;         // elapsed bundan küçükse Kül sevinir
  final Duration nightBannerUntil;   // elapsed bundan küçükse gece bandı görünür
  final int nextKey;
}
```

## 3. Veri Yükleme

### 3.1 `GameRepository` (`lib/repositories/game_repository.dart`)

| Metot | Ne yapar |
|---|---|
| `Future<List<GameFakeDomain>> fetchActiveFakes()` | `game_fake_domains`'ten `is_active = true` satırlar, `id` sırasıyla |
| `Future<List<GameFakeDomain>> fetchAllFakes()` | Admin için tüm satırlar, `domain` sırasıyla |
| `Future<GameFakeDomain?> fetchFake(int id)` | Tek satır (`maybeSingle`) |
| `Future<void> saveFake(GameFakeDomainInput input, {int? id})` | `id` yoksa `insert`, varsa `update ... eq('id', id)` |
| `Future<void> deleteFake(int id)` | `delete ... eq('id', id)` |

Hatalar `mapDatabaseError` ile çevrilir; `PostgrestException` kodu `23505` (aynı adres) ise `AppException('Bu adres zaten listede.')`.

### 3.2 `GameFakesCache` (`lib/services/game_fakes_cache.dart`)

Modül 10'daki `KulAnswerCache` ile aynı yapı: anahtar `game_fakes_cache`, `load()` bozuk JSON'da anahtarı siler ve `null` döner, `save()` hatayı yutar.

### 3.3 `GameScoreStore` (`lib/services/game_score_store.dart`)

`Future<int> bestScore()` (`game_best_score`, yoksa 0), `Future<void> saveBestScore(int score)` (yalnızca mevcut değerden büyükse yazar), `Future<void> clear()`.

Çıkış yapılınca (`AuthController._clearDeviceData`, Modül 01) `GameFakesCache.clear()` ve `GameScoreStore.clear()` da çağrılır; hataları yok sayılır.

### 3.4 Provider'lar (`lib/providers/game_provider.dart`)

| Provider | Türü | Görevi |
|---|---|---|
| `gameRepositoryProvider` | `Provider<GameRepository>` | |
| `gameFakesCacheProvider`, `gameScoreStoreProvider` | `Provider` | |
| `gameFakesProvider` | `FutureProvider.autoDispose<List<GameFakeDomain>>` | `fetchActiveFakes()`; başarılıysa önbelleğe yazar. İnternet hatasında (`isNetworkError`) önbellek doluysa önbelleği döndürür, değilse hatayı fırlatır |
| `gameDeckProvider` | `FutureProvider.autoDispose<GameDeck>` | `gameFakesProvider` ve `ruleSetProvider` (Modül 02) sonuçlarından `GameDeck` kurar |
| `gameBestScoreProvider` | `FutureProvider.autoDispose<int>` | Ana sayfa kartı için |
| `gameControllerProvider` | `NotifierProvider.autoDispose<GameController, GameState>` | Bölüm 4 |
| `adminGameFakesProvider` | `FutureProvider.autoDispose<List<GameFakeDomain>>` | `fetchAllFakes()` |
| `adminGameFakeProvider` | `FutureProvider.autoDispose.family<GameFakeDomain?, int>` | `fetchFake(id)` |

Otomatik yeniden deneme kapalıdır (`retry: (retryCount, error) => null`).

`GameDeck` (`lib/models/game_deck.dart`): `List<String> realDomains`, `Map<String, String> brandOfReal` (alan adı → marka adı), `List<GameFakeDomain> fakes`, `bool get isPlayable => realDomains.length >= 3 && fakes.length >= 3`.

## 4. Oyun Motoru (`lib/providers/game_controller.dart`)

`GameController extends Notifier<GameState>`. Saat ve rastgelelik dışarıdan verilir; böylece testler kare kare ilerletebilir.

- `gameRandomProvider` (`Provider<Random>`, varsayılan `Random()`); testlerde tohumlu `Random(1)`.
- Ekran, kareler için `Ticker` kullanır ve her karede `tick(Duration dt)` çağırır (Bölüm 4.2). Ekran ayrıca alan yüksekliğini `setFieldHeight(double)` ile bildirir.

### 4.1 Metotlar

| Metot | Ne yapar |
|---|---|
| `void prepare(GameDeck deck, int bestScore)` | Desteyi saklar, durumu `ready` yapar (can 3, puan 0, gece 1, büyüteç 1). `GameScreen`, deste ve en iyi puan ilk geldiğinde bir kez çağırır |
| `void start()` | `ready` ya da `over` iken: durumu sıfırlar, `playing` yapar; ilk adres 0,3 s sonra gelecek şekilde üretim sayacını kurar |
| `void tick(Duration dt)` | Yalnızca `playing` iken çalışır (Bölüm 4.2) |
| `void tap(int key)` | Yalnızca `playing` iken. Sahteyse: öğe kaldırılır, `score += 10`, `happyUntil` 700 ms sonrası. Gerçekse: öğe kaldırılır, can −1, `currentMistake` ve `mistakes`'e eklenir, `explaining` |
| `void useMagnifier()` | `playing`, `magnifiers > 0` ve büyüteç kapalıyken: `magnifiers − 1`, `magnifierLeft = 5 s` |
| `void resumeAfterExplanation()` | `explaining` iken: can 0 ise `_finish()`, değilse `currentMistake = null`, `playing` |
| `void pause()` / `void resume()` | `playing` ↔ `paused` |
| `void _finish()` | `over`; `isNewRecord = score > bestScore && score > 0`; rekor ise `GameScoreStore.saveBestScore(score)` ve `bestScore` güncellenir; `gameBestScoreProvider` geçersiz kılınır |

### 4.2 Bir kare (`tick`)

1. `dt` en fazla 100 ms sayılır. `slow = magnifierLeft > 0 ? 0.35 : 1.0`.
2. Büyüteç açıksa `magnifierLeft -= dt` (gerçek süre; yavaşlamadan etkilenmez); sıfırın altına inerse 0.
3. Her öğe için `y += speed × slow × dt(saniye)`. `speed = min(120, 60 + 1.5 × spawned)`.
4. `y > fieldHeight − 200` olan öğe kaldırılır. Sahteyse: can −1, `currentMistake` (`wasFake: true`, açıklama `reason`), `explaining` ve kare biter. Gerçekse sessizce kaldırılır.
5. Üretim sayacı `slow × dt` kadar ilerler; `interval = max(0,9 s, 1,6 s − 40 ms × spawned)` dolduysa ve ekranda 3'ten az öğe varsa yeni öğe üretilir (Bölüm 4.3) ve sayaç sıfırlanır.
6. Yeni öğe sonrası `spawned % 8 == 0` ise `night += 1`, `magnifiers = min(3, magnifiers + 1)`, `nightBannerUntil` 700 ms sonrası.

Durumdaki `happyUntil` ve `nightBannerUntil` oyun içi süreyle tutulur (`elapsed`, yalnızca `playing` iken ilerler); ekran Kül'ün ifadesini ve balonu bunlardan hesaplar (`rule.md` Bölüm 5).

### 4.3 Yeni öğe

- `isFake = random.nextDouble() < 0.55`.
- Adres son 5 adreste yoksa seçilir (en fazla 10 deneme, sonra tekrar serbest).
- `x = random.nextDouble()`; `y = 0` (alanın en üstü; alan üst çubuğun altından başlar, `screen.md` Bölüm 1.1). Yeni öğe ilk 250 ms içinde belirir (opaklık 0 → 1).
- Açıklama: sahteyse `reason`; gerçekse `rule.md` Bölüm 4'teki metin, marka adı `brandOfReal`'den.

## 5. Admin Yardımcıları

`lib/core/utils/validators.dart`'a: `gameDomain(String? value, {required Set<String> officialDomains})`, `gameTrick(String? value, String domain)`, `gameReason(String? value)` (`rule.md` Bölüm 7). `normalizeGameDomain(String)`: `trim().toLowerCase()`.

`lib/services/audit_format.dart`: tablo `game_fake_domains` → `Oyun adresi`; alan etiketleri `rule.md` Bölüm 8. Denetim kaydında `brand_id` ve `category_id` değerleri sayı yerine ad olarak gösterilir: rol adları eşlemesine benzer biçimde `adminBrandsProvider` ve `adminCategoriesProvider` (Modül 07) verisinden marka ve kategori adı eşlemesi eklenir; denetim ekranı ve ayrıntı penceresi bunu kullanır. Ad bulunamazsa (silinmiş marka) sayı gösterilir. Bu değişiklik `brands` tablosundaki `category_id` ile önceki tablolardaki `brand_id` alanlarına da uygulanır ("Kategori: 3" yerine kategori adı).

## 6. Test Senaryoları

Testler Supabase'e bağlanmaz. Deste testlerde elle kurulur (`test/helpers/test_game_deck.dart`: Modül 02'deki `buildTestRuleSet()` resmi adresleri ve `013_game.sql`'deki ilk 6 sahte adres).

| Dosya | Senaryolar |
|---|---|
| `test/game_controller_test.dart` | `start` sonrası 0,3 s'de ilk öğe alanın en üstünde (`y = 0`) doğar; aralık 1,6 s'den her öğede 40 ms kısalır ve 0,9'un altına inmez; hız 60'tan başlar, her öğede 1,5 artar ve 120'yi geçmez; ekranda en fazla 3 öğe; sahteye dokununca +10 ve öğe kalkar; gerçeğe dokununca can −1 ve `explaining`; `explaining` iken `tick` öğeleri ilerletmez; sahte öğe alt sınırı geçince can −1 ve açıklama `reason`; gerçek öğe alt sınırı geçince ceza yok; 8 öğede gece 2 ve büyüteç +1, büyüteç 3'ü geçmez; büyüteç 5 s sürer, bu sırada öğeler 0,35 hızla düşer; büyüteç yokken `useMagnifier` bir şey yapmaz; can 0 olunca `resumeAfterExplanation` oyunu bitirir; rekor kaydedilir ve `isNewRecord` doğru; rekor değilse kaydedilmez; son 5 adres tekrar gelmez; `dt` 100 ms'de kırpılır; `pause` sırasında `tick` etkisizdir |
| `test/game_deck_test.dart` | Kural setinden gerçek adresler ve marka adları çıkarılır; kural setinde olmayan (pasif) markanın adresi desteye girmez; 3'ten az sahte ya da gerçek adreste `isPlayable` yanlış |
| `test/game_fakes_provider_test.dart` | Başarılı indirme önbelleğe yazar; internet hatasında önbellek döner; önbellek yoksa hata |
| `test/game_score_store_test.dart` | Küçük puan en iyiyi düşürmez; `clear` sonrası 0 |
| `test/game_validators_test.dart` | `rule.md` Bölüm 7'deki her kural için geçerli ve geçersiz örnek; resmi adres reddedilir |
| `test/game_screen_test.dart` | Başlangıç kartı ve **Nöbete başla**; başlayınca HUD görünür; yeni adres üst çubuğun alt kenarının altında doğar; sahte adrese dokununca puan artar; gerçek adrese dokununca açıklama kartı ve **Nöbete devam**; can bitince sonuç ekranı ve **Tekrar oyna**; deste oynanamazsa boş durum; geri tuşu duraklatma penceresini açar |
| `test/game_home_card_test.dart` | Açık temada kart zemini `#FFE7D6`, koyu temada `#30302E`; yükseklik 120; başlık, `Oyna` ve büyüteçli Kül (`KulMood.scan`) görünür ve Kül kartın sol yarısındadır; en iyi puan 0 iken etiket yoktur, 120 iken `120` görünür; hareketler kapalıyken tek mini adres tam opak ve sabittir; büyük yazıda kart taşmadan uzar; karta ve `Oyna`'ya dokununca `/home/oyun` açılır |
| `test/admin_game_fake_edit_test.dart` | Boş form kaydetmez; hileli kısım adreste yoksa hata; önizlemede hileli kısım vurgulu; kaydet başarılıysa geri döner |
| `test/audit_format_test.dart` (ek) | `game_fake_domains` tablosu ve alanları Türkçe etiketlenir; `brand_id` ve `category_id` eşlemede varsa adla, yoksa sayıyla gösterilir |
