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
