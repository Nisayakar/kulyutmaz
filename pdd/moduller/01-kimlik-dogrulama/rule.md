# Modül 01 – Kimlik Doğrulama: Modül Kuralları (rule.md)

Bu kurallar `pdd/rule.md` dosyasına eklenir.

## 1. Form Doğrulama Kuralları

Doğrulama fonksiyonları `lib/core/utils/validators.dart` dosyasında, `Validators` sınıfının statik metotları olarak yazılır. Her metot, değer geçerliyse `null`, değilse Türkçe hata mesajı döndürür. Tüm metotlar değerin başındaki ve sonundaki boşlukları yok sayar (`trim`).

| Metot | Kural | Hata mesajı |
|---|---|---|
| `fullName(String? value)` | Boş olamaz | `Ad soyad gerekli.` |
| | 2–80 karakter | `Ad soyad 2 ile 80 karakter arasında olmalı.` |
| `email(String? value)` | Boş olamaz | `E-posta gerekli.` |
| | `^[^@\s]+@[^@\s]+\.[^@\s]+$` biçiminde | `Geçerli bir e-posta adresi gir.` |
| `password(String? value)` | Boş olamaz | `Şifre gerekli.` |
| | En az 8 karakter | `Şifre en az 8 karakter olmalı.` |
| | En az bir harf ve en az bir rakam | `Şifre en az bir harf ve bir rakam içermeli.` |
| `passwordConfirm(String? value, String password)` | `password` ile aynı | `Şifreler eşleşmiyor.` |
| `requiredSelection(Object? value)` | `null` olamaz | `Lütfen bir seçim yap.` |
| `resetCode(String? value)` | Yalnızca rakam, 6 hane | `Kod 6 haneli olmalı.` |

Giriş ekranında şifre alanı yalnızca boş olup olmadığına göre doğrulanır (`Şifre gerekli.`). Uzunluk ve içerik kuralları yalnızca kayıt ve şifre sıfırlama ekranlarında uygulanır.

## 2. Hata Mesajları

Supabase kimlik doğrulama hataları (`AuthException`) `code` alanına göre aşağıdaki Türkçe mesajlara çevrilir. Eşleme `lib/core/utils/auth_error_mapper.dart` dosyasındaki `String mapAuthError(Object error)` fonksiyonuyla yapılır.

| Durum | Hata kodu | Mesaj |
|---|---|---|
| Yanlış e-posta veya şifre | `invalid_credentials` | `E-posta veya şifre hatalı.` |
| E-posta zaten kayıtlı | `user_already_exists`, `email_exists` | `Bu e-posta adresiyle zaten bir hesap var.` |
| Zayıf şifre | `weak_password` | `Şifre yeterince güçlü değil.` |
| Çok fazla istek | `over_email_send_rate_limit`, `over_request_rate_limit` | `Çok fazla deneme yapıldı. Lütfen biraz sonra tekrar dene.` |
| Kod hatalı veya süresi dolmuş | `otp_expired`, `invalid_otp` | `Kod hatalı veya süresi dolmuş.` |
| İnternet yok | `SocketException` | `AppStrings.noInternet` |
| Diğer | – | `AppStrings.genericError` |

## 3. Arayüz Kuralları

- Şifre alanlarında metni göster/gizle butonu bulunur (`Icons.visibility` / `Icons.visibility_off`).
- E-posta alanı `TextInputType.emailAddress` klavyesini kullanır, otomatik büyük harf ve otomatik düzeltme kapalıdır.
- Formlar gönderilirken buton devre dışı kalır ve içinde küçük bir yükleniyor göstergesi görünür (`pdd/rule.md` Bölüm 6.3).
- Çıkış işlemi her zaman onay penceresiyle yapılır.

## 4. Oturum Kuralları

- Oturum Supabase tarafından cihazda saklanır. Uygulama kapatılıp açıldığında kullanıcı yeniden giriş yapmak zorunda kalmaz.
- Kullanıcının rolü her açılışta ve her girişte veritabanından okunur. Rol bilgisi cihazda saklanmaz.
