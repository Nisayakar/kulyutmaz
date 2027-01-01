# Külyutmaz – Yeni Görsel Tasarım (Adım T2): Genel Bakış

Bu adım uygulamanın görünümünü baştan yeniler. Adım T'de (`pdd/tasarim.md`) kurulan logo, uygulama ikonu ve bildirim ikonu aynen kalır. Renkler, yazı tipi, kartlar, düğmeler ve ekran yerleşimleri bu klasördeki dokümanlara göre değişir. Bu adımdan sonra `pdd/tasarim.md` Bölüm 5–8'deki görsel kurallar yerine buradaki kurallar geçerlidir.

## 1. Amaç

- Uygulamaya bir yüz vermek: **Kül** adında bir baykuş maskotu. Kül, ekranın durumunu ruh hâliyle anlatır.
- Sonucu bir bakışta anlaşılır yapmak: risk puanı iri bir halkada, nedenleri altında kısa satırlarla.
- Sıcak ve modern bir görünüm: krem zemin, kor turuncusu vurgu, yuvarlak köşeler, yumuşak gölgeler, anlamlı küçük animasyonlar.
- Koyu temayı lacivertten **sıcak grafite** çevirmek.

## 2. Kapsam Dışı

Bu adım yalnızca **görünümü** değiştirir. Şunlar değişmez:

- Provider'lar, repository'ler, servisler, modeller, veritabanı, RLS, Supabase fonksiyonları.
- Route'lar ve yönlendirme kuralları (`resolveRedirect`). Yeni route eklenmez.
- Ekranların durumları (yükleniyor, hata, boş, veri) ve bu durumlarda yapılan işler.
- Ekranlardaki metinler. Bir metnin değiştiği yer dokümanda açıkça yazılıdır.
- Testlerde denenen davranışlar. Görünüme bağlı olarak bozulan bir test olursa testin **davranış beklentisi** korunarak bulucusu (`find.text`, `find.byType`) yeni yerleşime uyarlanır.

Yeni paket eklenmez. Animasyonlar Flutter'ın kendi araçlarıyla (`AnimationController`, `TweenAnimationBuilder`, `AnimatedSwitcher`, `CustomPainter`) yapılır.

## 3. Adımlar

Tasarım üç adımda uygulanır. Her adım ayrı bir günde çalıştırılır, telefonda denenir ve ayrı commit'lerle kaydedilir.

| Adım | Doküman | İçerik |
|---|---|---|
| T2.1 | `01-tema-ve-maskot.md` | Yazı tipi, renkler, tema, Kül maskotu, risk halkası, ortak widget'lar ve açılış rengi |
| T2.2 | `02-kullanici-akisi.md` | Açılış, giriş, kayıt, şifre sıfırlama, kullanıcı ana sayfası (kart sırası, kısayol ızgarası) ve alt menü, mesaj analizi, analiz sonucu, son analizler, ihbar önizleme, ihbarlarım |
| T2.3 | `03-diger-ekranlar.md` | Doğrulanmış akış ve kampanya ayrıntısı, Ailem ve aile ekranları, bildirimler, profil ve ayarlar, analist ve admin ana sayfaları |

T2.2 ve T2.3, T2.1'deki widget'ları kullanır; T2.1 bitmeden başlanmaz.

## 4. Tasarım İlkeleri

1. **Önce sonuç.** Bir ekranın en önemli bilgisi en üstte ve en iri yazılır.
2. **Renk tek başına anlam taşımaz.** Risk seviyesi her yerde renk + şekil (● ▲ ■) + yazıyla gösterilir.
3. **Anlamlı hareket.** Animasyon bir şeyi anlatır (halka puana kadar dolar, kartlar sırayla gelir, Kül göz kırpar). Telefonda "Animasyonları kaldır" açıksa (`MediaQuery.of(context).disableAnimations`) tüm animasyonlar kapanır ve öğeler son hâlinde çizilir.
4. **Dokunma alanı en az 48×48.** İkon düğmeleri de dahil.
5. **İki temada da okunur.** Yazı ile zemini arasında en az 4.5:1 kontrast. Bölüm 01'deki renkler bu kurala göre seçilmiştir; yeni renk uydurulmaz.
6. **Ekranlarda renk kodu yazılmaz.** Renkler `Theme.of(context).colorScheme`, `riskLevelColor` / `RiskColors` ve `KulPalette` (Bölüm 01) üzerinden alınır.

## 5. Kül'ün Ruh Hâlleri

| `KulMood` | Görünüş | Nerede |
|---|---|---|
| `calm` | Gözler açık, sakin | Ana sayfa, giriş, admin |
| `scan` | Elinde büyüteç, gözler yana bakar | Mesaj analizi, yükleniyor durumları |
| `alert` | Kaşlar çatık | Orta risk, ihbar önizleme, kampanya ayrıntısı, hata durumları |
| `alarm` | Gözler iri, kaşlar kalkık, titrer | Yüksek risk, aileden gelen uyarı |
| `happy` | Gözler kapalı gülümseme, yanaklar pembe | Düşük risk, açılış, kayıt, Ailem |
| `sleepy` | Gözler kapalı, yanında "z" süzülür | Boş durumlar |

## 6. Tasarım Taslağı

Ekranların çizimleri Claude tasarım tuvalindedir (Külyutmaz yeni tasarım). Doküman ile çizim arasında fark varsa **doküman** geçerlidir.
