# Tasarım 2 – Adım T2.4: Ana Sayfa Düzeni

Bu adım, kullanıcı ve aile üyesi ana sayfalarını sadeleştirir. Verinin kendisi, yollar ve provider'lar değişmez; yalnızca yerleşim ve görünüm değişir.

## 0. Neden

Telefonda görülen sorunlar:

1. **Aynı ekranda dört Kül:** koruma kartında, "Son kontroller"in boş hâlinde, oyun kartında ve sağ altta yüzen Kül. Üçü de uyuyor; maskot her yerde olunca anlamı kalmıyor.
2. **Çakışma:** yüzen Kül (`KulBuddy`, varsayılan yeri sağ alt) oyun kartındaki Kül'ün üstüne düşüyor.
3. **Uzun liste:** İhbarlarım, Doğrulanmış dolandırıcılıklar, Ailem ve Tespit nasıl çalışır alt alta dört geniş satır; sayfa uzuyor, oyun kartı arada kayboluyor.
4. **İki büyük kart arka arkaya:** koruma kartı ve oyun kartı göz için yarışıyor.

Hedef: ekranda **üç Kül**, her birinin bir görevi var: koruma kartında (korumanın durumu), oyun kartında (büyüteçli), köşede (`Kül'e sor`).

## 1. Kullanıcı Ana Sayfası (`UserHomeScreen`)

`tasarim-2/02-kullanici-akisi.md` Bölüm 4.2'deki kart sırasının yerini alır:

```
RoleHomeScaffold(
  title: 'Külyutmaz',
  hero: SmsProtectionCard(),              // değişmez
  bottomNavigationBar: UserBottomNav(...), // değişmez
  overlay: KulBuddy(basePath: '/home'),    // değişmez
  showHowItWorks: false,                   // yeni: ızgaraya taşındı
  children: [
    RecentAnalysesSection(),               // boş hâli değişir (Bölüm 3)
    HomeNavGrid(tiles: [
      MyReportsHomeTile(),                 // İhbarlarım
      FeedHomeCard(basePath: '/home'),     // Doğrulanmış dolandırıcılıklar
      FamilyHomeCard(),                    // Ailem
      HowItWorksHomeTile(),                // Tespit nasıl çalışır?
    ]),
    GameHomeCard(basePath: '/home'),       // en sonda, alçak hâli (Bölüm 4)
  ],
)
```

Bekleyen işlerin karşılanması (paylaşılan metin, bildirim dokunuşu) aynen kalır.

İhbarlarım kartı kodda zaten ayrı bir sınıfsa yeni sınıf açılmaz, o sınıfın görünümü değişir. Bu dosyadaki sınıf adları kodda farklıysa koddaki ad kullanılır ve son raporda belirtilir.

## 2. Kısayol Kutuları

Dört kutu da `HomeNavTile`'dır (`tasarim-2/03-diger-ekranlar.md` Bölüm 1.2) ve `HomeNavGrid` içinde iki sütun hâlinde durur. Davranışlar (gidilen yol, dönüşte geçersiz kılınan provider'lar, yükleniyor ve hata durumundaki alt yazılar) önceki kartlarla **aynıdır**; yalnızca görünüm `ListTile`'dan `HomeNavTile`'a geçer.

| Kutu | Sınıf / dosya | İkon | İkon zemini / rengi | Başlık | Alt yazı |
|---|---|---|---|---|---|
| İhbarlarım | `MyReportsHomeTile` (yeni, `lib/screens/report/my_reports_home_tile.dart`; `UserHomeScreen`'deki satır içi kartın yerine) | `Icons.flag_outlined` | `primaryContainer` / `primary` | `İhbarlarım` | `İhbarların, itirazların ve durumları` |
| Doğrulanmış dolandırıcılıklar | `FeedHomeCard` (aynı dosya, görünümü değişir) | `Icons.gpp_bad_outlined` | `riskLevelContainerColor(high)` / `riskLevelColor(high)` | `Doğrulanmış dolandırıcılıklar` | Modül 06'daki gibi (`recentVerifiedSubtitle`) |
| Ailem | `FamilyHomeCard` (aynı dosya, görünümü değişir; `primaryContainer` kart zemini kalkar) | `Icons.family_restroom` | `riskLevelContainerColor(low)` / `riskLevelColor(low)` | `Ailem` | Modül 08'deki gibi (`familyHomeSubtitle`) |
| Tespit nasıl çalışır? | `HowItWorksHomeTile` (yeni, `lib/screens/detection/how_it_works_home_tile.dart`) | `Icons.fact_check_outlined` | `surfaceContainerHigh` / `onSurface` | `Tespit nasıl çalışır?` | `Kuralları ve risk seviyelerini incele` |

`RoleHomeScaffold`'a `bool showHowItWorks = true` parametresi eklenir. `true` iken eskisi gibi listenin sonuna **Tespit nasıl çalışır?** kartı eklenir (analist ve admin ana sayfaları değişmez); `false` iken eklenmez.

## 3. Son Kontroller'in Boş Hâli

`RecentAnalysesSection` liste boşken `KulBubble` (uyuyan Kül ve balon) yerine **tek satırlık ipucu kartı** gösterir; ekranda gereksiz bir Kül daha olmaz:

- `Card` içinde `InkWell` → `context.push('/home/analyze')`; iç boşluk yatay 16, dikey 12.
- `Row`: `IconBadge(icon: Icons.manage_search_rounded)` (40×40), 12 piksel, `Expanded` metin `Henüz bir mesaja bakmadık. Şüphelendiğin ilk mesajı göster.` (`bodyMedium`, `onSurfaceVariant`, en fazla 2 satır), `Icons.chevron_right` (`onSurfaceVariant`).
- `Semantics(button: true)`.

Başlık satırı (`Son kontroller` · `Henüz analiz yok` · `Tümü`), dolu liste, iskelet ve hata hâli değişmez.

## 4. Oyun Kartının Alçak Hâli (`GameHomeCard`)

`moduller/11-gece-nobeti/ek-1-kart-ve-hiz.md` Bölüm 1.1 ve 1.2'deki yerleşimin yerini alır. Renk tablosu (açık / koyu), yıldızların yanıp sönmesi, Kül'ün süzülmesi, dokunma davranışı ve erişilebilirlik kuralları **aynen** geçerlidir.

- Yükseklik **120 piksel** (büyük yazı ölçeğinde içeriğe göre büyür), köşe 22.
- **Kül solda:** kartın sol altında, soldan 6, alttan −4 piksel (biraz taşar ve kırpılır), `KulMascot(mood: KulMood.scan, size: 88, showHalo: false)`. Yüzen `KulBuddy` sağ altta durduğu için artık çakışmaz.
- **Sağ sütun:** soldan 100 piksel, sağdan 14, üstten 14, alttan 12 piksel boşlukla `Column` (sola hizalı):
  1. **Mini adres şeridi** (22 piksel yükseklik): tek mini kart (Ek 1 Bölüm 1.2'deki görünüm). 4 saniyelik döngüde 8 piksel aşağı kayarak belirir, ortada durur, kaybolur; her döngüde `GameConstants.cardDomains` listesindeki sonraki adrese geçer.
  2. 6 piksel; `Kül'ün gece nöbeti` (16 punto `w800`, başlık rengi, harf aralığı −0,3, tek satır).
  3. 8 piksel; `Row` (8 piksel aralık): küçük **Oyna** düğmesi ve en iyi puan etiketi (Ek 1'deki gibi). Dar ekranda etiket alt satıra iner (`Wrap`).
- **Ay:** sağ üstte, kenarlardan 14 piksel; 30 piksellik hale içinde 20 piksellik ay.
- **Yıldızlar:** 4 nokta, sağ sütunun boş kısımlarında: (%45, %18), (%70, %55), (%58, %80), (%86, %62).
- Alt yazı (`Sahte adresleri yakala!`) görünmez; yalnızca erişilebilirlik etiketinde kalır.
- Hareketler kapalıyken mini kart ortadaki konumunda, tam opak durur.
- Uygulamada verilen kararlar: yıldızların yanıp sönme gecikmeleri 0, 0,7, 1,2 ve 0 saniyedir; ortak animasyon döngüsü, tek adres sırayla dönerken atlama olmasın diye 240 saniyedir; mini adres yazısı telefonun yazı boyutuyla büyümez (süs öğesidir, 22 piksellik şeride sığmalıdır); başlık tek satıra sığmazsa kesilmez, küçülür. Kullanılmayan `AppStrings.gameHomeSubtitle` silinir.

## 5. Aile Üyesi Ana Sayfası (`FamilyHomeScreen`)

`tasarim-2/03-diger-ekranlar.md` Bölüm 3.3'teki `children` değişir (yazı büyütme kuralı ve `FamilyAlertsHomeCard` aynen kalır):

```
RoleHomeScaffold(
  title: 'Aile Ekranı',
  hero: FamilyAlertsHomeCard(),
  overlay: KulBuddy(basePath: '/family'),
  showHowItWorks: false,
  children: [
    HomeNavGrid(tiles: [
      FeedHomeCard(basePath: '/family'),
      FamilyLinksCard(),          // görünümü HomeNavTile olur
      HowItWorksHomeTile(),       // tek sayıda olduğu için tam genişlikte
    ]),
    GameHomeCard(basePath: '/family'),
  ],
)
```

`FamilyLinksCard` kutusu: ikon `Icons.family_restroom`, zemin `riskLevelContainerColor(low)` / `riskLevelColor(low)`, başlık `Bağlı olduğun yakınların`, alt yazı Modül 08'deki gibi (`familyLinksSubtitle`, en fazla 3 satır); yol ve dönüş davranışı aynı.

## 6. Değişmeyenler

- Koruma kartı (`SmsProtectionCard`), alt menü, yüzen Kül (`KulBuddy`) ve başlık satırı.
- Analist ve admin ana sayfaları.
- Tüm yollar, provider'lar ve metinler (Bölüm 3'teki ipucu metninin sonu `bana göster` yerine `göster` olur; `AppStrings.recentChecksEmpty` güncellenir).

## 7. Testler

| Dosya | Senaryolar |
|---|---|
| `test/user_home_layout_test.dart` (yeni) | Kullanıcı ana sayfasında `HomeNavGrid` içinde 4 `HomeNavTile` (İhbarlarım, Doğrulanmış dolandırıcılıklar, Ailem, Tespit nasıl çalışır?); ızgaranın dışında ayrı bir "Tespit nasıl çalışır?" kartı yok; oyun kartı son çocuk; analiz geçmişi boşken `KulBubble` yok ve ipucu kartı var, dokununca `/home/analyze`; her kutu doğru yola gider |
| `test/family_home_layout_test.dart` (yeni) | Aile ana sayfasında 3 kutu (üçüncüsü tam genişlikte) ve oyun kartı; ayrı "Tespit nasıl çalışır?" kartı yok |
| `test/game_home_card_test.dart` | Kart yüksekliği 120; `KulMascot` kartın sol yarısında; tek mini adres; hareketler kapalıyken mini adres tam opak ve sabit; diğer senaryolar (renkler, Oyna, en iyi puan, büyük yazı) aynı |
| `test/recent_analyses_section_test.dart` | Boş hâlde Kül balonu yerine ipucu kartı |
| `test/user_home_layout_test.dart` (ek) | `RoleHomeScaffold` varsayılan hâlinde "Tespit nasıl çalışır?" kartı hâlâ görünür (analist ve admin ana sayfalarının ayrı testi olmadığı için burada denenir) |

## 8. Telefonda Deneme

1. Kullanıcı ana sayfası, açık ve koyu temada: koruma kartı, son kontroller, 2×2 kutular, en altta oyun kartı. Ekranda üç Kül olmalı ve hiçbiri üst üste binmemeli.
2. Dört kutuya ve ipucu kartına dokun: doğru ekranlar açılmalı.
3. Aile üyesi hesabında: uyarı kartı, 3 kutu, oyun kartı.
4. Telefonun yazı boyutunu büyüt: kutular ve oyun kartı taşmadan uzamalı.
