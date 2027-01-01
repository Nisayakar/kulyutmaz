# Külyutmaz – SMS Dolandırıcılık Tespit ve Uyarı Sistemi

Külyutmaz, kurumları (e-Devlet, PTT, kargo firmaları, bankalar) taklit eden sahte SMS'leri telefonda, kural tabanlı bir tespit motoruyla inceleyen ve kullanıcıyı nedenleriyle birlikte uyaran bir Android uygulamasıdır. Kullanıcılar şüpheli mesajları kişisel bilgileri maskelenmiş olarak ihbar eder. Aynı kampanya yeterli sayıda farklı kullanıcı tarafından ihbar edilince sistem onu kendiliğinden doğrular. Belirsiz durumlara ve itirazlara analistler bakar. Kullanıcılar aile üyelerini doğrulanmış dolandırıcılıklara karşı uyarabilir.

Uygulamanın maskotu **Kül** adında bir baykuştur. Ekranın durumunu ruh hâliyle anlatır, soruları yanıtlar (Kül'e sor) ve sahte adresleri yakalama oyununda (Gece Nöbeti) kullanıcıya eşlik eder.

Proje, Flutter dersi dönem projesi olarak **PDD (Prompt Driven Development)** yaklaşımıyla geliştirilmiştir.

## Özellikler

| Rol | Neler yapar |
|---|---|
| **Kullanıcı** (`user`) | Mesaj analizi (yapıştırma, paylaş menüsü, gelen SMS'lerin otomatik taranması), risk puanı ve nedenleri, ihbar ve itiraz, doğrulanmış dolandırıcılık akışı, aile üyesi ekleme ve uyarı gönderme, bildirimler, Kül'e sor, Gece Nöbeti |
| **Aile üyesi** (`family_viewer`) | Yakınından gelen uyarıları ve doğrulanmış akışı görür; büyük yazılı, sade ekran |
| **Analist** (`analyst`) | İnceleme kuyruğu, kampanya ve itiraz kararları, güvenilir alan adı önerileri |
| **Admin** (`admin`) | Kullanıcı ve rol yönetimi, tespit kuralları, markalar ve resmi alan adları, kategoriler, alan adı önerilerinin onayı, Kül'ün cevapları, oyun adresleri, denetim kayıtları |

Temel ilkeler:

- **Gizlilik:** Otomatik analiz tamamen telefonda yapılır. SMS içeriği yalnızca kullanıcı "İhbar Et" dediğinde ve kişisel bilgiler (IBAN, TC kimlik no, telefon, kart numarası, hitaptan sonraki isim) maskelenerek sunucuya gider.
- **Açıklanabilir risk:** 0–100 arası puan ve tetiklenen her kuralın Türkçe açıklaması. Tespit yapay zekâ kullanmaz; aynı mesaj ve aynı kural seti her zaman aynı sonucu verir.
- **Backend'de yetkilendirme:** Her tabloda Row Level Security açıktır; arayüzde gizlenen işlem veritabanında da engellenir.

## Teknolojiler

| Katman | Teknoloji |
|---|---|
| Mobil | Flutter 3.41.9, Dart 3.11.5, yalnızca Android (minSdk 24) |
| Durum yönetimi, yönlendirme | Riverpod 3, go_router 17 |
| Backend | Supabase: PostgreSQL, Auth, Row Level Security, Realtime, Edge Functions, Vault |
| Bildirim | Yerel bildirim (risk uyarıları), Firebase Cloud Messaging (uygulama kapalıyken hesap bildirimleri) |
| Yapay zekâ | Google Gemini, yalnızca Kül'e sor'da hazır cevabı olmayan sorular için, kişisel bilgiler gizlenerek |

Paketlerin tam listesi ve sürümleri: [`pdd/base.md`](pdd/base.md) Bölüm 3.

## Mimari

```mermaid
flowchart LR
  subgraph Telefon
    UI[Ekranlar] --> P[Provider'lar]
    P --> S[Servisler<br/>tespit motoru, SMS, bildirim]
    P --> R[Repository'ler]
  end
  R -->|HTTPS, oturum anahtarı| DB[(Supabase PostgreSQL<br/>24 tablo, RLS)]
  R --> AUTH[Supabase Auth]
  R --> EF1[Edge Function<br/>kul-ask]
  EF1 --> G[Google Gemini]
  DB -->|tetikleyici + pg_net| EF2[Edge Function<br/>send-push]
  EF2 --> FCM[Firebase Cloud Messaging]
  FCM --> Telefon
```

- Ekranlar Supabase'e doğrudan erişmez: `screens → providers → repositories → Supabase` ve `providers → services → cihaz`.
- Kullanıcının doğrudan yazamadığı tablolara (ihbarlar, bildirimler, aile bağlantıları) kayıt yalnızca `security definer` veritabanı fonksiyonlarıyla eklenir.
- Kural, marka veya alan adı değişince bir tetikleyici kural seti sürümünü artırır; telefon yeni kuralları açılışta indirir. Admin işlemleri tetikleyiciyle denetim kaydına yazılır.

Veritabanının tamamı (tablolar, ilişkiler, RLS politikaları, tetikleyiciler): [`pdd/veritabani.md`](pdd/veritabani.md).

## PDD dokümantasyonu

Uygulamanın kodu, [`pdd/`](pdd/) klasöründeki dokümanlar yapay zekâya (Claude Code) adım adım verilerek üretilmiştir. Kod doğrudan düzeltilmez: önce doküman düzeltilir, sonra ilgili adım yeniden çalıştırılır.

```
pdd/
├── README.md          adımların sırası ve her adımda verilen prompt
├── base.md            proje tabanı: kimlik, teknolojiler, roller, modüller, ilkeler
├── rule.md            tüm kod için genel kurallar (mimari, isimlendirme, hata yönetimi)
├── veritabani.md      veri modeli, ilişkiler, RLS, tetikleyiciler
├── kurulum.md         Adım 0: proje iskeleti
├── tasarim.md         logo ve ikonlar
├── tasarim-2/         görsel tasarım (tema, Kül maskotu, ekran yerleşimleri)
├── yayin.md           imzalı release APK
├── prompt-log.md      her çalıştırmanın tarihi, prompt'u, sonucu ve yapılan düzeltmeler
└── moduller/          her modül için base, rule, logic, screen, authorization (+ ekler)
    ├── 01-kimlik-dogrulama      07-admin
    ├── 02-tespit-motoru         08-aile
    ├── 03-analiz                09-profil-ve-bildirimler
    ├── 04-ihbar-ve-dogrulama    10-kule-sor
    ├── 05-analist               11-gece-nobeti
    └── 06-dogrulanmis-akis
```

## Kurulum

### 1. Gereksinimler

- Flutter 3.41.9 (Dart 3.11.5) ve Android SDK
- Bir Supabase projesi (ücretsiz plan yeterli)
- Bir Firebase projesi (yalnızca bildirimler için)

### 2. Veritabanı

Supabase panelinde **SQL Editor**'de `supabase/migrations/` klasöründeki dosyalar **sırayla** çalıştırılır:

`001_schema.sql` → `002_cities_anon_read.sql` → `003_detection_rules.sql` → `004_reports.sql` → `005_analyst.sql` → `006_feed.sql` → `007_admin.sql` → `008_family.sql` → `009_notifications.sql` → `010_kul.sql` → `011_kul_ai.sql` → `012_push.sql` → `013_game.sql` → `014_rule_keywords.sql`

### 3. Edge Functions

Supabase → **Edge Functions** → **Deploy a new function** → **Via Editor**:

| Fonksiyon | Dosya | Verify JWT | Secret'lar |
|---|---|---|---|
| `kul-ask` | `supabase/functions/kul-ask/index.ts` | açık | `GEMINI_API_KEY` |
| `send-push` | `supabase/functions/send-push/index.ts` | **kapalı** (güvenlik `x-push-secret` başlığıyla) | `FCM_SERVICE_ACCOUNT`, `PUSH_WEBHOOK_SECRET` |

`send-push` için Vault'a `push_function_url` ve `push_webhook_secret` eklenir. Adımların ayrıntısı: [`pdd/moduller/10-kule-sor/ek-2-yapay-zeka.md`](pdd/moduller/10-kule-sor/ek-2-yapay-zeka.md) ve [`pdd/moduller/09-profil-ve-bildirimler/ek-1-push-bildirimleri.md`](pdd/moduller/09-profil-ve-bildirimler/ek-1-push-bildirimleri.md).

### 4. Repoda olmayan iki dosya

Bu dosyalar gizli bilgi taşıdığı için `.gitignore`'dadır; her geliştirici kendisi oluşturur:

| Dosya | Nereden alınır |
|---|---|
| `.env` (kök klasör) | `.env.example` kopyalanır; Supabase → **Project Settings → API**'deki proje adresi ve `anon` anahtarı yazılır |
| `android/app/google-services.json` | Firebase konsolu → proje → Android uygulaması (`com.kulyutmaz.app`) → **google-services.json**'ı indir |

Uygulamada yalnızca `anon` anahtarı kullanılır; `service_role` anahtarı hiçbir dosyada yer almaz.

### 5. Çalıştırma

```powershell
flutter pub get
flutter run
```

### 6. Test hesapları ve roller

Her rolden bir test hesabı uygulamadan kayıt olunarak açılır; admin rolü ilk kez SQL Editor'den, diğerleri admin ekranından atanır. Adımlar: [`pdd/veritabani.md`](pdd/veritabani.md) Bölüm 6 ve 7.

## Testler

```powershell
flutter analyze
flutter test
```

Tespit motoru, maskeleme, şablon eşleştirme, oyun motoru, provider'lar ve ekranlar için 520'den fazla birim ve widget testi vardır. Testler Supabase'e bağlanmaz. Her modülün test senaryoları kendi `logic.md` dosyasında listelenir.

## Release APK

İmzalı APK'nın oluşturulması ve kurulum notları: [`pdd/yayin.md`](pdd/yayin.md).

Uygulama SMS okuma izni istediği için Play Store dışından (WhatsApp, tarayıcı, dosya yöneticisi) açılan APK'yı Google Play Protect engeller. Kurulum USB ile yapılır (`flutter install --release`) ya da Play Protect taraması kurulum süresince kapatılır. Xiaomi gibi telefonlarda arka planda SMS alımı için pil kısıtlamasının kaldırılması ve otomatik başlatmanın açılması gerekir (uygulamada Ayarlar → Korumayı güçlendir).

```powershell
flutter build apk --release
```
