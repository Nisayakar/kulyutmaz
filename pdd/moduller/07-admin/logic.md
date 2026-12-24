# Modül 07 – Admin Paneli: İş Mantığı (logic.md)

## 1. Veritabanı Fonksiyonları (`supabase/migrations/007_admin.sql`)

`supabase/migrations/007_admin.sql` dosyası aşağıdaki içerikle **aynen** oluşturulur. Dosya, modül uygulandıktan sonra Supabase SQL Editor'de elle çalıştırılır (`base.md` Bölüm 7). Yeni tablo, kolon veya RLS politikası eklenmez.

```sql
-- =====================================================================
-- Modül 07 – Admin paneli
-- Supabase SQL Editor'de bir kez çalıştırılır.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Kullanıcı listesi (ad veya e-postayla arama, role göre filtre)
-- E-posta auth.users tablosunda olduğu için fonksiyonla okunur.
-- ---------------------------------------------------------------------
create or replace function public.admin_list_users(
  p_query text default null,
  p_role text default null,
  p_limit integer default 50,
  p_offset integer default 0
)
returns table (
  id uuid,
  full_name text,
  email text,
  city_name text,
  role_code text,
  is_active boolean,
  created_at timestamptz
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
  if not public.has_role('admin') then
    raise exception 'not_allowed';
  end if;

  if (v_query is not null and char_length(v_query) not between 2 and 100)
     or (p_role is not null and p_role not in ('admin', 'analyst', 'user', 'family_viewer'))
     or p_limit is null or p_limit not between 1 and 100
     or p_offset is null or p_offset < 0 then
    raise exception 'invalid_input';
  end if;

  return query
  select p.id, p.full_name, u.email::text, c.name, r.code, ur.is_active, p.created_at
  from public.profiles p
  join auth.users u on u.id = p.id
  join public.user_roles ur on ur.user_id = p.id
  join public.roles r on r.id = ur.role_id
  left join public.cities c on c.id = p.city_id
  where (p_role is null or r.code = p_role)
    and (
      v_query is null
      -- Arama metni uygulamada foldText ile sadeleştirilmiş gelir.
      or strpos(translate(lower(p.full_name), 'çğıöşüâîû' || chr(775), 'cgiosuaiu'), v_query) > 0
      or strpos(lower(u.email), v_query) > 0
    )
  order by p.created_at desc, p.id
  limit p_limit
  offset p_offset;
end;
$$;

-- ---------------------------------------------------------------------
-- Tek kullanıcının ayrıntısı
-- ---------------------------------------------------------------------
create or replace function public.admin_get_user(p_user_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_result jsonb;
begin
  if not public.has_role('admin') then
    raise exception 'not_allowed';
  end if;

  select jsonb_build_object(
           'id', p.id,
           'full_name', p.full_name,
           'email', u.email,
           'city_name', c.name,
           'role_code', r.code,
           'is_active', ur.is_active,
           'created_at', p.created_at,
           'assigned_at', ur.assigned_at,
           'assigned_by_name', ab.full_name,
           'report_count', (select count(*) from public.reports x where x.reporter_id = p.id),
           'appeal_count', (select count(*) from public.appeals x where x.user_id = p.id)
         )
  into v_result
  from public.profiles p
  join auth.users u on u.id = p.id
  join public.user_roles ur on ur.user_id = p.id
  join public.roles r on r.id = ur.role_id
  left join public.cities c on c.id = p.city_id
  left join public.profiles ab on ab.id = ur.assigned_by
  where p.id = p_user_id;

  -- Kullanıcı yoksa null döner.
  return v_result;
end;
$$;

-- ---------------------------------------------------------------------
-- Rol değiştirme (user, analyst, admin)
-- ---------------------------------------------------------------------
create or replace function public.admin_set_user_role(p_user_id uuid, p_role_code text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_current text;
  v_role_id smallint;
  v_role_name text;
begin
  if not public.has_role('admin') then
    raise exception 'not_allowed';
  end if;

  if p_role_code is null or p_role_code not in ('user', 'analyst', 'admin') then
    raise exception 'invalid_input';
  end if;

  if p_user_id = auth.uid() then
    raise exception 'cannot_change_self';
  end if;

  select r.code into v_current
  from public.user_roles ur
  join public.roles r on r.id = ur.role_id
  where ur.user_id = p_user_id
  for update of ur;

  if not found then
    raise exception 'not_found';
  end if;

  -- Aile üyesi rolü aile bağlantısıyla belirlenir (Modül 08).
  if v_current = 'family_viewer' then
    raise exception 'family_role_locked';
  end if;

  if v_current = p_role_code then
    return jsonb_build_object('changed', false);
  end if;

  select id, name into v_role_id, v_role_name from public.roles where code = p_role_code;

  update public.user_roles
  set role_id = v_role_id, assigned_by = auth.uid(), assigned_at = now()
  where user_id = p_user_id;

  insert into public.notifications (user_id, type, title, body)
  values (
    p_user_id,
    'role_changed',
    'Rolün değişti',
    'Hesabının rolü "' || v_role_name || '" olarak değiştirildi. Yeni ekranlar için uygulamayı yeniden aç.'
  );

  return jsonb_build_object('changed', true);
end;
$$;

-- ---------------------------------------------------------------------
-- Hesabı askıya alma / yeniden etkinleştirme
-- ---------------------------------------------------------------------
create or replace function public.admin_set_user_active(p_user_id uuid, p_active boolean)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_current boolean;
begin
  if not public.has_role('admin') then
    raise exception 'not_allowed';
  end if;

  if p_active is null then
    raise exception 'invalid_input';
  end if;

  if p_user_id = auth.uid() then
    raise exception 'cannot_change_self';
  end if;

  select is_active into v_current
  from public.user_roles
  where user_id = p_user_id
  for update;

  if not found then
    raise exception 'not_found';
  end if;

  if v_current = p_active then
    return jsonb_build_object('changed', false);
  end if;

  update public.user_roles set is_active = p_active where user_id = p_user_id;

  return jsonb_build_object('changed', true);
end;
$$;

-- ---------------------------------------------------------------------
-- Alan adı önerisini onaylama veya reddetme
-- Onayda alan adı seçilen markanın resmi alan adı olur (brand_domains).
-- ---------------------------------------------------------------------
create or replace function public.admin_review_suggestion(
  p_suggestion_id uuid,
  p_approve boolean,
  p_brand_id integer default null
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_suggestion public.trusted_domain_suggestions%rowtype;
  v_brand_id integer;
  v_existing_brand integer;
begin
  if not public.has_role('admin') then
    raise exception 'not_allowed';
  end if;

  if p_approve is null then
    raise exception 'invalid_input';
  end if;

  select * into v_suggestion
  from public.trusted_domain_suggestions
  where id = p_suggestion_id
  for update;

  if not found then
    raise exception 'not_found';
  end if;

  if v_suggestion.status <> 'pending' then
    raise exception 'already_resolved';
  end if;

  if p_approve then
    v_brand_id := coalesce(p_brand_id, v_suggestion.brand_id);
    if v_brand_id is null then
      raise exception 'brand_required';
    end if;
    if not exists (select 1 from public.brands where id = v_brand_id) then
      raise exception 'not_found';
    end if;

    select brand_id into v_existing_brand
    from public.brand_domains
    where domain = v_suggestion.domain;

    if found and v_existing_brand <> v_brand_id then
      raise exception 'domain_taken';
    end if;

    if not found then
      insert into public.brand_domains (brand_id, domain)
      values (v_brand_id, v_suggestion.domain);
    end if;

    update public.trusted_domain_suggestions
    set status = 'approved', brand_id = v_brand_id, reviewed_by = auth.uid(), reviewed_at = now()
    where id = p_suggestion_id;

    insert into public.notifications (user_id, type, title, body, related_id)
    values (
      v_suggestion.suggested_by,
      'suggestion_result',
      'Alan adı önerin onaylandı',
      v_suggestion.domain || ' resmi alan adı olarak eklendi.',
      p_suggestion_id
    );
  else
    update public.trusted_domain_suggestions
    set status = 'rejected', reviewed_by = auth.uid(), reviewed_at = now()
    where id = p_suggestion_id;

    insert into public.notifications (user_id, type, title, body, related_id)
    values (
      v_suggestion.suggested_by,
      'suggestion_result',
      'Alan adı önerin reddedildi',
      v_suggestion.domain || ' resmi alan adı olarak eklenmedi.',
      p_suggestion_id
    );
  end if;

  return jsonb_build_object('approved', p_approve, 'brand_id', v_brand_id);
end;
$$;

-- ---------------------------------------------------------------------
-- Admin kendi rolünü veya hesap durumunu değiştiremez.
-- Doğrudan tablo güncellemesine karşı da korur. SQL Editor'den yapılan
-- güncellemelerde (auth.uid() boş) ve admin olmayan kullanıcıların kendi
-- satırlarında (Modül 08) çalışmaz.
-- ---------------------------------------------------------------------
create or replace function public.guard_user_roles_self_change()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is not null
     and new.user_id = auth.uid()
     and public.has_role('admin')
     and (new.role_id is distinct from old.role_id or new.is_active is distinct from old.is_active) then
    raise exception 'cannot_change_self';
  end if;
  return new;
end;
$$;

drop trigger if exists user_roles_guard_self_change on public.user_roles;
create trigger user_roles_guard_self_change
  before update on public.user_roles
  for each row execute function public.guard_user_roles_self_change();

-- Öneri kararları da denetim kaydına yazılır.
drop trigger if exists trusted_domain_suggestions_audit on public.trusted_domain_suggestions;
create trigger trusted_domain_suggestions_audit
  after update on public.trusted_domain_suggestions
  for each row execute function public.write_audit_log();

revoke all on function public.admin_list_users(text, text, integer, integer) from public, anon;
grant execute on function public.admin_list_users(text, text, integer, integer) to authenticated;

revoke all on function public.admin_get_user(uuid) from public, anon;
grant execute on function public.admin_get_user(uuid) to authenticated;

revoke all on function public.admin_set_user_role(uuid, text) from public, anon;
grant execute on function public.admin_set_user_role(uuid, text) to authenticated;

revoke all on function public.admin_set_user_active(uuid, boolean) from public, anon;
grant execute on function public.admin_set_user_active(uuid, boolean) to authenticated;

revoke all on function public.admin_review_suggestion(uuid, boolean, integer) from public, anon;
grant execute on function public.admin_review_suggestion(uuid, boolean, integer) to authenticated;

revoke all on function public.guard_user_roles_self_change() from public, anon, authenticated;
```

- Beş fonksiyon da `security definer`'dır ve ilk adımda `has_role('admin')` kontrol eder; admin olmayan, askıdaki veya oturumu olmayan çağrı `not_allowed` alır. `anon` rolünün çalıştırma yetkisi alınmıştır.
- `admin_list_users` ve `admin_get_user`, e-postayı `auth.users` tablosundan okur; uygulama bu tabloya doğrudan erişemez.
- `admin_get_user`, `admin_set_user_role` ve `admin_set_user_active` hedef kullanıcı yoksa sırasıyla `null`, `not_found`, `not_found` döndürür.
- `admin_set_user_role` ve `admin_set_user_active` `{"changed": true/false}` döndürür. `admin_review_suggestion` `{"approved": ..., "brand_id": ...}` döndürür.
- `guard_user_roles_self_change` tetikleyicisi, uygulama dışından yapılan doğrudan güncellemede de adminin kendi satırını değiştirmesini engeller. SQL Editor'de `auth.uid()` boş olduğu için ilk admin ataması (Bölüm 6) etkilenmez. Admin olmayan kullanıcının kendi satırını değiştiren güvenli fonksiyonlar (Modül 08 aile daveti) da etkilenmez.
- `trusted_domain_suggestions_audit` tetikleyicisi öneri kararlarını `audit_logs` tablosuna yazar. Onayda eklenen resmi alan adı, var olan `brand_domains_audit` tetikleyicisiyle ayrıca kaydedilir.
- Marka, resmi alan adı, kural ve kategori yazmaları fonksiyon kullanmaz; doğrudan tabloya yapılır (Bölüm 5).

## 2. Modeller

| Dosya | Sınıf | Alanlar |
|---|---|---|
| `lib/models/admin_user.dart` | `AdminUser` | `String id`, `String fullName`, `String email`, `String? cityName`, `AppRole? role` (`AppRole.fromCode(role_code)`, Modül 01), `bool isActive`, `DateTime createdAt` |
| `lib/models/admin_user_detail.dart` | `AdminUserDetail` | `AdminUser` ile aynı alanlar düz alan olarak + `DateTime assignedAt`, `String? assignedByName`, `int reportCount`, `int appealCount` |
| `lib/models/admin_suggestion.dart` | `AdminSuggestion` | `String id`, `String domain`, `int? brandId`, `String? brandName`, `String? suggestedByName`, `SuggestionStatus status` (Modül 05), `DateTime createdAt`, `DateTime? reviewedAt` |
| `lib/models/admin_brand.dart` | `AdminBrand` | `int id`, `String name`, `int categoryId`, `String? categoryName`, `List<String> keywords`, `bool isActive`, `List<AdminBrandDomain> domains` (alan adına göre sıralı) |
| `lib/models/admin_brand.dart` | `AdminBrandDomain` | `int id`, `String domain` |
| `lib/models/admin_rule.dart` | `AdminRule` | `int id`, `String code`, `String name`, `String description`, `int weight`, `bool isActive`, `Map<String, dynamic> parameters`, `DateTime updatedAt` |
| `lib/models/admin_category.dart` | `AdminCategory` | `int id`, `String name`, `String? description`, `bool isActive` |
| `lib/models/audit_entry.dart` | `AuditEntry` | `int id`, `String? actorName`, `String action` (`insert`, `update`, `delete`), `String targetTable`, `String? targetId`, `Map<String, dynamic> details`, `DateTime createdAt` |

JSON anahtarları sorgulardaki kolon adlarıdır (Bölüm 5). İlişkili kayıtlar şu adlarla gelir: `brand` (`{name}`), `suggester` (`{full_name}`), `category` (`{name}`), `brand_domains` (liste), `actor` (`{full_name}`). İlişki `null` ise ilgili alan `null` olur. `keywords` ve `brand_domains` yoksa boş liste; `details` yoksa boş harita. `report_count` ve `appeal_count` sayı olarak gelir.

## 3. Giriş Yardımcıları

### 3.1 `lib/services/admin_input.dart`

```dart
/// Türkçe kurallarına göre küçük harf: 'İ' → 'i', 'I' → 'ı', sonra toLowerCase; baş/son boşluk silinir.
/// Yalnızca anahtar kelimelerde kullanılır; alan adı ve uzantılarda kullanılmaz.
String turkishLower(String value);

/// foldText ile sadeleştirir; 2 karakterden kısaysa null, 100'den uzunsa ilk 100 karakter (trim).
String? normalizeSearchQuery(String raw);

enum ListItemKind { keyword, domain, tld }

/// Parametre anahtarından öğe türü: 'domains' → domain, 'tlds' → tld, diğerleri → keyword.
ListItemKind listItemKindForKey(String key);

/// Öğeyi normalleştirir ve doğrular (rule.md Bölüm 5). Geçerliyse value dolu, değilse error dolu.
({String? value, String? error}) normalizeListItem(String raw, ListItemKind kind);

/// Listeye öğe ekler: geçersiz, tekrar eden veya liste doluysa (200; keyword listesi markada 20) error döner.
({List<String>? items, String? error}) addListItem(List<String> items, String raw, ListItemKind kind, {int maxItems = 200});

/// Değeri metin listesi olan parametre anahtarları, sırası korunarak.
List<String> editableParameterKeys(Map<String, dynamic> parameters);

/// Parametre anahtarının Türkçe etiketi: keywords → 'Anahtar kelimeler', domains → 'Alan adları', tlds → 'Uzantılar', diğerleri → anahtarın kendisi.
String parameterLabel(String key);
```

`normalizeListItem` ayrıntısı:

1. `keyword` türünde `value = turkishLower(raw)`. `domain` ve `tld` türünde `value = raw.trim().toLowerCase()` (Türkçe kural **kullanılmaz**: `I` → `i`) ve baştaki `.` karakterleri silinir.
2. Uzunluk: `keyword` 2–40, diğerleri 2–60. Dışındaysa hata `Öğe 2–40 karakter olmalı.` (veya `2–60`).
3. `domain` ve `tld` boşluk içeriyorsa hata `Boşluk kullanılamaz.`. `domain` nokta içermiyorsa hata `Geçerli bir alan adı gir.`. `tld` yalnızca `[a-z0-9]` değilse hata `Geçerli bir uzantı gir.`.

`addListItem` tekrar eden öğede `Bu öğe zaten listede.`, dolu listede `En fazla {maxItems} öğe eklenebilir.` hatası verir; başarılıysa yeni bir liste döner (eski liste değişmez).

### 3.2 Doğrulayıcılar (`Validators`, `lib/core/utils/validators.dart`)

| Metot | Kural | Hata metni |
|---|---|---|
| `brandName(String?)` | trim sonrası 2–60 | `Marka adı 2–60 karakter olmalı.` |
| `categoryName(String?)` | trim sonrası 2–40 | `Kategori adı 2–40 karakter olmalı.` |
| `categoryDescription(String?)` | boş olabilir; en fazla 200 | `Açıklama en fazla 200 karakter olabilir.` |
| `ruleName(String?)` | trim sonrası 2–60 | `Kural adı 2–60 karakter olmalı.` |
| `ruleDescription(String?)` | trim sonrası 10–300 | `Açıklama 10–300 karakter olmalı.` |
| `ruleWeight(String?)` | `int.tryParse` başarılı ve −100 ile 100 arası | `Puan −100 ile 100 arasında bir tam sayı olmalı.` |

## 4. Denetim Kaydı Biçimlendirme (`lib/services/audit_format.dart`)

```dart
class AuditChange {
  final String field;     // Türkçe alan etiketi
  final String? oldValue; // biçimlendirilmiş; eklemede null
  final String? newValue; // biçimlendirilmiş; silmede null
}

String auditTableLabel(String table);
String auditActionLabel(String action);
String auditFieldLabel(String field);
String formatAuditValue(String field, Object? value, {Map<int, String> roleNames = const {}});
List<AuditChange> auditChanges(AuditEntry entry, {Map<int, String> roleNames = const {}});
```

| Fonksiyon | Değerler |
|---|---|
| `auditTableLabel` | `user_roles` → `Kullanıcı rolleri`, `detection_rules` → `Kurallar`, `brands` → `Markalar`, `brand_domains` → `Resmi alan adları`, `categories` → `Kategoriler`, `trusted_domain_suggestions` → `Alan adı önerileri`; diğer → tablo adı |
| `auditActionLabel` | `insert` → `eklendi`, `update` → `güncellendi`, `delete` → `silindi` |
| `auditFieldLabel` | `name` → `Ad`, `description` → `Açıklama`, `weight` → `Puan`, `is_active` → `Etkin`, `parameters` → `Parametreler`, `keywords` → `Anahtar kelimeler`, `category_id` → `Kategori`, `brand_id` → `Marka`, `domain` → `Alan adı`, `role_id` → `Rol`, `status` → `Durum`, `code` → `Kod`; diğer → alan adı |
| `formatAuditValue` | `null` → `–`; `bool` → `Evet` / `Hayır`; `List` → öğeler `, ` ile birleşik; `Map` → `jsonEncode`; `role_id` → `roleNames[değer]` (yoksa sayı); diğer → `toString()` |

`auditChanges` kuralları:

1. Gösterilmeyen alanlar: `id`, `created_at`, `updated_at`, `assigned_at`, `assigned_by`, `reviewed_at`, `reviewed_by`, `user_id`.
2. `old = details['old'] as Map?`, `new = details['new'] as Map?`.
3. `update`: `new` içindeki her alan için `jsonEncode(old[alan]) != jsonEncode(new[alan])` ise değişiklik (eski ve yeni değer).
4. `insert`: `new` içindeki değeri `null` olmayan alanlar (yalnızca yeni değer).
5. `delete`: `old` içindeki değeri `null` olmayan alanlar (yalnızca eski değer).
6. Sıra, haritadaki alan sırasıdır.

## 5. Sorgular (`lib/repositories/admin_repository.dart`)

`AdminRepository`, yapıcıda `SupabaseClient` alır. Tüm hatalar `mapRpcError` ile çevrilir.

### 5.1 Okuma

| Metot | Sorgu |
|---|---|
| `Future<List<AdminUser>> listUsers({String? query, String? roleCode})` | `rpc('admin_list_users', params: {'p_query': query, 'p_role': roleCode, 'p_limit': 50, 'p_offset': 0})` |
| `Future<AdminUserDetail?> getUser(String id)` | `rpc('admin_get_user', params: {'p_user_id': id})`; `null` ise `null` |
| `Future<int> countUsers()` | `from('profiles').count(CountOption.exact)` |
| `Future<List<AdminSuggestion>> fetchSuggestions({required bool pending})` | `from('trusted_domain_suggestions').select('id, domain, status, brand_id, created_at, reviewed_at, brand:brands(name), suggester:profiles!trusted_domain_suggestions_suggested_by_fkey(full_name)')`; `pending` ise `.eq('status', 'pending').order('created_at').limit(100)`, değilse `.neq('status', 'pending').order('reviewed_at', ascending: false).limit(50)` |
| `Future<int> countPendingSuggestions()` | `from('trusted_domain_suggestions').count(CountOption.exact).eq('status', 'pending')` |
| `Future<List<AdminBrand>> fetchBrands()` | `from('brands').select('id, name, category_id, keywords, is_active, category:categories(name), brand_domains(id, domain)').order('name')` |
| `Future<AdminBrand?> fetchBrand(int id)` | Aynı seçim, `.eq('id', id).maybeSingle()` |
| `Future<List<AdminRule>> fetchRules()` | `from('detection_rules').select('id, code, name, description, weight, is_active, parameters, updated_at').order('id')` |
| `Future<AdminRule?> fetchRule(int id)` | Aynı seçim, `.eq('id', id).maybeSingle()` |
| `Future<List<AdminCategory>> fetchCategories()` | `from('categories').select('id, name, description, is_active').order('name')` (etkin olmayanlar dahil) |
| `Future<Map<int, String>> fetchRoleNames()` | `from('roles').select('id, name')` → `{id: name}` |
| `Future<List<AuditEntry>> fetchAuditLogs({String? table})` | `from('audit_logs').select('id, action, target_table, target_id, details, created_at, actor:profiles(full_name)')`; `table` doluysa `.eq('target_table', table)`; `.order('id', ascending: false).limit(100)` |

Marka sayısı ve kategori sayısı `fetchBrands()` ve `fetchCategories()` sonuçlarının uzunluğundan alınır. Kural seti sürümü Modül 02'deki `RuleSetRepository.fetchLatestVersion()` ile okunur.

### 5.2 Yazma

| Metot | Sorgu |
|---|---|
| `Future<bool> setUserRole(String userId, AppRole role)` | `rpc('admin_set_user_role', params: {'p_user_id': userId, 'p_role_code': role.code})` → `changed` |
| `Future<bool> setUserActive(String userId, bool active)` | `rpc('admin_set_user_active', params: {'p_user_id': userId, 'p_active': active})` → `changed` |
| `Future<void> reviewSuggestion(String id, {required bool approve, int? brandId})` | `rpc('admin_review_suggestion', params: {'p_suggestion_id': id, 'p_approve': approve, 'p_brand_id': brandId})` |
| `Future<int> createBrand(BrandInput input)` | `from('brands').insert(input.toJson()).select('id').single()` → `id` |
| `Future<void> updateBrand(int id, BrandInput input)` | `from('brands').update(input.toJson()).eq('id', id).select('id')`; boş liste → `AppException(AppStrings.notFound)` |
| `Future<void> addBrandDomain(int brandId, String domain)` | `from('brand_domains').insert({'brand_id': brandId, 'domain': domain})` |
| `Future<void> deleteBrandDomain(int id)` | `from('brand_domains').delete().eq('id', id).select('id')`; boş liste → `AppException(AppStrings.notFound)` |
| `Future<void> updateRule(int id, RuleInput input)` | `from('detection_rules').update(input.toJson()).eq('id', id).select('id')`; boş liste → `AppException(AppStrings.notFound)` |
| `Future<void> createCategory(CategoryInput input)` | `from('categories').insert(input.toJson())` |
| `Future<void> updateCategory(int id, CategoryInput input)` | `from('categories').update(input.toJson()).eq('id', id).select('id')`; boş liste → `AppException(AppStrings.notFound)` |

Giriş sınıfları `lib/models/admin_inputs.dart` dosyasındadır (`toJson` anahtarları kolon adlarıdır):

| Sınıf | Alanlar | `toJson` |
|---|---|---|
| `BrandInput` | `String name`, `int categoryId`, `List<String> keywords`, `bool isActive` | `name` (trim), `category_id`, `keywords`, `is_active` |
| `RuleInput` | `String name`, `String description`, `int weight`, `bool isActive`, `Map<String, dynamic> parameters` | `name` (trim), `description` (trim), `weight`, `is_active`, `parameters` |
| `CategoryInput` | `String name`, `String? description`, `bool isActive` | `name` (trim), `description` (trim; boşsa `null`), `is_active` |

`RuleInput.parameters`, kuralın mevcut `parameters` haritasının kopyasıdır; yalnızca düzenlenen liste anahtarları yeni listelerle değiştirilir. Diğer anahtarlar korunur.

## 6. Provider'lar (`lib/providers/admin_provider.dart`)

| Provider | Türü | Görevi |
|---|---|---|
| `adminRepositoryProvider` | `Provider<AdminRepository>` | `supabaseClientProvider` ile |
| `adminUserCountProvider` | `FutureProvider.autoDispose<int>` | `countUsers()` |
| `pendingSuggestionCountProvider` | `FutureProvider.autoDispose<int>` | `countPendingSuggestions()` |
| `adminRuleSetVersionProvider` | `FutureProvider.autoDispose<int>` | Modül 02 `ruleSetRepositoryProvider` ile `fetchLatestVersion()` |
| `adminUserFilterProvider` | `NotifierProvider.autoDispose<AdminUserFilterNotifier, AdminUserFilter>` | `AdminUserFilter` (`String? query`, `String? roleCode`, `==`/`hashCode`). Metotlar `setQuery(String raw)` (`normalizeSearchQuery`), `setRole(String? code)`; yalnızca değer değişirse `state` atanır |
| `adminUsersProvider` | `FutureProvider.autoDispose<List<AdminUser>>` | Filtreyi izler, `listUsers(...)` |
| `adminUserProvider` | `FutureProvider.autoDispose.family<AdminUserDetail?, String>` | `getUser(id)` |
| `adminSuggestionsProvider` | `FutureProvider.autoDispose.family<List<AdminSuggestion>, bool>` | Anahtar `pending`; `fetchSuggestions(pending: ...)` |
| `adminBrandsProvider` | `FutureProvider.autoDispose<List<AdminBrand>>` | `fetchBrands()` |
| `adminBrandProvider` | `FutureProvider.autoDispose.family<AdminBrand?, int>` | `fetchBrand(id)` |
| `adminRulesProvider` | `FutureProvider.autoDispose<List<AdminRule>>` | `fetchRules()` |
| `adminRuleProvider` | `FutureProvider.autoDispose.family<AdminRule?, int>` | `fetchRule(id)` |
| `adminCategoriesProvider` | `FutureProvider.autoDispose<List<AdminCategory>>` | `fetchCategories()` |
| `adminRoleNamesProvider` | `FutureProvider.autoDispose<Map<int, String>>` | `fetchRoleNames()` |
| `adminAuditTableProvider` | `NotifierProvider.autoDispose<AdminAuditTableNotifier, String?>` | Seçili tablo; `setTable(String? table)` |
| `adminAuditLogsProvider` | `FutureProvider.autoDispose<List<AuditEntry>>` | Seçili tabloyu izler, `fetchAuditLogs(table: ...)` |

Tüm `FutureProvider`'larda otomatik yeniden deneme kapalıdır (`retry: (retryCount, error) => null`).

`void invalidateAdminData(ProviderContainer container)`: bir yazmadan sonra yukarıdaki tüm veri provider'larını (filtre provider'ları hariç) geçersiz kılar. Ekranlar bunu `ProviderScope.containerOf(context, listen: false)` ile çağırır (Modül 05'teki `invalidateAnalystData` gibi).

## 7. Hata Eşleme (`lib/core/utils/rpc_error_mapper.dart`)

`mapRpcError` içine `rule.md` Bölüm 7'deki kodlar eklenir:

- `PostgrestException.message` değeri `cannot_change_self`, `family_role_locked`, `brand_required`, `domain_taken` ise ilgili `AppStrings` metni.
- `PostgrestException.code` değeri `23505`, `23503` veya `42501` ise ilgili `AppStrings` metni. Kod kontrolü mesaj kontrolünden **sonra** yapılır.
- Diğer durumlar eskisi gibi `mapDatabaseError`'a gider.

## 8. Test Senaryoları

Testler `test/` klasöründe yazılır, Supabase'e ve telefona bağlanmaz.

| Dosya | Senaryolar |
|---|---|
| `admin_models_test.dart` | `AdminUser.fromJson`: tüm alanlar; `city_name` `null`; `role_code` `analyst` → `AppRole.analyst`, bilinmeyen kod → `null`; `is_active` `false`. `AdminUserDetail.fromJson`: sayılar ve `assigned_by_name` `null`. `AdminSuggestion.fromJson`: `brand` ve `suggester` dolu ve `null`; `status` `approved`. `AdminBrand.fromJson`: alan adları `domain` sırasına dizilir; `category` `null`; `keywords` boş. `AdminRule.fromJson`: `parameters` harita olarak; negatif `weight`. `AdminCategory.fromJson`: `description` `null`. `AuditEntry.fromJson`: `actor` `null`, `details` yok → boş harita. `BrandInput`, `RuleInput`, `CategoryInput` `toJson` (trim ve boş açıklama → `null`) |
| `admin_input_test.dart` | `turkishLower`: `'  İnönü '` → `'inönü'`, `'IŞIK'` → `'ışık'`, `'KARGO'` → `'kargo'`. `normalizeSearchQuery`: `'a'` → `null`, `'  Şule Işık '` → `'sule isik'`, 150 karakter → 100. `listItemKindForKey`. `normalizeListItem`: anahtar kelime `'Son Gün'` → `'son gün'`; `'a'` hata; 41 karakter hata; alan adı `'.Bit.LY'` → `'bit.ly'`, `'BIT.LY'` → `'bit.ly'`, `'INONU.EDU.TR'` → `'inonu.edu.tr'`; `'bit ly'` hata; `'bitly'` hata; uzantı `'.XYZ'` → `'xyz'`, `'.ICU'` → `'icu'`; `'x-y'` hata. `addListItem`: ekleme yeni liste döner ve eski liste değişmez; tekrar eden öğe hata; `maxItems: 2` ile üçüncü öğe hata. `editableParameterKeys`: `{'keywords': ['a'], 'x': 1, 'tlds': []}` → `['keywords', 'tlds']`. `parameterLabel` |
| `audit_format_test.dart` | `auditTableLabel`, `auditActionLabel`, `auditFieldLabel` (bilinen ve bilinmeyen). `formatAuditValue`: `null`, `true`, `false`, liste, harita, `role_id` adı ve bilinmeyen `role_id`. `auditChanges`: güncellemede yalnızca değişen alanlar ve gizli alanlar (`updated_at`, `assigned_by`) yok; liste değişikliği (`keywords`); eklemede yeni değerler, `null` alanlar yok; silmede eski değerler; `details` boş → boş liste |
| `validators_test.dart` | Bölüm 3.2'deki altı doğrulayıcının sınır değerleri (`ruleWeight`: `'-100'`, `'100'` geçerli; `'101'`, `'abc'`, `''` hatalı; `categoryDescription`: boş geçerli, 201 karakter hatalı) |
| `rpc_error_test.dart` | Yeni dört mesaj kodu ve üç PostgreSQL kodu doğru metne çevrilir; bilinmeyen kod genel hata kalır |
