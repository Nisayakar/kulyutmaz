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
