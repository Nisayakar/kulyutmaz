# Modül 04 – İhbar ve Doğrulama: İş Mantığı (logic.md)

## 1. Veritabanı Fonksiyonu (`supabase/migrations/004_reports.sql`)

`supabase/migrations/004_reports.sql` dosyası aşağıdaki içerikle **aynen** oluşturulur. Dosya, modül uygulandıktan sonra Supabase SQL Editor'de elle çalıştırılır (`base.md` Bölüm 7). Yeni tablo veya kolon eklenmez.

```sql
-- =====================================================================
-- Modül 04 – İhbar ve topluluk doğrulaması
-- Supabase SQL Editor'de bir kez çalıştırılır.
-- =====================================================================

create or replace function public.submit_report(
  p_masked_text text,
  p_skeleton text,
  p_fingerprint_hash text,
  p_primary_domain text,
  p_risk_score integer,
  p_risk_level text,
  p_source text,
  p_brand_id integer,
  p_category_id integer,
  p_rule_hits jsonb
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid := auth.uid();
  v_brand_id integer;
  v_category_id smallint;
  v_domain text;
  v_campaign public.campaigns%rowtype;
  v_report_id uuid;
  v_newly_verified boolean := false;
begin
  -- 1. Yetki: yalnızca aktif 'user' rolü ihbar eder.
  if v_user_id is null or not public.has_role('user') then
    raise exception 'not_allowed';
  end if;

  -- 2. Girdi kontrolü: yalnızca orta ve yüksek risk, seviye puana uygun olmalı.
  if p_masked_text is null or btrim(p_masked_text) = '' or char_length(p_masked_text) > 2000
     or p_skeleton is null or btrim(p_skeleton) = '' or char_length(p_skeleton) > 2000
     or p_risk_score is null or p_risk_score < 40 or p_risk_score > 100
     or p_risk_level is distinct from (case when p_risk_score >= 70 then 'high' else 'medium' end)
     or p_source is null or p_source not in ('manual', 'share', 'sms') then
    raise exception 'invalid_input';
  end if;

  -- 3. Özet şablondan yeniden hesaplanır; eşleşmezse ihbar reddedilir.
  if p_fingerprint_hash is distinct from encode(sha256(convert_to(p_skeleton, 'UTF8')), 'hex') then
    raise exception 'invalid_fingerprint';
  end if;

  -- 4. Günlük sınır: son 24 saatte en fazla 20 ihbar.
  if (select count(*) from public.reports
      where reporter_id = v_user_id
        and created_at > now() - interval '24 hours') >= 20 then
    raise exception 'rate_limited';
  end if;

  -- 5. Marka varsa kategori markadan alınır; yoksa gönderilen kategori kontrol edilir.
  select b.id, b.category_id into v_brand_id, v_category_id
  from public.brands b
  where b.id = p_brand_id and b.is_active;

  if v_brand_id is null then
    select c.id into v_category_id
    from public.categories c
    where c.id = p_category_id and c.is_active;
  end if;

  v_domain := nullif(lower(btrim(coalesce(p_primary_domain, ''))), '');
  if v_domain is not null and char_length(v_domain) > 253 then
    v_domain := null;
  end if;

  -- 6. Kampanya: şablon yeniyse oluşturulur, varsa kilitlenip kullanılır.
  insert into public.campaigns (fingerprint_hash, skeleton, primary_domain, category_id, brand_id)
  values (p_fingerprint_hash, p_skeleton, v_domain, v_category_id, v_brand_id)
  on conflict (fingerprint_hash) do nothing;

  select * into v_campaign
  from public.campaigns
  where fingerprint_hash = p_fingerprint_hash
  for update;

  -- 7. İhbar: bir kullanıcı bir kampanyayı bir kez ihbar eder.
  begin
    insert into public.reports (reporter_id, campaign_id, masked_text, risk_score, risk_level, source)
    values (v_user_id, v_campaign.id, p_masked_text, p_risk_score, p_risk_level, p_source)
    returning id into v_report_id;
  exception when unique_violation then
    raise exception 'already_reported';
  end;

  -- 8. Tetiklenen kurallar: bilinmeyen kural ve aralık dışı puan yok sayılır.
  insert into public.report_rule_hits (report_id, rule_id, points)
  select v_report_id, h.rule_id, h.points
  from jsonb_to_recordset(coalesce(p_rule_hits, '[]'::jsonb)) as h(rule_id integer, points integer)
  where h.points between -100 and 100
    and exists (select 1 from public.detection_rules r where r.id = h.rule_id)
  on conflict (report_id, rule_id) do nothing;

  -- 9. Sayaçlar ve boş kampanya alanları.
  update public.campaigns c
  set report_count = s.report_count,
      unique_reporter_count = s.unique_reporter_count,
      avg_risk_score = s.avg_risk_score,
      last_seen_at = now(),
      primary_domain = coalesce(c.primary_domain, v_domain),
      brand_id = coalesce(c.brand_id, v_brand_id),
      category_id = coalesce(c.category_id, v_category_id)
  from (
    select count(*)::integer as report_count,
           count(distinct r.reporter_id)::integer as unique_reporter_count,
           round(avg(r.risk_score), 2) as avg_risk_score
    from public.reports r
    where r.campaign_id = v_campaign.id
  ) s
  where c.id = v_campaign.id
  returning c.* into v_campaign;

  -- 10. Topluluk doğrulaması: en az 3 farklı kullanıcı ve ortalama risk en az 50.
  if v_campaign.status = 'pending'
     and v_campaign.unique_reporter_count >= 3
     and v_campaign.avg_risk_score >= 50 then
    update public.campaigns
    set status = 'verified',
        verified_by = 'community',
        verified_at = now()
    where id = v_campaign.id
    returning * into v_campaign;

    v_newly_verified := true;

    insert into public.notifications (user_id, type, title, body, related_id)
    select distinct r.reporter_id,
           'report_result',
           'İhbarın doğrulandı',
           'İhbar ettiğin mesaj, başka kullanıcıların ihbarlarıyla birlikte dolandırıcılık olarak doğrulandı. Teşekkürler!',
           v_campaign.id
    from public.reports r
    where r.campaign_id = v_campaign.id;
  end if;

  return jsonb_build_object(
    'report_id', v_report_id,
    'campaign_id', v_campaign.id,
    'status', v_campaign.status,
    'unique_reporter_count', v_campaign.unique_reporter_count,
    'newly_verified', v_newly_verified
  );
end;
$$;

revoke all on function public.submit_report(text, text, text, text, integer, text, text, integer, integer, jsonb) from public, anon;
grant execute on function public.submit_report(text, text, text, text, integer, text, text, integer, integer, jsonb) to authenticated;
```

- `sha256(bytea)` PostgreSQL'in kendi fonksiyonudur (11 ve sonrası), eklenti gerekmez.
- Fonksiyon `security definer` olduğu için RLS'e takılmadan `campaigns`, `reports`, `report_rule_hits` ve `notifications` tablolarına yazar. Kullanıcılar bu tablolara doğrudan yazamaz (`pdd/veritabani.md` Bölüm 1, kural 7).
- Hatalar `raise exception '<kod>'` ile döner; Supabase bunu `PostgrestException` olarak iletir ve `message` alanı koddur (`rule.md` Bölüm 6).

## 2. Kişisel Veri Maskeleme (`lib/core/utils/personal_data_masker.dart`)

### 2.1 Link konumları

Modül 02'deki `ExtractedLink` sınıfına (`lib/core/utils/link_extractor.dart`) iki alan eklenir: `int start` ve `int end`. Değerler düzenli ifade eşleşmesinin `match.start` ve `match.end` değerleridir (linkin metindeki başlangıç ve bitiş konumu). `extractLinks` fonksiyonunun hangi linkleri kabul ettiği değişmez.

### 2.2 Türler

Aynı dosyada:

```dart
enum MaskType {
  iban('[IBAN]', 'IBAN'),
  card('[KART]', 'Kart numarası'),
  nationalId('[TCKN]', 'TC kimlik no'),
  phone('[TELEFON]', 'Telefon'),
  name('[İSİM]', 'İsim');

  const MaskType(this.token, this.label);
  final String token;
  final String label;
}
```

`MaskResult`: `String text` (maskelenmiş metin), `Map<MaskType, int> counts` (yalnızca en az bir kez maskelenen türler), `int get total` (sayıların toplamı).

### 2.3 `MaskResult maskPersonalData(String text)`

1. `links = extractLinks(text)` (`extraTlds` verilmez; böylece sonuç kural setine bağlı olmaz).
2. Metin, linklerin `start`–`end` aralıkları dışında kalan **parçalara** bölünür. Link aralıkları olduğu gibi bırakılır.
3. Her parçaya aşağıdaki desenler **bu sırayla** uygulanır; her eşleşme türün işaretiyle değiştirilir ve sayılır:

| Sıra | Tür | Desen (Dart `RegExp`) |
|---|---|---|
| 1 | `iban` | `r'(?<![A-Za-z0-9])TR\d{2}(?: ?\d{4}){5} ?\d{2}(?!\d)'`, `caseSensitive: false` |
| 2 | `card` | `r'(?<!\d)(?:\d[ -]?){12,18}\d(?!\d)'` |
| 3 | `nationalId` | `r'(?<!\d)[1-9]\d{10}(?!\d)'` |
| 4 | `phone` | `r'(?<!\d)(?:(?:\+\|00)?90[ -]?)?(?:\(?0\)?[ -]?)?\(?[2-5]\d{2}\)?[ -]?\d{3}[ -]?\d{2}[ -]?\d{2}(?!\d)'` |
| 5 | `name` | `r'(?<!\p{L})(Sayın\|SAYIN\|Sn\.\|SN\.\|Değerli\|DEĞERLİ)(\s*)[^\s,.!?:;]+(?:\s+\p{Lu}[^\s,.!?:;]*){0,2}'`, `unicode: true` |

   (Tablodaki `\|` karakterleri Markdown kaçışıdır; kodda düz `|` yazılır.)

4. `name` deseninde hitap kalıbı ve ardındaki boşluk korunur, yalnızca isim değiştirilir: `'${m[1]}${m[2]}[İSİM]'`.
5. Parçalar ve link aralıkları sırasıyla birleştirilir.

Sıra önemlidir: IBAN kart deseninden, kart numarası TC kimlik ve telefon desenlerinden önce aranır.

## 3. Şablon ve Özet (`lib/core/utils/fingerprint.dart`)

### 3.1 `String buildSkeleton(String maskedText)`

Sırasıyla:
1. `extractLinks(maskedText)` ile bulunan her link aralığı `' <link> '` ile değiştirilir.
2. `foldText` uygulanır (Modül 02; küçük harf, Türkçe harflerin sadeleşmesi, boşlukların teke inmesi).
3. Sayılar `<sayi>` olur: `RegExp(r'\d+(?:[.,]\d+)*')`.
4. `a–z`, boşluk, `<`, `>`, `[` ve `]` dışındaki her karakter boşluğa çevrilir: `RegExp(r'[^a-z<>\[\] ]')`.
5. Art arda boşluklar teke indirilir, baştaki ve sondaki boşluk silinir.

Maskeleme işaretleri de sadeleşir: `[İSİM]` → `[isim]`, `[TELEFON]` → `[telefon]`.

### 3.2 `String fingerprintHash(String skeleton)`

`sha256.convert(utf8.encode(skeleton)).toString()` (`crypto` paketi). Sonuç 64 karakterlik küçük harf onaltılık metindir ve veritabanındaki `encode(sha256(convert_to(skeleton, 'UTF8')), 'hex')` ile aynıdır.

## 4. İhbar Taslağı (`lib/services/report_draft.dart`)

`ReportDraft`: `String maskedText`, `Map<MaskType, int> maskCounts`, `Map<String, dynamic> params`, `int get maskedCount` (`maskCounts` değerlerinin toplamı).

`ReportDraft buildReportDraft(AnalysisRecord record)`:

1. `mask = maskPersonalData(record.text)`.
2. `maskedText = prepareMessageText(mask.text)` (Modül 03; maskeleme metni uzatırsa 2000 karakterde güvenle keser).
3. `skeleton = prepareMessageText(buildSkeleton(maskedText))`. `<sayi>` ve `<link>` işaretleri şablonu mesajdan uzun yapabilir; sunucunun 2000 karakter sınırı aşılmasın diye şablon da kesilir. Özet kesilmiş şablondan hesaplanır.
4. `params`:

| Anahtar | Değer |
|---|---|
| `p_masked_text` | `maskedText` |
| `p_skeleton` | `skeleton` |
| `p_fingerprint_hash` | `fingerprintHash(skeleton)` |
| `p_primary_domain` | `record.result.linkHosts` boşsa `null`, değilse ilk öğe |
| `p_risk_score` | `record.result.score` |
| `p_risk_level` | `record.result.level.code` |
| `p_source` | `record.source.code` |
| `p_brand_id` | `record.result.brandId` |
| `p_category_id` | `record.result.categoryId` |
| `p_rule_hits` | `record.result.hits` içindeki her kural için `{'rule_id': hit.ruleId, 'points': hit.points}` |

Önizleme ekranı metni ve gizlenen bilgi sayısını bu taslaktan gösterir; servis aynı taslağın `params` değerini gönderir (`rule.md` Bölüm 1).

Aynı dosyada: `bool canReport(AnalysisRecord record)` → `record.reportedAt == null && record.result.level != RiskLevel.low`.

## 5. Cihazdaki Analiz Kaydı

### 5.1 `AnalysisRecord` değişikliği

- İsteğe bağlı alan: `DateTime? reportedAt`. JSON anahtarı `reported_at` (ISO 8601). Değer `null` ise anahtar JSON'a yazılmaz; okurken anahtar yoksa `null`. Böylece Modül 03'te kaydedilmiş eski kayıtlar okunmaya devam eder.
- `AnalysisRecord withReportedAt(DateTime at)`: diğer alanları aynı, `reportedAt` değeri verilen yeni bir kayıt döndürür.

### 5.2 `AnalysisHistoryStore` değişikliği

Aynı dosyada saf yardımcı fonksiyon:

```dart
List<AnalysisRecord> markRecordReported(List<AnalysisRecord> current, String id, DateTime at)
```

`id` değeri eşleşen ve `reportedAt` değeri `null` olan kaydı `withReportedAt(at)` ile değiştirir. Sıra ve diğer kayıtlar değişmez. Eşleşen kayıt yoksa liste aynı içerikle döner.

Yeni metot: `Future<void> markReported(String id, DateTime at)`: `loadAll()` sonucunu `markRecordReported` ile günceller ve yazar.

## 6. Sunucu İşlemleri (`lib/repositories/report_repository.dart`)

### 6.1 Modeller

| Dosya | Sınıf | Alanlar |
|---|---|---|
| `lib/models/campaign_status.dart` | `CampaignStatus` (enum) | `pending` (`Bekliyor`), `verified` (`Doğrulandı`), `safe` (`Güvenli`). Her değer `String code` ve `String label` taşır. `static CampaignStatus fromCode(String? code)` bilinmeyen veya `null` kodda `pending` döner |
| `lib/models/report_outcome.dart` | `ReportOutcome` | `String reportId`, `String campaignId`, `CampaignStatus status`, `int uniqueReporterCount`, `bool newlyVerified`. `fromJson` anahtarları: `report_id`, `campaign_id`, `status`, `unique_reporter_count`, `newly_verified` |
| `lib/models/my_report.dart` | `MyReport` | `String id`, `DateTime createdAt`, `String maskedText`, `int riskScore`, `RiskLevel riskLevel`, `CampaignStatus status`, `String? verifiedBy`, `int uniqueReporterCount`, `List<ReportedRule> rules` |
| `lib/models/my_report.dart` | `ReportedRule` | `String name`, `int points` |

`MyReport.fromJson` (Bölüm 6.2'deki sorgunun bir satırı):
- `id`, `created_at`, `masked_text`, `risk_score` doğrudan okunur.
- `riskLevel` = `RiskLevel.fromCode(risk_level)`; `null` ise `RiskLevel.fromScore(riskScore)`.
- `campaign` nesnesinden `status`, `verified_by`, `unique_reporter_count` okunur. `campaign` `null` ise `status` `pending`, `verifiedBy` `null`, `uniqueReporterCount` 1.
- `rules`: `report_rule_hits` listesindeki her öğe için `ReportedRule(name: rule.name, points: points)`; `rule` `null` ise ad boş metin. Liste `points` değerine göre büyükten küçüğe sıralanır.

### 6.2 `ReportRepository`

`ReportRepository`, yapıcıda `SupabaseClient` alır.

| Metot | Görevi |
|---|---|
| `Future<ReportOutcome> submit(Map<String, dynamic> params)` | `client.rpc('submit_report', params: params)`; sonuç `Map` olarak `ReportOutcome.fromJson` ile çevrilir |
| `Future<List<MyReport>> fetchMyReports()` | `client.from('reports').select(...)`, `.eq('reporter_id', <oturumdaki kullanıcının id'si>)`, `.order('created_at', ascending: false)`, `.limit(100)`; her satır `MyReport.fromJson` |

`fetchMyReports` seçim metni:

```
id, created_at, masked_text, risk_score, risk_level, campaign:campaigns(status, verified_by, unique_reporter_count), report_rule_hits(points, rule:detection_rules(name))
```

Oturumda kullanıcı yoksa `AppException(AppStrings.notAllowed)` fırlatılır. Tüm hatalar `mapReportError` ile çevrilip fırlatılır.

Aynı dosyada üst düzey, saf fonksiyon:

```dart
AppException mapReportError(Object error)
```

| Hata | Sonuç |
|---|---|
| `PostgrestException`, `message` = `already_reported` | `AlreadyReportedException(AppStrings.alreadyReported)` |
| `PostgrestException`, `message` = `rate_limited` | `AppException(AppStrings.reportRateLimited)` |
| `PostgrestException`, `message` = `not_allowed` | `AppException(AppStrings.notAllowed)` |
| Diğer her şey | `mapDatabaseError(error)` (Modül 02; `AppException` aynen döner, internet yoksa `noInternet`, diğerlerinde `genericError`) |

## 7. İhbarın Gönderilmesi (`lib/services/report_service.dart`)

`ReportService`, `ReportRepository` ve `AnalysisHistoryStore` ile oluşturulur.

`Future<ReportOutcome> submit(AnalysisRecord record)`:

1. `draft = buildReportDraft(record)`.
2. `outcome = await repository.submit(draft.params)`.
3. `await store.markReported(record.id, DateTime.now())`. Bu adımın hatası yakalanır ve yok sayılır (ihbar sunucuda kaydedilmiştir).
4. `outcome` döndürülür.

2. adım `AlreadyReportedException` fırlatırsa kayıt yine `markReported` ile işaretlenir (hatası yok sayılır) ve hata yeniden fırlatılır. Diğer hatalarda kayıt **işaretlenmez**.

## 8. Provider'lar (`lib/providers/report_provider.dart`)

| Provider | Türü | Görevi |
|---|---|---|
| `reportRepositoryProvider` | `Provider<ReportRepository>` | `supabaseClientProvider` ile |
| `reportServiceProvider` | `Provider<ReportService>` | `reportRepositoryProvider` ve `analysisHistoryStoreProvider` ile |
| `myReportsProvider` | `FutureProvider.autoDispose<List<MyReport>>` | `repository.fetchMyReports()`. Otomatik yeniden deneme kapalı (`retry: (retryCount, error) => null`) |

## 9. Test Senaryoları

Testler `test/` klasöründe yazılır, Supabase'e ve telefona bağlanmaz. Kural seti olarak Modül 02'deki `buildTestRuleSet()` kullanılır.

### 9.1 Demo mesajları

Üçü aynı kampanyadır (isim, telefon ve saat farklı; şablon aynı). Elle denemede ve testlerde kullanılır:

| Ad | Mesaj |
|---|---|
| Demo A | `Sayın Ahmet Yılmaz, PTT kargonuz teslim edilemedi. 24 saat içinde adresinizi güncelleyin: http://ptt-kargo-takip.xyz/tr Bilgi: 0532 123 45 67` |
| Demo B | `Sayın Ayşe Demir, PTT kargonuz teslim edilemedi. 12 saat içinde adresinizi güncelleyin: http://ptt-kargo-takip.xyz/tr Bilgi: 0505 987 65 43` |
| Demo C | `Sayın Mehmet Kaya, PTT kargonuz teslim edilemedi. 6 saat içinde adresinizi güncelleyin: http://ptt-kargo-takip.xyz/tr Bilgi: 0544 111 22 33` |

Üçünün maskelenmiş metni yalnızca saat sayısında farklıdır, örneğin Demo A: `Sayın [İSİM], PTT kargonuz teslim edilemedi. 24 saat içinde adresinizi güncelleyin: http://ptt-kargo-takip.xyz/tr Bilgi: [TELEFON]`. Şablonları aynıdır:

`sayin [isim] ptt kargonuz teslim edilemedi <sayi> saat icinde adresinizi guncelleyin <link> bilgi [telefon]`

### 9.2 Maskeleme (`personal_data_masker_test.dart`)

| Girdi | Beklenen metin | Beklenen sayılar |
|---|---|---|
| Test setinin 26. mesajı (Modül 02 Bölüm 10.3) | `Sn. [İSİM], randevunuz yarın saat 10:30'dadır. İptal için [TELEFON] numarasını arayın.` | `name` 1, `phone` 1 |
| Test setinin 27. mesajı | `Sn.[İSİM] hanım, Hepsiburada siparişiniz yolda.` | `name` 1 |
| Test setinin 2. mesajı | `Sayın [İSİM], Ziraat Bankası hesabınız …` (geri kalanı aynı) | `name` 1 |
| `Borcunuzu TR12 0006 1005 1978 6457 8413 26 hesabına yatırın. TC: 12345678901, kart 4543 1234 5678 9012, tel +90 532 123 45 67` | `Borcunuzu [IBAN] hesabına yatırın. TC: [TCKN], kart [KART], tel [TELEFON]` | `iban`, `nationalId`, `card`, `phone` 1'er |
| `Bilgi için 05321234567 arayın. Kod: 482913. Tutar 2.450 TL. Takip 1234567` | `Bilgi için [TELEFON] arayın. Kod: 482913. Tutar 2.450 TL. Takip 1234567` | `phone` 1 |
| `SAYIN AHMET YILMAZ, HESABINIZ ASKIYA ALINDI` | `SAYIN [İSİM], HESABINIZ ASKIYA ALINDI` | `name` 1 |
| `Sayın Ahmet Can Yılmaz, kargonuz yolda.` | `Sayın [İSİM], kargonuz yolda.` | `name` 1 |
| `Sayın Müşterimiz Ahmet Yılmaz, borcunuz var.` | `Sayın [İSİM], borcunuz var.` | `name` 1 |
| `IBAN: TR120006100519786457841326 ve link https://site.xyz/12345678901` | `IBAN: [IBAN] ve link https://site.xyz/12345678901` (linkteki sayı maskelenmez) | `iban` 1 |
| Test setinin 1. mesajı | Aynı metin | Boş, `total` 0 |
| Demo A | Bölüm 9.1'deki maskelenmiş metin | `name` 1, `phone` 1, `total` 2 |

### 9.3 Şablon ve özet (`fingerprint_test.dart`)

| Girdi (maskelenmiş metin) | Beklenen şablon |
|---|---|
| Test setinin 1. mesajı | `ptt kargonuz adres bilgisi eksik oldugu icin teslim edilemedi <sayi> saat icinde adresinizi guncelleyin <link>` |
| Test setinin 9. mesajı | `son uyari hakkinizda icra takibi baslatilmistir <sayi> saat icinde odeme yapmazsaniz haciz islemi uygulanacaktir <link>` |
| Test setinin 4. mesajı | `hgs gecis ucretinizden <sayi> tl borcunuz bulunmaktadir odenmezse <sayi> kat ceza uygulanacaktir odeme <link>` |
| Demo A, B ve C'nin maskelenmiş metni | Bölüm 9.1'deki şablon (üçü aynı) |

Ek senaryolar:
- Test setinin 1. mesajının şablonu için `fingerprintHash` = `80a8cf7926105306191b72b3983bc809b76ff5476d519af7894f6ce7ffed863f`.
- Test setinin 1. mesajı ile aynı mesajın `24` yerine `12` ve linki `https://ptt-teslimat.top` olan hâli aynı özeti verir.
- Test setinin 1. ve 9. mesajları farklı özet verir.
- `fingerprintHash` sonucu 64 karakter ve yalnızca `0–9`, `a–f` içerir.

### 9.4 Diğer testler

| Dosya | Senaryolar |
|---|---|
| `link_extractor_test.dart` (ek) | `Takip: https://ptt.gov.tr/x` metninde linkin `start` 7, `end` 27 |
| `report_draft_test.dart` | Demo A'nın analiz kaydı (kaynak `manual`): `p_masked_text` Bölüm 9.1'deki metin, `p_skeleton` Bölüm 9.1'deki şablon, `p_fingerprint_hash` = `fingerprintHash(p_skeleton)`, `p_primary_domain` `ptt-kargo-takip.xyz`, `p_risk_score` ve `p_risk_level` kaydın sonucuyla aynı, `p_source` `manual`, `p_brand_id` 2, `p_category_id` 1, `p_rule_hits` uzunluğu kaydın `hits` uzunluğuna eşit ve her öğede `rule_id` ve `points` var; `maskedCount` 2. Uzun şablon: `'1; ' * 600` metninin kaydında `p_skeleton` 2000 karakterdir ve `p_fingerprint_hash` bu kesilmiş şablonun özetidir. `canReport`: Demo A kaydı `true`; test setinin 24. mesajının kaydı `false`; `reportedAt` dolu kayıt `false` |
| `report_models_test.dart` | `CampaignStatus.fromCode`: üç kod çevrilir, bilinmeyen ve `null` → `pending`. `ReportOutcome.fromJson` tüm alanları okur. `MyReport.fromJson`: tam bir satır tüm alanları doğru okur ve kuralları puana göre büyükten küçüğe sıralar; `campaign` `null` olan satırda `status` `pending`, `uniqueReporterCount` 1; `risk_level` bilinmeyen satırda seviye puandan hesaplanır |
| `report_error_test.dart` | `mapReportError`: `PostgrestException(message: 'already_reported')` → `AlreadyReportedException`, mesaj `Bu mesajı zaten ihbar ettin.`; `rate_limited` ve `not_allowed` → `rule.md` Bölüm 6'daki mesajlar; `invalid_fingerprint` → `genericError`; `SocketException` → `noInternet`; `AppException` aynen döner |
| `analysis_history_store_test.dart` (ek) | `markRecordReported` yalnızca eşleşen kaydı işaretler, sıra değişmez; olmayan `id` listeyi değiştirmez; zaten işaretli kaydın tarihi değişmez. `markReported` sonrası `findById` kaydı `reportedAt` dolu döndürür |
| `analysis_record_test.dart` (ek) | `reportedAt` dolu kayıt JSON'a çevrilip geri okunduğunda tarih aynı; `reported_at` anahtarı olmayan JSON'da `reportedAt` `null`; `reportedAt` `null` iken JSON'da `reported_at` anahtarı yok |
