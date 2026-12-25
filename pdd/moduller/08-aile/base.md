# Modül 08 – Aile (base.md)

## 1. Amaç

Kullanıcının dolandırıcılık riskine açık yakınlarını (ör. anne, baba, büyükanne) uygulamaya bağlamasını ve doğrulanmış bir dolandırıcılık gördüğünde onları uyarmasını sağlamak. Kullanıcı bir davet kodu oluşturur ve yakınına iletir. Yakını Külyutmaz'a kayıt olup bu kodu girince hesabı **aile üyesi** (`family_viewer`) hesabına dönüşür. Kullanıcı, doğrulanmış bir kampanyanın ayrıntısından aile üyelerine not ekleyerek uyarı gönderir; aile üyesi uyarıları kendi ana sayfasından görür ve kampanyanın ayrıntısını açar.

## 2. Kapsam

Bu modülde yapılacaklar:

1. **Ailem** ekranı (`user`): aile üyelerini listeleme ve çıkarma, davet kodu oluşturma, paylaşma (WhatsApp gibi uygulamalarla), kopyalama ve silme.
2. **Davet kodu gir** ekranı (`user` ve `family_viewer`): `user` hesabı kodu girince `family_viewer` olur; `family_viewer` hesabı başka bir yakınına daha bağlanır.
3. Doğrulanmış kampanya ayrıntısına (Modül 06) **Ailemi uyar** düğmesi ve uyarı gönderme alt sayfası (`user`).
4. **Gönderdiğim uyarılar** ekranı (`user`): kime, hangi kampanya için, okundu mu.
5. **Gelen uyarılar** ekranı (`family_viewer`): uyarıyı okundu işaretleme ve kampanya ayrıntısını açma.
6. Ana sayfa kartları: kullanıcı ana sayfasına **Ailem**, aile ana sayfasına **Yakınlarından gelen uyarılar** ve **Bağlı olduğun yakınların**.
7. Yedi veritabanı fonksiyonu (`008_family.sql`, `logic.md` Bölüm 1).

## 3. Kapsam Dışı

- Davet kodunun kayıt formunda girilmesi. Yakın önce normal şekilde kayıt olur (Modül 01), sonra kodu **Davet kodu gir** ekranında girer. Bu sayede e-posta doğrulaması ve kayıt akışı değişmez.
- Aile üyesi hesabının yeniden kullanıcı hesabına dönmesi. Uygulamada bu işlem yoktur; admin de bu rolü değiştiremez (Modül 07).
- Aile üyesinin bağlantıyı kendisinin kaldırması. Bağlantıyı yalnızca kullanıcı (sahibi) kaldırır.
- Doğrulanmamış (bekleyen veya güvenli) kampanyalar için uyarı gönderme.
- Telefonda anlık bildirim (push). Uyarılar uygulama içinde görünür; bildirim listesi Modül 09'dadır. Bu modül bildirim kaydını yalnızca oluşturur.
- Aile üyesi için mesaj analizi, ihbar ve otomatik SMS koruması. Bu ekranlar yalnızca `user` rolündedir (Modül 03).

## 4. Kullanılan Veriler

| Veri | Kullanım |
|---|---|
| `family_invites` | Davet kodları: oluşturma (fonksiyonla), listeleme ve silme (RLS ile) |
| `family_links` | Kullanıcı ile aile üyesi arasındaki bağlantı: ekleme (fonksiyonla), listeleme (fonksiyonla), kaldırma (RLS ile) |
| `family_alerts` | Uyarılar: gönderme, listeleme ve okundu işaretleme (fonksiyonlarla), okunmamış sayısı (RLS ile) |
| `user_roles`, `roles` | Kodu kullanan `user` hesabının rolü `family_viewer` olur |
| `profiles` | Karşı tarafın adı (fonksiyonlarla okunur; `profiles` tablosu başkalarına kapalıdır) |
| `campaigns`, `brands`, `categories` | Uyarının ait olduğu kampanya, kurum ve kategori adı |
| `notifications` | Aile üyesine `family_alert` bildirimi (yalnızca ekleme ve okundu işaretleme) |

Yeni tablo, kolon veya RLS politikası **eklenmez**. Adım 0'daki `family_*` politikaları kullanılır.

## 5. Bu Modülde Oluşan Ekranlar

| Ekran | Route | Rol |
|---|---|---|
| Ailem | `/home/family` | user |
| Gönderdiğim uyarılar | `/home/family/sent` | user |
| Davet kodu gir | `/home/join-family` ve `/family/join` | user, family_viewer |
| Gelen uyarılar | `/family/alerts` | family_viewer |

**Davet kodu gir** ekranı iki route'ta aynı sınıfla açıldığı için tek ekran sayılır. Uyarı gönderme alt sayfası ve onay pencereleri ekran sayılmaz. Bu modülden sonra uygulamadaki ekran sayısı **37**'dir.

## 6. Önceki Adımlarda Değişecek Dosyalar

| Dosya | Değişiklik |
|---|---|
| `lib/screens/home/user_home_screen.dart` | Kartların sonuna **Ailem** kartı (`screen.md` Bölüm 1.1) |
| `lib/screens/home/family_home_screen.dart` | İki yeni kart ve sıralama (`screen.md` Bölüm 1.2) |
| `lib/screens/feed/feed_detail_screen.dart` | **Ailemi uyar** düğmesi (`screen.md` Bölüm 6) |
| `lib/core/router/app_router.dart` | Beş yeni route (`screen.md` Bölüm 8) |
| `lib/core/utils/rpc_error_mapper.dart` | Yeni hata kodları (`rule.md` Bölüm 6) |
| `lib/core/utils/validators.dart` | Yeni doğrulayıcılar (`logic.md` Bölüm 3.2) |
| `lib/core/constants/app_strings.dart` | Bu modülün metinleri |
| `pubspec.yaml` | `share_plus: 13.3.1` (`pdd/base.md` Bölüm 3.2) |

## 7. Elle Yapılacaklar

1. Modül uygulandıktan sonra `supabase/migrations/008_family.sql` dosyasının içeriği Supabase **SQL Editor**'de bir kez çalıştırılır.
2. Aile test hesabı: uygulamadan `aile@kulyutmaz.test` ile kayıt olunur, doğrulama kodu ekranından geri çıkılır ve SQL Editor'de çalıştırılır:

```sql
update auth.users set email_confirmed_at = now()
where email like '%@kulyutmaz.test' and email_confirmed_at is null;
```

Hesap bu noktada `user` rolündedir. `family_viewer` rolüne SQL ile **geçirilmez**; geçiş, Kabul Kriterleri'ndeki gibi uygulamadan davet koduyla yapılır.

## 8. Kabul Kriterleri

- `flutter analyze` hata ve uyarı vermez, `flutter test` tüm testleri geçer, `flutter build apk --debug` başarılı olur.
- **Ana sayfa:** `user` hesabının ana sayfasında, **Doğrulanmış dolandırıcılıklar** kartından sonra **Ailem** kartı görünür; aile üyesi yokken alt yazısı `Yakınlarını ekle ya da sana gelen davet kodunu gir` olur.
- **Davet kodu:** Ana hesapla **Ailem → Davet kodu oluştur** basılınca 8 karakterlik bir kod listede görünür, altında son geçerlilik tarihi (7 gün sonrası) yazar. **Paylaş** telefonun paylaşım menüsünü açar; WhatsApp seçilince davet metni mesaj kutusuna gelir; kod kendi satırında kalın görünür. **Kopyala** yalnızca 8 karakterlik kodu panoya alır. Üç geçerli kod varken dördüncüsü `Aynı anda en fazla 3 geçerli davet kodun olabilir. Kullanmadığın bir kodu sil.` gösterir. Kod silinebilir.
- **Katılma:** `aile@kulyutmaz.test` (henüz `user`) ile giriş yapılır, **Ailem → Davet kodun mu var?** açılır, kod küçük harfle veya tireyle yazılsa da kabul edilir; WhatsApp'tan gelen davet metninin tamamı yapıştırılsa da içindeki kod bulunur. Onay penceresinden sonra `{ana hesabın adı} ile bağlantı kuruldu.` görünür ve uygulama kendiliğinden **Aile Ekranı**'na geçer. **Bağlı olduğun yakınların** kartında ana hesabın adı yazar.
- **Kod hataları:** Kullanılmış kod `Bu davet kodu daha önce kullanılmış.`, olmayan kod `Davet kodu geçersiz.` gösterir. Ana hesap kendi kodunu girerse `Kendi davet kodunu kullanamazsın.` görünür.
- **Ailem:** Ana hesapta aile üyesi listede adıyla görünür, kullanılan kod listeden kalkar ve ana sayfa kartında `1 aile üyesi` yazar.
- **Uyarı gönderme:** Ana hesapla doğrulanmış HGS kampanyasının ayrıntısında, sayfanın sonunda **Ailemi uyar** düğmesi görünür. Aile üyesi seçili gelir; not yazılıp **Uyarı gönder** basılınca `Uyarı 1 kişiye gönderildi.` görünür. Aynı kampanya için tekrar gönderilince `Seçtiğin yakınların bu kampanya için zaten uyarılmış.` görünür. **Gönderdiğim uyarılar** ekranında uyarı `Okunmadı` olarak listelenir.
- **Uyarı alma:** Aile hesabıyla giriş yapılınca **Yakınlarından gelen uyarılar** kartında `1 okunmamış uyarı` yazar. Liste açılınca uyarı gönderenin adı, kurum (HGS), not ve tarih görünür. Uyarıya dokununca kampanya ayrıntısı açılır; ayrıntıda **Ailemi uyar** düğmesi görünmez. Geri dönülünce okunmamış işareti kalkar ve kartta `Yeni uyarı yok` yazar. `notifications` tablosunda uyarı için `family_alert` kaydı oluşur ve okundu olarak işaretlenir.
- **Okundu bilgisi:** Ana hesabın **Gönderdiğim uyarılar** ekranında uyarı `Okundu` olur.
- **Üye çıkarma:** Ana hesap **Ailem** ekranında aile üyesini çıkarınca liste boşalır; aile hesabının **Bağlı olduğun yakınların** kartında `Henüz kimseye bağlı değilsin. Davet kodu gir.` yazar ve daha önce gelen uyarı listede kalır. Yeni bir kodla yeniden bağlanılabilir.
- **Admin:** Admin'in kullanıcı listesinde aile hesabı `Aile Üyesi` olarak görünür; ayrıntısında `Rol atanma` satırının sonunda ana hesabın adı yazar.
- **Durumlar:** İnternet yokken Ailem ve Gelen uyarılar ekranları hata ve **Tekrar dene** gösterir; uyarı gönderme alt sayfası hata metnini gösterir ve açık kalır.
- **Yetki:** `family_viewer` hesabı `/home/family` ekranına, `user` hesabı `/family/alerts` ekranına giremez. Fonksiyonlar yanlış role `not_allowed` döner; doğrulanmamış kampanyaya veya bağlı olmayan birine uyarı gönderilemez (`authorization.md`).
