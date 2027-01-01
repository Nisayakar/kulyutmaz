# Modül 11 – Ek 2: Daha Hızlı Akış

Bu ek yalnızca oyunun hızını değiştirir. Modülün ve Ek 1'in geri kalanı aynen geçerlidir.

## 0. Neden

Telefonda denendiğinde adresler Ek 1'deki hızlarla da çok yavaş aktı. 34 px/s başlangıç hızıyla bir adresin ekranı inmesi 12–13 saniye sürüyor; oyun ilk gecelerde boş ve sıkıcı kalıyor.

## 1. Hız (`ek-1-kart-ve-hiz.md` Bölüm 2'nin yerini alır)

| Değer | Ek 1 | Ek 2 |
|---|---|---|
| Başlangıç düşme hızı | 34 px/s | **60 px/s** |
| Her yeni adreste hız artışı | +1,0 | **+1,5** |
| En yüksek hız | 75 px/s | **120 px/s** |
| İlk adresin gelişi | 0,3 s | 0,3 s |
| İki adres arası, başlangıç | 2,2 s | **1,6 s** |
| İki adres arası, her adreste kısalma | 50 ms | **40 ms** |
| İki adres arası, en kısa | 1,4 s | **0,9 s** |

Değerler `lib/core/constants/game_constants.dart` içinde güncellenir. `logic.md` Bölüm 4.2'deki formüller aynı sabitleri kullanır: `speed = min(120, 60 + 1.5 × spawned)`, `interval = max(0,9 s, 1,6 s − 40 ms × spawned)`.

Ekranda aynı anda en fazla 3 adres kuralı (`maxItems`), büyütecin yavaşlatma oranı (0,35) ve süresi (5 s) değişmez. Büyüteç açıkken hız 21 px/s'den başlar, böylece zorlanan oyuncu adresi rahatça okuyabilir.

## 2. Testler

| Dosya | Değişiklik |
|---|---|
| `test/game_controller_test.dart` | Yeni sabitler: hız 60'tan başlar, her adreste 1,5 artar, 120'yi geçmez; aralık 1,6 s'den başlar, 40 ms kısalır, 0,9 s'nin altına inmez; ilk öğe 0,3 s'de gelir |

Başka davranış değişmediği için diğer testler aynen geçmelidir.

## 3. Telefonda Deneme

1. İlk adres hemen gelmeli ve ekranı yaklaşık 7 saniyede inmeli.
2. 2–3 gece sonra tempo belirgin biçimde artmalı ama adresler hâlâ okunabilir olmalı.
3. Büyüteç açıkken adresler rahatça okunacak kadar yavaşlamalı.
