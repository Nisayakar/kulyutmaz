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
| `loginPassword(String? value)` | Boş olamaz (yalnızca giriş ekranında kullanılır) | `Şifre gerekli.` |
| `requiredSelection(Object? value)` | `null` olamaz | `Lütfen bir seçim yap.` |
| `resetCode(String? value)` | Yalnızca rakam, 6 hane. Şifre sıfırlama ve e-posta doğrulama ekranlarında kullanılır | `Kod 6 haneli olmalı.` |

Giriş ekranında şifre alanı `loginPassword` ile yalnızca boş olup olmadığına göre doğrulanır. Uzunluk ve içerik kuralları (`password`) yalnızca kayıt ve şifre sıfırlama ekranlarında uygulanır. Harf kontrolü Türkçe harfleri de kabul eder (`\p{L}`, unicode).

## 2. Hata Mesajları

Supabase kimlik doğrulama hataları (`AuthException`) `code` alanına göre aşağıdaki Türkçe mesajlara çevrilir. Eşleme `lib/core/utils/auth_error_mapper.dart` dosyasındaki `String mapAuthError(Object error)` fonksiyonuyla yapılır.

| Durum | Hata kodu | Mesaj |
|---|---|---|
| Yanlış e-posta veya şifre | `invalid_credentials` | `E-posta veya şifre hatalı.` |
| E-posta zaten kayıtlı | `user_already_exists`, `email_exists` | `Bu e-posta adresiyle zaten bir hesap var.` |
| Zayıf şifre | `weak_password` | `Şifre yeterince güçlü değil.` |
| Çok fazla istek | `over_email_send_rate_limit`, `over_request_rate_limit` | `Çok fazla deneme yapıldı. Lütfen biraz sonra tekrar dene.` |
| Kod hatalı veya süresi dolmuş | `otp_expired`, `invalid_otp` | `Kod hatalı veya süresi dolmuş.` |
| E-posta doğrulanmamış | `email_not_confirmed` | `E-posta adresin henüz doğrulanmadı.` |
| İnternet yok | `SocketException` veya `AuthRetryableFetchException` | `AppStrings.noInternet` |
| Diğer | – | `AppStrings.genericError` |

`AuthRepository.signIn`, `email_not_confirmed` hatasında `AppException` yerine onun alt sınıfı olan `EmailNotConfirmedException` fırlatır (`lib/core/errors/app_exception.dart` dosyasında, mesajı tablodaki metin). Giriş ekranı bu sınıfa bakarak kullanıcıyı e-posta doğrulama ekranına götürür (`logic.md` Bölüm 7.2).

## 3. Yardımcı Fonksiyonlar

| Dosya | Fonksiyon | Görevi |
|---|---|---|
| `lib/core/utils/error_message.dart` | `String errorMessage(Object? error)` | Hata `AppException` ise `message` alanını, değilse `AppStrings.genericError` döndürür. Ekranlar hata metnini her zaman bu fonksiyonla gösterir |
| `lib/core/utils/snack_bar_helper.dart` | `void showAppSnackBar(ScaffoldMessengerState messenger, String message)` | Önceki `SnackBar`'ı kapatıp yenisini gösterir. `ScaffoldMessengerState`, `await` öncesinde alınır |

## 4. Arayüz Kuralları

- Şifre alanlarında metni göster/gizle butonu bulunur (`Icons.visibility` / `Icons.visibility_off`).
- E-posta alanı `TextInputType.emailAddress` klavyesini kullanır, otomatik büyük harf ve otomatik düzeltme kapalıdır.
- Formlar gönderilirken buton devre dışı kalır ve içinde küçük bir yükleniyor göstergesi görünür (`pdd/rule.md` Bölüm 6.3).
- Çıkış işlemi her zaman onay penceresiyle yapılır.

## 5. Oturum Kuralları

- Oturum Supabase tarafından cihazda saklanır. Uygulama kapatılıp açıldığında kullanıcı yeniden giriş yapmak zorunda kalmaz.
- Kullanıcının rolü her açılışta ve her girişte veritabanından okunur. Son okunan rol yalnızca internetsiz açılış için cihazda saklanır ve veriye erişimi belirlemez (`ek-1-internetsiz-acilis.md`).
