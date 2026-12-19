# Modül 01 – Kimlik Doğrulama: Ekranlar (screen.md)

Tüm ekranlar `lib/screens/auth/` (giriş öncesi ekranlar) ve `lib/screens/home/` (rol ana sayfaları) klasörlerindedir. Genel arayüz kuralları `pdd/rule.md` Bölüm 6'dadır.

## 0. Ortak Widget'lar (`lib/widgets/`)

Bu modülde aşağıdaki ortak widget'lar oluşturulur ve ekranlar bunları kullanır:

| Widget | Dosya | Görevi |
|---|---|---|
| `AppBrandHeader` | `app_brand_header.dart` | Logo (`Icons.shield_outlined`, 72, `AppColors.primary`), uygulama adı (`headlineMedium`, kalın) ve alt başlık (`bodyMedium`), ortalanmış |
| `EmailField` | `email_field.dart` | `controller` ve `enabled` alır. E-posta klavyesi, otomatik düzeltme ve öneriler kapalı, `prefixIcon: Icons.email_outlined`, doğrulama `Validators.email` |
| `PasswordField` | `password_field.dart` | `controller`, `label`, `validator` ve isteğe bağlı `helperText` alır. `prefixIcon: Icons.lock_outline`, göster/gizle butonu |
| `LoadingButton` | `loading_button.dart` | `label`, `onPressed`, `isLoading` alır. Tam genişlikte `FilledButton`; `isLoading` iken devre dışıdır ve içinde 20 piksel `CircularProgressIndicator` (`strokeWidth: 2`) gösterir |
| `RoleHomeScaffold` | `role_home_scaffold.dart` | Bölüm 5'te tanımlıdır |

Tüm metin alanları `OutlineInputBorder` kenarlığı ve alanın üstünde görünen `labelText` ile gösterilir. Alan etiketleri aşağıda **kalın** yazılmıştır (ör. **E-posta** → `labelText: 'E-posta'`).

---

## 1. Açılış Ekranı

- **Route:** `/` · **Sınıf:** `SplashScreen` · **Dosya:** `lib/screens/auth/splash_screen.dart`
- **AppBar:** yok
- **İçerik (ortalanmış):**
  - `Icons.shield_outlined`, 72 boyut, `AppColors.primary`
  - `AppStrings.appName` (`headlineMedium`, kalın)
  - `AppStrings.appSubtitle` (`bodyMedium`)
  - 32 piksel boşluk, ardından:
    - Rol yükleniyorsa veya oturum bekleniyorsa: `LoadingView`
    - Rol okunurken hata olduysa: `ErrorView` + "Tekrar dene"

---

## 2. Giriş Ekranı

- **Route:** `/login` · **Sınıf:** `LoginScreen` · **Dosya:** `lib/screens/auth/login_screen.dart`
- **AppBar:** yok
- **İçerik (kaydırılabilir, 24 piksel kenar boşluğu):**
  1. `AppBrandHeader`, ardından 24 piksel boşluk
  2. Başlık: `Giriş yap` (`titleLarge`)
  3. **E-posta** alanı (`prefixIcon: Icons.email_outlined`)
  4. **Şifre** alanı (`prefixIcon: Icons.lock_outline`, göster/gizle butonu)
  5. Sağa hizalı `TextButton`: `Şifremi unuttum` → `/forgot-password`
  6. Tam genişlikte `FilledButton`: `Giriş yap`
  7. Ortalanmış satır: `Hesabın yok mu?` + `TextButton`: `Kayıt ol` → `/register`
- Alanlar arasında 16 piksel boşluk bulunur.

---

## 3. Kayıt Ekranı

- **Route:** `/register` · **Sınıf:** `RegisterScreen` · **Dosya:** `lib/screens/auth/register_screen.dart`
- **AppBar:** başlık `Kayıt ol`, geri butonu `/login`'e döner
- **İçerik (kaydırılabilir, 24 piksel kenar boşluğu):**
  1. **Ad soyad** (`prefixIcon: Icons.person_outline`, `TextCapitalization.words`)
  2. **E-posta** (`prefixIcon: Icons.email_outlined`)
  3. **Şehir:** `DropdownButtonFormField<int>`, `prefixIcon: Icons.location_city_outlined`, ipucu metni `Şehrini seç`. Seçenekler `citiesProvider`'dan gelir:
     - Yükleniyorsa: alanın yerine `LinearProgressIndicator`
     - Hata varsa: alanın yerine hata mesajı ve "Tekrar dene" `TextButton`'ı
  4. **Şifre** (`prefixIcon: Icons.lock_outline`, göster/gizle), altında yardımcı metin: `En az 8 karakter, en az bir harf ve bir rakam`
  5. **Şifre tekrar** (`prefixIcon: Icons.lock_outline`, göster/gizle)
  6. Tam genişlikte `FilledButton`: `Kayıt ol`
  7. Ortalanmış satır: `Zaten hesabın var mı?` + `TextButton`: `Giriş yap` → `/login`

---

## 3.1 E-posta Doğrulama Ekranı

- **Route:** `/verify-email?email=...` · **Sınıf:** `VerifyEmailScreen` (parametre `String email`) · **Dosya:** `lib/screens/auth/verify_email_screen.dart`
- **AppBar:** başlık `E-postanı doğrula`, geri butonu `/login`'e döner
- **İçerik (kaydırılabilir, 24 piksel kenar boşluğu):**
  1. Ortalanmış `Icons.mark_email_unread_outlined` (64 boyut, `colorScheme.primary`)
  2. 16 piksel boşluk, `Son bir adım kaldı` (`titleLarge`, ortalanmış)
  3. 8 piksel boşluk, `{email} adresine 6 haneli bir doğrulama kodu gönderdik. Kodu aşağıya gir.` (`bodyMedium`, ortalanmış, `onSurfaceVariant`)
  4. 24 piksel boşluk, **Doğrulama kodu** alanı: `TextInputType.number`, en fazla 6 karakter, `prefixIcon: Icons.pin_outlined`, doğrulama `Validators.resetCode`
  5. 16 piksel boşluk, `LoadingButton`: `Doğrula`
  6. 8 piksel boşluk, ortalanmış `TextButton`: `Kodu tekrar gönder` (60 saniyelik bekleme sırasında devre dışı ve `Kodu tekrar gönder (N)` biçiminde, `logic.md` Bölüm 7.3.1)
  7. Ortalanmış `bodySmall` (`onSurfaceVariant`): `Kod gelmediyse gereksiz (spam) klasörünü kontrol et.`

---

## 4. Şifre Sıfırlama Ekranı

- **Route:** `/forgot-password` · **Sınıf:** `ForgotPasswordScreen` · **Dosya:** `lib/screens/auth/forgot_password_screen.dart`
- **AppBar:** başlık `Şifremi unuttum`, geri butonu `/login`'e döner
- Ekran iki aşamalıdır ve aynı ekranda gösterilir (`logic.md` Bölüm 7.4).

**Aşama 1:**
1. Açıklama: `Hesabına kayıtlı e-posta adresini gir. Sana 6 haneli bir kod göndereceğiz.`
2. **E-posta** alanı
3. Tam genişlikte `FilledButton`: `Kod gönder`

**Aşama 2:**
1. Açıklama: `{e-posta} adresine gönderilen 6 haneli kodu ve yeni şifreni gir.`
2. **Kod** alanı: `TextInputType.number`, en fazla 6 karakter, `prefixIcon: Icons.pin_outlined`
3. **Yeni şifre** (göster/gizle) ve altında yardımcı metin: `En az 8 karakter, en az bir harf ve bir rakam`
4. **Yeni şifre tekrar** (göster/gizle)
5. Tam genişlikte `FilledButton`: `Şifreyi güncelle`
6. `TextButton`: `Kodu tekrar gönder`

---

## 5. Rol Ana Sayfaları

Dört ana sayfa aynı yapıdadır, yalnızca başlıkları farklıdır. Ortak yapı `lib/widgets/role_home_scaffold.dart` dosyasındaki `RoleHomeScaffold` widget'ıyla kurulur. Widget `String title` parametresi alır.

| Route | Sınıf | Dosya | AppBar başlığı |
|---|---|---|---|
| `/home` | `UserHomeScreen` | `lib/screens/home/user_home_screen.dart` | `Külyutmaz` |
| `/analyst` | `AnalystHomeScreen` | `lib/screens/home/analyst_home_screen.dart` | `Analist Paneli` |
| `/admin` | `AdminHomeScreen` | `lib/screens/home/admin_home_screen.dart` | `Admin Paneli` |
| `/family` | `FamilyHomeScreen` | `lib/screens/home/family_home_screen.dart` | `Aile Ekranı` |

**`RoleHomeScaffold` yapısı:**
- **AppBar:** `title` ve sağda çıkış butonu (`Icons.logout`, ipucu `Çıkış yap`). Çıkış onay penceresi `logic.md` Bölüm 7.5'te.
- **İçerik (16 piksel kenar boşluğu):** `currentProfileProvider` sonucuna göre:
  - Yükleniyor: `LoadingView`
  - Hata: `ErrorView` + "Tekrar dene"
  - Veri: bir `Card` içinde
    - `Merhaba, {fullName}` (`titleLarge`)
    - Rolün Türkçe adı (`AppRole.label`), yanında `Icons.verified_user_outlined`
    - Şehir varsa `Icons.location_on_outlined` ile şehir adı

---

## 6. Hesap Askıya Alındı Ekranı

- **Route:** `/suspended` · **Sınıf:** `SuspendedScreen` · **Dosya:** `lib/screens/auth/suspended_screen.dart`
- **AppBar:** yok
- **İçerik (ortalanmış, 24 piksel kenar boşluğu):**
  - `Icons.block`, 72 boyut, temanın `error` rengi
  - `Hesabın askıya alındı` (`titleLarge`)
  - `Daha fazla bilgi için uygulama yöneticisiyle iletişime geç.` (`bodyMedium`)
  - `FilledButton`: `Çıkış yap` (onay penceresi olmadan doğrudan çıkış yapar)
