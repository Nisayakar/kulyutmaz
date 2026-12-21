# Modül 05 – Analist: İş Mantığı (logic.md)

## 1. Veritabanı Fonksiyonları (`supabase/migrations/005_analyst.sql`)

`supabase/migrations/005_analyst.sql` dosyası aşağıdaki içerikle **aynen** oluşturulur. Dosya, modül uygulandıktan sonra Supabase SQL Editor'de elle çalıştırılır (`base.md` Bölüm 7). Yeni tablo veya kolon eklenmez.

```sql
-- =====================================================================
-- Modül 05 – İtiraz ve analist kararları
-- Supabase SQL Editor'de bir kez çalıştırılır.
-- =====================================================================

-- ---------------------------------------------------------------------
-- İtiraz gönderme (user)
-- ---------------------------------------------------------------------
create or replace function public.submit_appeal(
  p_masked_text text,
  p_skeleton text,
  p_fingerprint_hash text,
  p_risk_score integer,
  p_reason text
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid := auth.uid();
  v_reason text := btrim(coalesce(p_reason, ''));
  v_campaign_id uuid;
  v_appeal_id uuid;
begin
  -- 1. Yetki: yalnızca aktif 'user' rolü itiraz eder.
  if v_user_id is null or not public.has_role('user') then
    raise exception 'not_allowed';
  end if;

  -- 2. Girdi kontrolü: yalnızca orta ve yüksek risk, neden 5-500 karakter.
  if p_masked_text is null or btrim(p_masked_text) = '' or char_length(p_masked_text) > 2000
     or p_skeleton is null or btrim(p_skeleton) = '' or char_length(p_skeleton) > 2000
     or p_risk_score is null or p_risk_score < 40 or p_risk_score > 100
     or char_length(v_reason) < 5 or char_length(v_reason) > 500 then
    raise exception 'invalid_input';
  end if;

  -- 3. Özet şablondan yeniden hesaplanır (Modül 04 ile aynı).
  if p_fingerprint_hash is distinct from encode(sha256(convert_to(p_skeleton, 'UTF8')), 'hex') then
    raise exception 'invalid_fingerprint';
  end if;

  -- 4. Günlük sınır: son 24 saatte en fazla 10 itiraz.
  if (select count(*) from public.appeals
      where user_id = v_user_id
        and created_at > now() - interval '24 hours') >= 10 then
    raise exception 'rate_limited';
  end if;

  -- 5. Şablon bir kampanyaya aitse itiraz ona bağlanır; kampanya oluşturulmaz.
  select c.id into v_campaign_id
  from public.campaigns c
  where c.fingerprint_hash = p_fingerprint_hash;

  -- 6. Aynı mesaj veya kampanya için açık itiraz varsa yenisi açılmaz.
  if exists (
    select 1 from public.appeals a
    where a.user_id = v_user_id
      and a.status = 'open'
      and (a.masked_text = p_masked_text
           or (v_campaign_id is not null and a.campaign_id = v_campaign_id))
  ) then
    raise exception 'already_appealed';
  end if;

  insert into public.appeals (user_id, campaign_id, masked_text, risk_score, reason)
  values (v_user_id, v_campaign_id, p_masked_text, p_risk_score, v_reason)
  returning id into v_appeal_id;

  return jsonb_build_object('appeal_id', v_appeal_id, 'campaign_id', v_campaign_id);
end;
$$;

-- ---------------------------------------------------------------------
-- Kampanya kararı (analyst, admin)
-- ---------------------------------------------------------------------
create or replace function public.review_campaign(
  p_campaign_id uuid,
  p_decision text,
  p_note text
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid := auth.uid();
  v_note text := nullif(btrim(coalesce(p_note, '')), '');
  v_old_status text;
  v_new_status text;
  v_changed boolean;
begin
  if v_user_id is null or not public.is_staff() then
    raise exception 'not_allowed';
  end if;

  if p_decision is null or p_decision not in ('scam', 'safe')
     or char_length(coalesce(v_note, '')) > 500 then
    raise exception 'invalid_input';
  end if;

  select c.status into v_old_status
  from public.campaigns c
  where c.id = p_campaign_id
  for update;

  if not found then
    raise exception 'not_found';
  end if;

  v_new_status := case when p_decision = 'scam' then 'verified' else 'safe' end;
  v_changed := v_old_status is distinct from v_new_status;

  insert into public.analyst_reviews (analyst_id, campaign_id, decision, note)
  values (v_user_id, p_campaign_id, p_decision, v_note);

  update public.campaigns
  set status = v_new_status,
      verified_by = 'analyst',
      verified_at = now()
  where id = p_campaign_id;

  -- Durum değiştiyse kampanyayı ihbar eden herkese bildirim gider.
  if v_changed then
    insert into public.notifications (user_id, type, title, body, related_id)
    select distinct r.reporter_id,
           'report_result',
           case when p_decision = 'scam' then 'İhbarın doğrulandı' else 'İhbarın incelendi' end,
           case when p_decision = 'scam'
                then 'İhbar ettiğin mesaj bir analist tarafından dolandırıcılık olarak doğrulandı. Teşekkürler!'
                else 'İhbar ettiğin mesaj bir analist tarafından incelendi ve güvenli bulundu.'
           end,
           p_campaign_id
    from public.reports r
    where r.campaign_id = p_campaign_id;
  end if;

  return jsonb_build_object(
    'campaign_id', p_campaign_id,
    'status', v_new_status,
    'changed', v_changed
  );
end;
$$;

-- ---------------------------------------------------------------------
-- İtiraz kararı (analyst, admin)
-- ---------------------------------------------------------------------
create or replace function public.resolve_appeal(
  p_appeal_id uuid,
  p_accept boolean,
  p_note text,
  p_suggest_domain text
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid := auth.uid();
  v_note text := nullif(btrim(coalesce(p_note, '')), '');
  v_domain text := nullif(lower(btrim(coalesce(p_suggest_domain, ''))), '');
  v_appeal public.appeals%rowtype;
  v_campaign_status text;
  v_brand_id integer;
  v_suggestion_id uuid;
begin
  if v_user_id is null or not public.is_staff() then
    raise exception 'not_allowed';
  end if;

  if p_accept is null or char_length(coalesce(v_note, '')) > 500 then
    raise exception 'invalid_input';
  end if;

  -- Alan adı yalnızca kabulde önerilir ve geçerli olmalıdır.
  if v_domain is not null
     and (p_accept is not true
          or char_length(v_domain) > 253
          or v_domain !~ '^([a-z0-9]([a-z0-9-]*[a-z0-9])?\.)+[a-z]{2,24}$') then
    raise exception 'invalid_input';
  end if;

  select * into v_appeal
  from public.appeals
  where id = p_appeal_id
  for update;

  if not found then
    raise exception 'not_found';
  end if;

  if v_appeal.status <> 'open' then
    raise exception 'already_resolved';
  end if;

  update public.appeals
  set status = case when p_accept then 'accepted' else 'rejected' end,
      resolved_by = v_user_id,
      resolution_note = v_note,
      resolved_at = now()
  where id = p_appeal_id;

  insert into public.analyst_reviews (analyst_id, appeal_id, decision, note)
  values (v_user_id, p_appeal_id, case when p_accept then 'safe' else 'scam' end, v_note);

  -- Kabul edilen itiraz bir kampanyaya bağlıysa kampanya da güvenli olur.
  if v_appeal.campaign_id is not null then
    select c.status, c.brand_id into v_campaign_status, v_brand_id
    from public.campaigns c
    where c.id = v_appeal.campaign_id;

    if p_accept and v_campaign_status is distinct from 'safe' then
      perform public.review_campaign(v_appeal.campaign_id, 'safe', v_note);
    end if;
  end if;

  if v_domain is not null then
    insert into public.trusted_domain_suggestions (domain, brand_id, appeal_id, suggested_by)
    values (v_domain, v_brand_id, p_appeal_id, v_user_id)
    returning id into v_suggestion_id;
  end if;

  insert into public.notifications (user_id, type, title, body, related_id)
  values (
    v_appeal.user_id,
    'appeal_result',
    case when p_accept then 'İtirazın kabul edildi' else 'İtirazın sonuçlandı' end,
    case when p_accept
         then 'İtiraz ettiğin mesaj bir analist tarafından incelendi ve güvenli bulundu.'
         else 'İtiraz ettiğin mesaj bir analist tarafından incelendi; dolandırıcılık işaretleri taşıdığı onaylandı. Dikkatli ol.'
    end,
    p_appeal_id
  );

  return jsonb_build_object(
    'appeal_id', p_appeal_id,
    'status', case when p_accept then 'accepted' else 'rejected' end,
    'suggestion_id', v_suggestion_id
  );
end;
$$;

revoke all on function public.submit_appeal(text, text, text, integer, text) from public, anon;
grant execute on function public.submit_appeal(text, text, text, integer, text) to authenticated;

revoke all on function public.review_campaign(uuid, text, text) from public, anon;
grant execute on function public.review_campaign(uuid, text, text) to authenticated;

revoke all on function public.resolve_appeal(uuid, boolean, text, text) from public, anon;
grant execute on function public.resolve_appeal(uuid, boolean, text, text) to authenticated;
```

- Üç fonksiyon da `security definer`'dır. `appeals` tablosunda kullanıcı için bir ekleme politikası (`appeals_insert_own`) vardır, ama uygulama itirazı **yalnızca** `submit_appeal` ile gönderir: kampanya eşleştirmesi, özet kontrolü ve tekrar engeli ancak sunucuda yapılabilir.
- `resolve_appeal`, kampanyayı güvenli yaparken `review_campaign` fonksiyonunu çağırır; böylece kampanya kararı, geçmiş kaydı ve ihbarcı bildirimleri tek yerde kalır.
- Hatalar `raise exception '<kod>'` ile döner (`rule.md` Bölüm 5).

## 2. Cihazdaki Analiz Kaydı

### 2.1 `AnalysisRecord`

- İsteğe bağlı alan: `DateTime? appealedAt`. JSON anahtarı `appealed_at`; Modül 04'teki `reported_at` ile aynı kurallar (değer `null` ise yazılmaz, anahtar yoksa `null`).
- `AnalysisRecord withAppealedAt(DateTime at)`: diğer alanları (ve `reportedAt`) aynı, `appealedAt` değeri verilen yeni kayıt. Modül 04'teki `withReportedAt` da `appealedAt` değerini korur.

### 2.2 `AnalysisHistoryStore`

- Saf yardımcı fonksiyon: `List<AnalysisRecord> markRecordAppealed(List<AnalysisRecord> current, String id, DateTime at)`. `markRecordReported` ile aynı davranış (eşleşen ve `appealedAt` değeri `null` olan kayıt işaretlenir).
- Yeni metot: `Future<void> markAppealed(String id, DateTime at)`.

### 2.3 Uygunluk (`lib/services/report_draft.dart`)

```dart
bool canReport(AnalysisRecord record)   // reportedAt == null && appealedAt == null && level != low
bool canAppeal(AnalysisRecord record)   // reportedAt == null && appealedAt == null && level != low
```

İki fonksiyon aynı koşulu kullanır: bir mesaj **ya** ihbar edilir **ya** itiraz edilir.

## 3. İtirazın Gönderilmesi

### 3.1 Parametreler (`lib/services/appeal_params.dart`)

```dart
Map<String, dynamic> buildAppealParams(AnalysisRecord record, String reason)
```

`draft = buildReportDraft(record)` (Modül 04) ile:

| Anahtar | Değer |
|---|---|
| `p_masked_text` | `draft.params['p_masked_text']` |
| `p_skeleton` | `draft.params['p_skeleton']` |
| `p_fingerprint_hash` | `draft.params['p_fingerprint_hash']` |
| `p_risk_score` | `record.result.score` |
| `p_reason` | `reason.trim()` |

### 3.2 `AppealService` (`lib/services/appeal_service.dart`)

`AppealService`, `AppealRepository` ve `AnalysisHistoryStore` ile oluşturulur. `Future<void> submit(AnalysisRecord record, String reason)`:

1. `await repository.submit(buildAppealParams(record, reason))`.
2. `await store.markAppealed(record.id, DateTime.now())`; hatası yakalanır ve yok sayılır.

1. adım `AlreadyAppealedException` fırlatırsa kayıt yine işaretlenir (hatası yok sayılır) ve hata yeniden fırlatılır. Diğer hatalarda kayıt işaretlenmez. (Modül 04'teki `ReportService` ile aynı yapı.)

## 4. Modeller

| Dosya | Sınıf | Alanlar |
|---|---|---|
| `lib/models/appeal_status.dart` | `AppealStatus` (enum) | `open` (`İnceleniyor`), `accepted` (`Kabul edildi`), `rejected` (`Reddedildi`). `code`, `label`; `fromCode(String?)` bilinmeyen veya `null` kodda `open` |
| `lib/models/suggestion_status.dart` | `SuggestionStatus` (enum) | `pending` (`Bekliyor`), `approved` (`Onaylandı`), `rejected` (`Reddedildi`). `fromCode(String?)` bilinmeyende `pending` |
| `lib/models/my_appeal.dart` | `MyAppeal` | `String id`, `DateTime createdAt`, `String maskedText`, `int riskScore`, `RiskLevel riskLevel` (`RiskLevel.fromScore`), `String reason`, `AppealStatus status`, `String? resolutionNote`, `DateTime? resolvedAt` |
| `lib/models/queue_campaign.dart` | `QueueCampaign` | `String id`, `CampaignStatus status`, `String? primaryDomain`, `String? brandName`, `int uniqueReporterCount`, `double avgRiskScore`, `DateTime lastSeenAt`, `String? sampleText` (en son ihbarın maskelenmiş metni) |
| `lib/models/campaign_detail.dart` | `CampaignDetail` | `QueueCampaign` ile aynı alanlar düz alan olarak (`sampleText` hariç; örnek metinler `reports` listesindedir) + `String? categoryName`, `int reportCount`, `DateTime firstSeenAt`, `String? verifiedBy`, `List<CampaignReport> reports`, `List<CampaignReview> reviews` |
| `lib/models/campaign_detail.dart` | `CampaignReport` | `String maskedText`, `int riskScore`, `RiskLevel riskLevel`, `DateTime createdAt`, `List<ReportedRule> rules` (Modül 04'teki sınıf, puana göre büyükten küçüğe) |
| `lib/models/campaign_detail.dart` | `CampaignReview` | `String decision` (`scam` / `safe`), `String? note`, `DateTime createdAt` |
| `lib/models/staff_appeal.dart` | `StaffAppeal` | `String id`, `DateTime createdAt`, `String maskedText`, `int riskScore`, `RiskLevel riskLevel`, `String reason`, `AppealStatus status`, `String? resolutionNote`, `String? campaignId`, `CampaignStatus? campaignStatus`, `String? campaignDomain`, `String? campaignBrandName` |
| `lib/models/domain_suggestion.dart` | `DomainSuggestion` | `String id`, `String domain`, `String? brandName`, `SuggestionStatus status`, `DateTime createdAt`, `DateTime? reviewedAt` |

`avg_risk_score` veritabanında `numeric` olduğu için JSON'da sayı veya metin gelebilir: `double.parse('${json['avg_risk_score']}')` ile okunur.

`StaffAppeal` için yardımcı: `String? get suggestedDomain` → `campaignDomain` varsa o; yoksa `extractLinks(maskedText)` sonucundaki ilk linkin `host` değeri; o da yoksa `null` (`rule.md` Bölüm 4).

## 5. Sorgular

### 5.1 `AppealRepository` (`lib/repositories/appeal_repository.dart`)

| Metot | Sorgu |
|---|---|
| `Future<String> submit(Map<String, dynamic> params)` | `rpc('submit_appeal', params: params)`; sonuçtaki `appeal_id` döner |
| `Future<List<MyAppeal>> fetchMyAppeals()` | `from('appeals').select('id, created_at, masked_text, risk_score, reason, status, resolution_note, resolved_at').eq('user_id', <oturumdaki kullanıcı>).order('created_at', ascending: false).limit(100)` |

### 5.2 `AnalystRepository` (`lib/repositories/analyst_repository.dart`)

| Metot | Sorgu |
|---|---|
| `Future<int> countPendingCampaigns()` | `from('campaigns').count(CountOption.exact).eq('status', 'pending')` |
| `Future<int> countOpenAppeals()` | `from('appeals').count(CountOption.exact).eq('status', 'open')` |
| `Future<List<QueueCampaign>> fetchQueue()` | `from('campaigns').select(_queueSelect).eq('status', 'pending').order('unique_reporter_count', ascending: false).order('last_seen_at', ascending: false).order('created_at', referencedTable: 'reports', ascending: false).limit(1, referencedTable: 'reports').limit(50)` |
| `Future<CampaignDetail?> fetchCampaign(String id)` | `from('campaigns').select(_detailSelect).eq('id', id).order('created_at', referencedTable: 'reports', ascending: false).limit(5, referencedTable: 'reports').order('created_at', referencedTable: 'analyst_reviews', ascending: false).maybeSingle()`; `null` ise `null` |
| `Future<bool> reviewCampaign(String id, String decision, String? note)` | `rpc('review_campaign', params: {'p_campaign_id': id, 'p_decision': decision, 'p_note': note})`; sonuçtaki `changed` döner |
| `Future<List<StaffAppeal>> fetchOpenAppeals()` | `from('appeals').select(_appealSelect).eq('status', 'open').order('created_at', ascending: true).limit(50)` (en eski önce) |
| `Future<StaffAppeal?> fetchAppeal(String id)` | `from('appeals').select(_appealSelect).eq('id', id).maybeSingle()` |
| `Future<bool> resolveAppeal(String id, {required bool accept, String? note, String? suggestDomain})` | `rpc('resolve_appeal', params: {'p_appeal_id': id, 'p_accept': accept, 'p_note': note, 'p_suggest_domain': suggestDomain})`; sonuçtaki `suggestion_id` doluysa `true` |
| `Future<List<DomainSuggestion>> fetchMySuggestions()` | `from('trusted_domain_suggestions').select('id, domain, status, created_at, reviewed_at, brand:brands(name)').eq('suggested_by', <oturumdaki kullanıcı>).order('created_at', ascending: false).limit(100)` |

Seçim metinleri:

```
_queueSelect  = id, status, primary_domain, unique_reporter_count, avg_risk_score, last_seen_at, brand:brands(name), reports(masked_text, created_at)
_detailSelect = id, status, verified_by, primary_domain, unique_reporter_count, report_count, avg_risk_score, first_seen_at, last_seen_at, brand:brands(name), category:categories(name), reports(masked_text, risk_score, risk_level, created_at, report_rule_hits(points, rule:detection_rules(name))), analyst_reviews(decision, note, created_at)
_appealSelect = id, created_at, masked_text, risk_score, reason, status, resolution_note, campaign:campaigns(id, status, primary_domain, brand:brands(name))
```

Seçimlerde `reporter_id`, `user_id`, `analyst_id` gibi kişi alanları **bulunmaz** (`rule.md` Bölüm 1).

Oturumda kullanıcı yoksa `AppException(AppStrings.notAllowed)` fırlatılır. Tüm hatalar `mapRpcError` ile çevrilir.

## 6. Hatalar

### 6.1 `mapRpcError` (`lib/core/utils/rpc_error_mapper.dart`)

```dart
AppException mapRpcError(Object error)
```

`PostgrestException` ise `message` değeri `rule.md` Bölüm 5'teki tabloya göre çevrilir; diğer her şey `mapDatabaseError(error)` (Modül 02). Modül 04'teki `mapReportError` silinmez, gövdesi `=> mapRpcError(error)` olur; böylece Modül 04'ün testleri geçmeye devam eder.

`AlreadyAppealedException`, `lib/core/errors/app_exception.dart` dosyasında `AppException`'ın alt sınıfıdır.

## 7. Doğrulayıcılar (`Validators`)

| Metot | Durum | Mesaj |
|---|---|---|
| `appealReason(String? value)` | Boş veya yalnızca boşluk | `İtiraz nedeni boş olamaz.` |
| | `trim` sonrası 5 karakterden kısa | `İtiraz nedeni en az 5 karakter olmalı.` |
| | `trim` sonrası 500 karakterden uzun | `İtiraz nedeni en fazla 500 karakter olabilir.` |
| `domain(String? value)` | Boş veya yalnızca boşluk | `Alan adı boş olamaz.` |
| | `trim().toLowerCase()` sonrası `rule.md` Bölüm 4'teki desene uymuyor veya 253 karakterden uzun | `Geçerli bir alan adı gir (ör. ornek.com.tr).` |

Diğer durumlarda `null`.

## 8. Provider'lar

`lib/providers/appeal_provider.dart`:

| Provider | Türü | Görevi |
|---|---|---|
| `appealRepositoryProvider` | `Provider<AppealRepository>` | `supabaseClientProvider` ile |
| `appealServiceProvider` | `Provider<AppealService>` | `appealRepositoryProvider`, `analysisHistoryStoreProvider` ile |
| `myAppealsProvider` | `FutureProvider.autoDispose<List<MyAppeal>>` | `fetchMyAppeals()` |

`lib/providers/analyst_provider.dart`:

| Provider | Türü | Görevi |
|---|---|---|
| `analystRepositoryProvider` | `Provider<AnalystRepository>` | `supabaseClientProvider` ile |
| `pendingCampaignCountProvider` | `FutureProvider.autoDispose<int>` | `countPendingCampaigns()` |
| `openAppealCountProvider` | `FutureProvider.autoDispose<int>` | `countOpenAppeals()` |
| `campaignQueueProvider` | `FutureProvider.autoDispose<List<QueueCampaign>>` | `fetchQueue()` |
| `campaignDetailProvider` | `FutureProvider.autoDispose.family<CampaignDetail?, String>` | `fetchCampaign(id)` |
| `openAppealsProvider` | `FutureProvider.autoDispose<List<StaffAppeal>>` | `fetchOpenAppeals()` |
| `staffAppealProvider` | `FutureProvider.autoDispose.family<StaffAppeal?, String>` | `fetchAppeal(id)` |
| `mySuggestionsProvider` | `FutureProvider.autoDispose<List<DomainSuggestion>>` | `fetchMySuggestions()` |

Tüm `FutureProvider`'larda otomatik yeniden deneme kapalıdır (`retry: (retryCount, error) => null`).

Bir karardan sonra geçersiz kılınacaklar (`invalidateAnalystData(ProviderContainer container)`, aynı dosyada): `pendingCampaignCountProvider`, `openAppealCountProvider`, `campaignQueueProvider`, `openAppealsProvider`, `mySuggestionsProvider`, `campaignDetailProvider` (tüm aile), `staffAppealProvider` (tüm aile).

## 9. Karar Penceresi Sonucu

`lib/screens/analyst/decision_dialog.dart` içinde:

```dart
class DecisionInput {
  final String? note;           // trim edilmiş; boşsa null
  final String? suggestDomain;  // kutu işaretli değilse null; işaretliyse trim().toLowerCase()
}
```

Pencere `screen.md` Bölüm 8'de tanımlıdır.

## 10. Test Senaryoları

Testler `test/` klasöründe yazılır, Supabase'e ve telefona bağlanmaz.

### 10.1 Demo İtiraz mesajı

Gerçek bir kurumdan gelmiş ama tespit motorunun orta risk bulduğu ("yanlış alarm") örnek. `test/fixtures/demo_messages.dart` dosyasına `demoAppeal` olarak eklenir:

`İnönü Üniversitesi: Harç ücreti için son gün yarın. Ödenmeyen kayıtlar iptal edilecektir. Ödeme: http://obs.inonu.edu.tr/harc`

Beklenen sonuç: **45**, `medium`; tetiklenen kurallar `payment_or_info_request` (15), `urgency` (10), `threat` (10), `insecure_link` (10). Mesajda gizlenecek kişisel bilgi yoktur; linkin alan adı `obs.inonu.edu.tr`.

### 10.2 Testler

| Dosya | Senaryolar |
|---|---|
| `appeal_params_test.dart` | `demoAppeal` kaydı: tespit sonucu 45 ve Bölüm 10.1'deki dört kural; `buildAppealParams(record, '  Bu mesaj gerçekten okulumdan geldi.  ')` → `p_reason` boşluksuz, `p_masked_text`/`p_skeleton`/`p_fingerprint_hash` `buildReportDraft` ile aynı, `p_risk_score` 45. `canAppeal`: `demoAppeal` `true`; test setinin 24. mesajı `false`; `reportedAt` dolu kayıt `false`; `appealedAt` dolu kayıt `false`. `canReport`: `appealedAt` dolu kayıt `false` |
| `appeal_models_test.dart` | `AppealStatus.fromCode` ve `SuggestionStatus.fromCode` (tüm kodlar, bilinmeyen, `null`). `MyAppeal.fromJson`, `QueueCampaign.fromJson` (`avg_risk_score` sayı ve metin olarak; `reports` boşken `sampleText` `null`; `brand` `null`), `CampaignDetail.fromJson` (raporlar, kurallar sıralı, kararlar), `StaffAppeal.fromJson` (`campaign` dolu ve `null`), `DomainSuggestion.fromJson`. `StaffAppeal.suggestedDomain`: kampanya alan adı varsa o; yoksa metindeki ilk link (`demoAppeal` → `obs.inonu.edu.tr`); link yoksa `null` |
| `rpc_error_test.dart` | `mapRpcError`: `rule.md` Bölüm 5'teki her kod doğru mesaj ve sınıfla; `SocketException` → `noInternet`; `AppException` aynen döner. `mapReportError` ile `mapRpcError` aynı sonucu verir |
| `validators_test.dart` (ek) | `appealReason`: boş, yalnızca boşluk, 4 karakter, 501 karakter hata; `'  abcde  '` `null`. `domain`: boş, `ornek`, `-ornek.com`, `ornek..com`, `ornek.c` hata; `obs.inonu.edu.tr` ve `OBS.Inonu.EDU.tr` `null` |
| `analysis_history_store_test.dart` (ek) | `markRecordAppealed` yalnızca eşleşen kaydı işaretler ve `reportedAt`'e dokunmaz; `markAppealed` kalıcıdır |
| `analysis_record_test.dart` (ek) | `appealedAt` JSON gidiş-dönüşü; anahtar yokken `null`; `withReportedAt` `appealedAt`'i, `withAppealedAt` `reportedAt`'i korur |
| `report_error_test.dart` (güncelleme) | `rate_limited` beklenen mesajı `Bugün çok fazla istek gönderdin. Yarın tekrar dene.` olur |
