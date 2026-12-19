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
