# Modül 11 – Kül'ün Gece Nöbeti (base.md)

## 1. Amaç

Kullanıcının ve aile üyesinin, SMS dolandırıcılığının en önemli ipucu olan **sahte web adreslerini** oyun oynarken tanımayı öğrenmesi.

Kül gece telefonda nöbet tutar. Gece gökyüzünden web adresleri düşer. Oyuncu sahte adreslere dokunup onları yakalar, gerçek adresleri geçirir. Hata yapınca oyun durur ve Kül, adresin neden sahte ya da neden gerçek olduğunu açıklar. Oyun gece gece hızlanır.

Gerçek adresler tespit motorunun kullandığı resmi alan adlarıdır (`brand_domains`, Modül 02 ve 07). Sahte adresler ve açıklamaları yeni `game_fake_domains` tablosundadır. Admin uygulamayı güncellemeden yeni sahte adres ekleyebilir.

## 2. Kapsam

1. `013_game.sql`: `game_fake_domains` tablosu (24. tablo), RLS, denetim kaydı tetikleyicisi ve 23 başlangıç adresi (`logic.md` Bölüm 1). Dosya **hazır gelir**.
2. **Oyun motoru** (`GameController`): düşen adresler, hız, puan, can, gece, büyüteç; zamana bağlı ve test edilebilir saf mantık (`logic.md` Bölüm 4).
3. **Gece Nöbeti** ekranı (`user` ve `family_viewer`): başlangıç, oyun, açıklama kartı, duraklatma ve sonuç (`screen.md` Bölüm 1).
4. Kullanıcı ve aile üyesi ana sayfalarında **Gece Nöbeti** kartı; en yüksek puanı gösterir.
5. Admin: **Gece Nöbeti adresleri** listesi ve adres ekleme, düzenleme, silme ekranı; admin ana sayfasına sekizinci kutu.
6. Sahte adres listesinin telefonda saklanması: internet yokken son indirilen listeyle oynanır. Gerçek adresler zaten telefonda saklanan kural setinden gelir.

## 3. Kapsam Dışı

- Sunucuda puan tablosu, sıralama ya da kullanıcılar arası yarışma. En yüksek puan yalnızca telefonda tutulur.
- Ses efektleri ve müzik (yalnızca titreşim).
- Analist ve admin rolleri için oyun ekranı (admin yalnızca adresleri yönetir).
- Tam web adresi (yol, `https://`) gösterimi; yalnızca alan adı düşer.

## 4. Kullanılan Veriler

| Veri | Kullanım |
|---|---|
| `game_fake_domains` (yeni) | Sahte adres, büyüteçte kırmızı gösterilecek parça (`trick`), açıklama (`reason`), taklit edilen marka |
| `brand_domains`, `brands` | Gerçek adresler ve markaların adı; telefondaki kural setinden okunur (`ruleSetProvider`, Modül 02) |
| `SharedPreferences` (cihaz) | Son indirilen sahte adres listesi (`game_fakes_cache`) ve en yüksek puan (`game_best_score`) |

## 5. Bu Modülde Oluşan Ekranlar

| Ekran | Route | Rol |
|---|---|---|
| Gece Nöbeti | `/home/oyun`, `/family/oyun` | `user`, `family_viewer` |
| Gece Nöbeti adresleri | `/admin/oyun` | `admin` |
| Adres ekle / düzenle | `/admin/oyun/:id` (`new` ile ekleme) | `admin` |

Uygulamadaki ekran sayısı 45'ten **48**'e, tablo sayısı 23'ten **24**'e çıkar.

## 6. Paketler

Yeni paket eklenmez. Titreşim için Flutter'ın `HapticFeedback` sınıfı, çizim için `CustomPainter` kullanılır.

## 7. Elle Yapılacaklar

- **Sonra:** `supabase/migrations/013_game.sql` dosyasını Supabase SQL Editor'de çalıştır.

## 8. Kabul Kriterleri

- Kullanıcı ana sayfasındaki karta dokununca oyun açılır; **Nöbete başla** ile adresler düşmeye başlar.
- Sahte adrese dokununca `+10` görünür, Kül sevinir, titreşim olur.
- Gerçek adrese dokununca ya da sahte adres yere ulaşınca bir can gider, oyun durur ve açıklama kartı çıkar; **Nöbete devam** ile sürer.
- Her 8 adreste gece ilerler ve bir büyüteç kazanılır. Büyüteç 5 saniye zamanı yavaşlatır ve sahte adreslerin hileli kısmını kırmızıyla gösterir; bu sırada Kül büyüteçle bakar.
- Üç can bitince sonuç ekranında puan, en yüksek puan ve kaçırılan ipuçları görünür. Yeni rekor kırılınca kutlanır.
- Uygulama arka plana geçince ya da geri tuşuna basılınca oyun durur.
- İnternet yokken, daha önce bir kez indirilmiş listeyle oyun açılır.
- Admin yeni bir sahte adres ekleyince (ve kullanıcı oyunu yeniden açınca) adres oyunda düşmeye başlar.
