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
├── yayin.md           → imzalı release APK ve kurulum notları
├── prompt-log.md      → hangi adımın ne zaman, hangi sonuçla çalıştırıldığının kaydı
├── degisiklikler/     → sonradan özellik ekleme süreci; açık öneri ve arsiv/ (uygulanmış değişiklikler)
└── moduller/
    └── NN-modul-adi/
        ├── base.md           → modülün amacı ve kapsamı
        ├── rule.md           → modüle özel kurallar
        ├── logic.md          → iş mantığı, veritabanı fonksiyonları, test senaryoları
        ├── screen.md         → ekranlar, route'lar, durumlar
        └── authorization.md  → rol bazlı erişim kuralları
```

Her modülün dosyaları o modülün **son hâlini** anlatır. Telefonda denendikten sonra yapılan değişiklikler ilgili modülün dosyalarına işlenmiştir; ayrı bir ek dosyası veya "… ile değişti" notu yoktur. Sonradan yapılan her değişiklik önce `pdd/degisiklikler/` altında bir öneri olarak yazılır, uygulanınca modül dosyalarına işlenir ve `pdd/degisiklikler/arsiv/` altına taşınır (Bölüm "Sonradan Özellik Ekleme").

## Hangi Konu Nerede?

| Konu | Dosya |
|---|---|
| Kod yazım kuralları, isimlendirme, katmanlar, test | `pdd/rule.md` |
| Teknolojiler ve paket sürümleri | `pdd/base.md` Bölüm 3 |
| Tablolar, ilişkiler, RLS, tetikleyiciler | `pdd/veritabani.md` |
| Kimlik doğrulama: giriş, kayıt, e-posta kodu, şifre sıfırlama, şifre ve token kararları | `pdd/moduller/01-kimlik-dogrulama/` (kararlar `base.md` Bölüm 7) |
| Yetkilendirme: roller ve her rolün tablo izinleri | `pdd/base.md` Bölüm 4, `pdd/veritabani.md` Bölüm 4 (yetki tablosu) ve 5 (RLS); ekran erişimi her modülün `authorization.md` dosyasında |
| Güvenlik ve gizlilik genel kuralları | `pdd/rule.md` Bölüm 8 ve 9 |
| Tespit motoru, kurallar, risk puanı | `pdd/moduller/02-tespit-motoru/` |
| Mesaj analizi, otomatik SMS, yerel bildirim | `pdd/moduller/03-analiz/` |
| İhbar, maskeleme, topluluk doğrulaması | `pdd/moduller/04-ihbar-ve-dogrulama/` |
| Analist paneli, itiraz | `pdd/moduller/05-analist/` |
| Doğrulanmış akış | `pdd/moduller/06-dogrulanmis-akis/` |
| Admin ekranları, denetim kaydı | `pdd/moduller/07-admin/` |
| Aile daveti ve uyarıları | `pdd/moduller/08-aile/` |
| Profil, ayarlar, bildirimler, push (FCM) | `pdd/moduller/09-profil-ve-bildirimler/` |
| Kül'e sor (hazır cevap, yapay zekâ, ses) | `pdd/moduller/10-kule-sor/` |
| Gece Nöbeti oyunu | `pdd/moduller/11-gece-nobeti/` |
| Görsel tasarım, tema, Kül maskotu, ana sayfa düzeni | `pdd/tasarim-2/` |
| Kurulum iskeleti | `pdd/kurulum.md` |
| Release APK, Play Protect, Xiaomi ayarları | `pdd/yayin.md` |
| Sonradan özellik ekleme, değişiklik geçmişi | `pdd/degisiklikler/` |

Her modül klasöründe: amaç (`base.md`), modül kuralları (`rule.md`), iş mantığı ve test senaryoları (`logic.md`), ekranlar (`screen.md`), roller (`authorization.md`).

## Nasıl Çalıştırılır? (Sıfırdan Kurulum)

Adımlar tablodaki **sırasıyla** uygulanır. Her adımda yapay zeka asistanına tablodaki prompt **aynen** verilir. Asistan ilgili dosyaları okuyup adımı uygular ve sonunda değişen dosyaları, varsayımları ve test yöntemini özetler. Her adımdan sonra uygulama yeniden derlenir; "SQL" yazan dosyalar Supabase SQL Editor'de çalıştırılır.

| Adım | Prompt | Elle yapılacaklar |
|---|---|---|
| 0 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md ve pdd/kurulum.md dosyalarını oku ve kurulum adımını uygula.` | Önce: Supabase projesi ve `.env`. Sonra: `001_schema.sql` dosyasını Supabase SQL Editor'de çalıştır. |
| 1 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md dosyalarını ve pdd/moduller/01-kimlik-dogrulama/ klasöründeki tüm dosyaları oku ve bu modülü Bölüm 9 hariç uygula.` | Önce: Supabase e-posta ayarları ve şifre sıfırlama şablonu (`logic.md` Bölüm 1). Sonra: `002_cities_anon_read.sql`. |
| 2 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md dosyalarını ve pdd/moduller/02-tespit-motoru/ klasöründeki tüm dosyaları oku ve bu modülü uygula.` | Sonra: `003_detection_rules.sql`. |
| T | `pdd/base.md, pdd/rule.md ve pdd/tasarim.md dosyalarını oku ve tasarım adımını uygula.` | Önce: `assets/` klasöründeki hazır logo, ikon ve yazı tipi dosyaları repoda olmalı. |
| 3 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md dosyalarını ve pdd/moduller/03-analiz/ klasöründeki tüm dosyaları oku ve bu modülü uygula.` | Sonra: Xiaomi gibi telefonlarda "Otomatik başlatma" iznini aç (`base.md` Bölüm 7). |
| 4 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md dosyalarını ve pdd/moduller/04-ihbar-ve-dogrulama/ klasöründeki tüm dosyaları oku ve bu modülü uygula.` | Sonra: `004_reports.sql`; topluluk doğrulamasını denemek için üç `user` hesabı (`base.md` Bölüm 7). |
| 5 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md dosyalarını ve pdd/moduller/05-analist/ klasöründeki tüm dosyaları oku ve bu modülü uygula.` | Sonra: `005_analyst.sql`; analist test hesabı (`base.md` Bölüm 7). |
| 6 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md dosyalarını ve pdd/moduller/06-dogrulanmis-akis/ klasöründeki tüm dosyaları oku ve bu modülü uygula.` | Sonra: `006_feed.sql`. |
| 7 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md dosyalarını ve pdd/moduller/07-admin/ klasöründeki tüm dosyaları oku ve bu modülü uygula.` | Sonra: `007_admin.sql`, admin test hesabı (`base.md` Bölüm 7). |
| 8 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md dosyalarını ve pdd/moduller/08-aile/ klasöründeki tüm dosyaları oku ve bu modülü uygula.` | Sonra: `008_family.sql`, aile test hesabını kaydet ve davet koduyla bağla (`base.md` Bölüm 7–8). |
| 9 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md, pdd/tasarim.md dosyalarını ve pdd/moduller/09-profil-ve-bildirimler/ klasöründeki tüm dosyaları oku ve bu modülü Bölüm 12 hariç uygula.` | Sonra: `009_notifications.sql`; Supabase'de "Secure password change" kapalı olmalı (`base.md` Bölüm 7). |
| T2.1 | `pdd/base.md, pdd/rule.md, pdd/tasarim-2/base.md ve pdd/tasarim-2/01-tema-ve-maskot.md dosyalarını oku ve bu tasarım adımını uygula.` | Önce: `assets/fonts/` altındaki Plus Jakarta Sans dosyaları repoda olmalı. |
| T2.2 | `pdd/base.md, pdd/rule.md, pdd/tasarim-2/base.md, pdd/tasarim-2/01-tema-ve-maskot.md ve pdd/tasarim-2/02-kullanici-akisi.md dosyalarını oku ve bu tasarım adımını uygula.` | — |
| T2.3 | `pdd/base.md, pdd/rule.md, pdd/tasarim-2/ klasöründeki base.md, 01-tema-ve-maskot.md, 02-kullanici-akisi.md ve 03-diger-ekranlar.md dosyalarını oku ve bu tasarım adımını uygula.` | — |
| 10 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md, pdd/tasarim-2/01-tema-ve-maskot.md dosyalarını ve pdd/moduller/10-kule-sor/ klasöründeki tüm dosyaları oku ve bu modülü uygula.` | Önce: Gemini anahtarı, `kul-ask` fonksiyonu ve `GEMINI_API_KEY` secret'ı (`base.md` Bölüm 8, adım 2–4). Sonra: `010_kul.sql` ve `011_kul_ai.sql`; telefonda Türkçe konuşma sesi (adım 6). |
| 11 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md, pdd/tasarim-2/01-tema-ve-maskot.md dosyalarını ve pdd/moduller/11-gece-nobeti/ klasöründeki tüm dosyaları oku ve bu modülü uygula.` | Sonra: `013_game.sql` ve `014_rule_keywords.sql` (tespit kurallarına ek anahtar kelimeler). |
| 1.1 | `pdd/base.md, pdd/rule.md dosyalarını ve pdd/moduller/01-kimlik-dogrulama/ klasöründeki tüm dosyaları oku; bu adımda yalnızca pdd/moduller/01-kimlik-dogrulama/logic.md Bölüm 9'u (internetsiz açılış ve çıkış) uygula.` | Sonra: `logic.md` Bölüm 9.13'teki telefon denemesi. |
| 9.1 | `pdd/base.md, pdd/rule.md, pdd/veritabani.md dosyalarını ve pdd/moduller/09-profil-ve-bildirimler/ klasöründeki tüm dosyaları oku; bu adımda yalnızca pdd/moduller/09-profil-ve-bildirimler/logic.md Bölüm 12'yi (uygulama kapalıyken bildirim, FCM) uygula.` | Önce: `logic.md` Bölüm 12.9 adım 1–3 (Firebase projesi, `google-services.json`, `FCM_SERVICE_ACCOUNT`). Sonra: adım 4–7 (secret, Vault, `send-push`, `012_push.sql`). |
| Y | `pdd/base.md, pdd/rule.md ve pdd/yayin.md dosyalarını oku; bu adımda pdd/yayin.md Bölüm 3'ü uygula.` | Önce: Bölüm 1 ve 2 (anahtar, `key.properties`). Sonra: Bölüm 4. |

**Sıra neden böyle?**

- Adım T, Modül 02 ile 03 arasındadır; T2.1–T2.3 Modül 09'dan sonra, sırayla uygulanır. Modül 10 ve 11 yeni tasarımın (T2) üstüne kurulur.
- T2.2'deki ana sayfa düzeni `KulBuddy` (Modül 10) ve `GameHomeCard` (Modül 11) satırlarını içerir; bu iki satır o modüller uygulanınca eklenir.
- Modül 01'in **Bölüm 9**'u (internetsiz açılış) çıkışta Modül 03, 09 ve 10'un cihaz verilerini de sildiği ve ana sayfayı (T2) kullandığı için en sonda, **Adım 1.1** olarak uygulanır.
- Modül 09'un **Bölüm 12**'si (FCM) Modül 01 Bölüm 9'daki çıkış akışına eklendiği için ondan sonra, **Adım 9.1** olarak uygulanır. `google-services.json` olmadan uygulama derlenmez.

## Sonradan Özellik Ekleme

Uygulama tamamlandıktan sonraki her yeni özellik veya davranış değişikliği `pdd/degisiklikler/README.md` dosyasındaki akışla yapılır: öneri (`oneri.md`) → Claude Code ile uygulama → telefonda deneme ve `prompt-log.md` satırı → önerinin son hâlinin modül dosyalarına işlenmesi → önerinin `arsiv/YYYY-MM-DD-<ad>/` klasörüne taşınması. Öneri şablonu ve Claude Code prompt'u o dosyadadır.

Geliştirme sırasında telefonda denendikten sonra yapılan sekiz değişiklik (prompt-log'daki 10.1, 10.2, 10.3, 1.1, 9.1, 11.1, T2.4, 11.2 adımları) bu akışla modül dosyalarına işlenmiş ve arşivlenmiştir; listesi `pdd/degisiklikler/README.md` "Arşiv" bölümündedir. Arşivdeki dosyalar sıfırdan kurulumda **uygulanmaz**.

## Kurallar

- Bir adımda hata bulunursa önce ilgili doküman düzeltilir, sonra adım yeniden çalıştırılır. Kod doğrudan düzeltilmez.
- Düzeltme gerektiren her çalıştırma `prompt-log.md` dosyasına kaydedilir.
