# Külyutmaz – PDD Çalıştırma Sırası

Bu proje PDD (Prompt Driven Development) yaklaşımıyla geliştirilir. Uygulamanın tamamı bu klasördeki dokümanlardan üretilir.

## Klasör Yapısı

```
pdd/
├── README.md          → bu dosya: adımlar ve çalıştırma sırası
├── base.md            → projenin amacı, kapsamı, teknolojiler ve sürümler, roller, modüller
├── rule.md            → tüm projede geçerli kodlama ve mimari kurallar
├── veritabani.md      → tablolar, ilişkiler, RLS politikaları, tetikleyiciler, başlangıç verisi
├── kurulum.md         → Adım 0: proje iskeleti
├── tasarim.md         → Adım T: logo, ikonlar, renkler, açık ve koyu tema
├── tasarim-2/         → Adım T2: yeni görsel tasarım (Kül maskotu, tema, ekran görünümleri)
├── prompt-log.md      → hangi adımın ne zaman, hangi sonuçla çalıştırıldığının kaydı
└── moduller/
    └── NN-modul-adi/
        ├── base.md           → modülün amacı ve kapsamı
        ├── rule.md           → modüle özel kurallar
        ├── logic.md          → iş mantığı, veritabanı fonksiyonları, test senaryoları
        ├── screen.md         → ekranlar, route'lar, durumlar
        └── authorization.md  → rol bazlı erişim kuralları
```

## Nasıl Çalıştırılır?

Adımlar tablodaki **sırasıyla** uygulanır (Adım T, Adım 2 ile Adım 3 arasındadır). Her adımda yapay zeka asistanına tablodaki prompt **aynen** verilir. Asistan ilgili dosyaları okuyup adımı uygular ve sonunda değişen dosyaları, varsayımları ve test yöntemini özetler.

| Adım | Prompt | Elle yapılacaklar |
|---|---|---|
| 0 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md ve pdd/kurulum.md dosyalarını oku ve kurulum adımını uygula.` | Önce: Supabase projesi ve `.env`. Sonra: `001_schema.sql` dosyasını Supabase SQL Editor'de çalıştır. |
| 1 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md dosyalarını ve pdd/moduller/01-kimlik-dogrulama/ klasöründeki tüm dosyaları oku ve bu modülü uygula.` | Önce: Supabase e-posta ayarları ve şifre sıfırlama şablonu (`logic.md` Bölüm 1). Sonra: `002_cities_anon_read.sql` dosyasını SQL Editor'de çalıştır. |
| 2 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md dosyalarını ve pdd/moduller/02-tespit-motoru/ klasöründeki tüm dosyaları oku ve bu modülü uygula.` | Sonra: `003_detection_rules.sql` dosyasını SQL Editor'de çalıştır. |
| T | `pdd/base.md, pdd/rule.md ve pdd/tasarim.md dosyalarını oku ve tasarım adımını uygula.` | Önce: `assets/` klasöründeki hazır logo, ikon ve yazı tipi dosyaları repoda olmalı. Sonra: uygulamayı yeniden derle. |
| 3 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md dosyalarını ve pdd/moduller/03-analiz/ klasöründeki tüm dosyaları oku ve bu modülü uygula.` | Sonra: uygulamayı yeniden derle; Xiaomi gibi telefonlarda "Otomatik başlatma" iznini aç (`base.md` Bölüm 7). |
| 4 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md dosyalarını ve pdd/moduller/04-ihbar-ve-dogrulama/ klasöründeki tüm dosyaları oku ve bu modülü uygula.` | Sonra: `004_reports.sql` dosyasını SQL Editor'de çalıştır; topluluk doğrulamasını denemek için üç `user` hesabı hazırla (`base.md` Bölüm 7). |
| 5 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md dosyalarını ve pdd/moduller/05-analist/ klasöründeki tüm dosyaları oku ve bu modülü uygula.` | Sonra: `005_analyst.sql` dosyasını SQL Editor'de çalıştır; analist test hesabını hazırla (`base.md` Bölüm 7). |
| 6 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md dosyalarını ve pdd/moduller/06-dogrulanmis-akis/ klasöründeki tüm dosyaları oku ve bu modülü uygula.` | Sonra: `006_feed.sql` dosyasını SQL Editor'de çalıştır. |
| 7 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md dosyalarını ve pdd/moduller/07-admin/ klasöründeki tüm dosyaları oku ve bu modülü uygula.` | Sonra: `007_admin.sql` dosyasını SQL Editor'de çalıştır, admin test hesabını oluştur (`base.md` Bölüm 7). |
| 8 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md dosyalarını ve pdd/moduller/08-aile/ klasöründeki tüm dosyaları oku ve bu modülü uygula.` | Sonra: `008_family.sql` dosyasını SQL Editor'de çalıştır, aile test hesabını kaydet ve davet koduyla bağla (`base.md` Bölüm 7–8). |
| 9 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md, pdd/tasarim.md dosyalarını ve pdd/moduller/09-profil-ve-bildirimler/ klasöründeki tüm dosyaları oku ve bu modülü uygula.` | Sonra: `009_notifications.sql` dosyasını SQL Editor'de çalıştır; Supabase'de "Secure password change" kapalı olmalı (`base.md` Bölüm 7). |
| T2.1 | `pdd/base.md, pdd/rule.md, pdd/tasarim-2/base.md ve pdd/tasarim-2/01-tema-ve-maskot.md dosyalarını oku ve bu tasarım adımını uygula.` | Önce: `assets/fonts/` altındaki Plus Jakarta Sans dosyaları repoda olmalı. Sonra: uygulamayı yeniden derle. |
| T2.2 | `pdd/base.md, pdd/rule.md, pdd/tasarim-2/base.md, pdd/tasarim-2/01-tema-ve-maskot.md ve pdd/tasarim-2/02-kullanici-akisi.md dosyalarını oku ve bu tasarım adımını uygula.` | Sonra: uygulamayı yeniden derle. |
| T2.3 | `pdd/base.md, pdd/rule.md, pdd/tasarim-2/ klasöründeki base.md, 01-tema-ve-maskot.md, 02-kullanici-akisi.md ve 03-diger-ekranlar.md dosyalarını oku ve bu tasarım adımını uygula.` | Sonra: uygulamayı yeniden derle. |
| 10 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md dosyalarını ve pdd/moduller/10-kule-sor/ klasöründeki tüm dosyaları oku ve bu modülü uygula.` | Sonra: `010_kul.sql` dosyasını SQL Editor'de çalıştır; telefonda Türkçe konuşma sesi yüklü olmalı (`base.md` Bölüm 8). |
| 10.1 | `pdd/base.md, pdd/rule.md, pdd/tasarim-2/01-tema-ve-maskot.md dosyalarını ve pdd/moduller/10-kule-sor/ klasöründeki tüm dosyaları oku; bu adımda pdd/moduller/10-kule-sor/ek-1-karakter-ve-ses.md dosyasını uygula.` | Sonra: uygulamayı yeniden derle; telefonda Google konuşma motoruna Türkçe ses paketlerini indir (`ek-1-karakter-ve-ses.md` Bölüm 5.4). |
| 10.2 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md dosyalarını ve pdd/moduller/10-kule-sor/ klasöründeki tüm dosyaları oku; bu adımda pdd/moduller/10-kule-sor/ek-2-yapay-zeka.md dosyasını uygula.` | Önce: Gemini anahtarını al, `kul-ask` fonksiyonunu Supabase panelinden kur, `GEMINI_API_KEY` secret'ını ekle (`ek-2-yapay-zeka.md` Bölüm 10). Sonra: `011_kul_ai.sql` dosyasını SQL Editor'de çalıştır, uygulamayı yeniden derle. |
| 10.3 | `pdd/base.md, pdd/rule.md, pdd/tasarim-2/01-tema-ve-maskot.md dosyalarını ve pdd/moduller/10-kule-sor/ klasöründeki tüm dosyaları oku; bu adımda pdd/moduller/10-kule-sor/ek-3-yazisma-ve-sesli-mod.md dosyasını uygula.` | Önce: güncel `kul-ask` kodunu Supabase panelinde yeniden yükle (`ek-3-yazisma-ve-sesli-mod.md` Bölüm 8). Sonra: uygulamayı yeniden derle. |
| 1.1 | `pdd/base.md, pdd/rule.md dosyalarını ve pdd/moduller/01-kimlik-dogrulama/ klasöründeki tüm dosyaları oku; bu adımda pdd/moduller/01-kimlik-dogrulama/ek-1-internetsiz-acilis.md dosyasını uygula.` | Yok. Sonra: uygulamayı yeniden derle, `ek-1-internetsiz-acilis.md` Bölüm 10'daki denemeyi yap. |
| 9.1 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md dosyalarını ve pdd/moduller/09-profil-ve-bildirimler/ klasöründeki tüm dosyaları oku; bu adımda pdd/moduller/09-profil-ve-bildirimler/ek-1-push-bildirimleri.md dosyasını uygula.` | Önce: Firebase projesi, `google-services.json`, `FCM_SERVICE_ACCOUNT` secret'ı (`ek-1-push-bildirimleri.md` Bölüm 9, adım 1–3). Sonra: adım 4–7 (secret, Vault, `send-push` fonksiyonu, `012_push.sql`), uygulamayı yeniden derle. |
| 11 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md, pdd/tasarim-2/01-tema-ve-maskot.md dosyalarını ve pdd/moduller/11-gece-nobeti/ klasöründeki tüm dosyaları oku ve bu modülü uygula.` | Sonra: `013_game.sql` dosyasını SQL Editor'de çalıştır, uygulamayı yeniden derle. |
| 11.1 | `pdd/base.md, pdd/rule.md, pdd/tasarim-2/01-tema-ve-maskot.md dosyalarını ve pdd/moduller/11-gece-nobeti/ klasöründeki tüm dosyaları oku; bu adımda pdd/moduller/11-gece-nobeti/ek-1-kart-ve-hiz.md dosyasını uygula.` | Sonra: uygulamayı yeniden derle. |
| T2.4 | `pdd/base.md, pdd/rule.md, pdd/tasarim-2/ klasöründeki tüm dosyaları ve pdd/moduller/11-gece-nobeti/ek-1-kart-ve-hiz.md dosyasını oku; bu adımda pdd/tasarim-2/04-ana-sayfa-duzeni.md dosyasını uygula.` | Sonra: uygulamayı yeniden derle. |
| 11.2 | `pdd/base.md, pdd/rule.md ve pdd/moduller/11-gece-nobeti/ klasöründeki tüm dosyaları oku; bu adımda pdd/moduller/11-gece-nobeti/ek-2-hiz.md dosyasını uygula.` | Sonra: uygulamayı yeniden derle. |
| Y | `pdd/base.md, pdd/rule.md ve pdd/yayin.md dosyalarını oku; bu adımda pdd/yayin.md Bölüm 3'ü uygula.` | Önce: Bölüm 1 ve 2 (anahtar, `key.properties`). Sonra: Bölüm 4. |

Adım 2–9'daki prompt, Adım 1'deki ile aynı kalıptadır; yalnızca modül klasörünün adı değişir. Adım T2.1–T2.3 Modül 09'dan sonra, sırayla ve ayrı günlerde uygulanır. Modül 10, yeni tasarımın (T2) üstüne kurulur.

## Kurallar

- Bir adımda hata bulunursa önce ilgili doküman düzeltilir, sonra adım yeniden çalıştırılır. Kod doğrudan düzeltilmez.
- Düzeltme gerektiren her çalıştırma `prompt-log.md` dosyasına kaydedilir.
