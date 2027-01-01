# Modül 09 – Profil ve Bildirimler: Kurallar (rule.md)

Bu dosyadaki kurallar `pdd/rule.md` dosyasına ek olarak bu modülde geçerlidir.

## 1. Bildirim Listesi

- Bildirimler en yeniden eskiye, en fazla **50** kayıt olarak listelenir.
- Okunmamış bildirim kalın başlık ve sağda nokta ile gösterilir.
- Bildirime dokununca önce okundu işaretlenir (hata gösterilmez), sonra türüne ve kullanıcının rolüne göre ilgili ekran açılır:

| Tür (`type`) | Rol | Açılan ekran |
|---|---|---|
| `report_result` | `user` | `/home/reports` |
| `appeal_result` | `user` | `/home/reports?tab=appeals` |
| `family_alert` | `family_viewer` | `/family/alerts` |
| `suggestion_result` | `analyst` | `/analyst/suggestions` |
| `role_changed` | Hepsi | Hiçbiri (rol zaten değişmiştir) |

  Tür rolle eşleşmiyorsa (ör. aile üyesine geçmiş bir hesabın eski ihbar bildirimi) bildirim yalnızca okundu işaretlenir.
- **Tümünü okundu yap** düğmesi yalnızca okunmamış bildirim varken görünür.
- Bildirim silinmez.

## 2. Zil Düğmesi

- Okunmamış bildirim sayısı zilin üstünde rozet olarak gösterilir. `0` ise rozet görünmez; `99`'dan büyükse `99+` yazar.
- Sayı; ana sayfa açılırken, Bildirimler ekranından dönülünce, Realtime ile yeni bildirim gelince ve uygulama ön plana dönünce yenilenir.

## 3. Gerçek Zamanlı Bildirim

- Giriş yapmış her hesap, kendi `user_id`'sine ait `notifications` eklemelerini Supabase Realtime ile dinler. Çıkış yapılınca dinleme durur; başka hesapla girilince o hesap için yeniden başlar.
- Yeni bildirim gelince:
  1. Bildirim listesi ve okunmamış sayısı yenilenir.
  2. Tür `role_changed` ise kullanıcının rolü yeniden okunur; yönlendirici kullanıcıyı yeni rolün ana sayfasına götürür.
  3. Tür `family_alert` ise aile uyarıları ve okunmamış uyarı sayısı da yenilenir (Modül 08).
  4. **Telefon bildirimleri** ayarı açıksa, bildirimin başlığı ve metniyle telefonun bildirim çubuğunda yerel bildirim gösterilir (kanal `Hesap bildirimleri`). Uygulama ön planda olsa da gösterilir.
- Uygulama tamamen kapalıyken aynı bildirim Firebase Cloud Messaging ile gelir ve uygulama tarafından gösterilir; yalnızca bu telefonda giriş yapmış hesaba aitse ve **Telefon bildirimleri** açıksa. Realtime ve FCM aynı bildirimi getirirse telefonda tek bildirim görünür (`logic.md` Bölüm 12).
- Telefon bildirimine dokununca uygulama açılır; belirli bir ekran açılmaz.
- Telefon bildirimleri ayarı varsayılan olarak **açıktır**.
- Android 13 ve sonrasında bildirim izni gerekir. Telefon bildirimleri açıkken izin daha önce hiç sorulmamışsa, giriş yapıldıktan sonra **bir kez** sorulur. Reddedilirse bir daha otomatik sorulmaz; kullanıcı Ayarlar ekranında telefon bildirimlerini kapatıp açarak izni yeniden isteyebilir.

## 4. Ayarlar

| Ayar | Seçenekler | Varsayılan | Kimde görünür |
|---|---|---|---|
| Tema | Sistem, Açık, Koyu | Sistem | Herkes |
| Telefon bildirimleri | Açık / Kapalı | Açık | Herkes |
| SMS uyarı eşiği | Orta ve yüksek risk (40+), Önerilen (60+), Yalnızca yüksek risk (70+) | Önerilen (60+) | Yalnızca `user` |
| Korumayı güçlendir | Pil kısıtlamasını kaldır, Otomatik başlatmayı aç | — | `user` ve `family_viewer` |

- Ayarlar telefonda (`SharedPreferences`) tutulur ve hesaba bağlı değildir; aynı telefonda başka hesapla girilse de geçerlidir. Çıkış yapınca silinmez.
- Seçilen tema hemen uygulanır ve uygulama yeniden açıldığında korunur.
- SMS uyarı eşiği, otomatik SMS korumasının **telefon bildirimi** göstereceği en düşük risk puanıdır. Analiz her durumda yapılır ve Son analizler'e eklenir; eşik yalnızca bildirimi etkiler. Eşik, uygulama kapalıyken arka planda işlenen SMS'lerde de geçerlidir.
- Eşik seçenekleri `lib/core/constants/risk_constants.dart` içinde tanımlıdır: `notificationThresholdOptions = [40, 60, 70]`; varsayılan `notificationThreshold = 60` (Modül 03'teki sabit) olarak kalır. Kayıtlı değer bu üçünden biri değilse varsayılan kullanılır.
- **Korumayı güçlendir:** Android'in pil tasarrufu ve bazı markaların (Xiaomi, Redmi, Oppo, Vivo, Huawei) otomatik başlatma kısıtlaması uygulamayı arka planda kapatabilir; bu da SMS uyarılarını ve gerçek zamanlı bildirimleri geciktirir. Pil kısıtlaması uygulamadan kaldırılabilir; otomatik başlatma telefona ait bir ayardır, uygulama yalnızca ayar sayfasını açar ve ne yapılacağını yazar.

## 5. Profil

- Ad soyad Modül 01'deki kurala uyar (`Validators.fullName`: 2–80 karakter). Şehir listeden seçilir ve zorunludur.
- E-posta ve rol değiştirilemez; yalnızca gösterilir.
- Kaydedince karşılama kartındaki ad ve şehir hemen güncellenir.

## 6. Şifre Değiştirme

- Mevcut şifre, yeni şifre ve yeni şifre tekrarı istenir. Yeni şifre Modül 01'deki kurala uyar (`Validators.password`: en az 8 karakter, en az bir harf ve bir rakam); tekrar eşleşmelidir (`Validators.passwordConfirm`).
- Önce mevcut şifre, oturumdaki e-postayla giriş yapılarak doğrulanır. Doğrulanamazsa `Mevcut şifren hatalı.` gösterilir ve şifre değiştirilmez.
- Yeni şifre mevcut şifreyle aynıysa `Yeni şifren mevcut şifrenle aynı olamaz.` gösterilir.
- Başarılı olunca oturum açık kalır ve `Şifren değiştirildi.` gösterilir.
- İnternet hatası ve diğer hatalar Modül 01'deki `mapAuthError` ile çevrilir.

## 7. Arayüz Metinleri

Bu modüldeki tüm sabit arayüz metinleri `AppStrings` sınıfına eklenir.
