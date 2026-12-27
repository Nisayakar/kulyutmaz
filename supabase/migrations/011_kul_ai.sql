-- Modül 10 Ek 2 – Kül'e sor: yapay zekâ cevapları için günlük kullanım sınırı
-- Sorular ve cevaplar saklanmaz; yalnızca kişi başına günlük soru sayısı tutulur.

create table public.kul_ai_usage (
  user_id uuid not null references auth.users (id) on delete cascade,
  day date not null,
  count smallint not null default 0 check (count between 0 and 1000),
  primary key (user_id, day)
);

alter table public.kul_ai_usage enable row level security;

-- Herkes yalnızca kendi sayacını okuyabilir; yazma yalnızca aşağıdaki fonksiyonla.
create policy "kul_ai_usage_select_own" on public.kul_ai_usage for select to authenticated
  using (user_id = auth.uid());

grant select on public.kul_ai_usage to authenticated;

-- Bir soru hakkı kullanır. Kalan hakkı döndürür; hak bittiyse -1.
-- Yalnızca user ve family_viewer rolleri kullanabilir. Gün Türkiye saatine göredir.
create or replace function public.kul_ai_take_quota()
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  daily_limit constant integer := 30;
  today date := (now() at time zone 'Europe/Istanbul')::date;
  used integer;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated';
  end if;
  if coalesce(public.current_role_code(), '') not in ('user', 'family_viewer') then
    raise exception 'not_allowed';
  end if;

  -- Eski günlerin sayaçları tutulmaz.
  delete from public.kul_ai_usage
  where user_id = auth.uid() and day < today;

  insert into public.kul_ai_usage as u (user_id, day, count)
  values (auth.uid(), today, 1)
  on conflict (user_id, day) do update
    set count = u.count + 1
    where u.count < daily_limit
  returning u.count into used;

  if used is null then
    return -1;
  end if;
  return daily_limit - used;
end;
$$;

revoke all on function public.kul_ai_take_quota() from public, anon;
grant execute on function public.kul_ai_take_quota() to authenticated;

-- Hazır cevaplardan ikisi artık doğru değil: yapay zekâ ile ilgili olan ve gizlilik cevabı.
-- (Admin daha önce bu cevapları değiştirdiyse yine bu metinlere döner.)
update public.kul_answers
set answer = 'Ben Kül''üm, bir baykuşum! Önce hazırlanmış cevaplarıma bakarım. Bulamazsam Google''ın yapay zekâsından yardım alırım; o zaman sorun, ad ve telefon gibi kişisel bilgiler gizlenerek gönderilir ve hiçbir yerde saklanmaz.'
where title = 'Sen yapay zekâ mısın?';

update public.kul_answers
set answer = 'Mesajlarını telefonunda incelerim, hiçbirini kendiliğinden sunucuya göndermem. Yalnızca sen "İhbar Et"e basarsan mesaj, kişisel bilgiler gizlenerek gönderilir. Bana sorduğun ve hazır cevabımın olmadığı sorular da kişisel bilgiler gizlenerek yapay zekâya sorulur, saklanmaz.'
where title = 'Mesajlarım nereye gidiyor?';
