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
