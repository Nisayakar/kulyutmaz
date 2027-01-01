# Modül 09 – Profil ve Bildirimler: Ekranlar (screen.md)

Bu modülün ekranları `lib/screens/account/` klasöründedir. Genel arayüz kuralları `pdd/rule.md` Bölüm 6'da, renkler ve ortak parçalar `pdd/tasarim.md` dosyasındadır. Önceki modüllerden `IconBadge`, `LoadingView`, `ErrorView`, `EmptyView`, `LoadingButton`, `showAppSnackBar`, `errorMessage`, `formatDateTime`, `SectionTitle`, `EmailField` ve `PasswordField` kullanılır.

Dört ekran da parametre olarak `String basePath` alır (`/home`, `/analyst`, `/admin` veya `/family`); ekranlar arası geçişler `'$basePath/...'` ile yapılır. Ortak parçalar `lib/screens/account/` içinde ayrı dosyalarda tutulabilir.

Liste ve form ekranlarında ortak davranış (Modül 07 ve 08 ile aynı):

- Yükleniyor → `LoadingView`; hata → `ErrorView` (`errorMessage(error)`, **Tekrar dene** → ilgili provider `invalidate`); liste → `RefreshIndicator` içinde `ListView` (`physics: const AlwaysScrollableScrollPhysics()`, 16 piksel kenar boşluğu, kartlar arasında 8 piksel).
- Formlar `SingleChildScrollView` içinde `Column` kullanır (Modül 07 kuralı: ekran dışındaki alanlar da doğrulanır).
- Yazma sürerken ilgili düğmeler devre dışıdır.

---

## 1. Üst Çubuk (`RoleHomeScaffold` değişikliği)

`lib/widgets/role_home_scaffold.dart` dosyasındaki `AppBar`'ın `actions` listesine, mevcut çıkış düğmesinin **soluna** sırayla eklenir. Rol henüz yüklenmediyse (`role == null`) bu iki düğme gösterilmez; `basePath` `role.homePath`'tir.

1. `NotificationBellButton(basePath: basePath)` (`lib/screens/account/notification_bell_button.dart`):
   - `unreadNotificationCountProvider`'ı izler.
   - `IconButton(tooltip: 'Bildirimler', icon: Badge(isLabelVisible: count > 0, label: Text(unreadBadgeLabel(count)), child: Icon(Icons.notifications_outlined)))`. Yüklenirken veya hatada rozet gösterilmez.
   - Dokununca `await context.push('$basePath/notifications')`; dönünce widget ekrandaysa `unreadNotificationCountProvider` geçersiz kılınır.
2. `IconButton(tooltip: 'Profil', icon: Icon(Icons.account_circle_outlined))` → `context.push('$basePath/profile')`.

Karşılama kartı ve kartlar değişmez.

---

## 2. Bildirimler (`{basePath}/notifications`)

- **Sınıf:** `NotificationsScreen` (`ConsumerStatefulWidget`) · **Dosya:** `lib/screens/account/notifications_screen.dart` · **AppBar:** `Bildirimler`
- **Veri:** `notificationsProvider`.
- **AppBar eylemi:** Listede okunmamış bildirim varsa `IconButton(Icons.done_all, tooltip: 'Tümünü okundu yap')` → `markAllRead()`; başarıda `notificationsProvider` ve `unreadNotificationCountProvider` geçersiz kılınır ve `Tüm bildirimler okundu olarak işaretlendi.` gösterilir; hatada `errorMessage(error)`.
- Boş: `EmptyView(message: 'Henüz bildirimin yok.', icon: Icons.notifications_none)`.
- Her bildirim: `Card` içinde `ListTile`:
  - `leading`: `IconBadge` (türe göre ikon): `reportResult` → `Icons.flag_outlined`, `appealResult` → `Icons.feedback_outlined`, `familyAlert` → `Icons.family_restroom`, `roleChanged` → `Icons.manage_accounts_outlined`, `suggestionResult` → `Icons.verified_outlined`, `null` → `Icons.notifications_outlined`.
  - `title`: `title`; okunmadıysa kalın (`FontWeight.bold`).
  - `subtitle` (`Column`, sola hizalı): `body` (en fazla 3 satır, `…`); `formatDateTime(createdAt)` (`bodySmall`).
  - `trailing`: okunmadıysa 10 piksellik dolu daire (`colorScheme.primary`), okunduysa yok.
  - **Dokununca:**
    1. Okunmadıysa `markRead(id)`; hata yakalanır ve gösterilmez. Ardından `notificationsProvider` ve `unreadNotificationCountProvider` geçersiz kılınır.
    2. `final target = notificationTarget(type, role);` (`role`, `roleStateProvider`'daki roldür). `target` doluysa `context.push(target)`.
  - Aynı anda iki dokunma işlenmez (`_busy`).

---

## 3. Profil (`{basePath}/profile`)

- **Sınıf:** `ProfileScreen` (`ConsumerStatefulWidget`) · **Dosya:** `lib/screens/account/profile_screen.dart` · **AppBar:** `Profil`
- **Veri:** `currentProfileProvider` (Modül 01) ve `citiesProvider` (Modül 01). İkisinden biri yüklenirken `LoadingView`, hatalıysa `ErrorView` (**Tekrar dene** ikisini de geçersiz kılar). Oturum arka planda yenilenince profil yeniden yüklenir; bu sırada `LoadingView` gösterilmez (`skipLoadingOnReload: true`), formdaki yazılanlar korunur.
- İçerik (`SingleChildScrollView`, 16 piksel, `Column`, `crossAxisAlignment: CrossAxisAlignment.stretch`):
  1. **Hesap kartı** (`Card`, 16 piksel iç boşluk): ad (`titleLarge`), altında e-posta (`authRepositoryProvider.currentUser?.email`, `bodyMedium`) ve rol adı (`role.label`, `bodySmall`).
  2. `SectionTitle('Bilgilerini düzenle')` ve `Form`:
     - `TextFormField` (`labelText: 'Ad soyad'`, `prefixIcon: Icons.person_outline`, `validator: Validators.fullName`, ilk değer profildeki ad).
     - 12 piksel, `DropdownButtonFormField<int>` (`labelText: 'Şehir'`, `prefixIcon: Icons.location_city_outlined`, seçenekler `citiesProvider`, `validator: Validators.requiredSelection`, ilk değer profildeki `cityId`).
     - 16 piksel, `LoadingButton('Kaydet')` → `profileRepositoryProvider.updateProfile(...)`; başarıda `currentProfileProvider` geçersiz kılınır ve `Profil kaydedildi.` gösterilir; hatada `errorMessage(error)`.
  3. 16 piksel, `Card` içinde iki `ListTile` (aralarında `Divider(height: 1)`):
     - `leading` `IconBadge(icon: Icons.lock_outline)`, `title` `Şifre değiştir`, `trailing` `Icons.chevron_right` → `context.push('$basePath/profile/password')`.
     - `leading` `IconBadge(icon: Icons.settings_outlined)`, `title` `Ayarlar`, `subtitle` `Tema, bildirimler ve koruma`, `trailing` `Icons.chevron_right` → `context.push('$basePath/settings')`.

---

## 4. Şifre Değiştir (`{basePath}/profile/password`)

- **Sınıf:** `ChangePasswordScreen` (`ConsumerStatefulWidget`) · **Dosya:** `lib/screens/account/change_password_screen.dart` · **AppBar:** `Şifre değiştir`
- `Form` içinde `SingleChildScrollView` (16 piksel) ve `Column` (`crossAxisAlignment: CrossAxisAlignment.stretch`):
  1. Açıklama (`bodyMedium`): `Güvenliğin için önce mevcut şifreni gir.`
  2. 16 piksel, `PasswordField` `Mevcut şifre` (`validator: Validators.loginPassword`).
  3. 12 piksel, `PasswordField` `Yeni şifre` (`validator: Validators.password`).
  4. 12 piksel, `PasswordField` `Yeni şifre (tekrar)` (`validator: (v) => Validators.passwordConfirm(v, yeniŞifre)`).
  5. 24 piksel, `LoadingButton('Şifreyi değiştir')` → `changePassword(...)`.
- Başarıda `Şifren değiştirildi.` gösterilir ve `context.pop()`. Hatada `SnackBar` ile `errorMessage(error)`; alanlar yerinde kalır.
- `PasswordField` Modül 01'deki parçadır; alan etiketi parametreyle verilemiyorsa aynı görünümde bir `TextFormField` (`obscureText: true`, görünürlük düğmesiyle) kullanılır.

---

## 5. Ayarlar (`{basePath}/settings`)

- **Sınıf:** `SettingsScreen` (`ConsumerWidget`) · **Dosya:** `lib/screens/account/settings_screen.dart` · **AppBar:** `Ayarlar`
- `ListView` (16 piksel). Rol `roleStateProvider`'dan okunur.

1. `SectionTitle('Görünüm')` ve `Card` (16 piksel iç boşluk):
   - `Tema` (`titleSmall`), 8 piksel, tam genişlikte `SegmentedButton<ThemeMode>` (`showSelectedIcon: false`, yatay iç boşluk 8 piksel; 360 dp ekranda yazılar sığsın diye): `Sistem` (`Icons.brightness_auto_outlined`), `Açık` (`Icons.light_mode_outlined`), `Koyu` (`Icons.dark_mode_outlined`). Seçili değer `themeModeProvider`; değişince `themeModeProvider.notifier.set(mode)`.
2. `SectionTitle('Bildirimler')` ve `Card`:
   - `SwitchListTile`: `title` `Telefon bildirimleri`, `subtitle` `İhbar sonucu, itiraz, aile uyarısı ve rol değişikliği bildirimlerini, uygulama kapalıyken de telefonun bildirim çubuğunda göster.`, değer `accountNotificationsProvider` (yüklenirken devre dışı). Açılınca `set(true)` sonucu `false` ise (izin verilmedi) `SnackBar`: `Bildirim izni verilmedi. Telefonun ayarlarından Külyutmaz'a bildirim izni verebilirsin.`
   - Yalnızca `user`: `Divider(height: 1)`, ardından `ListTile` (`title` `SMS uyarı eşiği`, `subtitle` `Otomatik korumanın telefon bildirimi göstereceği en düşük risk puanı. Analiz her durumda yapılır.`) ve `notificationThresholdOptions` için birer `RadioListTile<int>` (`title` `thresholdLabel(value)`), seçili değer `notificationThresholdProvider`. Seçilince `set(value)`.
3. Yalnızca `user` ve `familyViewer`: `SectionTitle('Korumayı güçlendir')` ve `Card`:
   - 16 piksel iç boşluklu açıklama (`bodyMedium`): `Telefonun pil tasarrufu Külyutmaz'ı arka planda kapatabilir. Bu da SMS uyarılarını ve bildirimleri geciktirebilir.`
   - `ListTile`: `leading` `IconBadge(icon: Icons.battery_saver_outlined)`, `title` `Pil kısıtlamasını kaldır`, `subtitle` `batteryOptimizationIgnoredProvider` `true` ise `Kaldırıldı`, değilse `Külyutmaz'ın arka planda çalışmasına izin ver`. Kaldırılmamışsa dokununca `requestIgnoreBatteryOptimization()`, ardından provider geçersiz kılınır. Kaldırıldıysa `trailing` `Icon(Icons.check_circle, color: riskLevelColor(context, RiskLevel.low))`, dokunulamaz.
   - `Divider(height: 1)`, `ListTile`: `leading` `IconBadge(icon: Icons.rocket_launch_outlined)`, `title` `Otomatik başlatmayı aç`, `subtitle` `Xiaomi, Redmi, Oppo ve Vivo gibi telefonlarda açılan sayfada "Otomatik başlatma"yı aç.`, `trailing` `Icons.open_in_new` → `permissionService.openSettings()`.
4. 24 piksel, ortalanmış `Külyutmaz 1.0.0` (`bodySmall`, `colorScheme.onSurfaceVariant`).

Bu ekran internet kullanmaz; tüm ayarlar telefonda tutulur.

---

## 6. `pdd/tasarim.md` Değişikliği

Bölüm 6'nın sonundaki cümle bu modülle birlikte şöyle güncellenmiştir (dosyada değişiklik yapılmaz, yalnızca bilgi içindir): `MaterialApp.router`: `theme: AppTheme.light`, `darkTheme: AppTheme.dark`, `themeMode: ref.watch(themeModeProvider)`. Varsayılan `ThemeMode.system`'dir; kullanıcı Ayarlar ekranında (Modül 09) açık veya koyu temayı seçebilir.

---

## 7. Route'lar

`lib/core/router/app_router.dart` dosyasına, dört ana yolun (`/home`, `/analyst`, `/admin`, `/family`) her biri için mevcut route'larla aynı biçimde dört route eklenir (toplam 16):

| Route | Ekran |
|---|---|
| `{ana yol}/notifications` | `NotificationsScreen(basePath: ana yol)` |
| `{ana yol}/profile` | `ProfileScreen(basePath: ana yol)` |
| `{ana yol}/profile/password` | `ChangePasswordScreen(basePath: ana yol)` |
| `{ana yol}/settings` | `SettingsScreen(basePath: ana yol)` |

Route'lar tekrarı önlemek için bir döngüyle üretilebilir (ör. `for (final base in ['/home', '/analyst', '/admin', '/family']) ...[...]`). `resolveRedirect` değişmez: her rol yalnızca kendi ana yolunun alt yollarına girebilir.

Bu dosyadaki, `logic.md` ve `rule.md` dosyalarındaki tüm sabit metinler `AppStrings` sınıfına açıklayıcı İngilizce adlarla eklenir.
