# Modül 06 – Doğrulanmış Akış: İş Mantığı (logic.md)

## 1. Veritabanı Fonksiyonları (`supabase/migrations/006_feed.sql`)

`supabase/migrations/006_feed.sql` dosyası aşağıdaki içerikle **aynen** oluşturulur. Dosya, modül uygulandıktan sonra Supabase SQL Editor'de elle çalıştırılır (`base.md` Bölüm 7). Yeni tablo, kolon veya RLS politikası eklenmez.

```sql
-- =====================================================================
-- Modül 06 – Doğrulanmış dolandırıcılık akışı
-- Supabase SQL Editor'de bir kez çalıştırılır.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Doğrulanmış kampanyaların listesi (arama, filtre, sıralama, sayfalama)
-- ---------------------------------------------------------------------
create or replace function public.list_verified_campaigns(
  p_query text default null,
  p_category_id integer default null,
  p_days integer default null,
  p_sort text default 'recent',
  p_limit integer default 20,
  p_offset integer default 0
)
returns table (
  id uuid,
  primary_domain text,
  brand_name text,
  category_id smallint,
  category_name text,
  verified_by text,
  unique_reporter_count integer,
  avg_risk_score numeric,
  last_seen_at timestamptz,
  verified_at timestamptz,
  sample_text text
)
language plpgsql
stable
security definer
set search_path = public
as $$
#variable_conflict use_column
declare
  v_query text := nullif(btrim(coalesce(p_query, '')), '');
begin
  if auth.uid() is null or public.current_role_code() is null then
    raise exception 'not_allowed';
  end if;

  if (v_query is not null and char_length(v_query) not between 2 and 100)
     or (p_days is not null and p_days not in (7, 30))
     or p_sort is null or p_sort not in ('recent', 'popular')
     or p_limit is null or p_limit not between 1 and 50
     or p_offset is null or p_offset < 0 then
    raise exception 'invalid_input';
  end if;

  return query
  select
    c.id,
    c.primary_domain,
    b.name,
    c.category_id,
    cat.name,
    c.verified_by,
    c.unique_reporter_count,
    c.avg_risk_score,
    c.last_seen_at,
    c.verified_at,
    s.masked_text
  from public.campaigns c
  left join public.brands b on b.id = c.brand_id
  left join public.categories cat on cat.id = c.category_id
  left join lateral (
    select r.masked_text
    from public.reports r
    where r.campaign_id = c.id
    order by r.created_at desc
    limit 1
  ) s on true
  where c.status = 'verified'
    and (p_category_id is null or c.category_id = p_category_id)
    and (p_days is null or c.last_seen_at >= now() - make_interval(days => p_days))
    and (
      v_query is null
      -- Arama metni uygulamada foldText ile sadeleştirilmiş gelir;
      -- şablon (skeleton) de aynı şekilde sadeleştirilmiştir.
      or strpos(c.skeleton, v_query) > 0
      or strpos(coalesce(c.primary_domain, ''), v_query) > 0
      or strpos(translate(lower(coalesce(b.name, '')), 'çğıöşüâîû' || chr(775), 'cgiosuaiu'), v_query) > 0
      or strpos(translate(lower(coalesce(cat.name, '')), 'çğıöşüâîû' || chr(775), 'cgiosuaiu'), v_query) > 0
    )
  order by
    case when p_sort = 'popular' then c.unique_reporter_count end desc nulls last,
    c.last_seen_at desc,
    c.id
  limit p_limit
  offset p_offset;
end;
$$;

-- ---------------------------------------------------------------------
-- Doğrulanmış tek kampanyanın ayrıntısı
-- ---------------------------------------------------------------------
create or replace function public.get_verified_campaign(p_campaign_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_campaign public.campaigns%rowtype;
  v_brand_name text;
  v_category_name text;
  v_sample_id uuid;
  v_sample_text text;
  v_rules jsonb;
  v_domains jsonb;
begin
  if auth.uid() is null or public.current_role_code() is null then
    raise exception 'not_allowed';
  end if;

  select * into v_campaign
  from public.campaigns
  where id = p_campaign_id and status = 'verified';

  -- Kampanya yoksa veya artık doğrulanmış değilse (ör. analist güvenli yaptı) null döner.
  if not found then
    return null;
  end if;

  select name into v_brand_name from public.brands where id = v_campaign.brand_id;
  select name into v_category_name from public.categories where id = v_campaign.category_id;

  -- Örnek mesaj: kampanyanın en son ihbarı (maskelenmiş). İhbar edenin kimliği seçilmez.
  select r.id, r.masked_text into v_sample_id, v_sample_text
  from public.reports r
  where r.campaign_id = v_campaign.id
  order by r.created_at desc
  limit 1;

  select coalesce(
           jsonb_agg(
             jsonb_build_object('name', d.name, 'description', d.description, 'points', h.points)
             order by h.points desc, d.id
           ),
           '[]'::jsonb
         )
  into v_rules
  from public.report_rule_hits h
  join public.detection_rules d on d.id = h.rule_id
  where h.report_id = v_sample_id;

  select coalesce(jsonb_agg(bd.domain order by bd.domain), '[]'::jsonb)
  into v_domains
  from public.brand_domains bd
  where bd.brand_id = v_campaign.brand_id;

  return jsonb_build_object(
    'id', v_campaign.id,
    'primary_domain', v_campaign.primary_domain,
    'brand_name', v_brand_name,
    'category_id', v_campaign.category_id,
    'category_name', v_category_name,
    'verified_by', v_campaign.verified_by,
    'unique_reporter_count', v_campaign.unique_reporter_count,
    'report_count', v_campaign.report_count,
    'avg_risk_score', v_campaign.avg_risk_score,
    'first_seen_at', v_campaign.first_seen_at,
    'last_seen_at', v_campaign.last_seen_at,
    'verified_at', v_campaign.verified_at,
    'sample_text', v_sample_text,
    'rules', v_rules,
    'official_domains', v_domains
  );
end;
$$;

revoke all on function public.list_verified_campaigns(text, integer, integer, text, integer, integer) from public, anon;
grant execute on function public.list_verified_campaigns(text, integer, integer, text, integer, integer) to authenticated;

revoke all on function public.get_verified_campaign(uuid) from public, anon;
grant execute on function public.get_verified_campaign(uuid) to authenticated;
```

- İki fonksiyon da `security definer`'dır, çünkü kullanıcılar başkalarının ihbarlarını `reports` tablosundan okuyamaz (Modül 04 RLS). Fonksiyonlar örnek metni yalnızca **doğrulanmış** kampanyalar için ve yalnızca `masked_text` kolonundan okur (`rule.md` Bölüm 1).
- İlk adım `current_role_code()` kontrolüdür: oturum açmamış kullanıcı ve askıya alınmış hesap `not_allowed` alır. Etkin her rol (user, family_viewer, analyst, admin) fonksiyonları çağırabilir.
- `list_verified_campaigns` satır listesi döndürür (Supabase'de `List<Map>`). `#variable_conflict use_column` satırı, dönüş tablosundaki kolon adlarının (`id`, `verified_by` …) sorgudaki kolonlarla karışmasını önler.
- `get_verified_campaign`, kampanya yoksa veya artık `verified` değilse hata yerine `null` döndürür.
- Ana sayfa kartındaki sayı ve analiz sonucundaki eşleşme fonksiyon kullanmaz; `campaigns` tablosu doğrudan okunur. `campaigns_select` politikası doğrulanmış kampanyaları etkin her role açar (Adım 0); sorgular ayrıca `status = 'verified'` filtresi kullanır, çünkü kullanıcı kendi ihbar ettiği bekleyen kampanyaları da görebilir.
- Hatalar `raise exception '<kod>'` ile döner (`rule.md` Bölüm 6).

## 2. Modeller

| Dosya | Sınıf | Alanlar |
|---|---|---|
| `lib/models/feed_sort.dart` | `FeedSort` (enum) | `recent` (`En yeni`), `popular` (`En çok ihbar edilen`). Her değer `String code` (`recent`, `popular`) ve `String label` taşır |
| `lib/models/feed_campaign.dart` | `FeedCampaign` | `String id`, `String? primaryDomain`, `String? brandName`, `int? categoryId`, `String? categoryName`, `String? verifiedBy`, `int uniqueReporterCount`, `double avgRiskScore`, `DateTime lastSeenAt`, `DateTime? verifiedAt`, `String? sampleText`. Yardımcılar: `int get score => avgRiskScore.round()`, `RiskLevel get level => RiskLevel.fromScore(score)` |
| `lib/models/feed_campaign_detail.dart` | `FeedCampaignDetail` | `FeedCampaign` ile aynı alanlar düz alan olarak + `int reportCount`, `DateTime firstSeenAt`, `List<FeedRule> rules`, `List<String> officialDomains`. Aynı `score` ve `level` yardımcıları |
| `lib/models/feed_campaign_detail.dart` | `FeedRule` | `String name`, `String description`, `int points` |
| `lib/models/feed_category.dart` | `FeedCategory` | `int id`, `String name` |
| `lib/models/verified_match.dart` | `VerifiedMatch` | `String id`, `String? verifiedBy`, `int uniqueReporterCount` |

JSON anahtarları veritabanı kolon adlarıdır (`primary_domain`, `brand_name`, `category_id`, `category_name`, `verified_by`, `unique_reporter_count`, `report_count`, `avg_risk_score`, `first_seen_at`, `last_seen_at`, `verified_at`, `sample_text`, `rules`, `official_domains`). Tarihler Modül 04 ve 05'teki modellerle aynı şekilde okunur.

- `avg_risk_score` JSON'da sayı veya metin gelebilir: `double.parse('${json['avg_risk_score']}')` (Modül 05 ile aynı).
- `rules` ve `official_domains` yoksa veya `null` ise boş liste. `rules`, `points` değerine göre büyükten küçüğe sıralanır (eşitlikte gelen sıra korunur).

## 3. Filtre (`lib/models/feed_filter.dart`)

```dart
class FeedFilter {
  final String? query;      // foldText ile sadeleşmiş, 2–100 karakter; yoksa null
  final int? categoryId;    // null = Tümü
  final int? days;          // null = Tüm zamanlar; yalnızca 7 veya 30
  final FeedSort sort;      // varsayılan FeedSort.recent

  static const initial = FeedFilter();
  static String? normalizeQuery(String raw);
  bool get isFiltered;      // query, categoryId veya days doluysa true; sıralama sayılmaz

  FeedFilter withQuery(String raw);      // query = normalizeQuery(raw)
  FeedFilter withCategory(int? id);
  FeedFilter withDays(int? days);
  FeedFilter withSort(FeedSort sort);
}
```

- `normalizeQuery`: `folded = foldText(raw)` (Modül 02). `folded` 2 karakterden kısaysa `null`. 100 karakterden uzunsa `folded.substring(0, 100).trim()`. Diğer durumda `folded`.
- `with...` metotları diğer alanları koruyarak yeni nesne döndürür. `null` verilebilen alanlar (`categoryId`, `days`) bu metotlarla `null` yapılabilir.
- `==` ve `hashCode` dört alanın tamamıyla tanımlanır. Böylece aynı filtre yeniden ayarlandığında liste yeniden yüklenmez.

## 4. Parametreler (`lib/services/feed_params.dart`)

```dart
const int feedPageSize = 20;

Map<String, dynamic> buildFeedParams(FeedFilter filter, {required int offset, int limit = feedPageSize});
String recordFingerprint(AnalysisRecord record);
```

`buildFeedParams` sonucu:

| Anahtar | Değer |
|---|---|
| `p_query` | `filter.query` |
| `p_category_id` | `filter.categoryId` |
| `p_days` | `filter.days` |
| `p_sort` | `filter.sort.code` |
| `p_limit` | `limit` |
| `p_offset` | `offset` |

`recordFingerprint(record)` → `buildReportDraft(record).params['p_fingerprint_hash'] as String` (Modül 04). İhbar ve itirazla aynı parmak izi olduğu için eşleşme, ihbar edilen kampanyalarla birebir aynıdır.

## 5. Sayfa Durumu (`lib/models/feed_state.dart`)

```dart
class FeedState {
  final List<FeedCampaign> items;
  final int fetchedCount;            // sunucudan gelen toplam satır (bir sonraki offset)
  final bool hasMore;
  final bool isLoadingMore;
  final AppException? loadMoreError;

  static const empty = FeedState(items: [], fetchedCount: 0, hasMore: true, isLoadingMore: false);
  FeedState copyWith({bool? isLoadingMore, AppException? loadMoreError, bool clearLoadMoreError = false});
}

FeedState appendPage(FeedState current, List<FeedCampaign> page, {int pageSize = feedPageSize});
```

`appendPage` saf bir fonksiyondur:

1. `items` = `current.items` + `page` içinden `id` değeri `current.items` içinde **olmayan** kampanyalar (sıra korunur).
2. `fetchedCount` = `current.fetchedCount + page.length` (tekrar eden satırlar da sayılır; offset sunucudaki sıraya göre ilerler).
3. `hasMore` = `page.length == pageSize`.
4. `isLoadingMore` = `false`, `loadMoreError` = `null`.

## 6. Sorgular (`lib/repositories/feed_repository.dart`)

`FeedRepository`, yapıcıda `SupabaseClient` alır.

| Metot | Sorgu |
|---|---|
| `Future<List<FeedCampaign>> listVerified(FeedFilter filter, {required int offset})` | `rpc('list_verified_campaigns', params: buildFeedParams(filter, offset: offset))`; sonuç liste olarak `FeedCampaign.fromJson` ile çevrilir |
| `Future<FeedCampaignDetail?> fetchDetail(String id)` | `rpc('get_verified_campaign', params: {'p_campaign_id': id})`; sonuç `null` ise `null`, değilse `FeedCampaignDetail.fromJson` |
| `Future<List<FeedCategory>> fetchCategories()` | `from('categories').select('id, name').eq('is_active', true).order('name')` |
| `Future<int> countRecentVerified()` | `from('campaigns').count(CountOption.exact).eq('status', 'verified').gte('verified_at', DateTime.now().toUtc().subtract(const Duration(days: 7)).toIso8601String())` |
| `Future<VerifiedMatch?> findVerifiedMatch(String fingerprintHash)` | `from('campaigns').select('id, verified_by, unique_reporter_count').eq('fingerprint_hash', fingerprintHash).eq('status', 'verified').maybeSingle()`; `null` ise `null` |

Tüm hatalar `mapRpcError` ile çevrilir (Modül 05). Sorgularda kişi alanı, `skeleton` ve `fingerprint_hash` **seçilmez** (`rule.md` Bölüm 1).

## 7. Provider'lar (`lib/providers/feed_provider.dart`)

| Provider | Türü | Görevi |
|---|---|---|
| `feedRepositoryProvider` | `Provider<FeedRepository>` | `supabaseClientProvider` ile |
| `feedCategoriesProvider` | `FutureProvider.autoDispose<List<FeedCategory>>` | `fetchCategories()` |
| `feedFilterProvider` | `NotifierProvider.autoDispose<FeedFilterNotifier, FeedFilter>` | Başlangıç `FeedFilter.initial`. Metotlar: `setQuery(String raw)`, `setCategory(int? id)`, `setDays(int? days)`, `setSort(FeedSort sort)`. Her metot yeni filtreyi hesaplar ve yalnızca `next != state` ise `state = next` yapar |
| `feedControllerProvider` | `AsyncNotifierProvider.autoDispose<FeedController, FeedState>` | Aşağıda |
| `feedDetailProvider` | `FutureProvider.autoDispose.family<FeedCampaignDetail?, String>` | `fetchDetail(id)` |
| `recentVerifiedCountProvider` | `FutureProvider.autoDispose<int>` | `countRecentVerified()` |
| `verifiedMatchProvider` | `FutureProvider.autoDispose.family<VerifiedMatch?, String>` | Anahtar parmak izidir; `findVerifiedMatch(fingerprint)` |

Tüm `FutureProvider` ve `AsyncNotifierProvider`'larda otomatik yeniden deneme kapalıdır (`retry: (retryCount, error) => null`).

### 7.1 `FeedController`

`AsyncNotifier<FeedState>` (Riverpod 3 sözdizimi, kod üretimi yok). Sınıf içinde `int _generation = 0` tutulur.

- `build()`:
  1. `final filter = ref.watch(feedFilterProvider);` (filtre değişince liste yeniden kurulur)
  2. `_generation++`
  3. `final page = await ref.read(feedRepositoryProvider).listVerified(filter, offset: 0);`
  4. `return appendPage(FeedState.empty, page);`
- `Future<void> loadMore()`:
  1. `final current = state.value;` `current` `null` ise, `state.isLoading` ise, `!current.hasMore` ise veya `current.isLoadingMore` ise hiçbir şey yapılmaz.
  2. `final generation = _generation;` ve `state = AsyncData(current.copyWith(isLoadingMore: true, clearLoadMoreError: true));`
  3. `page = await repository.listVerified(ref.read(feedFilterProvider), offset: current.fetchedCount);`
  4. `generation != _generation` ise (bu arada filtre değişti veya liste yenilendi) sonuç atılır.
  5. Başarıda `state = AsyncData(appendPage(current, page));`
  6. Hatada `state = AsyncData(current.copyWith(isLoadingMore: false, loadMoreError: mapRpcError(error)));` — liste ekranda kalır, yalnızca liste sonunda hata ve **Tekrar dene** görünür (`screen.md` Bölüm 2.4).

## 8. Metin Yardımcıları (`lib/screens/feed/feed_messages.dart`)

| Fonksiyon | Sonuç |
|---|---|
| `String feedVerifiedByLabel(String? verifiedBy)` | `analyst` → `Analist`; diğer → `Topluluk` |
| `String feedVerificationText(String? verifiedBy, int uniqueReporterCount)` | `analyst` → `Bir analist tarafından dolandırıcılık olarak doğrulandı.`; diğer → `{n} farklı kullanıcının ihbarıyla doğrulandı.` |
| `String verifiedMatchSubtitle(VerifiedMatch match)` | `analyst` → `Bir analist doğruladı · Ayrıntıları gör`; diğer → `{n} kişi ihbar etti · Ayrıntıları gör` |
| `String recentVerifiedSubtitle(int count)` | `count > 0` → `Son 7 günde {count} yeni kampanya`; `0` → `Topluluğun doğruladığı mesajları incele` |

## 9. Test Senaryoları

Testler `test/` klasöründe yazılır, Supabase'e ve telefona bağlanmaz.

| Dosya | Senaryolar |
|---|---|
| `feed_models_test.dart` | `FeedSort` kodları ve etiketleri. `FeedCampaign.fromJson`: tüm alanlar dolu (`avg_risk_score` `90` → `score` 90, `level` `high`); `avg_risk_score` metin `'45.50'` → `45.5`, `score` 46, `level` `medium`; `primary_domain`, `brand_name`, `category_id`, `category_name`, `verified_at`, `sample_text` `null`. `FeedCampaignDetail.fromJson`: kurallar puana göre büyükten küçüğe (`[10, 40, 15]` → `[40, 15, 10]`), resmi alan adları; `rules` ve `official_domains` boş liste ve `null`; `sample_text` `null`. `FeedCategory.fromJson`, `VerifiedMatch.fromJson` (`verified_by` `null` dahil) |
| `feed_filter_test.dart` | `normalizeQuery`: `''` → `null`; `' a '` → `null`; `'  HGS '` → `'hgs'`; `'İş Bankası'` → `'is bankasi'`; `'Ceza  ve   Borç'` → `'ceza ve borc'`; 150 karakterlik `'a'` dizisi → 100 karakter. `isFiltered`: `initial` `false`; yalnızca sıralama değişmiş `false`; sorgu, kategori veya gün dolu `true`. `withCategory(null)` ve `withDays(null)` alanı temizler. Aynı alanlı iki filtre `==` ve aynı `hashCode`; `initial.withQuery('a') == initial`. `buildFeedParams`: `initial`, `offset: 0` → `{p_query: null, p_category_id: null, p_days: null, p_sort: 'recent', p_limit: 20, p_offset: 0}`; sorgu `hgs`, kategori 1, 30 gün, `popular`, `offset: 40` → karşılık gelen harita. `recordFingerprint`: test setinin 1. mesajının kaydı → `80a8cf7926105306191b72b3983bc809b76ff5476d519af7894f6ce7ffed863f` (Modül 04 ile aynı); 4. mesajın kaydı → `buildReportDraft` sonucundaki özetle aynı |
| `feed_state_test.dart` | `appendPage`: `empty` + 20 kampanya → 20 öğe, `fetchedCount` 20, `hasMore` `true`; ardından 5 kampanya → 25 öğe, `hasMore` `false`; tekrar eden `id` içeren sayfa → tekrar eden eklenmez ama `fetchedCount` artar; `isLoadingMore: true` ve `loadMoreError` dolu durumdan sonra ikisi de temizlenir; boş sayfa → `hasMore` `false` |
| `feed_messages_test.dart` | Bölüm 8'deki dört fonksiyonun tüm dalları (`verifiedBy` `analyst`, `community`, `null`; sayı 0 ve 3) |
