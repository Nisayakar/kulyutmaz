# Modül 11 – Ek 1: Canlı Ana Sayfa Kartı ve Hız

Bu ek, telefonda yapılan ilk denemeden sonra üç şeyi değiştirir. Modülün geri kalanı aynen geçerlidir.

## 0. Neden

1. Ana sayfadaki kart düz bir liste satırı gibi duruyor, oyuna çağırmıyor.
2. Adresler çok yavaş düşüyor; oyun ilk saniyelerde sıkıcı.
3. Yeni adresler ekranın en üstünden girdiği için ilk anlarda üst çubuğun (can, gece, puan) arkasından geçiyor.

## 1. Canlı Gece Kartı (`GameHomeCard`)

`screen.md` Bölüm 2'deki kartın yerini alır. Dosya, sınıf, parametre (`basePath`) ve ana sayfalardaki yeri değişmez.

### 1.1 Yerleşim

> **T2.4 ile değişti:** kart artık 120 piksel yüksekliğinde, Kül solda ve tek mini adresli alçak hâliyle sayfanın en altındadır (`pdd/tasarim-2/04-ana-sayfa-duzeni.md` Bölüm 4). Renk tablosu ve hareket kuralları geçerlidir.

- Tam genişlikte, **178 piksel** yüksekliğinde, köşeleri 22 piksel yuvarlak bir kutu. Kenarlık ve gölge yoktur.
- **Kart temaya uyar** (oyun ekranı ise her zaman gece kalır): koyu temada gece, açık temada sıcak alacakaranlık. Renkler `lib/core/theme/game_colors.dart` içinde `GameCardColors.light` ve `GameCardColors.dark` olarak tutulur ve `Theme.of(context).brightness`'a göre seçilir:

| Parça | Açık tema | Koyu tema |
|---|---|---|
| Kart zemini | `#FFE7D6` | `#30302E` |
| Yıldız | `#E8784B`, 3 piksel | `#F5F4EE`, 2 piksel |
| Ay halesi / ay | `#FFD2B5` / `#FFF8F0` | `#3A2A22` / `#F4E4CF` |
| Mini adres gölgesi | `#F0C3A5` | `#1A1917` |
| Başlık / alt yazı | `#1E1916` / `#5E554C` | `#F5F4EE` / `#B3B0A6` |
| Oyna düğmesi zemin / yazı / gölge | `#C9470F` / `#FFFFFF` / `#8F300A` | `#E8784B` / `#1E1916` / `#B4440F` |
| En iyi puan etiketi zemin / yazı | `#FFFFFF` / `#7A5200` | `#3A3936` / `#F3C04F` |

  Mini adres kartının zemini ve yazısı iki temada da `#FFFFFF` / `#1E1916`'dır; Kül aynıdır.
- Tüm kart dokunulabilir (`InkWell`, köşelere kırpılmış) → `context.push('$basePath/oyun')`.
- İçerik `Stack` (`clipBehavior: Clip.hardEdge`), alttan üste:
  1. **Yıldızlar:** 6 nokta (renk ve boyut tablodan), sabit konumlar: (%12, %14), (%30, %30), (%56, %12), (%44, %46), (%20, %52), (%70, %38). Her biri 2,5 saniyede 1 ↔ 0,3 opaklıkta yanıp söner; başlangıçları 0, 0,7, 1,2, 0, 1,6 ve 0,4 saniye kaydırılmıştır.
  2. **Ay:** sağ üstte, kenarlardan 16 piksel; 46 piksellik hale dairesi içinde 32 piksellik ay dairesi (renkler tablodan).
  3. **Düşen mini adresler:** iki mini kart (Bölüm 1.2).
  4. **Sol alt metin bloğu:** soldan ve alttan 16 piksel, sağdan 110 piksel boşluk bırakarak `Column` (sola hizalı):
     - `Kül'ün gece nöbeti` (18 punto `w800`, başlık rengi, harf aralığı −0,3).
     - 2 piksel; `Sahte adresleri yakala!` (12 punto, alt yazı rengi).
     - 10 piksel; `Row` (8 piksel aralık):
       - **Oyna düğmesi:** `GameButton`'ın küçük hâli (`compact: true`): yükseklik 36, yatay 16 piksel iç boşluk, köşe 12, 4 piksel düz gölge (renkler tablodan); içinde `Icons.play_arrow_rounded` 18 + `Oyna` (13 punto `w800`). Dokununca kartla aynı yere gider.
       - **En iyi puan etiketi** (yalnızca en iyi puan > 0 ise): tam yuvarlak, yatay 9 dikey 5 piksel; `Icons.star_rounded` 14 + puan (11 punto `w700`; renkler tablodan).
  5. **Kül:** sağ altta, sağdan 8 piksel, alttan −6 piksel (biraz taşar ve kırpılır); `KulMascot(mood: KulMood.scan, size: 96, showHalo: false)`: büyüteçle bakan, uyanık Kül. 3 saniyede 4 piksel yukarı aşağı süzülür.

### 1.2 Mini adresler

- Mini kart: `GameColors.domainCard` zemin, köşe 10, yatay 8 dikey 4 piksel iç boşluk, 3 piksel düz gölge (renk tablodan); yazı 11 punto `w800`, `GameColors.domainText`, tek satır.
- İki mini kart, kartın üst yarısında yukarıdan aşağı süzülür: her biri 4 saniyelik döngüde −30 pikselden +50 piksele iner (başlığın arkasına geçmesin diye); döngünün ilk ve son %15'inde belirip kaybolur. İkinci kart 2 saniye geriden gelir. Yatay konumlar: birincisi soldan 16, ikincisi soldan 110 piksel.
- Adresler `lib/core/constants/game_constants.dart` içindeki sabit listeden sırayla alınır ve her döngüde bir sonrakine geçer: `ptt-kargo-takip.com`, `turkiye.gov.tr`, `yurticikarqo.com`, `isbank.com.tr`. (Kart veritabanına bağlı değildir; internet yokken de aynı görünür.)
- Mini kartlar dokunulabilir değildir (`IgnorePointer`).

### 1.3 Hareket ve erişilebilirlik

- Tüm döngüler tek bir `AnimationController` (`repeat`) üzerinden yürür; kart ekrandan çıkınca durur (`TickerMode` varsayılanı).
- `Motion.loopsEnabled(context)` kapalıysa: yıldızlar sabit (0,8 opak), mini kartlar tam opak olarak birincisi 12, ikincisi 44 piksel yükseklikte durur (üst üste binmesinler diye), Kül süzülmez.
- `Semantics(button: true, label: 'Kül\'ün gece nöbeti. Sahte adresleri yakala. Oyna.' + (en iyi > 0 ? ' En iyi puan {n}.' : ''))`; iç parçalar `ExcludeSemantics`.
- Büyük yazı ölçeğinde (`textScaler` > 1,3) yükseklik içeriğe göre büyür (en az 178).

## 2. Hız (`rule.md` Bölüm 2 değişir)

> **Ek 2 ile değişti:** güncel hızlar `ek-2-hiz.md` Bölüm 1'dedir.

| Değer | Eski | Yeni |
|---|---|---|
| Başlangıç düşme hızı | 20 px/s | **34 px/s** |
| Her yeni adreste hız artışı | +0,9 | **+1,0** |
| En yüksek hız | 60 px/s | **75 px/s** |
| İlk adresin gelişi | 0,6 s | **0,3 s** |
| İki adres arası, başlangıç | 2,8 s | **2,2 s** |
| İki adres arası, her adreste kısalma | 50 ms | 50 ms |
| İki adres arası, en kısa | 1,7 s | **1,4 s** |

Değerler `game_constants.dart` içinde güncellenir; `logic.md` Bölüm 4.2'deki formüller bu sabitleri kullanır (`speed = min(75, 34 + 1.0 × spawned)`, `interval = max(1.4 s, 2.2 s − 50 ms × spawned)`).

## 3. Adreslerin Giriş Yeri (`screen.md` Bölüm 1.1 değişir)

- Düşen adreslerin alanı **üst çubuğun altından** başlar: alanın üst kenarı = üst çubuğun alt kenarı + 8 piksel. Adresler bu alanın dışına çizilmez (alan `ClipRect` içindedir), böylece hiçbir zaman can, gece ve puan etiketlerinin arkasından geçmez.
- Yeni adres alanın en üstünde (`y = 0`) doğar ve ilk **250 ms** içinde opaklığı 0'dan 1'e çıkar.
- `logic.md` Bölüm 4.3'te yeni öğenin başlangıç `y` değeri `−60` yerine **`0`** olur. Alt sınır kuralı (alan yüksekliği − 200) aynıdır; alan yüksekliği artık üst çubuğun altından ölçülür.
- Büyüteç, açıklama kartı ve sonuç katmanı değişmez.

## 4. Testler

| Dosya | Değişiklik |
|---|---|
| `test/game_controller_test.dart` | Yeni sabitler: ilk öğe 0,3 s'de; aralık 2,2 s'den başlar, 1,4'ün altına inmez; hız 34'ten başlar, 75'i geçmez; yeni öğe `y = 0`'da doğar |
| `test/game_home_card_test.dart` | Açık temada kart zemini `#FFE7D6`, koyu temada `#30302E`; kartta başlık, `Oyna` düğmesi ve büyüteçli Kül (`KulMood.scan`) görünür; en iyi puan 0 iken etiket yoktur, 120 iken `120` görünür; karta ve `Oyna`'ya dokununca `/home/oyun` açılır; hareketler kapalıyken `pumpAndSettle` zaman aşımına uğramaz |
| `test/game_screen_test.dart` | Yeni adres üst çubuğun alt kenarının altında doğar |

## 5. Telefonda Deneme

1. Ana sayfada kart, açık ve koyu temada ayrı ayrı (Ayarlar → Tema): yıldızlar yanıp sönmeli, iki mini adres süzülmeli, Kül büyüteçle süzülmeli. Karta da `Oyna`'ya da dokununca oyun açılmalı.
2. Oyun: ilk adres hemen gelmeli; tempo baştan akıcı ama okunabilir olmalı. Adresler üst çubuğun arkasından geçmemeli, altından belirerek girmeli.
3. Aile üyesi hesabında da aynı kart görünmeli.
4. Telefonun ayarlarından "animasyonları kaldır" açıkken kart sabit görünmeli.
