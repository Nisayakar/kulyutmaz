-- =====================================================================
-- Modül 09 Ek 1 – Push bildirimleri (FCM)
-- Supabase SQL Editor'de bir kez çalıştırılır. Önce Vault'a iki secret
-- eklenmiş olmalıdır (ek-1-push-bildirimleri.md Bölüm 9, adım 5).
-- =====================================================================

-- pg_net: veritabanından HTTP isteği gönderir. İstek, kayıt eklenen işlem
-- tamamlandıktan sonra arka planda gider; bildirimi ekleyen işlemi bekletmez.
create extension if not exists pg_net;

-- ---------------------------------------------------------------------
-- 23. tablo: telefonların FCM adresleri (token)
-- ---------------------------------------------------------------------
create table if not exists public.device_tokens (
  token text primary key check (char_length(token) between 20 and 4096),
  user_id uuid not null references auth.users (id) on delete cascade,
  updated_at timestamptz not null default now()
);

create index if not exists device_tokens_user_id_idx
  on public.device_tokens (user_id, updated_at desc);

-- Uygulama tabloya doğrudan erişmez; yalnızca aşağıdaki iki fonksiyonu
-- çağırır. Politika olmadığı için authenticated rolü hiçbir satırı göremez.
alter table public.device_tokens enable row level security;
revoke all on public.device_tokens from anon, authenticated;

-- ---------------------------------------------------------------------
-- Token kaydı: aynı telefon başka hesapla açılırsa token o hesaba geçer.
-- Bir hesap en fazla 5 telefonda kayıtlı kalır; en eskisi silinir.
-- ---------------------------------------------------------------------
create or replace function public.register_device_token(p_token text)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user uuid := auth.uid();
begin
  if v_user is null then
    raise exception 'not_authenticated';
  end if;
  if p_token is null or char_length(p_token) not between 20 and 4096 then
    raise exception 'invalid_token';
  end if;

  insert into public.device_tokens (token, user_id, updated_at)
  values (p_token, v_user, clock_timestamp())
  on conflict (token) do update
    set user_id = excluded.user_id, updated_at = excluded.updated_at;

  delete from public.device_tokens
  where user_id = v_user
    and token not in (
      select token from public.device_tokens
      where user_id = v_user
      order by updated_at desc
      limit 5
    );
end;
$$;

create or replace function public.unregister_device_token(p_token text)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is null then
    raise exception 'not_authenticated';
  end if;
  delete from public.device_tokens
  where token = p_token and user_id = auth.uid();
end;
$$;

revoke all on function public.register_device_token(text) from public, anon;
revoke all on function public.unregister_device_token(text) from public, anon;
grant execute on function public.register_device_token(text) to authenticated;
grant execute on function public.unregister_device_token(text) to authenticated;

-- ---------------------------------------------------------------------
-- Yeni bildirim eklenince send-push fonksiyonu çağrılır.
-- Adres ve paylaşılan secret Vault'tan okunur; repoda durmaz.
-- Herhangi bir hata bildirimin eklenmesini engellemez.
-- ---------------------------------------------------------------------
create or replace function public.notify_push()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_url text;
  v_secret text;
begin
  -- Telefonu kayıtlı olmayan kullanıcı için istek gönderilmez.
  if not exists (select 1 from public.device_tokens where user_id = new.user_id) then
    return new;
  end if;

  begin
    select decrypted_secret into v_url
    from vault.decrypted_secrets where name = 'push_function_url';
    select decrypted_secret into v_secret
    from vault.decrypted_secrets where name = 'push_webhook_secret';

    if v_url is null or v_secret is null then
      return new;
    end if;

    perform net.http_post(
      url := v_url,
      body := jsonb_build_object(
        'notification_id', new.id,
        'user_id', new.user_id,
        'type', new.type,
        'title', new.title,
        'body', new.body
      ),
      headers := jsonb_build_object(
        'Content-Type', 'application/json',
        'x-push-secret', v_secret
      ),
      timeout_milliseconds := 10000
    );
  exception when others then
    raise warning 'push gönderilemedi: %', sqlerrm;
  end;
  return new;
end;
$$;

revoke all on function public.notify_push() from public, anon, authenticated;

drop trigger if exists notifications_push on public.notifications;
create trigger notifications_push
  after insert on public.notifications
  for each row execute function public.notify_push();
