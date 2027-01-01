# Modül 11 – Kül'ün Gece Nöbeti: Kurallar (rule.md)

Bu dosyadaki kurallar `pdd/rule.md` dosyasına ek olarak bu modülde geçerlidir. Sayılar `lib/core/constants/game_constants.dart` dosyasında sabit olarak tutulur.

## 1. Oyun Kuralları

| Kural | Değer |
|---|---|
| Başlangıç canı | 3 |
| Sahte adres yakalama | +10 puan |
| Gerçek adrese dokunma | −1 can, oyun durur, açıklama kartı |
| Sahte adresin yere ulaşması (kaçması) | −1 can, oyun durur, açıklama kartı |
| Gerçek adresin yere ulaşması | Hiçbir şey olmaz (doğru davranış), puan yok |
| Sahte adres oranı | Her yeni adres %55 olasılıkla sahte |
| Aynı anda ekranda | En fazla 3 adres |
| Gece | Her 8 yeni adreste gece bir artar (Gece 1, Gece 2…) |
| Büyüteç | Başta 1; her yeni gecede +1; en fazla 3 |
| Büyüteç etkisi | 5 saniye boyunca düşme ve adres üretme hızı 0,35 katına iner, sahte adreslerin `trick` kısmı kırmızı gösterilir |
| Oyun sonu | Can 0 olunca |

## 2. Hız

- Düşme hızı saniyede **60 mantıksal pikselle** başlar, her yeni adreste **+1,5** artar, en fazla **120**'dir. Büyüteç açıkken bu hız 0,35 katına iner.
- İki adres arasındaki süre **1,6 saniyeyle** başlar, her yeni adreste **40 ms** kısalır, en az **0,9 saniyedir**.
- Oyun başlarken ilk adres 0,3 saniye sonra gelir.
- Sayılar `lib/core/constants/game_constants.dart` içindedir: `startSpeed = 60.0`, `speedStep = 1.5`, `maxSpeed = 120.0`, `startInterval = 1600 ms`, `intervalStep = 40 ms`, `minInterval = 900 ms`, `firstSpawnDelay = 300 ms`.
- Hızlar telefonun kare hızından bağımsızdır: her karede geçen süreyle (`dt`) çarpılır. Tek karede `dt` en fazla 100 ms sayılır (takılmada adresler sıçramasın).

## 3. Adres Seçimi

- **Gerçek adres:** kural setindeki resmi alan adlarından (`ruleSet.domains`) rastgele biri; yalnızca markası kural setindeki (etkin) markalar arasında olanlar. Kural seti tüm `brand_domains` satırlarını indirir ama yalnızca etkin markaları içerir; süzme `GameDeck` kurulurken yapılır, tespit motoru ve kural seti kodu değişmez.
- **Sahte adres:** telefondaki sahte adres listesinden rastgele biri.
- Son **5** adres tekrar seçilmez (liste yeterince uzunsa).
- Oyun için en az **3 gerçek** ve **3 sahte** adres gerekir; yoksa oyun açılmaz (`screen.md` Bölüm 1.2).

## 4. Açıklama Metinleri

| Durum | Başlık | Metin |
|---|---|---|
| Gerçek adrese dokunuldu, markası biliniyor | `Bu adres gerçekti` | `Bu adres {marka} adına kayıtlı resmi adres. Gerçek adreslere dokunma, geçmelerine izin ver.` |
| Gerçek adrese dokunuldu, marka bilinmiyor | `Bu adres gerçekti` | `Bu, bir kurumun resmi adresi. Gerçek adreslere dokunma, geçmelerine izin ver.` |
| Sahte adres kaçtı | `Bir sahte adres kaçtı` | Adresin `reason` alanı |

Marka adına Türkçe ek eklenmez ("PTT'nin", "Turkcell'in" gibi ekler markaya göre değiştiği için metin ek gerektirmeyecek biçimde yazılmıştır).

## 5. Kül'ün Sözleri ve İfadesi

| An | İfade | Söz (balon) |
|---|---|---|
| Başlangıç ekranı | `sleepy` | — |
| Oyun başlar | `calm`, `waving: true` | `Sahte adresleri yakala!` |
| Sahte adres yakalandı | 700 ms `happy` | `Yakaladım! Bu sahteydi.` |
| Hata (açıklama kartı açık) | `alarm` | — |
| Büyüteç açık | `scan` | `Büyüteç! İpuçlarına bak.` |
| Yeni gece | `happy` (700 ms) | `Gece {n}! Bir büyüteç kazandın.` |
| Sonuç, puan ≥ en yüksek puan ve > 0 | `happy` | — |
| Sonuç, diğer | `calm` | — |

## 6. Sonuç Ekranı

- Başlık: `Nöbet bitti` · büyük puan · altında `En iyi: {n}`.
- Yeni rekor (önceki en iyiden büyük ve 0'dan büyük): başlığın üstünde `Yeni rekor!` etiketi.
- Yorum: puan ≥ 80 → `Kül seninle gurur duyuyor. Sahte adresleri çok iyi ayırt ettin!`, diğer → `Sahte adresler sinsidir. Bir nöbet daha tutalım mı?`
- **Kaçırdıkların**: oyunda kaçan ya da yanlış dokunulan adresler, en fazla 3 tane, her birinin altında açıklaması. Hiç hata yoksa bu bölüm görünmez.
- Düğmeler: `Tekrar oyna` (ana düğme) ve `Ana sayfaya dön`.

## 7. Admin Formu

| Alan | Kural | Hata metni |
|---|---|---|
| Adres | Baştaki ve sondaki boşluk silinir, küçük harfe çevrilir; 4–80 karakter; yalnızca `a-z`, `0-9`, `.` ve `-`; harf ya da rakamla başlayıp biter; resmi alan adlarından biri olamaz | `Geçerli bir adres yaz (ör. ptt-kargo.com).` · `Bu, resmi bir adres; sahte adres olarak eklenemez.` |
| Hileli kısım | 1–40 karakter; adresin içinde aynen geçmeli | `Hileli kısım adresin içinde geçmeli.` |
| Açıklama | 10–160 karakter | `Açıklama 10–160 karakter olmalı.` |
| Marka | İsteğe bağlı; `brands` listesinden | — |
| Etkin | Açık / kapalı | — |

Aynı adres iki kez eklenirse (`unique` hatası): `Bu adres zaten listede.` Silme onayı: başlık `Adresi sil`, metin `{adres} oyundan silinsin mi?`, düğmeler `Vazgeç` / `Sil`.

## 8. Arayüz Metinleri

Tüm sabit metinler `AppStrings`'e eklenir. Denetim kaydında tablo adı `Oyun adresi`; alanlar: `domain` → `Adres`, `trick` → `Hileli kısım`, `reason` → `Açıklama`, `brand_id` → `Marka`, `is_active` → `Etkin`.
