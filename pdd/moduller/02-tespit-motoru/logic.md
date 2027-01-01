# Modül 02 – Tespit Motoru: İş Mantığı (logic.md)

## 1. Veritabanı: Tespit Kuralları

`supabase/migrations/003_detection_rules.sql` dosyası aşağıdaki içerikle **aynen** oluşturulur. Dosya, modül uygulandıktan sonra Supabase SQL Editor'de elle çalıştırılır (`base.md` Bölüm 7).

```sql
-- Külyutmaz – Modül 02: Tespit kuralları
-- Supabase SQL Editor'de bir kez çalıştırılır.

insert into public.detection_rules (code, name, description, weight, parameters) values
  ('lookalike_domain', 'Taklit alan adı',
   'Link, tanınmış bir kurumun adını taşıyor ama kurumun resmi alan adına ait değil.',
   40, '{}'::jsonb),
  ('brand_link_mismatch', 'Kurum adı ve link uyuşmuyor',
   'Mesajda bir kurumun adı geçiyor ama link o kurumun resmi alan adına gitmiyor.',
   25, '{}'::jsonb),
  ('payment_or_info_request', 'Ödeme veya bilgi isteği',
   'Mesaj senden ödeme yapmanı ya da kart, şifre veya kişisel bilgilerini girmeni istiyor.',
   15, '{"keywords": ["ödeme", "öde", "ücreti", "kart bilgi", "kart numara", "kredi kart", "cvv", "şifre", "doğrula", "güncelle", "bilgilerini", "iban", "havale"]}'::jsonb),
  ('url_shortener', 'Link kısaltıcı',
   'Link, gerçek adresi gizleyen bir kısaltma servisiyle oluşturulmuş.',
   15, '{"domains": ["bit.ly", "tinyurl.com", "t.ly", "cutt.ly", "is.gd", "shorturl.at", "rebrand.ly", "goo.gl", "ow.ly", "s.id", "rb.gy", "tiny.cc", "t.co", "buff.ly"]}'::jsonb),
  ('suspicious_tld', 'Şüpheli uzantı',
   'Link, dolandırıcılıkta sık kullanılan bir alan adı uzantısına sahip.',
   15, '{"tlds": ["xyz", "top", "click", "info", "online", "site", "live", "icu", "shop", "cfd", "sbs", "lol", "buzz", "cyou", "rest", "monster", "support", "win", "bid", "loan", "work", "vip", "club"]}'::jsonb),
  ('prize_bait', 'Ödül vaadi',
   'Mesaj sana ödül, hediye veya çekiliş kazandığını söylüyor.',
   15, '{"keywords": ["kazan", "hediye", "çekiliş", "ödül", "bedava", "ücretsiz", "tebrikler"]}'::jsonb),
  ('urgency', 'Aciliyet baskısı',
   'Mesaj, düşünmeden hareket etmen için süre baskısı kuruyor.',
   10, '{"keywords": ["acil", "hemen", "derhal", "son gün", "son uyarı", "son fırsat", "24 saat", "48 saat", "bugün içinde", "en geç", "sona er", "süresi dol"]}'::jsonb),
  ('threat', 'Tehdit veya ceza',
   'Mesaj ceza, icra veya hesap kapatma gibi tehditler içeriyor.',
   10, '{"keywords": ["ceza", "icra", "haciz", "askıya", "bloke", "kapatıl", "iptal edil", "yasal işlem", "engellen", "dava", "gecikme faizi"]}'::jsonb),
  ('insecure_link', 'Güvensiz bağlantı',
   'Link şifrelenmemiş (http) bir bağlantı ya da doğrudan bir IP adresi kullanıyor.',
   10, '{}'::jsonb),
  ('official_domain', 'Resmi alan adı',
   'Mesajdaki tüm linkler kayıtlı resmi kurum alan adlarına ait.',
   -30, '{}'::jsonb);
```

Bu ekleme, `detection_rules` tablosundaki tetikleyiciler sayesinde kural seti sürümünü 1'den 2'ye çıkarır ve her kural için `audit_logs` tablosuna bir kayıt yazar (`pdd/veritabani.md` Bölüm 5.5).

**Sonradan eklenen anahtar kelimeler:** Kelime listeleri admin tarafından yönetilir (Modül 07). Telefonda yapılan denemede linksiz bir sosyal mühendislik mesajı ("T. C ni atarsan sana 10000tl hesabına para atıcam") hiçbir kuralı tetiklemedi. Bu yüzden `supabase/migrations/014_rule_keywords.sql` ile iki listeye kelime eklendi (1 Ocak 2027, SQL Editor'de çalıştırıldı, kural seti sürümü 8 oldu):

- `payment_or_info_request`: `tc kimlik`, `tc no`, `t.c`, `t. c`, `kimlik no`, `kimlik numara`, `hesabına`
- `prize_bait`: `para at`, `para gönder`

Aynı mesaj artık 30 puan alır (Düşük risk) ve iki kuralı gerekçe olarak gösterir. Motorun kodu ve testleri değişmez; testler kendi kural setini kullanır (`test/helpers/test_rule_set.dart`).

Kuralların özeti:

| Kod | Ad | Puan | Parametre |
|---|---|---|---|
| `lookalike_domain` | Taklit alan adı | +40 | – (markalar ve resmi alan adları kullanılır) |
| `brand_link_mismatch` | Kurum adı ve link uyuşmuyor | +25 | – (markalar ve resmi alan adları kullanılır) |
| `payment_or_info_request` | Ödeme veya bilgi isteği | +15 | `keywords` |
| `url_shortener` | Link kısaltıcı | +15 | `domains` |
| `suspicious_tld` | Şüpheli uzantı | +15 | `tlds` |
| `prize_bait` | Ödül vaadi | +15 | `keywords` |
| `urgency` | Aciliyet baskısı | +10 | `keywords` |
| `threat` | Tehdit veya ceza | +10 | `keywords` |
| `insecure_link` | Güvensiz bağlantı | +10 | – |
| `official_domain` | Resmi alan adı | −30 | – (resmi alan adları kullanılır) |

Kural kodları `lib/core/constants/rule_codes.dart` dosyasında `abstract final class RuleCodes` içinde `static const String` olarak tanımlanır: `lookalikeDomain`, `brandLinkMismatch`, `paymentOrInfoRequest`, `urlShortener`, `suspiciousTld`, `prizeBait`, `urgency`, `threat`, `insecureLink`, `officialDomain`.

## 2. Modeller (`lib/models/`)

Modellerin `fromJson` ve `toJson` anahtarları veritabanı kolon adlarıyla aynıdır (`snake_case`).

| Dosya | Sınıf | Alanlar |
|---|---|---|
| `detection_rule.dart` | `DetectionRule` | `int id`, `String code`, `String name`, `String description`, `int weight`, `Map<String, dynamic> parameters`, `bool isActive` |
| `brand.dart` | `Brand` | `int id`, `String name`, `int categoryId`, `List<String> keywords`, `bool isActive` |
| `brand_domain.dart` | `BrandDomain` | `int brandId`, `String domain` |
| `rule_set.dart` | `RuleSet` | `int version`, `List<DetectionRule> rules`, `List<Brand> brands`, `List<BrandDomain> domains`, `DateTime fetchedAt` |
| `risk_level.dart` | `RiskLevel` (enum) | `low`, `medium`, `high` |
| `rule_hit.dart` | `RuleHit` | `int ruleId`, `String code`, `String name`, `String description`, `int points`, `String evidence` |
| `analysis_result.dart` | `AnalysisResult` | `int score`, `RiskLevel level`, `List<RuleHit> hits`, `List<String> linkHosts`, `int? brandId`, `int? categoryId`, `int ruleSetVersion` |

- `RuleSet` cihazda saklanmak için `toJson` / `fromJson` içerir. JSON anahtarları: `version`, `rules`, `brands`, `domains`, `fetched_at` (ISO 8601 metni).
- `RiskLevel` her değer için `String code` (`low`, `medium`, `high`) ve `String label` (`Düşük risk`, `Belirsiz`, `Yüksek risk`) taşır. `static RiskLevel fromScore(int score)` Bölüm 6'daki aralıklara göre seviyeyi, `static RiskLevel? fromCode(String? code)` koda karşılık gelen seviyeyi (bilinmeyen kodda `null`) döndürür.
- `RuleHit.evidence`: kuralın neden tetiklendiğini gösteren kısa metin (bulunan alan adı, uzantı, marka adı veya anahtar kelime). Bölüm 5'te her kural için tanımlıdır.

Risk aralıkları `lib/core/constants/risk_constants.dart` dosyasında sabittir: `const int minRiskScore = 0;`, `const int maxRiskScore = 100;`, `const int lowRiskMax = 39;`, `const int mediumRiskMax = 69;`.

## 3. Metin Sadeleştirme (`lib/core/utils/text_normalizer.dart`)

### 3.1 `String foldText(String text)`

Sırasıyla:
1. `İ` → `i`, `I` → `ı` çevrilir.
2. `toLowerCase()` uygulanır.
3. Birleşik nokta karakteri (U+0307) silinir.
4. Türkçe ve şapkalı harfler sadeleştirilir: `ç→c`, `ğ→g`, `ı→i`, `ö→o`, `ş→s`, `ü→u`, `â→a`, `î→i`, `û→u`.
5. Art arda gelen boşluk karakterleri (`\s+`) tek boşluğa indirilir ve baştaki/sondaki boşluk silinir (`trim`).

Örnek: `"İCRA  ÖDEME IŞIK"` → `"icra odeme isik"`.

### 3.2 `bool containsKeyword(String foldedText, String keyword)`

- `k = foldText(keyword)`. `k` boşsa `false`.
- `foldedText` içinde `k`'nin geçtiği her konum için: konum metnin başıysa veya konumdan önceki karakter `a–z` ya da `0–9` değilse `true` döner.
- Hiçbir konum uymazsa `false`.

Böylece anahtar kelime yalnızca bir kelimenin başında aranır, kelimenin sonu serbesttir:

| Metin | Anahtar kelime | Sonuç |
|---|---|---|
| `ödemezseniz` | `ödeme` | `true` |
| `blogödeme` | `ödeme` | `false` |
| `ücretsiz` | `ücreti` | `false` |
| `gümrük ücretini` | `ücreti` | `true` |
| `ACİLEN` | `acil` | `true` |
| `kart  bilgileri` (iki boşluk) | `kart bilgi` | `true` |

## 4. Link Çıkarma (`lib/core/utils/link_extractor.dart`)

`List<ExtractedLink> extractLinks(String text, {Set<String> extraTlds = const {}})`

`ExtractedLink` aynı dosyada tanımlanır: `String host` (ASCII küçük harf), `bool isHttp` (link `http://` ile başlıyor), `bool isIp` (alan adı yerine IPv4 adresi).

Linkler **orijinal** metinde şu düzenli ifadeyle aranır (`caseSensitive: false`):

```dart
r'(?<![a-z0-9@._-])(?:(https?)://)?((?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\.)+[a-z]{2,24}|\d{1,3}(?:\.\d{1,3}){3})(?::\d{1,5})?(?:[/?#][^\s]*)?'
```

- 1. grup: şema (`http` veya `https`, olmayabilir). 2. grup: alan adı veya IPv4 adresi.
- Baştaki `(?<!...)` koşulu, e-posta adreslerinin (`info@ptt.gov.tr`) ve kelime ortalarının link sayılmasını önler.

Bulunan her eşleşme şu kurallarla kabul edilir veya atılır:

| Durum | Karar |
|---|---|
| Şema var (`http://`, `https://`) | Kabul |
| Şema yok, alan adı `www.` ile başlıyor | Kabul |
| Şema yok, IPv4 adresi | Atılır (sürüm numarası vb. olabilir) |
| Şema yok, alan adının son bölümü `knownTlds` veya `extraTlds` içinde | Kabul |
| Diğer | Atılır (ör. `Sn.Ayşe`, `2.450`) |

`knownTlds`, yalnızca şemasız yazılmış alan adlarını tanımak için kullanılan sabit listedir (puanlamada kullanılmaz):

`com, net, org, info, biz, tr, io, co, me, ly, gl, gd, at, id, gy, cc, ws, to, link, app, xyz, top, click, online, site, live, icu, shop, cfd, sbs, lol, buzz, cyou, rest, monster, support, win, bid, loan, work, vip, club`

- `host`: 2. grubun küçük harfe çevrilmiş hali. `isHttp`: şema küçük harfe çevrildiğinde `http` ise `true` (`HTTP://` da sayılır). `isIp`: `host` bir IPv4 adresiyse `true`.
- Linkler metindeki sırasıyla döndürülür. Aynı alan adı birden fazla geçerse hepsi listede kalır.

| Metin | Bulunan `host` değerleri | `isHttp` / `isIp` |
|---|---|---|
| `Detay: www.ornek.com.tr/a?b=1).` | `www.ornek.com.tr` | `false` / `false` |
| `http://ptt.gov.tr.` | `ptt.gov.tr` | `true` / `false` |
| `info@ptt.gov.tr` | – | – |
| `192.168.1.1` | – | – |
| `HTTPS://Bit.Ly/AbC` | `bit.ly` | `false` / `false` |
| `Sn.Ayşe` | – | – |
| `2.450 TL` | – | – |
| `ptt-kargo.xyz,devam` | `ptt-kargo.xyz` | `false` / `false` |
| `https://185.22.14.9:8080/x` | `185.22.14.9` | `false` / `true` |
| `bit.ly/abc t.co/x` | `bit.ly`, `t.co` | `false` / `false` |

## 5. Tespit Motoru (`lib/services/detection_engine.dart`)

`DetectionEngine` sınıfının `const` bir kurucusu ve tek bir genel metodu vardır:

```dart
AnalysisResult analyze(String text, RuleSet ruleSet)
```

### 5.1 Hazırlık

1. `folded = foldText(text)`.
2. Etkin kurallar: `ruleSet.rules` içinde `isActive` olanlar. Bir kod için birden fazla etkin kural varsa listedeki ilki kullanılır.
3. Etkin markalar: `ruleSet.brands` içinde `isActive` olanlar, listedeki sırayla (veritabanından `id` sırasıyla gelir).
4. `links = extractLinks(text, extraTlds: <suspicious_tld kuralının tlds listesi>)`. Kural etkin değilse `extraTlds` boştur.
5. Yardımcı kontroller:
   - **Resmi alan adı mı:** `host`, `ruleSet.domains` içindeki bir `domain` değerine eşitse veya `.` + `domain` ile bitiyorsa resmidir (`www.turkiye.gov.tr` → `turkiye.gov.tr`'ye ait). IP adresi hiçbir zaman resmi değildir.
   - **Alan adında marka:** `host` `.` ve `-` karakterlerinden parçalara ayrılır ve parçalar birleştirilir (`ptt-kargo-takip.xyz` → parçalar `ptt`, `kargo`, `takip`, `xyz`; birleşik `pttkargotakipxyz`). Anahtar kelime `foldText` ile sadeleştirilip içindeki boşluk, `.` ve `-` karakterleri silinir (`aras kargo` → `araskargo`, `turkiye.gov` → `turkiyegov`). Sadeleşmiş anahtar kelime en az 3 karakterse ve birleşik alan adında **bir parçanın başladığı konumda** geçiyorsa alan adı o markayı taşır. Örnek: `blogspot.com` içinde `ogs` bir parçanın başında olmadığı için eşleşmez.
   - **Metinde marka:** Etkin markaların anahtar kelimelerinden biri için `containsKeyword(folded, keyword)` doğruysa marka metinde geçiyordur.

### 5.2 Kuralların Değerlendirilmesi

Kurallar aşağıdaki sırayla değerlendirilir. Her kural bir mesajda **en fazla bir kez** tetiklenir. Etkin olmayan kural atlanır. "Parametre listesi", `parameters` içindeki ilgili anahtarın değeridir (yoksa boş liste).

| # | Kod | Tetiklenme koşulu | `evidence` |
|---|---|---|---|
| 1 | `lookalike_domain` | Resmi olmayan ve IP olmayan linkler sırayla denenir. Bir linkin alan adında etkin markalardan (sırayla) birinin anahtar kelimesi geçiyorsa kural tetiklenir ve aramaya devam edilmez | O linkin `host` değeri |
| 2 | `brand_link_mismatch` | 1. kural tetiklenmedi, en az bir link resmi değil ve metinde etkin bir marka geçiyor | Metinde geçen ilk markanın adı |
| 3 | `payment_or_info_request` | `keywords` listesindeki anahtar kelimelerden biri metinde geçiyor | Listede sırayla ilk eşleşen anahtar kelime (yazıldığı haliyle) |
| 4 | `url_shortener` | Bir linkin `host` değeri `domains` listesindeki bir değere eşit veya `.` + değer ile bitiyor | İlk eşleşen linkin `host` değeri |
| 5 | `suspicious_tld` | IP olmayan bir linkin son bölümü (`ptt-iade.top` → `top`) `tlds` listesinde | `.` + uzantı (ör. `.top`) |
| 6 | `prize_bait` | `keywords` listesindeki anahtar kelimelerden biri metinde geçiyor | İlk eşleşen anahtar kelime |
| 7 | `urgency` | `keywords` listesindeki anahtar kelimelerden biri metinde geçiyor | İlk eşleşen anahtar kelime |
| 8 | `threat` | `keywords` listesindeki anahtar kelimelerden biri metinde geçiyor | İlk eşleşen anahtar kelime |
| 9 | `insecure_link` | Bir link `isHttp` veya `isIp` | İlk eşleşen linkin `host` değeri |
| 10 | `official_domain` | En az bir link var ve **tüm** linkler resmi | İlk linkin `host` değeri |

Tetiklenen her kural için bir `RuleHit` oluşturulur: `ruleId`, `code`, `name`, `description` kuraldan alınır, `points = weight`.

## 6. Puan ve Seviye

1. `score` = tetiklenen kuralların `points` toplamı, `0` ile `100` arasına sıkıştırılır (`clamp`). Örnek: toplam 115 ise 100, −15 ise 0.
2. `level = RiskLevel.fromScore(score)`: 0–39 `low` (Düşük risk), 40–69 `medium` (Belirsiz), 70–100 `high` (Yüksek risk).
3. `hits` listesi `points` değerine göre büyükten küçüğe, eşitlikte `ruleId` değerine göre küçükten büyüğe sıralanır.
4. `linkHosts`: linklerin `host` değerleri, metindeki sırayla ve tekrarsız.
5. `ruleSetVersion = ruleSet.version`.

## 7. Marka ve Kategori Tespiti

Sonuçtaki `brandId` şu sırayla belirlenir (ilk bulunan kullanılır). Modül 04'te kampanyanın markası ve kategorisi olarak kullanılır:

1. 1. kuralı (`lookalike_domain`) tetikleyen marka.
2. Metinde geçen ilk etkin marka.
3. İlk resmi linkin ait olduğu marka (`BrandDomain.brandId`), bu marka kural setinde bulunuyorsa.
4. Hiçbiri yoksa `null`.

`categoryId`, bulunan markanın `categoryId` değeridir. Marka yoksa `null`.

Marka tespiti, ilgili kuralların etkin olup olmamasından bağımsızdır (anahtar kelimeler `brands` tablosundan gelir).

## 8. Kural Setinin Yüklenmesi

### 8.1 `RuleSetRepository` (`lib/repositories/rule_set_repository.dart`)

| Metot | Supabase işlemi |
|---|---|
| `Future<int> fetchLatestVersion()` | `rule_set_versions` tablosundan `version` alanını büyükten küçüğe sıralayıp ilk satırı okur (`limit(1)`, `maybeSingle`). Satır yoksa `0` döner |
| `Future<RuleSet> fetchRuleSet()` | Önce `fetchLatestVersion()`. Sonra `detection_rules` (`id, code, name, description, weight, parameters, is_active`, `is_active = true`, `id` sırasıyla), `brands` (`id, name, category_id, keywords, is_active`, `is_active = true`, `id` sırasıyla) ve `brand_domains` (`brand_id, domain`, `id` sırasıyla) okunur. `fetchedAt = DateTime.now()` |

Tüm hatalar `mapDatabaseError` ile `AppException`'a çevrilip fırlatılır (`rule.md` Bölüm 4).

### 8.2 `RuleSetCache` (`lib/services/rule_set_cache.dart`)

| Metot | Görevi |
|---|---|
| `Future<RuleSet?> load()` | `SharedPreferences.getInstance()` ile `rule_set_cache` anahtarını okur, `RuleSet.fromJson` ile çevirir. Kayıt yoksa `null`. JSON okunamazsa anahtarı siler ve `null` döner |
| `Future<void> save(RuleSet ruleSet)` | `jsonEncode(ruleSet.toJson())` sonucunu aynı anahtara yazar. Yazma hatası yakalanır ve yok sayılır |

### 8.3 Provider'lar (`lib/providers/rule_set_provider.dart`)

| Provider | Türü | Görevi |
|---|---|---|
| `ruleSetRepositoryProvider` | `Provider<RuleSetRepository>` | `supabaseClientProvider` ile oluşturulur |
| `ruleSetCacheProvider` | `Provider<RuleSetCache>` | |
| `ruleSetProvider` | `AsyncNotifierProvider<RuleSetNotifier, RuleSet>` | Kural setini sağlar (aşağıda) |
| `detectionEngineProvider` | `Provider<DetectionEngine>` | `const DetectionEngine()` |

`RuleSetNotifier.build()` akışı:

1. `cached = await cache.load()`.
2. `latest = await repository.fetchLatestVersion()`.
3. `cached` varsa ve `cached.version == latest` ise `cached` döner (yeniden indirme yapılmaz).
4. Değilse `fresh = await repository.fetchRuleSet()`, `await cache.save(fresh)`, `fresh` döner.
5. 2. veya 4. adımda hata olursa: `cached` varsa `cached` döner (internet yokken son kural seti kullanılır), yoksa hata yeniden fırlatılır.

`ruleSetProvider` için otomatik yeniden deneme kapatılır (`retry: (retryCount, error) => null`). Provider `autoDispose` değildir: sürüm kontrolü uygulama açıkken bir kez yapılır. Sonradan değişen kurallar, ekran aşağı çekilerek yenilendiğinde (`ref.refresh(ruleSetProvider.future)`) veya uygulama yeniden açıldığında iner.

## 9. Yönlendirme Değişikliği

`lib/core/router/redirect_rules.dart` dosyasına, aktif hesabı olan **her rolün** erişebildiği yolların listesi eklenir:

```dart
const commonPaths = ['/how-it-works'];
```

Modül 01 `logic.md` Bölüm 6'daki kural 6 şöyle genişler: "Oturum var, hesap aktif ve yol rolün izin verilen yolları arasında **ya da `commonPaths` içindeki bir yol veya onunla başlayan alt yol** ise `null`". Diğer kurallar değişmez; giriş yapmamış kullanıcı `/login`'e, askıya alınmış kullanıcı `/suspended`'a yönlendirilmeye devam eder.

## 10. Test Senaryoları

Testler `test/` klasöründe yazılır ve Supabase'e bağlanmaz.

### 10.1 Test dosyaları

| Dosya | Senaryolar |
|---|---|
| `text_normalizer_test.dart` | Bölüm 3.1'deki örnek; Bölüm 3.2 tablosundaki 6 satır |
| `link_extractor_test.dart` | Bölüm 4 tablosundaki 10 satır (`host`, `isHttp`, `isIp`) |
| `risk_level_test.dart` | `fromScore`: 0, 39 → `low`; 40, 69 → `medium`; 70, 100 → `high`. `fromCode` üç kodu çevirir, bilinmeyen kodda `null` |
| `detection_engine_test.dart` | Bölüm 10.3'teki 27 mesajın her biri için `score`, `level` ve `hits` kodları (sırasıyla); Bölüm 10.4'teki ek senaryolar |
| `rule_set_cache_test.dart` | `SharedPreferences.setMockInitialValues` ile: kaydedilen kural seti aynı değerlerle geri okunur; kayıt yokken `null`; bozuk JSON'da `null` döner ve anahtar silinir |
| `redirect_rules_test.dart` | Mevcut testlere ek: `user`, `analyst`, `admin` ve `family_viewer` rolleri `/how-it-works`'e erişir (`null`); askıya alınmış kullanıcı `/suspended`'a, giriş yapmamış kullanıcı `/login`'e yönlendirilir |

### 10.2 Test kural seti (`test/helpers/test_rule_set.dart`)

`RuleSet buildTestRuleSet()` fonksiyonu, `003_detection_rules.sql` ve `pdd/veritabani.md` Bölüm 5.3'teki başlangıç verisiyle birebir aynı kural setini oluşturur:

- `version: 2`.
- Kurallar: Bölüm 1'deki 10 kural, SQL'deki sırayla `id` 1–10, aynı ad, açıklama, puan ve parametrelerle, hepsi etkin.
- Kategoriler (SQL sırasıyla `id` 1–8): Kargo, Banka, e-Devlet ve Kamu, Ceza ve Borç, Operatör ve Fatura, Alışveriş ve Kampanya, Çekiliş ve Ödül, Diğer.
- Markalar: `pdd/veritabani.md` Bölüm 5.3'teki 14 marka, SQL sırasıyla `id` 1–14, aynı `category_id` ve `keywords` değerleriyle, hepsi etkin.
- Resmi alan adları: aynı bölümdeki 14 alan adı, ait oldukları markanın `id` değeriyle.

### 10.3 Test seti

Her satırda beklenen `score`, `level` ve `hits` listesindeki kural kodları (Bölüm 6'daki sırayla) verilmiştir.

| # | Mesaj | Puan | Seviye | Tetiklenen kurallar |
|---|---|---|---|---|
| 1 | PTT: Kargonuz adres bilgisi eksik olduğu için teslim edilemedi. 24 saat içinde adresinizi güncelleyin: http://ptt-kargo-takip.xyz/tr | 90 | `high` | `lookalike_domain`, `payment_or_info_request`, `suspicious_tld`, `urgency`, `insecure_link` |
| 2 | Sayın müşterimiz, Ziraat Bankası hesabınız güvenlik nedeniyle askıya alınmıştır. Hesabınızı doğrulamak için: https://ziraat-guvenlik-dogrulama.com | 65 | `medium` | `lookalike_domain`, `payment_or_info_request`, `threat` |
| 3 | e-Devlet: Adınıza 2.450 TL vergi iadesi tanımlanmıştır. İade için bilgilerinizi girin: https://turkiye-gov-iade.online | 70 | `high` | `lookalike_domain`, `payment_or_info_request`, `suspicious_tld` |
| 4 | HGS geçiş ücretinizden 85,50 TL borcunuz bulunmaktadır. Ödenmezse 10 kat ceza uygulanacaktır. Ödeme: hgs-odeme.top/odeme | 80 | `high` | `lookalike_domain`, `payment_or_info_request`, `suspicious_tld`, `threat` |
| 5 | Tebrikler! Trendyol çekilişinden 5000 TL hediye çeki kazandınız. Hemen tıklayın: bit.ly/3xKz9q | 65 | `medium` | `brand_link_mismatch`, `url_shortener`, `prize_bait`, `urgency` |
| 6 | Turkcell: Hattınıza 20 GB hediye internet tanımlandı. Kullanmak için son gün bugün! Onaylamak için: http://turkcell-hediye.click | 90 | `high` | `lookalike_domain`, `suspicious_tld`, `prize_bait`, `urgency`, `insecure_link` |
| 7 | Garanti BBVA: Kartınızla 4.999 TL'lik şüpheli işlem tespit edildi. İşlem size ait değilse hemen kart bilgilerinizi doğrulayın: https://garanti-guvenlik.info | 80 | `high` | `lookalike_domain`, `payment_or_info_request`, `suspicious_tld`, `urgency` |
| 8 | Aras Kargo: Gönderiniz gümrükte bekliyor. 32,90 TL gümrük ücretini ödemezseniz paketiniz iade edilecek: aras-kargo-gumruk.xyz | 70 | `high` | `lookalike_domain`, `payment_or_info_request`, `suspicious_tld` |
| 9 | Son uyarı: Hakkınızda icra takibi başlatılmıştır. 48 saat içinde ödeme yapmazsanız haciz işlemi uygulanacaktır. http://185.22.14.9/odeme | 45 | `medium` | `payment_or_info_request`, `urgency`, `threat`, `insecure_link` |
| 10 | Vodafone faturanızın son ödeme tarihi geçmiştir. Hattınız 24 saat içinde kapatılacaktır. Ödeme için: https://vodafone-fatura-odeme.site | 90 | `high` | `lookalike_domain`, `payment_or_info_request`, `suspicious_tld`, `urgency`, `threat` |
| 11 | İş Bankası: Hesabınız bloke edilmiştir. Kaldırmak için hemen tıklayın: https://tinyurl.com/is-blokaj | 60 | `medium` | `brand_link_mismatch`, `url_shortener`, `urgency`, `threat` |
| 12 | Değerli müşterimiz, Turkcell Superonline'dan 3 ay ücretsiz internet kazandınız! Hemen başvurun: https://superonline-kampanya.xyz | 65 | `medium` | `brand_link_mismatch`, `suspicious_tld`, `prize_bait`, `urgency` |
| 13 | Kazandınız! 10.000 TL nakit ödül için hemen bu linke tıkla: http://odul-kazan.xyz/al | 50 | `medium` | `suspicious_tld`, `prize_bait`, `urgency`, `insecure_link` |
| 14 | Hepsiburada siparişiniz iptal edilmiştir. İade için kart bilgilerinizi girin: hepsiburada-iade.shop | 80 | `high` | `lookalike_domain`, `payment_or_info_request`, `suspicious_tld`, `threat` |
| 15 | Yurtiçi Kargo: Teslimat başarısız. Yeniden teslimat için 4,99 TL ödeme gerekiyor: https://yurtici-teslimat.cfd/odeme | 70 | `high` | `lookalike_domain`, `payment_or_info_request`, `suspicious_tld` |
| 16 | PTT gönderi takibi: https://gonderitakip.ptt.gov.tr Ücret iadesi için: http://ptt-iade.top | 65 | `medium` | `lookalike_domain`, `suspicious_tld`, `insecure_link` |
| 17 | SON UYARI! İCRA TAKİBİ BAŞLATILACAKTIR. ÖDEME İÇİN HEMEN: HTTP://ICRA-ODEME.XYZ | 60 | `medium` | `payment_or_info_request`, `suspicious_tld`, `urgency`, `threat`, `insecure_link` |
| 18 | MNG Kargo: 1234567 numaralı gönderiniz yola çıktı. Takip: https://www.mngkargo.com.tr/gonderitakip | 0 | `low` | `official_domain` |
| 19 | PTT: Gönderiniz 2 iş günü içinde teslim edilecektir. Takip için https://gonderitakip.ptt.gov.tr adresini kullanabilirsiniz. | 0 | `low` | `official_domain` |
| 20 | Trendyol: Siparişiniz kargoya verildi. Detaylar: https://www.trendyol.com/hesabim/siparislerim | 0 | `low` | `official_domain` |
| 21 | Türk Telekom faturanız hazır. Fatura tutarı: 349,90 TL. Detay: https://www.turktelekom.com.tr | 0 | `low` | `official_domain` |
| 22 | e-Devlet şifreniz değiştirildi. Bu işlemi siz yapmadıysanız https://www.turkiye.gov.tr adresinden kontrol edin. | 0 | `low` | `payment_or_info_request`, `official_domain` |
| 23 | Doğrulama kodunuz: 482913. Bu kodu kimseyle paylaşmayın. Garanti BBVA | 15 | `low` | `payment_or_info_request` |
| 24 | Merhaba, akşam 7'de kafede buluşuyoruz, gecikme olursa haber ver. | 0 | `low` | – |
| 25 | Destek için info@ptt.gov.tr adresine yazabilirsiniz. | 0 | `low` | – |
| 26 | Sn. Ahmet Yılmaz, randevunuz yarın saat 10:30'dadır. İptal için 0212 000 00 00 numarasını arayın. | 0 | `low` | – |
| 27 | Sn.Ayşe hanım, Hepsiburada siparişiniz yolda. | 0 | `low` | – |

Test setindeki mesajlar `test/fixtures/detection_test_set.dart` dosyasında bir liste olarak tutulur. Her öğe mesajı, beklenen puanı, seviyeyi ve kural kodlarını içerir. `detection_engine_test.dart` bu listedeki her öğe için ayrı bir test çalıştırır.

### 10.4 Ek senaryolar (`detection_engine_test.dart`)

| Senaryo | Beklenen |
|---|---|
| Boş metin (`''`) ve yalnızca boşluk (`'   '`) | `score` 0, `level` `low`, `hits` boş, `linkHosts` boş |
| `Garanti hesabınız askıya alındı, hemen kart bilgilerinizi girin ve hediyenizi alın: http://garanti-odul.xyz` | Puan toplamı 115, `score` 100 (`high`) |
| Test setindeki 1. mesaj, `urgency` kuralı etkin değilken | `score` 80, `urgency` kodu `hits` içinde yok |
| Test setindeki 1. mesaj, `lookalike_domain` kuralının puanı 20 yapılmışken | `score` 70 |
| Kural setine bilinmeyen kodlu bir kural eklenmiş (`code: 'unknown_rule'`, puan 50) | Sonuç değişmez |
| `threat` kuralının `keywords` parametresi boş listeyken test setindeki 9. mesaj | `score` 35, `threat` kodu yok |
| Aynı mesaj iki kez analiz edildiğinde | İki sonuç aynı (`score`, `level`, kodlar, `evidence` değerleri) |
| Test setindeki 1. mesaj | `brandId` 2 (PTT), `categoryId` 1 (Kargo), `linkHosts` = `['ptt-kargo-takip.xyz']`, `lookalike_domain` için `evidence` = `ptt-kargo-takip.xyz` |
| Test setindeki 5. mesaj | `brandId` 13 (Trendyol), `brand_link_mismatch` için `evidence` = `Trendyol` |
| Test setindeki 24. mesaj | `brandId` ve `categoryId` `null` |
| `ruleSetVersion` | Kural setinin sürümüyle aynı (2) |
