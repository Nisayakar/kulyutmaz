# Modül 07 – Admin Paneli: Kurallar (rule.md)

Bu dosyadaki kurallar `pdd/rule.md` dosyasına ek olarak bu modülde geçerlidir.

## 1. Rol ve Hesap Durumu

- Admin bir kullanıcının rolünü yalnızca `user`, `analyst` ve `admin` arasında değiştirebilir.
- `family_viewer` rolündeki hesabın rolü değiştirilemez (`family_role_locked`); bu hesap yalnızca askıya alınabilir veya etkinleştirilebilir.
- Admin **kendi** rolünü ve hesap durumunu değiştiremez (`cannot_change_self`). Bu kural hem fonksiyonlarda hem `user_roles` tablosundaki tetikleyicide uygulanır. Böylece sistemde her zaman en az bir etkin admin kalır.
- Rol değişince `assigned_by` (işlemi yapan admin) ve `assigned_at` güncellenir ve kullanıcıya `role_changed` bildirimi yazılır. Askıya alma ve etkinleştirmede bildirim yazılmaz (askıdaki hesap bildirim okuyamaz).
- Aynı rol veya aynı durum yeniden seçilirse hiçbir şey değişmez (`changed: false`), bildirim yazılmaz.
- Rol ve durum değişiklikleri onay penceresinden sonra gönderilir.
- Askıya alınan hesap, bir sonraki ekran geçişinde veya uygulama açılışında askıya alındı ekranına yönlendirilir (Modül 01). Rolü değişen kullanıcı yeni ana sayfasını uygulamayı yeniden açınca görür.

## 2. Kullanıcı Listesi

- Liste en yeni kayıttan eskiye sıralanır ve en fazla **50** kullanıcı gösterilir. 50 sonuç geldiyse liste altında aramayı daraltma notu görünür.
- Arama metni `foldText` ile sadeleştirilir; 2 karakterden kısaysa arama yapılmaz, 100 karakterden uzunsa kesilir (Modül 06 ile aynı kural). Yazmayı bıraktıktan **400 ms** sonra uygulanır.
- Sunucuda arama ad (aynı şekilde sadeleştirilerek) veya e-posta içinde yapılır.
- Rol filtresi: `Tümü`, `Kullanıcı`, `Analist`, `Admin`, `Aile Üyesi`.
- E-posta yalnızca admin fonksiyonlarıyla okunur; uygulamada başka hiçbir rolde e-posta listesi yoktur.

## 3. Alan Adı Önerileri

- Bir öneri onaylanırken **marka seçmek zorunludur**. Öneride marka varsa seçili gelir. Marka yoksa admin önce Markalar ekranından markayı ekler.
- Onayda alan adı seçilen markanın resmi alan adı olarak `brand_domains` tablosuna eklenir. Alan adı zaten aynı markaya kayıtlıysa yeniden eklenmez; başka bir markaya kayıtlıysa onay reddedilir (`domain_taken`).
- Onay ve ret, öneren analiste `suggestion_result` bildirimi yazar.
- Sonuçlanmış öneri yeniden karara bağlanamaz (`already_resolved`).
- **Bekleyen** sekmesi en eski öneriden yeniye (en fazla 100), **Sonuçlanan** sekmesi en son karardan eskiye (en fazla 50) sıralanır.
- Aynı anda tek karar gönderilir: bir öneri için işlem sürerken tüm kartların **Onayla** ve **Reddet** düğmeleri devre dışıdır.

## 4. Kurallar, Markalar ve Kategoriler

- Yazmalar doğrudan tablolara yapılır; yetkiyi `*_admin_write` RLS politikaları sağlar. Her güncelleme `select('id')` ile yapılır; satır dönmezse (kayıt yok veya yetki yok) `Kayıt bulunamadı.` hatası gösterilir.
- Kural, marka veya resmi alan adı kaydedilince veritabanı kural seti sürümünü bir artırır (Modül 02 tetikleyicisi). Kullanıcı cihazları yeni kural setini uygulama açılışında indirir. Kaydetme sonrası mesaj bunu belirtir: `Kaydedildi. Kullanıcılar yeni kuralları uygulamayı açınca alır.`
- Kategori değişiklikleri kural setini etkilemez.
- **Kural:** kod değiştirilemez. Düzenlenebilenler: ad (2–60 karakter), açıklama (10–300), puan (−100 ile 100 arası tam sayı), etkinlik ve değeri metin listesi olan parametreler. Diğer parametreler olduğu gibi korunur.
- **Marka:** ad (2–60, benzersiz), kategori (zorunlu; seçenekler etkin kategoriler ve markanın mevcut kategorisi), en az 1 en fazla 20 anahtar kelime, etkinlik.
- **Resmi alan adı:** baştaki ve sondaki boşluklar silinip `toLowerCase()` ile küçültülür (Türkçe kural kullanılmaz), Modül 05'teki `Validators.domain` kuralına uyar, benzersizdir. Silme onay penceresinden sonra yapılır.
- **Kategori:** ad (2–40, benzersiz), açıklama (isteğe bağlı, en fazla 200), etkinlik. Kapalı kategori yeni marka formunda seçilemez.

## 5. Liste Öğeleri (anahtar kelime, alan adı, uzantı)

- Her öğe baştaki ve sondaki boşluklardan arındırılır ve küçük harfe çevrilir. **Anahtar kelimeler** Türkçe kurallarına göre küçültülür (`İ` → `i`, `I` → `ı`; `İnönü` → `inönü`). **Alan adı ve uzantılar** Türkçe kural kullanılmadan, yalnızca ASCII olarak küçültülür (`BIT.LY` → `bit.ly`, `INONU.EDU.TR` → `inonu.edu.tr`); aksi halde `I` harfi `ı` olur ve alan adı hiçbir linkle eşleşmez.
- Anahtar kelime 2–40 karakterdir ve iç boşluk içerebilir (`son gün`).
- Alan adı (`domains`) ve uzantı (`tlds`) öğeleri boşluk içeremez; baştaki `.` silinir (`.xyz` → `xyz`). Alan adı en az bir nokta içerir; uzantı yalnızca harf ve rakamdır. Uzunluk 2–60.
- Aynı öğe bir listede iki kez bulunamaz. Bir listede en fazla 200 öğe olur.
- Geçersiz öğe eklenmez; alanın altında hata metni gösterilir.

## 6. Denetim Kayıtları

- Kayıtları veritabanı tetikleyicileri yazar: `user_roles`, `detection_rules`, `brands`, `brand_domains`, `categories` ve bu modülle `trusted_domain_suggestions` (güncelleme).
- Ekran son **100** kaydı en yeniden eskiye gösterir; tabloya göre filtrelenebilir.
- İşlemi yapan admin adıyla gösterilir. `actor_id` boşsa (SQL Editor'den yapılan işlem) `Sistem` yazar.
- Ayrıntıda yalnızca anlamlı alanlar listelenir; `id`, `created_at`, `updated_at`, `assigned_at`, `assigned_by`, `reviewed_at`, `reviewed_by`, `user_id` gösterilmez. Güncellemede yalnızca değişen alanlar, eklemede yeni değerler, silmede eski değerler görünür.
- `role_id` değerleri rol adıyla gösterilir (`roles` tablosundan).

## 7. Hatalar

Hatalar Modül 05'teki `mapRpcError` ile çevrilir. Bu modülde eklenenler:

| Kod | Gösterilen mesaj |
|---|---|
| `cannot_change_self` | `Kendi hesabının rolünü veya durumunu değiştiremezsin.` |
| `family_role_locked` | `Aile üyesi hesabının rolü aile bağlantısıyla belirlenir.` |
| `brand_required` | `Onaylamak için bir marka seç.` |
| `domain_taken` | `Bu alan adı başka bir markaya kayıtlı.` |
| PostgreSQL `23505` (benzersizlik) | `Bu ad veya alan adı zaten kayıtlı.` |
| PostgreSQL `23503` (bağlı kayıt) | `Bu kayıt başka kayıtlarda kullanıldığı için değiştirilemez.` |
| PostgreSQL `42501` (yetki / RLS) | `Bu işlem için yetkin yok.` |

`not_found`, `already_resolved`, `not_allowed`, `invalid_input` ve internet hatası Modül 05 ve 06'daki gibi çevrilir.

## 8. Arayüz Metinleri

Bu modüldeki tüm sabit arayüz metinleri `AppStrings` sınıfına eklenir.
