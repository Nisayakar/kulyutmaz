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
