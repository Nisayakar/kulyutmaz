# Modül 01 – Kimlik Doğrulama (base.md)

## 1. Amaç

Kullanıcıların uygulamaya kayıt olmasını, giriş ve çıkış yapmasını, şifresini sıfırlamasını ve giriş yaptıktan sonra **rolüne göre** kendi ana sayfasına yönlendirilmesini sağlamak.

## 2. Kapsam

Bu modülde yapılacaklar:

1. Açılış ekranı: oturum ve rol bilgisi okunurken gösterilir, ardından kullanıcı doğru ekrana yönlendirilir.
2. Giriş: e-posta ve şifre ile.
3. Kayıt: ad soyad, e-posta, şehir ve şifre ile. Kayıt olan kullanıcı `user` rolünü alır (veritabanındaki `handle_new_user` tetikleyicisi). Hesap, e-postaya gönderilen 6 haneli kodla doğrulanmadan kullanılamaz.
4. Şifre sıfırlama: e-postaya gönderilen doğrulama koduyla yeni şifre belirleme.
5. Çıkış.
6. Rol bazlı yönlendirme: her rol yalnızca kendi ana sayfasına ve izin verilen ekranlara erişir.
7. Askıya alınmış hesap ekranı (`user_roles.is_active = false`).
8. Her rol için ana sayfa. Bu modülde ana sayfalar yalnızca karşılama kartı ve çıkış butonu içerir; içerikleri sonraki modüllerde eklenir.

## 3. Kapsam Dışı

- Davet koduyla aile üyesi kaydı (Modül 08)
- Profil düzenleme ve ayarlar (Modül 09)
- Rol atama (Modül 07)
- Sosyal medya hesabıyla giriş, telefon numarasıyla giriş, iki adımlı doğrulama

## 4. Kullanılan Tablolar

| Tablo | Kullanım |
|---|---|
| `cities` | Kayıt formundaki şehir listesi |
| `profiles` | Ana sayfadaki karşılama kartında ad ve şehir |
| `user_roles`, `roles` | Kullanıcının rolü ve hesabının aktif olup olmadığı |

## 5. Bu Modülde Oluşan Ekranlar

| Ekran | Route |
|---|---|
| Açılış | `/` |
| Giriş | `/login` |
| Kayıt | `/register` |
| E-posta doğrulama | `/verify-email` |
| Şifre sıfırlama | `/forgot-password` |
| Kullanıcı ana sayfası | `/home` |
| Analist ana sayfası | `/analyst` |
| Admin ana sayfası | `/admin` |
| Aile üyesi ana sayfası | `/family` |
| Hesap askıya alındı | `/suspended` |

Ekranların ayrıntıları `screen.md`, iş kuralları `logic.md`, erişim kuralları `authorization.md`, modüle özel kurallar `rule.md` dosyasındadır.

## 6. Önceki Adımda Değişecek Dosyalar

Adım 0'daki geçici başlangıç ekranı bu modülde kaldırılır:

- `lib/screens/startup/startup_screen.dart` silinir.
- `lib/repositories/health_repository.dart` silinir.
- `lib/providers/connection_provider.dart` silinir. İçindeki `supabaseClientProvider`, `lib/providers/supabase_provider.dart` dosyasına taşınır.
- `AppStrings` içindeki `checkingConnection` ve `connectionOk` sabitleri silinir.

## 7. Güvenlik Kararları

Bu kararlar Supabase Auth'un davranışıdır; uygulama kodu bunları yeniden yazmaz, yalnızca bunlara uyar.

| Konu | Karar |
|---|---|
| Kimlik doğrulama sağlayıcısı | Supabase Auth (`supabase_flutter` 2.18.5 içindeki `gotrue`). Kendi giriş sunucumuz ya da şifre tablomuz yoktur |
| Giriş yöntemi | E-posta ve şifre. Sosyal hesap, telefon ve iki adımlı doğrulama (MFA) yoktur (Bölüm 3); hesabın sahibi kayıtta e-postaya giden 6 haneli kodla doğrulanır |
| Neden iki adımlı doğrulama yok | Supabase ikinci adım olarak yalnızca doğrulayıcı uygulama (TOTP) ve SMS kodunu destekler; SMS ücretli bir sağlayıcı ister. Uygulamanın hedef kitlesi (ve aile üyesi olarak yaşça büyük yakınlar) için ayrı bir doğrulayıcı uygulama kurmak girişi zorlaştırır. Hesapta para ya da ödeme bilgisi yoktur; SMS içerikleri sunucuya yalnızca maskelenerek ve kullanıcı istediğinde gider. Admin ve analist gibi yetkili hesaplar için TOTP ile iki adımlı doğrulama, `pdd/degisiklikler/` sürecindeki ilk geliştirme adayıdır (`supabase_flutter` `auth.mfa` metotları yeni paket gerektirmez) |
| Şifrenin saklanması | Şifre uygulamada, cihazda ve `public` şemasındaki hiçbir tabloda tutulmaz. Supabase, şifreyi `auth.users` tablosunda **bcrypt** özeti (hash) olarak saklar |
| Şifre kuralı | En az 8 karakter, en az bir harf ve bir rakam (`rule.md` Bölüm 1) |
| Oturum | Girişte Supabase bir **JWT erişim anahtarı** (varsayılan ömrü 1 saat) ve bir **yenileme anahtarı** verir. `supabase_flutter` oturumu cihazda saklar ve erişim anahtarını kendiliğinden yeniler; uygulama token'ı elle okumaz ya da saklamaz |
| Veritabanında kimlik | Her istek bu JWT ile gider; RLS politikaları kullanıcıyı `auth.uid()` ile tanır (`pdd/veritabani.md` Bölüm 4–5) |
| Anahtarlar | Uygulamada yalnızca `anon` anahtarı bulunur (`.env`); `service_role` hiçbir dosyada yer almaz (`pdd/rule.md` Bölüm 8) |
| Kod gelmezse | Doğrulama ve şifre sıfırlama ekranlarında 60 saniye sonra açılan **Kodu tekrar gönder** düğmesi ve spam klasörü uyarısı (`screen.md`); çok fazla istekte Türkçe hız sınırı mesajı (`rule.md` Bölüm 2) |
| Çıkış | Oturumla birlikte cihazdaki kişisel veriler de silinir, internet yokken de (`logic.md` Bölüm 9.11) |

