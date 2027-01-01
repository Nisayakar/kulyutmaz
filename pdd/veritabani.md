# Külyutmaz – Veritabanı (veritabani.md)

> Bu dosya projenin tüm veritabanını tanımlar: tablolar, ilişkiler, yetkilendirme (RLS) politikaları, tetikleyiciler ve başlangıç verisi. Veritabanında bu dosyada tanımlanmayan tablo veya kolon oluşturulmaz. Belirli bir modülün iş akışına ait veritabanı fonksiyonları (ör. ihbar gönderme, analist kararı) o modülün `logic.md` dosyasında tanımlanır.

---

## 1. Genel Kurallar

1. Veritabanı Supabase üzerindeki PostgreSQL'dir. Tüm tablolar `public` şemasındadır.
2. Tablo ve kolon isimleri İngilizce ve `snake_case`'tir. Tablo isimleri çoğuldur.
3. Kullanıcıya ait kayıtların birincil anahtarı `uuid` (`gen_random_uuid()`), sabit liste tablolarınınki `smallint` veya `integer`'dır.
4. Tüm zaman kolonları `timestamptz` türündedir ve varsayılan değeri `now()`'dır.
5. Durum (status) gibi sabit değer alan kolonlar `check` kısıtıyla sınırlandırılır.
6. **Her tabloda Row Level Security (RLS) açıktır.** Tüm politikalar `authenticated` rolü için yazılır. Tek istisna: kayıt ekranındaki şehir listesi için `cities` tablosu anonim (`anon`) kullanıcıya yalnızca okuma için açılır (Modül 01, `002_cities_anon_read.sql`). Başka hiçbir tablo anonim kullanıcıya açık değildir.
7. Kullanıcıların doğrudan yazamadığı tablolara (ör. `reports`, `notifications`) kayıt yalnızca `security definer` veritabanı fonksiyonlarıyla eklenir.
8. Kayıt sırasında `full_name` 2–80 karakter olmalıdır. Bu kural veritabanında `check` kısıtıyla da uygulandığı için kayıt formu (Modül 01) aynı kuralı arayüzde doğrular; aksi halde kayıt veritabanında reddedilir.
9. Bu dosyadaki SQL, Adım 0'da `supabase/migrations/001_schema.sql` dosyasına **değiştirilmeden** kopyalanır ve Supabase SQL Editor'de tek seferde çalıştırılır.

---

## 2. Tablolar

| # | Tablo | Amacı | Yazabilen |
|---|---|---|---|
| 1 | `cities` | Türkiye'nin 81 ili (profil ve istatistikler için) | Admin |
| 2 | `roles` | 4 kullanıcı rolünün tanımı | Admin |
| 3 | `profiles` | Kullanıcının adı ve şehri (Supabase `auth.users` tablosuna bağlı) | Kullanıcının kendisi |
| 4 | `user_roles` | Her kullanıcının rolü ve hesabının aktif olup olmadığı | Admin |
| 5 | `categories` | Dolandırıcılık türleri (kargo, banka, e-Devlet…) | Admin |
| 6 | `brands` | Taklit edilen kurum ve markalar, tespit için anahtar kelimeleri | Admin |
| 7 | `brand_domains` | Markaların resmi alan adları | Admin |
| 8 | `detection_rules` | Tespit motorunun kuralları ve puanları | Admin |
| 9 | `rule_set_versions` | Kural setinin sürüm numarası; cihaz güncel kuralları buna göre indirir | Sistem (tetikleyici) |
| 10 | `campaigns` | Aynı şablona sahip ihbarların oluşturduğu dolandırıcılık kampanyaları | Sistem, analist |
| 11 | `reports` | Kullanıcıların ihbar ettiği maskelenmiş mesajlar | Sistem (fonksiyon) |
| 12 | `report_rule_hits` | Her ihbarda tetiklenen kurallar ve aldıkları puan | Sistem (fonksiyon) |
| 13 | `analyst_reviews` | Analistlerin kampanya ve itiraz kararları | Analist |
| 14 | `appeals` | "Yanlış alarm" itirazları | Kullanıcı (oluşturma), analist (sonuçlandırma) |
| 15 | `trusted_domain_suggestions` | Analistlerin güvenilir alan adı önerileri | Analist (öneri), admin (onay) |
| 16 | `family_invites` | Aile üyesi davet kodları | Kullanıcı |
| 17 | `family_links` | Kullanıcı ile aile üyesi arasındaki bağlantılar | Sistem (fonksiyon) |
| 18 | `family_alerts` | Kullanıcının aile üyesine gönderdiği dolandırıcılık uyarıları | Kullanıcı |
| 19 | `notifications` | Uygulama içi bildirimler | Sistem (fonksiyon) |
| 20 | `audit_logs` | Admin işlemlerinin denetim kaydı | Sistem (tetikleyici) |
| 21 | `kul_answers` | Kül'e sor ekranının hazır cevapları, örnek soruları ve anahtar kelimeleri (Modül 10) | Admin |
| 22 | `kul_ai_usage` | Kül'ün yapay zekâ cevapları için kişi başına günlük soru sayısı; soru ve cevap saklanmaz (Modül 10 `logic.md` Bölüm 10) | Sistem (fonksiyon) |
| 23 | `device_tokens` | Telefonların FCM adresleri (token); uygulama kapalıyken bildirim iletmek için (Modül 09 `logic.md` Bölüm 12) | Sistem (fonksiyon) |
| 24 | `game_fake_domains` | Gece Nöbeti oyununun sahte adresleri, hileli kısımları ve açıklamaları (Modül 11) | Admin |

`kul_answers` tablosu Adım 0'daki `001_schema.sql` içinde değil, Modül 10'un `010_kul.sql` dosyasında oluşturulur; tam tanımı `pdd/moduller/10-kule-sor/logic.md` Bölüm 1'dedir. Başka hiçbir tabloya bağlı değildir. `kul_ai_usage` tablosu ve `kul_ai_take_quota()` fonksiyonu `011_kul_ai.sql` dosyasındadır (`pdd/moduller/10-kule-sor/logic.md` Bölüm 10.1); tablo `auth.users`'a bağlıdır. `device_tokens` tablosu, `register_device_token()`, `unregister_device_token()` fonksiyonları ve `notifications_push` tetikleyicisi `012_push.sql` dosyasındadır (`pdd/moduller/09-profil-ve-bildirimler/ek-1-push-bildirimleri.md` Bölüm 3); tablo `auth.users`'a bağlıdır, RLS açıktır ve hiçbir politikası yoktur (yalnızca bu fonksiyonlar ve `send-push` erişir). `game_fake_domains` tablosu `013_game.sql` dosyasındadır (`pdd/moduller/11-gece-nobeti/logic.md` Bölüm 1); `brands` tablosuna bağlıdır (marka silinince `brand_id` boşalır). Oyunun gerçek adresleri mevcut `brand_domains` tablosundan gelir. `014_rule_keywords.sql` yeni tablo oluşturmaz; `detection_rules` tablosundaki iki kuralın anahtar kelime listesine ekleme yapar (`pdd/moduller/02-tespit-motoru/logic.md` Bölüm 1).

---

## 3. İlişkiler

```mermaid
erDiagram
    cities ||--o{ profiles : "şehir"
    profiles ||--|| user_roles : "rol"
    roles ||--o{ user_roles : "tanım"
    categories ||--o{ brands : "tür"
    brands ||--o{ brand_domains : "resmi alan adı"
    categories ||--o{ campaigns : "tür"
    brands ||--o{ campaigns : "taklit edilen"
    campaigns ||--o{ reports : "ihbarlar"
    profiles ||--o{ reports : "ihbar eden"
    reports ||--o{ report_rule_hits : "tetiklenen kurallar"
    detection_rules ||--o{ report_rule_hits : "kural"
    campaigns ||--o{ analyst_reviews : "karar"
    appeals ||--o{ analyst_reviews : "karar"
    profiles ||--o{ analyst_reviews : "analist"
    profiles ||--o{ appeals : "itiraz eden"
    campaigns ||--o{ appeals : "ilgili kampanya"
    brands ||--o{ trusted_domain_suggestions : "marka"
    appeals ||--o{ trusted_domain_suggestions : "kaynak itiraz"
    profiles ||--o{ family_invites : "davet eden"
    profiles ||--o{ family_links : "sahip / üye"
    profiles ||--o{ family_alerts : "gönderen / alan"
    campaigns ||--o{ family_alerts : "uyarılan kampanya"
    profiles ||--o{ notifications : "alıcı"
    profiles ||--o{ audit_logs : "işlemi yapan"
```

---

## 4. Yetki Özeti

Aşağıdaki tablo, her rolün hangi tabloda ne yapabildiğini özetler. Kesin kurallar Bölüm 5'teki SQL'de RLS politikalarıyla uygulanır.
Kısaltmalar: **O** = okuma, **E** = ekleme, **G** = güncelleme, **S** = silme. "Kendi" = yalnızca kullanıcının kendisine ait kayıtlar.

| Tablo | user | family_viewer | analyst | admin |
|---|---|---|---|---|
| `cities`, `roles`, `categories` | O | O | O | O, E, G, S |
| `brands`, `brand_domains`, `detection_rules`, `rule_set_versions` | O | O | O | O, E, G, S |
| `profiles` | O, G (kendi) | O, G (kendi) | O, G (kendi) | O (tümü), G (kendi) |
| `user_roles` | O (kendi) | O (kendi) | O (kendi) | O, E, G (tümü) |
| `campaigns` | O (doğrulanmış + kendi ihbar ettiği) | O (doğrulanmış) | O, G (tümü) | O, G (tümü) |
| `reports`, `report_rule_hits` | O (kendi) | – | O (tümü) | O (tümü) |
| `analyst_reviews` | – | – | O, E | O, E |
| `appeals` | O, E (kendi) | – | O, G (tümü) | O, G (tümü) |
| `trusted_domain_suggestions` | – | – | O, E | O, G |
| `family_invites` | O, E, S (kendi) | – | – | – |
| `family_links` | O, S (sahibi olduğu) | O (üyesi olduğu) | – | – |
| `family_alerts` | O, E (gönderdiği) | O, G (aldığı) | – | – |
| `notifications` | O, G (kendi) | O, G (kendi) | O, G (kendi) | O, G (kendi) |
| `audit_logs` | – | – | – | O |
| `kul_answers` | O (etkin + kendi rolüne açık) | O (etkin + kendi rolüne açık) | – | O, E, G, S |
| `kul_ai_usage` | O (kendi); artırma yalnızca `kul_ai_take_quota()` | O (kendi); aynı | – | – |
| `device_tokens` | Doğrudan erişim yok; kendi token'ını `register_device_token()` / `unregister_device_token()` ile ekler ve siler | Aynı | Aynı | Aynı |
| `game_fake_domains` | O (etkin) | O (etkin) | – | O, E, G, S |

- Hesabı askıya alınmış (`user_roles.is_active = false`) bir kullanıcının rolü yok sayılır ve hiçbir tabloya erişemez.
- `profiles`, `notifications` ve `family_alerts` tablolarında kullanıcılar yalnızca belirli kolonları güncelleyebilir (Bölüm 5'te `grant update (...)` satırları).

---

## 5. SQL Şeması

```sql
-- =====================================================================
-- Külyutmaz veritabanı şeması
-- Supabase SQL Editor'de tek seferde çalıştırılır.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 5.1 Tablolar
-- ---------------------------------------------------------------------

create table public.cities (
  id smallint primary key,                       -- plaka kodu
  name text not null unique
);

create table public.roles (
  id smallint primary key,
  code text not null unique check (code in ('admin', 'analyst', 'user', 'family_viewer')),
  name text not null                             -- Türkçe görünen ad
);

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null check (char_length(full_name) between 2 and 80),
  city_id smallint references public.cities (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.user_roles (
  user_id uuid primary key references public.profiles (id) on delete cascade,
  role_id smallint not null references public.roles (id),
  is_active boolean not null default true,       -- false = hesap askıya alındı
  assigned_by uuid references public.profiles (id) on delete set null,
  assigned_at timestamptz not null default now()
);

create table public.categories (
  id smallint generated always as identity primary key,
  name text not null unique,
  description text,
  is_active boolean not null default true
);

create table public.brands (
  id integer generated always as identity primary key,
  name text not null unique,
  category_id smallint not null references public.categories (id),
  keywords text[] not null default '{}',         -- küçük harf, mesajda markayı tanımak için
  is_active boolean not null default true
);

create table public.brand_domains (
  id integer generated always as identity primary key,
  brand_id integer not null references public.brands (id) on delete cascade,
  domain text not null unique check (domain = lower(domain)),
  created_at timestamptz not null default now()
);

create table public.detection_rules (
  id integer generated always as identity primary key,
  code text not null unique,                     -- ör. 'lookalike_domain'
  name text not null,                            -- Türkçe kısa ad
  description text not null,                     -- kullanıcıya gösterilen Türkçe açıklama
  weight smallint not null check (weight between -100 and 100),
  parameters jsonb not null default '{}'::jsonb, -- kurala özel ayarlar (anahtar kelimeler vb.)
  is_active boolean not null default true,
  updated_at timestamptz not null default now()
);

create table public.rule_set_versions (
  id integer generated always as identity primary key,
  version integer not null unique,
  changed_by uuid references public.profiles (id) on delete set null,
  note text,
  changed_at timestamptz not null default now()
);

create table public.campaigns (
  id uuid primary key default gen_random_uuid(),
  fingerprint_hash text not null unique,         -- şablonun SHA-256 özeti
  skeleton text not null,                        -- normalize edilmiş şablon metni
  primary_domain text,                           -- mesajdaki ilk linkin alan adı
  category_id smallint references public.categories (id),
  brand_id integer references public.brands (id),
  status text not null default 'pending' check (status in ('pending', 'verified', 'safe')),
  verified_by text check (verified_by in ('community', 'analyst')),
  report_count integer not null default 0,
  unique_reporter_count integer not null default 0,
  avg_risk_score numeric(5, 2) not null default 0,
  first_seen_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now(),
  verified_at timestamptz
);

create table public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references public.profiles (id) on delete cascade,
  campaign_id uuid not null references public.campaigns (id) on delete cascade,
  masked_text text not null check (char_length(masked_text) <= 2000),
  risk_score smallint not null check (risk_score between 0 and 100),
  risk_level text not null check (risk_level in ('low', 'medium', 'high')),
  source text not null check (source in ('manual', 'share', 'sms')),
  created_at timestamptz not null default now(),
  unique (reporter_id, campaign_id)              -- bir kullanıcı bir kampanyayı bir kez ihbar eder
);

create table public.report_rule_hits (
  report_id uuid not null references public.reports (id) on delete cascade,
  rule_id integer not null references public.detection_rules (id),
  points smallint not null,
  primary key (report_id, rule_id)
);

create table public.appeals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  campaign_id uuid references public.campaigns (id) on delete set null,
  masked_text text not null check (char_length(masked_text) <= 2000),
  risk_score smallint not null check (risk_score between 0 and 100),
  reason text not null check (char_length(reason) between 5 and 500),
  status text not null default 'open' check (status in ('open', 'accepted', 'rejected')),
  resolved_by uuid references public.profiles (id) on delete set null,
  resolution_note text,
  created_at timestamptz not null default now(),
  resolved_at timestamptz
);

create table public.analyst_reviews (
  id uuid primary key default gen_random_uuid(),
  analyst_id uuid not null references public.profiles (id),
  campaign_id uuid references public.campaigns (id) on delete cascade,
  appeal_id uuid references public.appeals (id) on delete cascade,
  decision text not null check (decision in ('scam', 'safe')),
  note text check (char_length(note) <= 500),
  created_at timestamptz not null default now(),
  check (num_nonnulls(campaign_id, appeal_id) = 1)  -- karar ya kampanyaya ya itiraza aittir
);

create table public.trusted_domain_suggestions (
  id uuid primary key default gen_random_uuid(),
  domain text not null check (domain = lower(domain)),
  brand_id integer references public.brands (id) on delete set null,
  appeal_id uuid references public.appeals (id) on delete set null,
  suggested_by uuid not null references public.profiles (id),
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  reviewed_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  reviewed_at timestamptz
);

create table public.family_invites (
  id uuid primary key default gen_random_uuid(),
  inviter_id uuid not null references public.profiles (id) on delete cascade,
  code text not null unique check (code ~ '^[A-Z0-9]{8}$'),
  expires_at timestamptz not null default (now() + interval '7 days'),
  used_by uuid references public.profiles (id) on delete set null,
  used_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.family_links (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles (id) on delete cascade,   -- user
  member_id uuid not null references public.profiles (id) on delete cascade,  -- family_viewer
  created_at timestamptz not null default now(),
  unique (owner_id, member_id),
  check (owner_id <> member_id)
);

create table public.family_alerts (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid not null references public.profiles (id) on delete cascade,
  recipient_id uuid not null references public.profiles (id) on delete cascade,
  campaign_id uuid not null references public.campaigns (id) on delete cascade,
  note text check (char_length(note) <= 300),
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  type text not null check (type in ('report_result', 'appeal_result', 'family_alert', 'role_changed', 'suggestion_result')),
  title text not null,
  body text not null,
  related_id uuid,                               -- ilgili kaydın id'si (kampanya, itiraz vb.)
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.audit_logs (
  id bigint generated always as identity primary key,
  actor_id uuid references public.profiles (id) on delete set null,
  action text not null check (action in ('insert', 'update', 'delete')),
  target_table text not null,
  target_id text,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- 5.2 İndeksler
-- ---------------------------------------------------------------------

create index reports_reporter_id_idx on public.reports (reporter_id);
create index reports_campaign_id_idx on public.reports (campaign_id);
create index campaigns_status_idx on public.campaigns (status);
create index campaigns_primary_domain_idx on public.campaigns (primary_domain);
create index appeals_status_idx on public.appeals (status);
create index family_alerts_recipient_id_idx on public.family_alerts (recipient_id);
create index notifications_user_id_idx on public.notifications (user_id, is_read);
create index audit_logs_created_at_idx on public.audit_logs (created_at desc);

-- ---------------------------------------------------------------------
-- 5.3 Başlangıç verisi
-- Tetikleyicilerden önce eklenir, böylece denetim kaydına ve sürüm tablosuna düşmez.
-- ---------------------------------------------------------------------

insert into public.roles (id, code, name) values
  (1, 'admin', 'Admin'),
  (2, 'analyst', 'Analist'),
  (3, 'user', 'Kullanıcı'),
  (4, 'family_viewer', 'Aile Üyesi');

insert into public.cities (id, name) values
  (1, 'Adana'), (2, 'Adıyaman'), (3, 'Afyonkarahisar'), (4, 'Ağrı'), (5, 'Amasya'),
  (6, 'Ankara'), (7, 'Antalya'), (8, 'Artvin'), (9, 'Aydın'), (10, 'Balıkesir'),
  (11, 'Bilecik'), (12, 'Bingöl'), (13, 'Bitlis'), (14, 'Bolu'), (15, 'Burdur'),
  (16, 'Bursa'), (17, 'Çanakkale'), (18, 'Çankırı'), (19, 'Çorum'), (20, 'Denizli'),
  (21, 'Diyarbakır'), (22, 'Edirne'), (23, 'Elazığ'), (24, 'Erzincan'), (25, 'Erzurum'),
  (26, 'Eskişehir'), (27, 'Gaziantep'), (28, 'Giresun'), (29, 'Gümüşhane'), (30, 'Hakkari'),
  (31, 'Hatay'), (32, 'Isparta'), (33, 'Mersin'), (34, 'İstanbul'), (35, 'İzmir'),
  (36, 'Kars'), (37, 'Kastamonu'), (38, 'Kayseri'), (39, 'Kırklareli'), (40, 'Kırşehir'),
  (41, 'Kocaeli'), (42, 'Konya'), (43, 'Kütahya'), (44, 'Malatya'), (45, 'Manisa'),
  (46, 'Kahramanmaraş'), (47, 'Mardin'), (48, 'Muğla'), (49, 'Muş'), (50, 'Nevşehir'),
  (51, 'Niğde'), (52, 'Ordu'), (53, 'Rize'), (54, 'Sakarya'), (55, 'Samsun'),
  (56, 'Siirt'), (57, 'Sinop'), (58, 'Sivas'), (59, 'Tekirdağ'), (60, 'Tokat'),
  (61, 'Trabzon'), (62, 'Tunceli'), (63, 'Şanlıurfa'), (64, 'Uşak'), (65, 'Van'),
  (66, 'Yozgat'), (67, 'Zonguldak'), (68, 'Aksaray'), (69, 'Bayburt'), (70, 'Karaman'),
  (71, 'Kırıkkale'), (72, 'Batman'), (73, 'Şırnak'), (74, 'Bartın'), (75, 'Ardahan'),
  (76, 'Iğdır'), (77, 'Yalova'), (78, 'Karabük'), (79, 'Kilis'), (80, 'Osmaniye'),
  (81, 'Düzce');

insert into public.categories (name, description) values
  ('Kargo', 'Teslimat, adres güncelleme ve gümrük ücreti bahaneli mesajlar'),
  ('Banka', 'Hesap askıya alma, şüpheli işlem ve kart doğrulama bahaneli mesajlar'),
  ('e-Devlet ve Kamu', 'e-Devlet, vergi iadesi ve kamu kurumu adına gönderilen mesajlar'),
  ('Ceza ve Borç', 'Trafik cezası, HGS/OGS geçiş ücreti ve icra bahaneli mesajlar'),
  ('Operatör ve Fatura', 'Fatura, hat kapatma ve hediye internet bahaneli mesajlar'),
  ('Alışveriş ve Kampanya', 'Sahte indirim, sipariş ve iade mesajları'),
  ('Çekiliş ve Ödül', 'Kazandınız, ödül ve hediye bahaneli mesajlar'),
  ('Diğer', 'Diğer kategorilere girmeyen mesajlar');

insert into public.brands (name, category_id, keywords) values
  ('e-Devlet', (select id from public.categories where name = 'e-Devlet ve Kamu'), array['e-devlet', 'edevlet', 'turkiye.gov']),
  ('PTT', (select id from public.categories where name = 'Kargo'), array['ptt']),
  ('Yurtiçi Kargo', (select id from public.categories where name = 'Kargo'), array['yurtici', 'yurtiçi']),
  ('Aras Kargo', (select id from public.categories where name = 'Kargo'), array['aras kargo', 'araskargo']),
  ('MNG Kargo', (select id from public.categories where name = 'Kargo'), array['mng kargo', 'mngkargo']),
  ('Karayolları (HGS/OGS)', (select id from public.categories where name = 'Ceza ve Borç'), array['hgs', 'ogs', 'geçiş ücreti', 'gecis ucreti']),
  ('Ziraat Bankası', (select id from public.categories where name = 'Banka'), array['ziraat']),
  ('İş Bankası', (select id from public.categories where name = 'Banka'), array['iş bankası', 'is bankasi', 'isbank']),
  ('Garanti BBVA', (select id from public.categories where name = 'Banka'), array['garanti']),
  ('Turkcell', (select id from public.categories where name = 'Operatör ve Fatura'), array['turkcell']),
  ('Vodafone', (select id from public.categories where name = 'Operatör ve Fatura'), array['vodafone']),
  ('Türk Telekom', (select id from public.categories where name = 'Operatör ve Fatura'), array['türk telekom', 'turk telekom', 'turktelekom']),
  ('Trendyol', (select id from public.categories where name = 'Alışveriş ve Kampanya'), array['trendyol']),
  ('Hepsiburada', (select id from public.categories where name = 'Alışveriş ve Kampanya'), array['hepsiburada']);

insert into public.brand_domains (brand_id, domain) values
  ((select id from public.brands where name = 'e-Devlet'), 'turkiye.gov.tr'),
  ((select id from public.brands where name = 'PTT'), 'ptt.gov.tr'),
  ((select id from public.brands where name = 'Yurtiçi Kargo'), 'yurticikargo.com'),
  ((select id from public.brands where name = 'Aras Kargo'), 'araskargo.com.tr'),
  ((select id from public.brands where name = 'MNG Kargo'), 'mngkargo.com.tr'),
  ((select id from public.brands where name = 'Karayolları (HGS/OGS)'), 'kgm.gov.tr'),
  ((select id from public.brands where name = 'Ziraat Bankası'), 'ziraatbank.com.tr'),
  ((select id from public.brands where name = 'İş Bankası'), 'isbank.com.tr'),
  ((select id from public.brands where name = 'Garanti BBVA'), 'garantibbva.com.tr'),
  ((select id from public.brands where name = 'Turkcell'), 'turkcell.com.tr'),
  ((select id from public.brands where name = 'Vodafone'), 'vodafone.com.tr'),
  ((select id from public.brands where name = 'Türk Telekom'), 'turktelekom.com.tr'),
  ((select id from public.brands where name = 'Trendyol'), 'trendyol.com'),
  ((select id from public.brands where name = 'Hepsiburada'), 'hepsiburada.com');

insert into public.rule_set_versions (version, note) values (1, 'ilk kurulum');

-- Tespit kuralları Modül 02'de (02-tespit-motoru/logic.md) eklenir.

-- ---------------------------------------------------------------------
-- 5.4 Yetki yardımcı fonksiyonları
-- security definer: user_roles tablosunun RLS politikalarına takılmadan rolü okur.
-- ---------------------------------------------------------------------

create or replace function public.current_role_code()
returns text
language sql
stable
security definer
set search_path = public
as $$
  select r.code
  from public.user_roles ur
  join public.roles r on r.id = ur.role_id
  where ur.user_id = auth.uid()
    and ur.is_active
$$;

create or replace function public.has_role(role_code text)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(public.current_role_code() = role_code, false)
$$;

create or replace function public.is_staff()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(public.current_role_code() in ('analyst', 'admin'), false)
$$;

-- ---------------------------------------------------------------------
-- 5.5 Tetikleyiciler
-- ---------------------------------------------------------------------

-- Yeni kayıt olan kullanıcı için profil oluşturur ve 'user' rolünü atar.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, city_id)
  values (
    new.id,
    coalesce(nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''), 'Kullanıcı'),
    nullif(new.raw_user_meta_data ->> 'city_id', '')::smallint
  );

  insert into public.user_roles (user_id, role_id)
  values (new.id, (select id from public.roles where code = 'user'));

  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- updated_at kolonunu günceller.
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

create trigger detection_rules_set_updated_at
  before update on public.detection_rules
  for each row execute function public.set_updated_at();

-- Kurallar, markalar veya resmi alan adları değiştiğinde kural seti sürümünü bir artırır.
create or replace function public.bump_rule_set_version()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.rule_set_versions (version, changed_by, note)
  select coalesce(max(version), 0) + 1, auth.uid(), tg_table_name || ' ' || lower(tg_op)
  from public.rule_set_versions;
  return null;
end;
$$;

create trigger detection_rules_bump_version
  after insert or update or delete on public.detection_rules
  for each statement execute function public.bump_rule_set_version();

create trigger brands_bump_version
  after insert or update or delete on public.brands
  for each statement execute function public.bump_rule_set_version();

create trigger brand_domains_bump_version
  after insert or update or delete on public.brand_domains
  for each statement execute function public.bump_rule_set_version();

-- Admin işlemlerini audit_logs tablosuna yazar.
create or replace function public.write_audit_log()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  rec jsonb;
begin
  if tg_op = 'DELETE' then
    rec := to_jsonb(old);
  else
    rec := to_jsonb(new);
  end if;

  insert into public.audit_logs (actor_id, action, target_table, target_id, details)
  values (
    auth.uid(),
    lower(tg_op),
    tg_table_name,
    coalesce(rec ->> 'id', rec ->> 'user_id'),
    jsonb_build_object(
      'old', case when tg_op in ('UPDATE', 'DELETE') then to_jsonb(old) end,
      'new', case when tg_op in ('INSERT', 'UPDATE') then to_jsonb(new) end
    )
  );

  return coalesce(new, old);
end;
$$;

create trigger user_roles_audit
  after update or delete on public.user_roles
  for each row execute function public.write_audit_log();

create trigger detection_rules_audit
  after insert or update or delete on public.detection_rules
  for each row execute function public.write_audit_log();

create trigger brands_audit
  after insert or update or delete on public.brands
  for each row execute function public.write_audit_log();

create trigger brand_domains_audit
  after insert or update or delete on public.brand_domains
  for each row execute function public.write_audit_log();

create trigger categories_audit
  after insert or update or delete on public.categories
  for each row execute function public.write_audit_log();

-- ---------------------------------------------------------------------
-- 5.6 Row Level Security
-- ---------------------------------------------------------------------

alter table public.cities enable row level security;
alter table public.roles enable row level security;
alter table public.profiles enable row level security;
alter table public.user_roles enable row level security;
alter table public.categories enable row level security;
alter table public.brands enable row level security;
alter table public.brand_domains enable row level security;
alter table public.detection_rules enable row level security;
alter table public.rule_set_versions enable row level security;
alter table public.campaigns enable row level security;
alter table public.reports enable row level security;
alter table public.report_rule_hits enable row level security;
alter table public.appeals enable row level security;
alter table public.analyst_reviews enable row level security;
alter table public.trusted_domain_suggestions enable row level security;
alter table public.family_invites enable row level security;
alter table public.family_links enable row level security;
alter table public.family_alerts enable row level security;
alter table public.notifications enable row level security;
alter table public.audit_logs enable row level security;

-- Tablo erişim izinleri (Supabase projesinin ayarlarından bağımsız olarak açıkça verilir).
-- Hangi satırlara erişilebileceğini aşağıdaki RLS politikaları belirler.
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on all tables in schema public to authenticated;
grant usage, select on all sequences in schema public to authenticated;
-- Uygulamanın sunucu bağlantı kontrolü için: anon rolü cities tablosunu sorgulayabilir,
-- ancak anon için RLS politikası olmadığından hiçbir satır dönmez.
grant select on public.cities to anon;

-- Sabit listeler ve tespit verileri: herkes okur, yalnızca admin yazar.
create policy "cities_select" on public.cities for select to authenticated using (true);
create policy "cities_admin_write" on public.cities for all to authenticated
  using (public.has_role('admin')) with check (public.has_role('admin'));

create policy "roles_select" on public.roles for select to authenticated using (true);
create policy "roles_admin_write" on public.roles for all to authenticated
  using (public.has_role('admin')) with check (public.has_role('admin'));

create policy "categories_select" on public.categories for select to authenticated using (true);
create policy "categories_admin_write" on public.categories for all to authenticated
  using (public.has_role('admin')) with check (public.has_role('admin'));

create policy "brands_select" on public.brands for select to authenticated using (true);
create policy "brands_admin_write" on public.brands for all to authenticated
  using (public.has_role('admin')) with check (public.has_role('admin'));

create policy "brand_domains_select" on public.brand_domains for select to authenticated using (true);
create policy "brand_domains_admin_write" on public.brand_domains for all to authenticated
  using (public.has_role('admin')) with check (public.has_role('admin'));

create policy "detection_rules_select" on public.detection_rules for select to authenticated using (true);
create policy "detection_rules_admin_write" on public.detection_rules for all to authenticated
  using (public.has_role('admin')) with check (public.has_role('admin'));

create policy "rule_set_versions_select" on public.rule_set_versions for select to authenticated using (true);

-- profiles: herkes kendi profilini görür ve günceller, admin tümünü görür.
create policy "profiles_select" on public.profiles for select to authenticated
  using (id = auth.uid() or public.has_role('admin'));
create policy "profiles_update_own" on public.profiles for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());
revoke update on public.profiles from authenticated;
grant update (full_name, city_id) on public.profiles to authenticated;

-- user_roles: herkes kendi rolünü görür, yalnızca admin değiştirir.
create policy "user_roles_select" on public.user_roles for select to authenticated
  using (user_id = auth.uid() or public.has_role('admin'));
create policy "user_roles_admin_update" on public.user_roles for update to authenticated
  using (public.has_role('admin')) with check (public.has_role('admin'));

-- campaigns: doğrulanmışları herkes, kendi ihbar ettiklerini kullanıcı, tümünü analist ve admin görür.
create policy "campaigns_select" on public.campaigns for select to authenticated
  using (
    (status = 'verified' and public.current_role_code() is not null)
    or public.is_staff()
    or exists (
      select 1 from public.reports r
      where r.campaign_id = campaigns.id and r.reporter_id = auth.uid()
    )
  );
create policy "campaigns_staff_update" on public.campaigns for update to authenticated
  using (public.is_staff()) with check (public.is_staff());

-- reports ve report_rule_hits: kullanıcı kendisininkini, analist ve admin tümünü görür.
-- Ekleme yalnızca Modül 04'teki submit_report fonksiyonuyla yapılır.
create policy "reports_select" on public.reports for select to authenticated
  using (reporter_id = auth.uid() or public.is_staff());

create policy "report_rule_hits_select" on public.report_rule_hits for select to authenticated
  using (
    exists (
      select 1 from public.reports r
      where r.id = report_rule_hits.report_id
        and (r.reporter_id = auth.uid() or public.is_staff())
    )
  );

-- appeals: kullanıcı kendi itirazını oluşturur ve görür, analist ve admin sonuçlandırır.
create policy "appeals_select" on public.appeals for select to authenticated
  using (user_id = auth.uid() or public.is_staff());
create policy "appeals_insert_own" on public.appeals for insert to authenticated
  with check (user_id = auth.uid() and status = 'open' and public.has_role('user'));
create policy "appeals_staff_update" on public.appeals for update to authenticated
  using (public.is_staff()) with check (public.is_staff());

-- analyst_reviews: yalnızca analist ve admin.
create policy "analyst_reviews_select" on public.analyst_reviews for select to authenticated
  using (public.is_staff());
create policy "analyst_reviews_insert" on public.analyst_reviews for insert to authenticated
  with check (analyst_id = auth.uid() and public.is_staff());

-- trusted_domain_suggestions: analist önerir, admin onaylar.
create policy "suggestions_select" on public.trusted_domain_suggestions for select to authenticated
  using (public.is_staff());
create policy "suggestions_insert" on public.trusted_domain_suggestions for insert to authenticated
  with check (suggested_by = auth.uid() and status = 'pending' and public.is_staff());
create policy "suggestions_admin_update" on public.trusted_domain_suggestions for update to authenticated
  using (public.has_role('admin')) with check (public.has_role('admin'));

-- family_invites: kullanıcı kendi davet kodlarını yönetir. Kod kullanımı Modül 08'deki fonksiyonla yapılır.
create policy "family_invites_select" on public.family_invites for select to authenticated
  using (inviter_id = auth.uid());
create policy "family_invites_insert" on public.family_invites for insert to authenticated
  with check (inviter_id = auth.uid() and used_by is null and public.has_role('user'));
create policy "family_invites_delete" on public.family_invites for delete to authenticated
  using (inviter_id = auth.uid() and used_by is null);

-- family_links: iki taraf da görür, yalnızca sahibi siler. Ekleme Modül 08'deki fonksiyonla yapılır.
create policy "family_links_select" on public.family_links for select to authenticated
  using (owner_id = auth.uid() or member_id = auth.uid());
create policy "family_links_delete" on public.family_links for delete to authenticated
  using (owner_id = auth.uid());

-- family_alerts: kullanıcı yalnızca bağlı aile üyesine ve yalnızca doğrulanmış kampanya için uyarı gönderir.
create policy "family_alerts_select" on public.family_alerts for select to authenticated
  using (sender_id = auth.uid() or recipient_id = auth.uid());
create policy "family_alerts_insert" on public.family_alerts for insert to authenticated
  with check (
    sender_id = auth.uid()
    and public.has_role('user')
    and exists (
      select 1 from public.family_links fl
      where fl.owner_id = auth.uid() and fl.member_id = family_alerts.recipient_id
    )
    and exists (
      select 1 from public.campaigns c
      where c.id = family_alerts.campaign_id and c.status = 'verified'
    )
  );
create policy "family_alerts_update_recipient" on public.family_alerts for update to authenticated
  using (recipient_id = auth.uid()) with check (recipient_id = auth.uid());
revoke update on public.family_alerts from authenticated;
grant update (is_read) on public.family_alerts to authenticated;

-- notifications: herkes yalnızca kendi bildirimlerini görür ve okundu işaretler.
create policy "notifications_select" on public.notifications for select to authenticated
  using (user_id = auth.uid());
create policy "notifications_update_own" on public.notifications for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
revoke update on public.notifications from authenticated;
grant update (is_read) on public.notifications to authenticated;

-- audit_logs: yalnızca admin okur. Kayıtları tetikleyiciler yazar.
create policy "audit_logs_select" on public.audit_logs for select to authenticated
  using (public.has_role('admin'));
```

---

## 6. İlk Admin Hesabı

Kayıt olan her kullanıcı `user` rolüyle başlar. İlk admin hesabı uygulamadan oluşturulamaz, aşağıdaki adımlarla atanır:

1. Uygulamadan normal şekilde kayıt olunur.
2. Supabase panelinde **SQL Editor** açılır ve aşağıdaki sorgu, e-posta adresi değiştirilerek çalıştırılır:

```sql
update public.user_roles
set role_id = (select id from public.roles where code = 'admin')
where user_id = (select id from auth.users where email = 'admin@ornek.com');
```

Sonraki analist ve admin atamaları uygulama içinden (Modül 07) yapılır.

---

## 7. Test Hesapları

Demo ve test için her rolden bir hesap bulunur. Hesaplar uygulamadan kayıt olunarak oluşturulur, rolleri Bölüm 6'daki yöntemle veya Modül 07'deki admin ekranından atanır:

| Rol | E-posta |
|---|---|
| admin | `admin@kulyutmaz.test` |
| analyst | `analist@kulyutmaz.test` |
| user | `kullanici@kulyutmaz.test` |
| family_viewer | `aile@kulyutmaz.test` (Modül 08'deki davet koduyla) |

E-posta doğrulaması açık olduğu için (Modül 01) `.test` uzantılı adreslere doğrulama kodu gitmez. Bu hesaplar uygulamadan kayıt olunduktan sonra SQL Editor'de elle doğrulanır:

```sql
update auth.users set email_confirmed_at = now()
where email like '%@kulyutmaz.test' and email_confirmed_at is null;
```
