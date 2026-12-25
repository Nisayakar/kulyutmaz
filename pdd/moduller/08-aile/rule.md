# Modül 08 – Aile: Kurallar (rule.md)

Bu dosyadaki kurallar `pdd/rule.md` dosyasına ek olarak bu modülde geçerlidir.

## 1. Davet Kodu

- Davet kodunu yalnızca `user` rolündeki hesap oluşturur.
- Kod 8 karakterdir ve yalnızca büyük harf ve rakamdan oluşur. Karışan karakterler (`0`, `O`, `1`, `I`) üretilmez. Kodu veritabanı üretir.
- Kod oluşturulduktan **7 gün** sonra geçersiz olur (`family_invites.expires_at`).
- Bir kullanıcının aynı anda en fazla **3** geçerli (kullanılmamış ve süresi dolmamış) kodu olur (`invite_limit`).
- Bir kullanıcının en fazla **5** aile üyesi olur. 5 üyesi olan kullanıcı kod oluşturamaz; onun kodu da kullanılamaz (`family_full`).
- Bir kod yalnızca bir kez kullanılır. Kullanılan kod **Ailem** ekranındaki listeden kalkar.
- Kullanılmamış kod (süresi dolmuş olsa da) silinebilir. Süresi dolmuş kod listede `Süresi doldu` olarak kalır ve kopyalanamaz.
- **Paylaş** düğmesi davet metnini (kod, geçerlilik tarihi ve kısa açıklama) telefonun paylaşım menüsüyle gönderir (`share_plus`, `logic.md` Bölüm 4). Kullanıcı WhatsApp, SMS veya istediği uygulamayı seçer.
- **Kopyala** düğmesi yalnızca kodu panoya alır; böylece kod doğrudan **Davet kodu gir** alanına yapıştırılabilir.
- Süresi dolmuş kod paylaşılamaz ve kopyalanamaz.

## 2. Kodu Kullanma ve Rol Geçişi

- Kodu `user` ve `family_viewer` rolündeki hesaplar girebilir. `analyst` ve `admin` giremez.
- Girilen metin `extractInviteCode` ile koda çevrilir (`logic.md` Bölüm 3.1): metnin içinde tek başına duran 8 karakterlik büyük harf ve rakam dizisi varsa (davet metninin tamamı yapıştırıldığında) o alınır; yoksa harf ve rakam dışındaki karakterler (boşluk, tire) silinir ve harfler büyütülür (`abcd-2345` → `ABCD2345`). Sonuç 8 karakter değilse istek gönderilmez.
- **`user` hesabı** kodu girince:
  - Önce onay penceresi gösterilir; hesap türünün değişeceği ve geri alınamayacağı açıkça yazar.
  - Rolü `family_viewer` olur. `assigned_by` daveti gönderen kullanıcı, `assigned_at` şimdiki zaman olur.
  - Kullanılmamış kendi davet kodları silinir.
  - Kendi aile üyeleri varsa geçiş reddedilir (`has_family_members`); önce üyelerini çıkarması gerekir.
  - Cihazdaki analiz geçmişi silinir ve otomatik SMS koruması kapatılır (Modül 03'teki çıkış adımlarıyla aynı, `logic.md` Bölüm 6). Uygulama, rolü yeniden okuyunca aile ana sayfasına geçer.
- **`family_viewer` hesabı** kodu girince yalnızca yeni bağlantı eklenir; rol değişmez. Böylece bir aile üyesi birden fazla yakınından uyarı alabilir.
- Reddedilen durumlar: kendi kodu (`own_invite`), kullanılmış kod (`invite_used`), süresi dolmuş kod (`invite_expired`), zaten bağlı olunan kişinin kodu (`already_linked`), olmayan kod ya da daveti gönderenin artık etkin bir `user` hesabı olmaması (`invalid_code`).

## 3. Aile Üyeleri

- **Ailem** ekranında üyeler en eski bağlantıdan yeniye listelenir.
- Bağlantıyı yalnızca kullanıcı (sahibi) kaldırır; onay penceresinden sonra yapılır.
- Bağlantı kaldırılınca aile üyesinin rolü değişmez ve daha önce aldığı uyarılar onda kalır. Kullanıcı ona artık uyarı gönderemez (`not_linked`).
- Aile üyesi, **Bağlı olduğun yakınların** kartında kendisini ekleyen kişilerin adlarını görür.
- Kullanıcılar birbirinin e-postasını, şehrini veya analizlerini görmez; yalnızca adını görür.

## 4. Uyarı Gönderme

- Uyarıyı yalnızca `user` rolündeki hesap, yalnızca **doğrulanmış** bir kampanya için ve yalnızca **bağlı** aile üyelerine gönderir.
- **Ailemi uyar** düğmesi kampanya ayrıntısında yalnızca `user` rolünde görünür.
- Bir gönderimde en az 1, en fazla 5 kişi seçilir. Alt sayfa açılınca tüm aile üyeleri seçili gelir.
- Not isteğe bağlıdır, en fazla **300** karakterdir. Baştaki ve sondaki boşluklar silinir; boş not gönderilmez (`null`).
- Aynı kişiye aynı kampanya için ikinci uyarı gönderilmez; o kişi **atlanır** ve sonuç mesajında belirtilir. Diğer seçili kişilere gönderim yapılır.
- Bir kullanıcı son 24 saatte en fazla **20** uyarı gönderebilir (`rate_limited`).
- Her gönderilen uyarı için alıcıya `family_alert` türünde bildirim kaydı yazılır: başlık `Yakınından dolandırıcılık uyarısı`, metin `{gönderenin adı} seni bir dolandırıcılık mesajına karşı uyardı.`, `related_id` uyarının `id` değeri.

## 5. Uyarıları Görme

- **Gelen uyarılar** en yeniden eskiye, en fazla **50** kayıt olarak listelenir. **Gönderdiğim uyarılar** da aynı kurala uyar.
- Okunmamış uyarı listede kalın başlık ve sağda nokta ile gösterilir.
- Uyarıya dokununca uyarı ve ona bağlı bildirim birlikte okundu işaretlenir. Okundu işaretleme başarısız olursa hata gösterilmez; kampanya ayrıntısı yine açılır.
- Kampanya artık doğrulanmış değilse (analist güvenli yaptıysa) ayrıntı açılmaz; `Bu kampanya artık doğrulanmış listede değil.` gösterilir.
- Gönderen tarafta uyarının durumu `Okundu` veya `Okunmadı` olarak görünür.

## 6. Hatalar

Hatalar Modül 05'teki `mapRpcError` ile çevrilir. Bu modülde eklenenler:

| Kod | Gösterilen mesaj |
|---|---|
| `invalid_code` | `Davet kodu geçersiz.` |
| `invite_used` | `Bu davet kodu daha önce kullanılmış.` |
| `invite_expired` | `Bu davet kodunun süresi dolmuş. Yakınından yeni bir kod iste.` |
| `own_invite` | `Kendi davet kodunu kullanamazsın.` |
| `already_linked` | `Bu kişiyle zaten bağlısın.` |
| `family_full` | `Bir ailede en fazla 5 aile üyesi olabilir.` |
| `invite_limit` | `Aynı anda en fazla 3 geçerli davet kodun olabilir. Kullanmadığın bir kodu sil.` |
| `has_family_members` | `Aile üyelerin olduğu için aile üyesi hesabına geçemezsin. Önce onları Ailem ekranından çıkar.` |
| `not_linked` | `Seçtiğin kişilerden biri artık aile üyen değil.` |

`rate_limited`, `not_found`, `not_allowed`, `invalid_input`, PostgreSQL kodları ve internet hatası önceki modüllerdeki gibi çevrilir.

## 7. Arayüz Metinleri

Bu modüldeki tüm sabit arayüz metinleri `AppStrings` sınıfına eklenir.
