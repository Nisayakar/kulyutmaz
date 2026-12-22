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
