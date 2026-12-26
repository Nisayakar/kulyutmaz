# Modül 09 – Profil ve Bildirimler (base.md)

## 1. Amaç

Önceki modüllerde oluşan uygulama içi bildirimlerin (ihbar sonucu, itiraz sonucu, aile uyarısı, rol değişikliği, alan adı önerisi sonucu) listelenmesini ve **yeni bir bildirim oluştuğu anda telefonun bildirim çubuğunda gösterilmesini** sağlamak. Ayrıca her rolün kendi profilini düzenleyebileceği, şifresini değiştirebileceği ve uygulama ayarlarını (tema, SMS uyarı eşiği, telefon bildirimleri, "Korumayı güçlendir") yönetebileceği ekranları eklemek.

## 2. Kapsam

Bu modülde yapılacaklar:

1. **Bildirimler** ekranı (tüm roller): bildirimleri listeleme, okundu işaretleme, tümünü okundu yapma ve bildirime göre ilgili ekrana gitme.
2. Ana sayfaların üst çubuğuna okunmamış sayısını gösteren **zil** düğmesi ve **profil** düğmesi (tüm roller, `RoleHomeScaffold`).
3. **Gerçek zamanlı bildirim:** Supabase Realtime ile `notifications` tablosuna gelen yeni kayıt uygulamaya anında ulaşır; ayar açıksa telefonun bildirim çubuğunda yerel bildirim olarak gösterilir. Rol değiştiyse uygulama yeni ana sayfaya kendiliğinden geçer.
4. **Profil** ekranı (tüm roller): ad, e-posta, rol ve şehir; ad soyad ve şehrin düzenlenmesi.
5. **Şifre değiştir** ekranı (tüm roller): mevcut şifre doğrulanarak yeni şifre belirlenir.
6. **Ayarlar** ekranı (tüm roller): tema (sistem / açık / koyu), telefon bildirimleri açık/kapalı, SMS uyarı eşiği (yalnızca `user`), **Korumayı güçlendir** (yalnızca `user` ve `family_viewer`).
7. `009_notifications.sql`: `notifications` tablosunun Realtime yayınına eklenmesi (`logic.md` Bölüm 1).

## 3. Kapsam Dışı

- Uygulama tamamen kapalıyken (Android süreci sonlandırdığında) bildirim gelmesi. Bunun için Firebase Cloud Messaging gibi bir push servisi gerekir; `pdd/base.md` Bölüm 7'de kapsam dışıdır. Uygulama açıkken veya arka plandayken bildirim gelir; kapalıyken oluşan bildirimler açılışta zil düğmesinin sayısında ve Bildirimler ekranında görünür.
- Telefon bildirimine dokununca belirli bir ekranın açılması. Dokunmak uygulamayı açar; bildirimler zil düğmesinden açılır.
- Bildirim silme. Bildirimler yalnızca okundu işaretlenir (`notifications` tablosunda yalnızca `is_read` güncellenebilir).
- E-posta adresinin değiştirilmesi ve hesabın silinmesi. Bu işlemler Supabase panelinden yapılır.
- Uygulama dilinin değiştirilmesi (uygulama yalnızca Türkçedir).

## 4. Kullanılan Veriler

| Veri | Kullanım |
|---|---|
| `notifications` | Listeleme, okunmamış sayısı, okundu işaretleme (RLS ile, doğrudan tabloya); yeni kayıtların Realtime ile dinlenmesi |
| `profiles`, `cities` | Profil okuma ve `full_name`, `city_id` güncelleme (Adım 0'daki `grant update (full_name, city_id)`) |
| Supabase Auth | E-posta adresi; mevcut şifrenin doğrulanması ve yeni şifre |
| `SharedPreferences` (cihaz) | Tema, telefon bildirimleri ayarı, SMS uyarı eşiği, bildirim izninin bir kez sorulduğu bilgisi |

Yeni tablo, kolon veya RLS politikası **eklenmez**. Yeni veritabanı fonksiyonu yoktur; bildirimler doğrudan tabloya RLS ile okunur ve güncellenir.

## 5. Bu Modülde Oluşan Ekranlar

| Ekran | Route | Rol |
|---|---|---|
| Bildirimler | `{ana yol}/notifications` | Tüm roller |
| Profil | `{ana yol}/profile` | Tüm roller |
| Şifre değiştir | `{ana yol}/profile/password` | Tüm roller |
| Ayarlar | `{ana yol}/settings` | Tüm roller |

`{ana yol}` rolün ana sayfa yoludur: `/home`, `/analyst`, `/admin`, `/family`. Her ekran dört route'ta aynı sınıfla açılır ve tek ekran sayılır. Bu modülden sonra uygulamadaki ekran sayısı **41**'dir.

## 6. Önceki Adımlarda Değişecek Dosyalar

| Dosya | Değişiklik |
|---|---|
| `lib/widgets/role_home_scaffold.dart` | Üst çubuğa zil ve profil düğmeleri (`screen.md` Bölüm 1) |
| `lib/app.dart` | Tema seçiminin uygulanması ve Realtime dinleyicisinin başlatılması (`logic.md` Bölüm 8) |
| `lib/main.dart` | Kayıtlı temanın uygulama açılmadan okunması (`logic.md` Bölüm 8) |
| `lib/services/sms_settings_store.dart` | SMS uyarı eşiğinin okunması ve kaydedilmesi (`logic.md` Bölüm 5.2) |
| `lib/services/sms_processor.dart` | Sabit eşik yerine kayıtlı eşik (`logic.md` Bölüm 5.2) |
| `lib/services/risk_notification_service.dart` | Hesap bildirimlerini gösteren yeni metot ve kanal (`logic.md` Bölüm 6) |
| `lib/services/permission_service.dart` | Pil kısıtlaması ve bildirim izni metotları (`logic.md` Bölüm 7) |
| `lib/core/constants/risk_constants.dart` | Eşik seçenekleri (`rule.md` Bölüm 4) |
| `android/app/src/main/AndroidManifest.xml` | `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` izni (`logic.md` Bölüm 7) |
| `lib/core/router/app_router.dart` | On altı yeni route (`screen.md` Bölüm 7) |
| `lib/core/constants/app_strings.dart` | Bu modülün metinleri |

`pdd/tasarim.md` Bölüm 6'daki `themeMode` cümlesi bu modülle birlikte güncellenmiştir; `pdd/` klasöründe ayrıca değişiklik yapılmaz.

## 7. Elle Yapılacaklar

1. Modül uygulandıktan sonra `supabase/migrations/009_notifications.sql` dosyasının içeriği Supabase **SQL Editor**'de bir kez çalıştırılır. İkinci kez çalıştırmak zarar vermez.
2. Supabase panelinde **Authentication → Providers → Email** altında **Secure password change** kapalı olmalıdır (varsayılan). Açıksa şifre değiştirme e-postayla ek doğrulama ister ve bu modüldeki akış çalışmaz.
3. Gerçek zamanlı bildirimi tek telefonla denemek için alıcı hesap telefonda açıkken SQL Editor'den bir bildirim eklenir:

```sql
insert into public.notifications (user_id, type, title, body)
select id, 'family_alert', 'Deneme bildirimi', 'Gerçek zamanlı bildirim çalışıyor.'
from public.profiles where full_name = 'Huri Kavurga';
```

## 8. Kabul Kriterleri

- `flutter analyze` hata ve uyarı vermez, `flutter test` tüm testleri geçer, `flutter build apk --debug` başarılı olur.
- **Üst çubuk:** Dört rolün ana sayfasında çıkış düğmesinin solunda zil ve profil düğmeleri görünür. Okunmamış bildirim varsa zilin üstünde sayı görünür (99'dan fazlaysa `99+`); yoksa sayı görünmez.
- **Bildirimler:** Elif Kavurga ile zile basınca önceki modüllerde oluşan bildirimler (ör. `İhbarın doğrulandı`, `İtirazın kabul edildi`) en yeniden eskiye listelenir. Okunmamışlar kalın ve noktalıdır. `İhbarın doğrulandı` bildirimine dokununca bildirim okundu olur ve **İhbarlarım** açılır; `İtirazın kabul edildi`'ye dokununca **İtirazlar** sekmesi açılır. **Tümünü okundu yap** sonrası `Tüm bildirimler okundu olarak işaretlendi.` görünür ve zilin sayısı kalkar.
- **Diğer roller:** Analist hesabında `Alan adı önerin onaylandı` bildirimine dokununca **Önerilerim** açılır. Huri Kavurga hesabında aile uyarısı bildirimine dokununca **Gelen uyarılar** açılır. Kullanıcı2 hesabında `Rolün değişti` bildirimi okundu olur, başka ekran açılmaz.
- **Gerçek zamanlı:** Huri Kavurga ile uygulama açıkken Elif başka bir cihazdan uyarı gönderdiğinde (veya `base.md` Bölüm 7'deki SQL çalıştırıldığında) birkaç saniye içinde telefonun bildirim çubuğunda bildirim çıkar ve zilin sayısı artar. Uygulama arka plandayken de bildirim çıkar. **Ayarlar**'da telefon bildirimleri kapatılınca bildirim çubuğunda bildirim çıkmaz ama zilin sayısı yine artar.
- **Rol değişikliği:** Kullanıcı2 uygulamada açıkken admin onu `Analist` yapınca, uygulama yeniden açılmadan birkaç saniye içinde Analist Paneli'ne geçer.
- **Bildirim izni:** Daha önce bildirim izni istenmemiş bir hesapla (ör. Huri) girişte bildirim izni bir kez sorulur; reddedilirse bir daha sorulmaz.
- **Profil:** Profil ekranında ad, e-posta, rol ve şehir görünür. Ad `Huri Kavurga` → `Huri Ana Kavurga` yapılıp kaydedilince `Profil kaydedildi.` görünür ve ana sayfanın karşılama kartında yeni ad yazar. Ad 1 karakter yapılırsa form hatası gösterir.
- **Şifre değiştir:** Yanlış mevcut şifreyle `Mevcut şifren hatalı.` görünür. Doğru mevcut şifre ve kurallara uyan yeni şifreyle `Şifren değiştirildi.` görünür; çıkış yapılıp yeni şifreyle giriş yapılabilir, eski şifreyle giriş yapılamaz.
- **Tema:** Ayarlar'da **Koyu** seçilince uygulama hemen koyu temaya geçer; uygulama tamamen kapatılıp açılınca koyu kalır. **Sistem** seçilince telefonun ayarını izler.
- **SMS uyarı eşiği:** Yalnızca `user` hesabında görünür. Eşik **Yalnızca yüksek risk (70+)** yapılınca, otomatik SMS koruması açıkken gelen 60–69 puanlık bir SMS için telefon bildirimi çıkmaz ama analiz **Son analizler**'de görünür. Örnek mesaj: `PTT: Kargonuz teslim edilemedi. Bugün son gün, adresinizi güncelleyin: https://bit.ly/ptt-adres` (beklenen puan 65; önce **Mesaj analiz et** ile puanı kontrol edilir). **Önerilen (60+)**'a dönünce yine çıkar.
- **Korumayı güçlendir:** `user` ve `family_viewer` hesaplarında görünür; `analyst` ve `admin`'de görünmez. **Pil kısıtlamasını kaldır** telefonun izin penceresini açar; izin verilince satırda `Kaldırıldı` yazar. **Otomatik başlatmayı aç** uygulamanın telefon ayarları sayfasını açar.
- **Durumlar:** İnternet yokken Bildirimler ekranı hata ve **Tekrar dene** gösterir. Profil ekranı, bu oturumda daha önce yüklenmiş profil ve şehir bilgisini gösterir; **Kaydet** internet hatası verir. Ayarlar ekranı internetsiz de çalışır.
- **Yetki:** Bir hesap başka bir hesabın bildirimlerini göremez ve okundu işaretleyemez; Realtime yalnızca kendi bildirimlerini iletir (`authorization.md`).
