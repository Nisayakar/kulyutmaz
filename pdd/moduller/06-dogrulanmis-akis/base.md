# Modül 06 – Doğrulanmış Dolandırıcılık Akışı (base.md)

## 1. Amaç

Topluluk ya da analist tarafından **doğrulanmış** dolandırıcılık kampanyalarını kullanıcılara bir akış olarak göstermek. Kullanıcı son dolandırıcılıkları görür, arar, türe ve zamana göre filtreler, sıralar ve bir kampanyanın ayrıntısında örnek mesajı, sahte alan adını, kurumun resmi alan adını, mesajın neden dolandırıcılık olduğunu ve ne yapması gerektiğini öğrenir. Ayrıca kullanıcının analiz ettiği bir mesaj doğrulanmış bir kampanyayla aynı şablondaysa analiz sonucunda bu belirtilir.

## 2. Kapsam

Bu modülde yapılacaklar:

1. Akış ekranı: doğrulanmış kampanyaların listesi, arama, kategori ve zaman filtresi, sıralama, sayfa sayfa yükleme, aşağı çekerek yenileme.
2. Kampanya ayrıntısı ekranı: özet, doğrulama bilgisi, örnek mesaj (maskelenmiş), sahte ve resmi alan adları, tetiklenen kurallar, güvenlik önerileri.
3. Kullanıcı ana sayfasına ve aile ana sayfasına **Doğrulanmış dolandırıcılıklar** kartı.
4. Analiz sonucu ekranına **doğrulanmış kampanya eşleşmesi** kartı.
5. İki veritabanı fonksiyonu: `list_verified_campaigns`, `get_verified_campaign` (`006_feed.sql`, `logic.md` Bölüm 1).

## 3. Kapsam Dışı

- Ayrıntı ekranından aile üyelerine uyarı gönderme ("Ailemi uyar", Modül 08). Bu modül ayrıntı ekranını Modül 08'in düğme ekleyebileceği şekilde kurar ama düğmeyi eklemez.
- Aile hesabının (`family_viewer`) oluşturulması ve telefonda denenmesi (Modül 08). Bu modül aile route'larını ve kartını ekler; erişimleri veritabanı testleriyle ve yönlendirme kurallarıyla doğrulanır.
- Yeni doğrulanan kampanyalar için bildirim gönderilmesi (Modül 09).
- Analist ve admin rollerinin akışı uygulamada görmesi. Bu roller kampanyaları kendi ekranlarından yönetir (Modül 05, Modül 07). Veritabanı fonksiyonları onlara da açıktır.
- Akış verisinin cihazda saklanması (çevrimdışı akış). Akış her açılışta sunucudan okunur.

## 4. Kullanılan Veriler

| Veri | Nerede | Kullanım |
|---|---|---|
| `campaigns` | Veritabanı | Doğrulanmış kampanyalar, sayılar, şablon (arama), parmak izi (eşleşme) |
| `reports` | Veritabanı | Kampanyanın en son ihbarının **maskelenmiş metni** (örnek mesaj); yalnızca fonksiyon içinden okunur |
| `report_rule_hits`, `detection_rules` | Veritabanı | Örnek ihbarda tetiklenen kuralların adı, açıklaması ve puanı |
| `brands`, `brand_domains`, `categories` | Veritabanı | Kurum adı, resmi alan adları, kategori adları ve kategori filtresi |
| Analiz kaydı | Cihaz (Modül 03) | Parmak izinin hesaplanması (Modül 04'teki `buildReportDraft`) |

Yeni tablo veya kolon **eklenmez**. Yeni RLS politikası **eklenmez**.

## 5. Bu Modülde Oluşan Ekranlar

| Ekran | Route | Rol |
|---|---|---|
| Doğrulanmış dolandırıcılıklar | `/home/feed` | user |
| Kampanya ayrıntısı | `/home/feed/:id` (`id` = kampanyanın `id` değeri) | user |

Aynı iki ekran aile üyesi için `/family/feed` ve `/family/feed/:id` route'larında da açılır; aynı sınıflar kullanıldığı için yeni ekran sayılmaz.

Bu modülden sonra uygulamadaki ekran sayısı **24**'tür.

## 6. Önceki Adımlarda Değişecek Dosyalar

| Dosya | Değişiklik |
|---|---|
| `lib/screens/home/user_home_screen.dart` | Kartların sonuna **Doğrulanmış dolandırıcılıklar** kartı (`screen.md` Bölüm 1) |
| `lib/screens/home/family_home_screen.dart` | `RoleHomeScaffold` `children` içine aynı kart (`screen.md` Bölüm 1) |
| `lib/screens/analysis/analysis_result_screen.dart` | Özet kartından hemen sonra eşleşme kartı (`screen.md` Bölüm 4) |
| `lib/core/router/app_router.dart` | Dört yeni route (`screen.md` Bölüm 5) |
| `lib/core/constants/app_strings.dart` | Bu modülün metinleri |

## 7. Elle Yapılacaklar

1. Modül uygulandıktan sonra `supabase/migrations/006_feed.sql` dosyasının içeriği Supabase **SQL Editor**'de bir kez çalıştırılır.
2. Test için yeni hesap gerekmez. Modül 04 ve 05'te doğrulanmış iki kampanya (test setinin 1. mesajı PTT, topluluk; 4. mesajı HGS, analist) akışta görünür.

## 8. Kabul Kriterleri

- `flutter analyze` hata ve uyarı vermez, `flutter test` tüm testleri geçer, `flutter build apk --debug` başarılı olur.
- **Ana sayfa:** `user` hesabının ana sayfasında **Doğrulanmış dolandırıcılıklar** kartı görünür; alt yazısı son 7 günde doğrulanan kampanya sayısını gösterir (ör. `Son 7 günde 2 yeni kampanya`).
- **Akış:** Kart açılınca iki kampanya listelenir: en son görülen önce (HGS, sonra PTT). PTT kartında `3 kişi ihbar etti` ve `Topluluk`, HGS kartında `1 kişi ihbar etti` ve `Analist` yazar. Örnek metinlerde kişisel bilgiler `[İSİM]` gibi işaretlerle gizlidir.
- **Sıralama:** `En çok ihbar edilen` seçilince PTT önce gelir.
- **Arama:** `ptt` yazınca yalnızca PTT, `hgs-odeme` yazınca yalnızca HGS, `karayollari` ya da `Karayolları` yazınca HGS kalır. `banka` yazınca `Aramana uygun doğrulanmış dolandırıcılık bulunamadı.` görünür. Arama kutusu temizlenince iki kampanya geri gelir. Tek harf yazmak listeyi değiştirmez.
- **Filtre:** `Kargo` kategorisi seçilince yalnızca PTT kalır; `Tümü` seçilince ikisi geri gelir. `Son 7 gün` ve `Son 30 gün` seçenekleri listeyi doğru daraltır.
- **Ayrıntı:** HGS kampanyası açılınca örnek mesaj, `Bir analist tarafından dolandırıcılık olarak doğrulandı.`, sahte alan adı `hgs-odeme.top`, resmi alan adı `kgm.gov.tr`, dört kural ve puanları (`Taklit alan adı +40` …) ve güvenlik önerileri görünür.
- **Eşleşme:** `user` hesabıyla test setinin 4. mesajı yeniden analiz edildiğinde sonuç ekranında, özet kartının altında `Bu mesaj doğrulanmış bir dolandırıcılık` kartı görünür; dokununca HGS ayrıntısı açılır. Demo İtiraz mesajında bu kart görünmez.
- **Durumlar:** Uçak modunda akış açılınca internet yok hatası ve **Tekrar dene** düğmesi görünür; internet gelince düğmeyle liste yüklenir. Analiz sonucu ekranı internetsizken eşleşme kartı olmadan normal açılır.
- **Yetki:** Analist güvenli yaptığı bir kampanya akıştan düşer ve ayrıntısı `Bu kampanya artık doğrulanmış listede değil.` gösterir. `analyst` hesabı `/home/feed` ekranına giremez. Fonksiyonlar oturum açmamış (`anon`) kullanıcıya ve askıya alınmış hesaba kapalıdır (`authorization.md`).
