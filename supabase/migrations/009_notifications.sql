-- =====================================================================
-- Modül 09 – Profil ve Bildirimler
-- Supabase SQL Editor'de bir kez çalıştırılır.
-- =====================================================================

-- notifications tablosundaki yeni kayıtlar Supabase Realtime ile
-- uygulamaya anında iletilir. RLS geçerlidir: herkes yalnızca kendi
-- bildirimlerini alır (notifications_select politikası).
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'notifications'
  ) then
    alter publication supabase_realtime add table public.notifications;
  end if;
end;
$$;
