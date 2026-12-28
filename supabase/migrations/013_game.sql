-- =====================================================================
-- Modül 11 – Kül'ün Gece Nöbeti: oyunun sahte adresleri
-- Supabase SQL Editor'de bir kez çalıştırılır.
-- Gerçek adresler mevcut brand_domains tablosundan gelir.
-- =====================================================================

-- 24. tablo
create table public.game_fake_domains (
  id integer generated always as identity primary key,
  domain text not null unique
    check (char_length(domain) between 4 and 80 and domain ~ '^[a-z0-9][a-z0-9.-]*[a-z0-9]$'),
  trick text not null
    check (char_length(trick) between 1 and 40),
  reason text not null
    check (char_length(reason) between 10 and 160),
  brand_id integer references public.brands (id) on delete set null,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  -- Büyüteç bu parçayı kırmızıyla gösterir; adresin içinde geçmelidir.
  constraint game_fake_domains_trick_in_domain check (position(trick in domain) > 0)
);

alter table public.game_fake_domains enable row level security;

grant select, insert, update, delete on public.game_fake_domains to authenticated;

-- Kullanıcı ve aile üyesi etkin adresleri okur; admin hepsini. Analist görmez.
create policy "game_fake_domains_select" on public.game_fake_domains for select to authenticated
  using (
    public.has_role('admin')
    or (is_active and public.current_role_code() in ('user', 'family_viewer'))
  );

create policy "game_fake_domains_admin_write" on public.game_fake_domains for all to authenticated
  using (public.has_role('admin')) with check (public.has_role('admin'));

-- Başlangıç adresleri. Denetim tetikleyicisi bundan sonra eklenir.
insert into public.game_fake_domains (domain, trick, reason, brand_id) values
  ('turkiye-gov.tr', '-gov.tr', 'Resmi adreste tire yok. Doğrusu turkiye.gov.tr.', (select id from public.brands where name = 'e-Devlet')),
  ('edevlet-odeme.com', 'edevlet-odeme.com', 'Devlet kurumlarının adresleri her zaman .gov.tr ile biter.', (select id from public.brands where name = 'e-Devlet')),
  ('turkiye.gov.tr.iade-al.com', '.iade-al.com', 'Adresin asıl sahibi en sondaki kısımdır: iade-al.com.', (select id from public.brands where name = 'e-Devlet')),
  ('ptt-kargo-takip.com', '-kargo-takip.com', 'PTT''nin adresi ptt.gov.tr ile biter.', (select id from public.brands where name = 'PTT')),
  ('pttgov.tr', 'pttgov', 'Aradaki nokta kaldırılmış. Doğrusu ptt.gov.tr.', (select id from public.brands where name = 'PTT')),
  ('yurticikarqo.com', 'q', '"g" harfinin yerine "q" yazılmış.', (select id from public.brands where name = 'Yurtiçi Kargo')),
  ('yurtici-kargo.net', '-kargo.net', 'Yurtiçi Kargo''nun adresi yurticikargo.com.', (select id from public.brands where name = 'Yurtiçi Kargo')),
  ('araskargo.com.tr-teslimat.info', '-teslimat.info', 'Adres aslında .info ile bitiyor; yani Aras Kargo''ya ait değil.', (select id from public.brands where name = 'Aras Kargo')),
  ('mngkargo-odeme.com', '-odeme.com', 'MNG Kargo''nun adresi mngkargo.com.tr.', (select id from public.brands where name = 'MNG Kargo')),
  ('kgm-hgs-ceza.com', '-hgs-ceza.com', 'HGS cezaları kgm.gov.tr ya da e-Devlet üzerinden sorgulanır.', (select id from public.brands where name = 'Karayolları (HGS/OGS)')),
  ('ziraatbank.com.tr.giris.co', '.giris.co', 'Adresin asıl sahibi en sondaki kısımdır: giris.co.', (select id from public.brands where name = 'Ziraat Bankası')),
  ('ziraat-bankasi-online.com', '-bankasi-online.com', 'Ziraat Bankası''nın adresi ziraatbank.com.tr.', (select id from public.brands where name = 'Ziraat Bankası')),
  ('isbank-guvenlik.xyz', '-guvenlik.xyz', 'Bankalar .xyz uzantısı kullanmaz. Doğrusu isbank.com.tr.', (select id from public.brands where name = 'İş Bankası')),
  ('lsbank.com.tr', 'l', 'Baştaki "i" harfinin yerine "l" yazılmış.', (select id from public.brands where name = 'İş Bankası')),
  ('garantibbva.com.tr-destek.net', '-destek.net', 'Adres aslında .net ile bitiyor; yani Garanti BBVA''ya ait değil.', (select id from public.brands where name = 'Garanti BBVA')),
  ('garantibbvaa.com.tr', 'bbvaa', 'Sona fazladan bir "a" eklenmiş.', (select id from public.brands where name = 'Garanti BBVA')),
  ('turkcell-hediye.com', '-hediye.com', 'Turkcell''in adresi turkcell.com.tr.', (select id from public.brands where name = 'Turkcell')),
  ('vodafone.com.tr.kampanya.click', '.kampanya.click', 'Adresin asıl sahibi en sondaki kısımdır: kampanya.click.', (select id from public.brands where name = 'Vodafone')),
  ('turktelekom-fatura.online', '-fatura.online', 'Türk Telekom''un adresi turktelekom.com.tr.', (select id from public.brands where name = 'Türk Telekom')),
  ('trendy0l.com', '0', '"o" harfinin yerine sıfır yazılmış.', (select id from public.brands where name = 'Trendyol')),
  ('trendyol-indirim.shop', '-indirim.shop', 'Trendyol''un adresi trendyol.com.', (select id from public.brands where name = 'Trendyol')),
  ('hepsiburada.kampanya.shop', '.kampanya.shop', 'Adresin asıl sahibi en sondaki kısımdır: kampanya.shop.', (select id from public.brands where name = 'Hepsiburada')),
  ('hepsibrada.com', 'hepsibrada', '"u" harfi eksik. Doğrusu hepsiburada.com.', (select id from public.brands where name = 'Hepsiburada'));

-- Admin'in sonraki değişiklikleri denetim kaydına yazılır.
create trigger game_fake_domains_audit
  after insert or update or delete on public.game_fake_domains
  for each row execute function public.write_audit_log();
