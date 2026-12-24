# Modül 07 – Admin Paneli (base.md)

## 1. Amaç

Admin rolünün sistemi uygulama içinden yönetmesini sağlamak: kullanıcıların rollerini değiştirmek ve hesaplarını askıya almak, analistlerin güvenilir alan adı önerilerini onaylamak, tespit kurallarını, markaları, resmi alan adlarını ve kategorileri düzenlemek, yapılan tüm işlemleri denetim kaydından izlemek. Kural, marka ve alan adı değişiklikleri kural seti sürümünü artırır; kullanıcı cihazları yeni kuralları otomatik indirir (Modül 02).

## 2. Kapsam

Bu modülde yapılacaklar:

1. Admin ana sayfasına altı kart: Kullanıcılar, Alan adı önerileri, Tespit kuralları, Markalar ve resmi alan adları, Kategoriler, Denetim kayıtları.
2. Kullanıcı listesi (ad veya e-postayla arama, role göre filtre) ve kullanıcı ayrıntısı (rol değiştirme, hesabı askıya alma veya etkinleştirme).
3. Alan adı önerileri: bekleyen önerileri bir markaya bağlayarak onaylama veya reddetme.
4. Tespit kuralları: ad, açıklama, puan, etkinlik ve liste parametrelerini (anahtar kelimeler, alan adları, uzantılar) düzenleme.
5. Markalar: ekleme, düzenleme (ad, kategori, anahtar kelimeler, etkinlik) ve markanın resmi alan adlarını ekleme ve silme.
6. Kategoriler: ekleme ve düzenleme (ad, açıklama, etkinlik).
7. Denetim kayıtları: son 100 admin işlemi, tabloya göre filtre, değişen alanların ayrıntısı.
8. Beş veritabanı fonksiyonu ve iki tetikleyici (`007_admin.sql`, `logic.md` Bölüm 1).

## 3. Kapsam Dışı

- Kullanıcı silme. Hesaplar silinmez, askıya alınır.
- Kural ekleme veya silme. Kuralların kodları tespit motorunda tanımlıdır (Modül 02); admin yalnızca var olan kuralları düzenler. Kurallar kapatılarak devre dışı bırakılır.
- Marka ve kategori silme. Kampanyalar ve markalar bunlara bağlı olabilir; kapatılarak devre dışı bırakılır. Resmi alan adları silinebilir.
- `family_viewer` rolünün admin tarafından atanması veya değiştirilmesi. Bu rol aile davetiyle belirlenir (Modül 08); admin yalnızca bu hesapları askıya alabilir.
- Kampanya ve itiraz kararları. Bunlar analist ekranlarındadır (Modül 05); `/analyst` ekranları admin rolüne açık değildir.
- Bildirimlerin uygulamada gösterilmesi (Modül 09). Bu modül bildirim kaydını yalnızca oluşturur.

## 4. Kullanılan Veriler

| Veri | Kullanım |
|---|---|
| `profiles`, `user_roles`, `roles`, `cities`, `auth.users` (e-posta) | Kullanıcı listesi, ayrıntı, rol ve durum değişikliği |
| `trusted_domain_suggestions`, `brand_domains` | Öneri onayı; onaylanan alan adı resmi alan adı olur |
| `detection_rules` | Kural düzenleme |
| `brands`, `brand_domains`, `categories` | Marka, resmi alan adı ve kategori yönetimi |
| `rule_set_versions` | Ana sayfada güncel kural seti sürümü |
| `audit_logs` | Denetim kayıtları |
| `reports`, `appeals` | Kullanıcı ayrıntısında yalnızca sayılar |
| `notifications` | Rol değişikliği ve öneri sonucu bildirimleri (yalnızca ekleme) |

Yeni tablo veya kolon **eklenmez**. Yeni RLS politikası **eklenmez**; marka, kural, kategori ve alan adı yazmaları Adım 0'daki `*_admin_write` politikalarıyla yapılır.

## 5. Bu Modülde Oluşan Ekranlar

| Ekran | Route | Rol |
|---|---|---|
| Kullanıcılar | `/admin/users` | admin |
| Kullanıcı ayrıntısı | `/admin/user/:id` (`id` = kullanıcının `id` değeri) | admin |
| Alan adı önerileri | `/admin/suggestions` | admin |
| Tespit kuralları | `/admin/rules` | admin |
| Kural düzenle | `/admin/rule/:id` | admin |
| Markalar | `/admin/brands` | admin |
| Marka ekle / düzenle | `/admin/brand/:id` (`id` = `new` veya markanın `id` değeri) | admin |
| Kategoriler | `/admin/categories` | admin |
| Denetim kayıtları | `/admin/audit` | admin |

Bu modülden sonra uygulamadaki ekran sayısı **33**'tür. Kategori düzenleme penceresi, öneri onay penceresi ve denetim kaydı ayrıntısı (alt sayfa) ekran sayılmaz.

## 6. Önceki Adımlarda Değişecek Dosyalar

| Dosya | Değişiklik |
|---|---|
| `lib/screens/home/admin_home_screen.dart` | Altı kart (`screen.md` Bölüm 1) |
| `lib/core/router/app_router.dart` | Dokuz yeni route (`screen.md` Bölüm 12) |
| `lib/core/utils/rpc_error_mapper.dart` | Yeni hata kodları (`rule.md` Bölüm 7) |
| `lib/core/utils/validators.dart` | Yeni doğrulayıcılar (`logic.md` Bölüm 3.2) |
| `lib/core/constants/app_strings.dart` | Bu modülün metinleri |

## 7. Elle Yapılacaklar

1. Modül uygulandıktan sonra `supabase/migrations/007_admin.sql` dosyasının içeriği Supabase **SQL Editor**'de bir kez çalıştırılır.
2. Admin test hesabı: uygulamadan `admin@kulyutmaz.test` ile kayıt olunur, doğrulama kodu ekranından geri çıkılır ve SQL Editor'de sırayla çalıştırılır:

```sql
update auth.users set email_confirmed_at = now()
where email like '%@kulyutmaz.test' and email_confirmed_at is null;
```

```sql
update public.user_roles
set role_id = (select id from public.roles where code = 'admin')
where user_id = (select id from auth.users where email = 'admin@kulyutmaz.test');
```

Sonraki rol değişiklikleri uygulamadan yapılır.

## 8. Kabul Kriterleri

- `flutter analyze` hata ve uyarı vermez, `flutter test` tüm testleri geçer, `flutter build apk --debug` başarılı olur.
- **Ana sayfa:** `admin` hesabıyla giriş yapılınca Admin Paneli'nde altı kart görünür; alt yazılarda kullanıcı sayısı, bekleyen öneri sayısı (`1 öneri bekliyor`), kural seti sürümü, marka ve kategori sayısı yazar.
- **Kullanıcılar:** Liste tüm hesapları en yeniden eskiye gösterir. `analist` yazınca analist hesabı kalır; **Admin** çipiyle yalnızca admin hesapları kalır. `Işık` gibi Türkçe harfli adlar sadeleştirilmiş aramayla bulunur.
- **Rol:** Bir test kullanıcısının rolü **Analist** yapılınca o hesapla giriş yapıldığında Analist Paneli açılır; `notifications` tablosunda `role_changed` kaydı oluşur. Rol **Kullanıcı**'ya geri alınabilir.
- **Askıya alma:** Hesap askıya alınınca o hesapla giriş yapıldığında askıya alındı ekranı görünür; yeniden etkinleştirilince normal ana sayfa açılır.
- **Kendi hesabı:** Admin kendi ayrıntı ekranında rol ve durum denetimlerini görmez, açıklama metnini görür. Veritabanı da bu değişikliği reddeder (`cannot_change_self`).
- **Aile hesabı:** `family_viewer` hesabının ayrıntısında rol değiştirilemez, yalnızca hesap durumu değiştirilebilir.
- **Öneri ve marka:** Markalar ekranından `İnönü Üniversitesi` markası (`e-Devlet ve Kamu`, anahtar kelime `inönü`) eklenir. Alan adı önerileri ekranında `obs.inonu.edu.tr` önerisi bu markayla onaylanır; öneri **Sonuçlanan** sekmesine `Onaylandı` olarak geçer, markanın resmi alan adlarında görünür, analistin **Alan adı önerilerim** ekranında `Onaylandı` yazar.
- **Uçtan uca etki:** Kullanıcı uygulamayı yeniden açıp Demo İtiraz mesajını analiz ettiğinde puan **15 (Düşük risk)** olur ve `Resmi alan adı −30` kuralı görünür (önce 45 idi).
- **Kural:** `Aciliyet baskısı` kuralının anahtar kelimelerine `12 saat` eklenir. Kullanıcı uygulamayı yeniden açıp Demo B mesajını analiz ettiğinde `Aciliyet baskısı +10` görünür ve puan 80'den 90'a çıkar. Kural seti sürümü ana sayfada artmış görünür.
- **Kategori:** Yeni bir kategori eklenip açıklaması düzenlenebilir; kapatılan kategori marka formundaki seçeneklerde görünmez.
- **Denetim:** Denetim kayıtlarında yapılan işlemler (rol, marka, alan adı, kural, öneri) admin adıyla görünür; bir kayda dokununca değişen alanlar `eski → yeni` biçiminde listelenir.
- **Hatalar:** Var olan bir marka adıyla kayıt `Bu ad veya alan adı zaten kayıtlı.` gösterir. İnternet yokken listeler hata ve **Tekrar dene** gösterir.
- **Yetki:** `analyst` ve `user` hesapları `/admin` yollarına giremez; admin fonksiyonları admin olmayan hesaplara `not_allowed` döner (`authorization.md`).
