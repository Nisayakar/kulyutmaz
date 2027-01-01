# Değişiklikler: Sonradan Özellik Ekleme ve Değiştirme

Modül dosyaları (`pdd/moduller/`, `pdd/tasarim-2/`, `pdd/base.md`, `pdd/veritabani.md`) uygulamanın **şu anki** hâlini anlatır. Uygulama bittikten sonra yeni bir özellik eklemek ya da var olanı değiştirmek için modül dosyaları doğrudan değiştirilmez. Önce bu klasörde bir **değişiklik önerisi** yazılır, kod ondan üretilir, iş bitince öneri modül dosyalarına işlenir ve arşive taşınır.

Böylece:

- Modül dosyaları her zaman tek ve güncel kaynaktır. Belgeyi ilk kez okuyan model eski hâli uygulamaz.
- Her değişikliğin neden ve ne zaman yapıldığı arşivde kalır.
- Devam eden bir değişiklik, bitmiş olanlardan ayrı durur.

## Ne zaman öneri yazılır?

| Durum | Ne yapılır |
|---|---|
| Yeni özellik, yeni ekran, yeni tablo | Öneri yazılır |
| Var olan davranışın değişmesi (kural, akış, görünüm) | Öneri yazılır |
| Yetki, RLS veya güvenlik değişikliği | Öneri yazılır |
| Kodun belgeye uymadığı bir hata | Öneri yazılmaz. Önce belge doğru mu bakılır; doğruysa aynı adım yeniden çalıştırılır, yanlışsa belge düzeltilir (`pdd/README.md` "Kurallar") |
| Yazım hatası, biçim | Belge doğrudan düzeltilir |

## Akış

```
1. Öneri   → pdd/degisiklikler/<kisa-ad>/oneri.md
2. Uygula  → Claude Code öneriyi okuyup kodu yazar, testler geçer
3. Dene    → telefonda kabul kriterleri; prompt-log.md'ye satır
4. İşle    → oneri.md'deki son hâl modül dosyalarına yazılır
5. Arşivle → klasör pdd/degisiklikler/arsiv/YYYY-MM-DD-<kisa-ad>/ altına taşınır
```

Kısa ad küçük harf ve tirelidir, ne yapıldığını söyler: `aile-uyari-sesi`, `ihbar-fotograf-ekleme`.

Adım 4 ile 5 aynı commit'tedir; arşive taşınan önerinin içeriği o commit'ten sonra modül dosyalarında bulunur. Aynı anda bu klasörde yalnızca **bir** açık öneri olur.

## `oneri.md` şablonu

```markdown
# Değişiklik: <başlık>

## 1. Neden
Hangi sorun ya da ihtiyaç; telefonda ne görüldü.

## 2. Ne değişiyor
Kullanıcının göreceği fark, 3–5 madde.

## 3. Etkilenen dosyalar
| Belge | Bölüm | Değişiklik |
|---|---|---|
| moduller/08-aile/rule.md | Bölüm 3 | DEĞİŞEN |
| moduller/08-aile/logic.md | Bölüm 9 (yeni) | EKLENEN |

## 4. Yeni metinler
Her satır için, modül dosyasına yazılacak **son hâl**:
### EKLENEN — moduller/08-aile/logic.md Bölüm 9
(bölümün tam metni)
### DEĞİŞEN — moduller/08-aile/rule.md Bölüm 3
(bölümün değişmiş tam metni; yalnızca farkı değil, bölümün tamamı)
### KALDIRILAN — moduller/08-aile/screen.md Bölüm 2.4
Neden kaldırıldığı.

## 5. Veritabanı
Yeni migration dosyası (`supabase/migrations/0NN_<ad>.sql`), tablo, RLS; yoksa "Yok".

## 6. Yetki ve güvenlik
Hangi rol ne görür/yapar; yeni RLS; kişisel veri; yoksa "Değişmez".

## 7. Kapsam dışı

## 8. Testler
| Dosya | Senaryolar |

## 9. Kabul kriterleri ve telefonda deneme

## 10. Elle yapılacaklar
```

## Claude Code prompt'u

```
pdd/base.md, pdd/rule.md, pdd/veritabani.md dosyalarını, pdd/degisiklikler/<kisa-ad>/oneri.md
dosyasını ve önerinin "Etkilenen dosyalar" tablosundaki modül klasörlerinin tüm dosyalarını oku.
Bu adımda yalnızca oneri.md'yi uygula. Modül dosyaları değişiklikten önceki hâli anlatır;
çeliştikleri yerde oneri.md geçerlidir. pdd/, supabase/, .env, google-services.json ve
key.properties dosyalarına dokunma; paket ekleme ve sürüm yükseltme. Sonunda flutter analyze
ve flutter test çalıştır; değişen dosyaları, varsayımları ve test sonucunu özetle.
```

## Arşiv

`arsiv/` altındaki dosyalar **uygulanmaz**; içerikleri modül dosyalarına işlenmiştir. Yalnızca bir değişikliğin ne zaman, neden yapıldığını görmek için durur. Uygulama tarihleri ve sonuçları `pdd/prompt-log.md` dosyasındadır.

Bu süreç tanımlanmadan önce yapılan değişiklikler "ek" dosyaları olarak yazılmıştı; onlar da işlenip aynı biçimde arşivlendi:

| Arşiv klasörü | Prompt-log adımı | Ne değişti | Şimdi nerede |
|---|---|---|---|
| `2026-12-27-kul-karakter-ve-ses` | 10.1 | Ana sayfadaki Kül, alttan açılan panel, ses seçimi, önceden indirme | Modül 10 `screen.md` Bölüm 1, 2, 8, 9 |
| `2026-12-27-kul-yapay-zeka` | 10.2 | Akıllı cevaplar (Gemini), `kul_ai_usage`, sohbet düzeni | Modül 10 `rule.md` Bölüm 2, `logic.md` Bölüm 10 |
| `2026-12-27-kul-sesli-mod` | 10.3 | Yazışma ve sesli mod ayrımı, Kül'ün ruh hâli | Modül 10 `rule.md` Bölüm 4, `screen.md` Bölüm 7, `logic.md` Bölüm 11 |
| `2026-12-28-internetsiz-acilis` | 1.1 | İnternetsiz açılış ve çıkış | Modül 01 `logic.md` Bölüm 9 |
| `2026-12-28-push-bildirimleri` | 9.1 | Uygulama kapalıyken bildirim (FCM) | Modül 09 `logic.md` Bölüm 12 |
| `2026-12-28-oyun-karti` | 11.1 | Canlı ana sayfa kartı, ilk hız ayarı | Modül 11 `screen.md` Bölüm 2 |
| `2026-12-28-ana-sayfa-duzeni` | T2.4 | Ana sayfanın sadeleşmesi (kısayol ızgarası, alçak oyun kartı) | `tasarim-2/02-kullanici-akisi.md` Bölüm 4, `03-diger-ekranlar.md` Bölüm 3.3 |
| `2026-12-29-oyun-hizi` | 11.2 | Oyunun son hızları | Modül 11 `rule.md` Bölüm 2, `logic.md` Bölüm 4.2 |
