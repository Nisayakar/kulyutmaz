# Modül 08 – Aile: İş Mantığı (logic.md)

## 1. Veritabanı Fonksiyonları (`supabase/migrations/008_family.sql`)

`supabase/migrations/008_family.sql` dosyası aşağıdaki içerikle **aynen** oluşturulur. Dosya, modül uygulandıktan sonra Supabase SQL Editor'de elle çalıştırılır (`base.md` Bölüm 7). Yeni tablo, kolon veya RLS politikası eklenmez.

```sql
-- =====================================================================
-- Modül 08 – Aile
-- Supabase SQL Editor'de bir kez çalıştırılır.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Davet kodu oluşturma (yalnızca user)
-- Kod 8 karakterdir; karışan harf ve rakamlar (0, O, 1, I) kullanılmaz.
-- ---------------------------------------------------------------------
create or replace function public.create_family_invite()
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_alphabet constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  v_code text;
  v_invite public.family_invites%rowtype;
  v_try integer := 0;
begin
  if not public.has_role('user') then
    raise exception 'not_allowed';
  end if;

  if (select count(*) from public.family_links where owner_id = auth.uid()) >= 5 then
    raise exception 'family_full';
  end if;

  if (select count(*) from public.family_invites
      where inviter_id = auth.uid() and used_by is null and expires_at > now()) >= 3 then
    raise exception 'invite_limit';
  end if;

  loop
    v_try := v_try + 1;
    v_code := '';
    for i in 1..8 loop
      v_code := v_code || substr(v_alphabet, 1 + floor(random() * 32)::integer, 1);
    end loop;
    exit when not exists (select 1 from public.family_invites where code = v_code);
    if v_try >= 10 then
      raise exception 'invalid_input';
    end if;
  end loop;

  insert into public.family_invites (inviter_id, code)
  values (auth.uid(), v_code)
  returning * into v_invite;

  return jsonb_build_object(
    'id', v_invite.id,
    'code', v_invite.code,
    'expires_at', v_invite.expires_at,
    'created_at', v_invite.created_at
  );
end;
$$;

-- ---------------------------------------------------------------------
-- Davet kodunu kullanma (user veya family_viewer)
-- user rolündeki hesap family_viewer olur; family_viewer yeni bir
-- yakınına daha bağlanır.
-- ---------------------------------------------------------------------
create or replace function public.accept_family_invite(p_code text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_role text := public.current_role_code();
  v_code text := upper(btrim(coalesce(p_code, '')));
  v_invite public.family_invites%rowtype;
  v_owner_name text;
  v_role_changed boolean := false;
begin
  if v_role is null or v_role not in ('user', 'family_viewer') then
    raise exception 'not_allowed';
  end if;

  if v_code !~ '^[A-Z0-9]{8}$' then
    raise exception 'invalid_code';
  end if;

  select * into v_invite
  from public.family_invites
  where code = v_code
  for update;

  if not found then
    raise exception 'invalid_code';
  end if;

  if v_invite.inviter_id = auth.uid() then
    raise exception 'own_invite';
  end if;

  if v_invite.used_by is not null then
    raise exception 'invite_used';
  end if;

  if v_invite.expires_at <= now() then
    raise exception 'invite_expired';
  end if;

  -- Davet eden hâlâ etkin bir user hesabı olmalı.
  if not exists (
    select 1 from public.user_roles ur
    join public.roles r on r.id = ur.role_id
    where ur.user_id = v_invite.inviter_id and ur.is_active and r.code = 'user'
  ) then
    raise exception 'invalid_code';
  end if;

  if exists (
    select 1 from public.family_links
    where owner_id = v_invite.inviter_id and member_id = auth.uid()
  ) then
    raise exception 'already_linked';
  end if;

  if (select count(*) from public.family_links where owner_id = v_invite.inviter_id) >= 5 then
    raise exception 'family_full';
  end if;

  if v_role = 'user' then
    -- Kendi aile üyeleri olan hesap aile üyesi hesabına geçemez.
    if exists (select 1 from public.family_links where owner_id = auth.uid()) then
      raise exception 'has_family_members';
    end if;

    update public.user_roles
    set role_id = (select id from public.roles where code = 'family_viewer'),
        assigned_by = v_invite.inviter_id,
        assigned_at = now()
    where user_id = auth.uid();

    -- Kullanılmamış kendi davet kodları artık geçersizdir.
    delete from public.family_invites
    where inviter_id = auth.uid() and used_by is null;

    v_role_changed := true;
  end if;

  insert into public.family_links (owner_id, member_id)
  values (v_invite.inviter_id, auth.uid());

  update public.family_invites
  set used_by = auth.uid(), used_at = now()
  where id = v_invite.id;

  select full_name into v_owner_name from public.profiles where id = v_invite.inviter_id;

  return jsonb_build_object('owner_name', v_owner_name, 'role_changed', v_role_changed);
end;
$$;

-- ---------------------------------------------------------------------
-- Bağlı kişiler: user için aile üyeleri, family_viewer için
-- kendisini ekleyen yakınları. Ad profiles tablosundan okunur.
-- ---------------------------------------------------------------------
create or replace function public.list_my_family()
returns table (
  link_id uuid,
  person_id uuid,
  full_name text,
  linked_at timestamptz
)
language plpgsql
stable
security definer
set search_path = public
as $$
#variable_conflict use_column
declare
  v_role text := public.current_role_code();
begin
  if v_role is null or v_role not in ('user', 'family_viewer') then
    raise exception 'not_allowed';
  end if;

  return query
  select fl.id,
         p.id,
         p.full_name,
         fl.created_at
  from public.family_links fl
  join public.profiles p
    on p.id = case when v_role = 'user' then fl.member_id else fl.owner_id end
  where (v_role = 'user' and fl.owner_id = auth.uid())
     or (v_role = 'family_viewer' and fl.member_id = auth.uid())
  order by fl.created_at, fl.id;
end;
$$;

-- ---------------------------------------------------------------------
-- Aileye uyarı gönderme (yalnızca user, yalnızca doğrulanmış kampanya)
-- Aynı kişiye aynı kampanya için ikinci uyarı gönderilmez (atlanır).
-- ---------------------------------------------------------------------
create or replace function public.send_family_alert(
  p_campaign_id uuid,
  p_recipient_ids uuid[],
  p_note text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_note text := nullif(btrim(coalesce(p_note, '')), '');
  v_count integer := coalesce(cardinality(p_recipient_ids), 0);
  v_sender_name text;
  v_recipient uuid;
  v_alert_id uuid;
  v_sent integer := 0;
  v_skipped integer := 0;
begin
  if not public.has_role('user') then
    raise exception 'not_allowed';
  end if;

  if p_campaign_id is null
     or v_count not between 1 and 5
     or (select count(distinct x) from unnest(p_recipient_ids) x where x is not null) <> v_count
     or (v_note is not null and char_length(v_note) > 300) then
    raise exception 'invalid_input';
  end if;

  if not exists (
    select 1 from public.campaigns where id = p_campaign_id and status = 'verified'
  ) then
    raise exception 'not_found';
  end if;

  if exists (
    select 1 from unnest(p_recipient_ids) x
    where not exists (
      select 1 from public.family_links fl
      where fl.owner_id = auth.uid() and fl.member_id = x
    )
  ) then
    raise exception 'not_linked';
  end if;

  if (select count(*) from public.family_alerts
      where sender_id = auth.uid() and created_at > now() - interval '1 day') + v_count > 20 then
    raise exception 'rate_limited';
  end if;

  select full_name into v_sender_name from public.profiles where id = auth.uid();

  foreach v_recipient in array p_recipient_ids loop
    if exists (
      select 1 from public.family_alerts
      where sender_id = auth.uid() and recipient_id = v_recipient and campaign_id = p_campaign_id
    ) then
      v_skipped := v_skipped + 1;
    else
      insert into public.family_alerts (sender_id, recipient_id, campaign_id, note)
      values (auth.uid(), v_recipient, p_campaign_id, v_note)
      returning id into v_alert_id;

      insert into public.notifications (user_id, type, title, body, related_id)
      values (
        v_recipient,
        'family_alert',
        'Yakınından dolandırıcılık uyarısı',
        v_sender_name || ' seni bir dolandırıcılık mesajına karşı uyardı.',
        v_alert_id
      );

      v_sent := v_sent + 1;
    end if;
  end loop;

  return jsonb_build_object('sent', v_sent, 'skipped', v_skipped);
end;
$$;

-- ---------------------------------------------------------------------
-- Aile üyesinin aldığı uyarılar
-- ---------------------------------------------------------------------
create or replace function public.list_received_family_alerts(
  p_limit integer default 50,
  p_offset integer default 0
)
returns table (
  id uuid,
  sender_name text,
  campaign_id uuid,
  brand_name text,
  category_name text,
  note text,
  is_read boolean,
  campaign_verified boolean,
  created_at timestamptz
)
language plpgsql
stable
security definer
set search_path = public
as $$
#variable_conflict use_column
begin
  if not public.has_role('family_viewer') then
    raise exception 'not_allowed';
  end if;

  if p_limit is null or p_limit not between 1 and 50 or p_offset is null or p_offset < 0 then
    raise exception 'invalid_input';
  end if;

  return query
  select a.id, s.full_name, a.campaign_id, b.name, c.name, a.note, a.is_read,
         cp.status = 'verified', a.created_at
  from public.family_alerts a
  join public.campaigns cp on cp.id = a.campaign_id
  left join public.profiles s on s.id = a.sender_id
  left join public.brands b on b.id = cp.brand_id
  left join public.categories c on c.id = cp.category_id
  where a.recipient_id = auth.uid()
  order by a.created_at desc, a.id
  limit p_limit
  offset p_offset;
end;
$$;

-- ---------------------------------------------------------------------
-- Kullanıcının gönderdiği uyarılar
-- ---------------------------------------------------------------------
create or replace function public.list_sent_family_alerts(
  p_limit integer default 50,
  p_offset integer default 0
)
returns table (
  id uuid,
  recipient_name text,
  campaign_id uuid,
  brand_name text,
  note text,
  is_read boolean,
  created_at timestamptz
)
language plpgsql
stable
security definer
set search_path = public
as $$
#variable_conflict use_column
begin
  if not public.has_role('user') then
    raise exception 'not_allowed';
  end if;

  if p_limit is null or p_limit not between 1 and 50 or p_offset is null or p_offset < 0 then
    raise exception 'invalid_input';
  end if;

  return query
  select a.id, r.full_name, a.campaign_id, b.name, a.note, a.is_read, a.created_at
  from public.family_alerts a
  join public.campaigns cp on cp.id = a.campaign_id
  left join public.profiles r on r.id = a.recipient_id
  left join public.brands b on b.id = cp.brand_id
  where a.sender_id = auth.uid()
  order by a.created_at desc, a.id
  limit p_limit
  offset p_offset;
end;
$$;

-- ---------------------------------------------------------------------
-- Uyarıyı okundu işaretleme: uyarı ve ona bağlı bildirim birlikte.
-- ---------------------------------------------------------------------
create or replace function public.mark_family_alert_read(p_alert_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.has_role('family_viewer') then
    raise exception 'not_allowed';
  end if;

  update public.family_alerts
  set is_read = true
  where id = p_alert_id and recipient_id = auth.uid();

  if not found then
    raise exception 'not_found';
  end if;

  update public.notifications
  set is_read = true
  where user_id = auth.uid() and type = 'family_alert' and related_id = p_alert_id;
end;
$$;

revoke all on function public.create_family_invite() from public, anon;
grant execute on function public.create_family_invite() to authenticated;

revoke all on function public.accept_family_invite(text) from public, anon;
grant execute on function public.accept_family_invite(text) to authenticated;

revoke all on function public.list_my_family() from public, anon;
grant execute on function public.list_my_family() to authenticated;

revoke all on function public.send_family_alert(uuid, uuid[], text) from public, anon;
grant execute on function public.send_family_alert(uuid, uuid[], text) to authenticated;

revoke all on function public.list_received_family_alerts(integer, integer) from public, anon;
grant execute on function public.list_received_family_alerts(integer, integer) to authenticated;

revoke all on function public.list_sent_family_alerts(integer, integer) from public, anon;
grant execute on function public.list_sent_family_alerts(integer, integer) to authenticated;

revoke all on function public.mark_family_alert_read(uuid) from public, anon;
grant execute on function public.mark_family_alert_read(uuid) to authenticated;
```

- Yedi fonksiyon da `security definer`'dır ve ilk adımda rolü kontrol eder; yanlış rol, askıdaki hesap veya oturumu olmayan çağrı `not_allowed` alır. `anon` rolünün çalıştırma yetkisi alınmıştır.
- `create_family_invite` yalnızca `user`; `accept_family_invite` ve `list_my_family` `user` ve `family_viewer`; `send_family_alert` ve `list_sent_family_alerts` yalnızca `user`; `list_received_family_alerts` ve `mark_family_alert_read` yalnızca `family_viewer` içindir.
- `accept_family_invite`, `user` rolündeki çağıranın `user_roles` satırını günceller. Modül 07'deki `user_roles_guard_self_change` tetikleyicisi yalnızca adminin kendi satırında çalıştığı için bu güncellemeyi engellemez. Değişiklik, var olan `user_roles_audit` tetikleyicisiyle denetim kaydına yazılır.
- `accept_family_invite` kod satırını `for update` ile kilitler; aynı kod iki kişi tarafından aynı anda kullanılamaz.
- `accept_family_invite` `{"owner_name": ..., "role_changed": true/false}`, `create_family_invite` `{"id", "code", "expires_at", "created_at"}`, `send_family_alert` `{"sent": n, "skipped": n}` döndürür.
- `list_my_family` çağıranın rolüne göre karşı tarafı döndürür: `user` için aile üyelerini, `family_viewer` için kendisini ekleyen yakınlarını.
- `profiles` tablosu yalnızca sahibine ve admin'e açık olduğu için karşı tarafın adı bu fonksiyonlarla okunur.
- Davet kodlarının listelenmesi ve silinmesi, bağlantının kaldırılması ve okunmamış uyarı sayısı fonksiyon kullanmaz; Adım 0'daki RLS politikalarıyla doğrudan tabloya yapılır (Bölüm 5).

## 2. Modeller

| Dosya | Sınıf | Alanlar |
|---|---|---|
| `lib/models/family_person.dart` | `FamilyPerson` | `String linkId` (`link_id`), `String personId` (`person_id`), `String fullName`, `DateTime linkedAt` |
| `lib/models/family_invite.dart` | `FamilyInvite` | `String id`, `String code`, `DateTime expiresAt`, `DateTime createdAt`; metot `bool isExpiredAt(DateTime now)` → `!expiresAt.isAfter(now)` |
| `lib/models/received_family_alert.dart` | `ReceivedFamilyAlert` | `String id`, `String? senderName`, `String campaignId`, `String? brandName`, `String? categoryName`, `String? note`, `bool isRead`, `bool campaignVerified`, `DateTime createdAt` |
| `lib/models/sent_family_alert.dart` | `SentFamilyAlert` | `String id`, `String? recipientName`, `String campaignId`, `String? brandName`, `String? note`, `bool isRead`, `DateTime createdAt` |
| `lib/models/join_family_result.dart` | `JoinFamilyResult` | `String? ownerName` (`owner_name`), `bool roleChanged` (`role_changed`) |
| `lib/models/send_alert_result.dart` | `SendAlertResult` | `int sent`, `int skipped` |

JSON anahtarları fonksiyonların ve sorguların döndürdüğü kolon adlarıdır (`snake_case`). Eksik `bool` alanlar `false`, eksik sayılar `0` kabul edilir. Zamanlar `DateTime.parse(...).toLocal()` ile okunur.

## 3. Giriş Yardımcıları

### 3.1 `lib/services/family_format.dart`

```dart
/// Harf ve rakam dışındaki karakterleri siler, harfleri büyütür: ' abcd-2345 ' → 'ABCD2345'.
/// toUpperCase dil kuralı kullanmaz ('i' → 'I').
String normalizeInviteCode(String raw);

/// Girilen veya yapıştırılan metinden kodu çıkarır:
/// 1. Metinde, önünde ve arkasında harf/rakam olmayan 8 karakterlik [A-Z0-9] dizisi varsa
///    ilki döner (davet metninin tamamı yapıştırıldığında).
/// 2. Yoksa normalizeInviteCode(raw) döner.
String extractInviteCode(String raw);

/// Notu sadeleştirir: baş/son boşluk silinir, boşsa null.
String? normalizeFamilyNote(String raw);

/// Paylaşılan davet metni.
String inviteShareText(FamilyInvite invite);

/// Davet kodunun alt yazısı: süresi dolduysa 'Süresi doldu', değilse 'Son geçerlilik: {formatDateTime(expiresAt)}'.
String inviteExpiryText(FamilyInvite invite, DateTime now);

/// Uyarı gönderiminin sonuç mesajı (rule.md Bölüm 4).
String sendAlertResultMessage(SendAlertResult result);

/// Ana sayfa kartlarının alt yazıları.
String familyHomeSubtitle(int memberCount);
String familyAlertsSubtitle(int unreadCount);
String familyLinksSubtitle(List<FamilyPerson> people);
```

| Fonksiyon | Sonuç |
|---|---|
| `inviteShareText` | Üç parça, aralarında satır sonu (`\n`): 1. satır `Külyutmaz davet kodun:`; 2. satır `*{code}*` (WhatsApp yıldızlı metni kalın gösterir; kod tek başına ve iri görünür); ardından boş satır ve `Uygulamaya kayıt ol, ana sayfadaki Ailem kartından "Davet kodun mu var?" bölümüne bu kodu gir. Kod {formatDateTime(expiresAt)} tarihine kadar geçerli.` |
| `sendAlertResultMessage` | `sent > 0` ve `skipped == 0` → `Uyarı {sent} kişiye gönderildi.`; `sent > 0` ve `skipped > 0` → `Uyarı {sent} kişiye gönderildi. {skipped} kişi bu kampanya için zaten uyarılmıştı.`; `sent == 0` → `Seçtiğin yakınların bu kampanya için zaten uyarılmış.` |
| `familyHomeSubtitle` | `0` → `Yakınlarını ekle ya da sana gelen davet kodunu gir`; diğer → `{n} aile üyesi` |
| `familyAlertsSubtitle` | `0` → `Yeni uyarı yok`; diğer → `{n} okunmamış uyarı` |
| `familyLinksSubtitle` | boş liste → `Henüz kimseye bağlı değilsin. Davet kodu gir.`; diğer → adlar `, ` ile birleşik |

`formatDateTime` Modül 03'teki tarih biçimlendirme fonksiyonudur.

### 3.2 Doğrulayıcılar (`Validators`, `lib/core/utils/validators.dart`)

| Metot | Kural | Hata metni |
|---|---|---|
| `inviteCode(String?)` | Değer `normalizeInviteCode` ile sadeleştirilmiş gelir. Boş | `Davet kodunu gir.` |
| | `^[A-Z0-9]{8}$` ile eşleşmiyor | `Davet kodu 8 harf ve rakamdan oluşur.` |
| `familyNote(String?)` | Boş olabilir; trim sonrası en fazla 300 | `Not en fazla 300 karakter olabilir.` |

## 4. Davet Metni, Paylaşma ve Kopyalama

```dart
String inviteShareText(FamilyInvite invite) =>
    'Külyutmaz davet kodun:\n'
    '*${invite.code}*\n'
    '\n'
    'Uygulamaya kayıt ol, ana sayfadaki Ailem kartından "Davet kodun mu var?" '
    'bölümüne bu kodu gir. Kod ${formatDateTime(invite.expiresAt)} tarihine kadar geçerli.';
```

Metin `AppStrings` içinde parametreli bir fonksiyon olarak da tutulabilir; çıktısı yukarıdakiyle aynı olmalıdır.

- **Paylaşma:** `share_plus` paketiyle (`pdd/base.md` Bölüm 3.2) yapılır. Paylaşım bir cihaz özelliği olduğu için `lib/services/share_service.dart` dosyasında `ShareService` sınıfı tanımlanır: `Future<void> shareText(String text)` → `SharePlus.instance.share(ShareParams(text: text))`. Sonuç (paylaşıldı / vazgeçildi) kullanılmaz. Provider `shareServiceProvider` (`Provider<ShareService>`, `lib/providers/family_provider.dart`). Ekran `ref.read(shareServiceProvider).shareText(inviteShareText(invite))` çağırır; hata olursa `SnackBar` ile `AppStrings.genericError`.
- **Kopyalama:** yalnızca kod (`invite.code`) Flutter'ın kendi `Clipboard.setData(ClipboardData(text: ...))` metoduyla (`package:flutter/services.dart`) panoya alınır.

`share_plus` eklenirken `flutter pub add share_plus:13.3.1` kullanılır ve `pubspec.yaml`'da sürüm `^` olmadan yazılır. Projedeki Android Gradle Plugin, Kotlin veya Gradle sürümü `pdd/base.md` Bölüm 3.2'deki en düşük sürümlerden eskiyse yalnızca o sürümlere yükseltilir; Flutter sürümü değiştirilmez.

## 5. Sorgular (`lib/repositories/family_repository.dart`)

`FamilyRepository`, yapıcıda `SupabaseClient` alır. Tüm hatalar `mapRpcError` ile çevrilir.

### 5.1 Okuma

| Metot | Sorgu |
|---|---|
| `Future<List<FamilyPerson>> listMyFamily()` | `rpc('list_my_family')` |
| `Future<List<FamilyInvite>> fetchInvites()` | `from('family_invites').select('id, code, expires_at, created_at').isFilter('used_by', null).order('created_at', ascending: false)` |
| `Future<List<SentFamilyAlert>> fetchSentAlerts()` | `rpc('list_sent_family_alerts', params: {'p_limit': 50, 'p_offset': 0})` |
| `Future<List<ReceivedFamilyAlert>> fetchReceivedAlerts()` | `rpc('list_received_family_alerts', params: {'p_limit': 50, 'p_offset': 0})` |
| `Future<int> countUnreadAlerts()` | Oturumdaki kullanıcı yoksa `0`. Varsa `from('family_alerts').count(CountOption.exact).eq('recipient_id', userId).eq('is_read', false)` |

### 5.2 Yazma

| Metot | Sorgu |
|---|---|
| `Future<FamilyInvite> createInvite()` | `rpc('create_family_invite')` → `FamilyInvite.fromJson` |
| `Future<void> deleteInvite(String id)` | `from('family_invites').delete().eq('id', id).select('id')`; boş liste → `AppException(AppStrings.notFound)` |
| `Future<JoinFamilyResult> acceptInvite(String code)` | `rpc('accept_family_invite', params: {'p_code': code})` |
| `Future<void> removeMember(String linkId)` | `from('family_links').delete().eq('id', linkId).select('id')`; boş liste → `AppException(AppStrings.notFound)` |
| `Future<SendAlertResult> sendAlert({required String campaignId, required List<String> recipientIds, String? note})` | `rpc('send_family_alert', params: {'p_campaign_id': campaignId, 'p_recipient_ids': recipientIds, 'p_note': note})` |
| `Future<void> markAlertRead(String alertId)` | `rpc('mark_family_alert_read', params: {'p_alert_id': alertId})` |

## 6. Provider'lar (`lib/providers/family_provider.dart`)

| Provider | Türü | Görevi |
|---|---|---|
| `familyRepositoryProvider` | `Provider<FamilyRepository>` | `supabaseClientProvider` ile |
| `familyMembersProvider` | `FutureProvider.autoDispose<List<FamilyPerson>>` | `listMyFamily()` (iki rolde de kullanılır) |
| `familyInvitesProvider` | `FutureProvider.autoDispose<List<FamilyInvite>>` | `fetchInvites()` |
| `sentFamilyAlertsProvider` | `FutureProvider.autoDispose<List<SentFamilyAlert>>` | `fetchSentAlerts()` |
| `receivedFamilyAlertsProvider` | `FutureProvider.autoDispose<List<ReceivedFamilyAlert>>` | `fetchReceivedAlerts()` |
| `unreadFamilyAlertCountProvider` | `FutureProvider.autoDispose<int>` | `countUnreadAlerts()` |

Tüm `FutureProvider`'larda otomatik yeniden deneme kapalıdır (`retry: (retryCount, error) => null`).

Aynı dosyada iki fonksiyon:

- `void invalidateFamilyData(ProviderContainer container)`: yukarıdaki beş veri provider'ını geçersiz kılar. Ekranlar bir yazmadan sonra bunu `ProviderScope.containerOf(context, listen: false)` ile çağırır (Modül 07'deki `invalidateAdminData` gibi).
- `Future<JoinFamilyResult> joinFamily(ProviderContainer container, String code)`:
  1. `container.read(familyRepositoryProvider).acceptInvite(code)`. Hata olursa fırlatılır, sonraki adımlar yapılmaz.
  2. `result.roleChanged` ise Modül 03'teki çıkış adımları uygulanır: `AnalysisHistoryStore().clear()` ve `SmsSettingsStore().setEnabled(false)` (hataları yakalanır ve yok sayılır), ardından `analysisHistoryProvider` ve `smsProtectionProvider` geçersiz kılınır.
  3. `invalidateFamilyData(container)`.
  4. `result.roleChanged` ise **en son** `roleStateProvider` geçersiz kılınır (Modül 01). Yönlendirici yeni rolü okuyunca kullanıcıyı `/family` ana sayfasına götürür.
  5. `result` döndürülür.

## 7. Hata Eşleme (`lib/core/utils/rpc_error_mapper.dart`)

`mapRpcError` içine `rule.md` Bölüm 6'daki dokuz kod eklenir: `PostgrestException.message` değeri `invalid_code`, `invite_used`, `invite_expired`, `own_invite`, `already_linked`, `family_full`, `invite_limit`, `has_family_members` veya `not_linked` ise ilgili `AppStrings` metni. Bu kontroller Modül 07'deki PostgreSQL kod kontrolünden **önce** yapılır. Diğer durumlar değişmez.

## 8. Test Senaryoları

Testler `test/` klasöründe yazılır, Supabase'e ve telefona bağlanmaz.

| Dosya | Senaryolar |
|---|---|
| `family_models_test.dart` | `FamilyPerson.fromJson`: tüm alanlar. `FamilyInvite.fromJson` ve `isExpiredAt`: `expiresAt`'ten önce `false`, tam o anda ve sonra `true`. `ReceivedFamilyAlert.fromJson`: tüm alanlar dolu; `sender_name`, `brand_name`, `category_name`, `note` `null`; `campaign_verified` `false`. `SentFamilyAlert.fromJson`: `recipient_name` ve `note` `null`. `JoinFamilyResult.fromJson`: `role_changed` `true` ve `false`, `owner_name` `null`. `SendAlertResult.fromJson`: `{sent: 2, skipped: 1}` |
| `family_format_test.dart` | `normalizeInviteCode`: `' abcd-2345 '` → `'ABCD2345'`, `'AB CD 23 45'` → `'ABCD2345'`, `'xyzw9876'` → `'XYZW9876'`, `''` → `''`. `extractInviteCode`: `inviteShareText(...)` ile üretilen metnin tamamı (yıldızlı kod satırıyla) → kodun kendisi; `'*KZLGFU4F*'` → `'KZLGFU4F'`; `'abcd-2345'` → `'ABCD2345'`; `'Kod: WEF47XY9.'` → `'WEF47XY9'`; `'WEF47XY9X'` (9 karakter, tek parça) → `'WEF47XY9X'`. `normalizeFamilyNote`: `'  Dikkat et  '` → `'Dikkat et'`, `'   '` → `null`. `inviteShareText`: ikinci satırı `*{code}*`, kodu ve tarihi içerir. `inviteExpiryText`: süresi dolmamış → `Son geçerlilik: …`, dolmuş → `Süresi doldu`. `sendAlertResultMessage`: `(1, 0)`, `(2, 1)`, `(0, 2)` için üç metin. `familyHomeSubtitle`: `0` ve `2`. `familyAlertsSubtitle`: `0` ve `3`. `familyLinksSubtitle`: boş liste ve iki kişi (`'Elif Kavurga, Ali Kavurga'`) |
| `validators_test.dart` | `inviteCode`: `''` → `Davet kodunu gir.`; `'ABCD234'` (7) ve `'ABCD23456'` (9) hatalı; `'ABCD2345'` geçerli. `familyNote`: boş ve `null` geçerli; 300 karakter geçerli; 301 karakter hatalı |
| `rpc_error_test.dart` | Yeni dokuz kod doğru metne çevrilir; `rate_limited` önceki metinde kalır |

Veritabanı fonksiyonlarının davranışı (rol kontrolü, rol geçişi, limitler, tekrar uyarı, okundu işaretleme) Supabase SQL Editor'de ve telefonda `base.md` Bölüm 8'deki adımlarla denenir.
