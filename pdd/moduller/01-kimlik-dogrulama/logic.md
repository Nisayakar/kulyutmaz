# Modül 01 – Kimlik Doğrulama: İş Mantığı (logic.md)

## 1. Supabase Ayarları (geliştirici tarafından elle yapılır)

Bu adımdan **önce** Supabase panelinde:

1. **Authentication → Sign In / Providers → Email**
   - **Confirm email:** kapalı. (Kayıt olan kullanıcı e-posta onayı beklemeden giriş yapar. Ücretsiz planın e-posta gönderim sınırı düşük olduğu için onay e-postası kullanılmaz.)
   - **Email OTP Length:** `6`
2. **Authentication → Emails → Templates → Reset Password**
   - **Subject:** `Külyutmaz şifre sıfırlama kodu`
   - **Body:**
     ```html
     <h2>Külyutmaz</h2>
     <p>Şifre sıfırlama kodun:</p>
     <h1>{{ .Token }}</h1>
     <p>Bu kodu uygulamadaki şifre sıfırlama ekranına gir. Bu isteği sen yapmadıysan bu e-postayı yok sayabilirsin.</p>
     ```
3. **SQL Editor**'de Bölüm 2'deki SQL çalıştırılır.

## 2. Veritabanı Değişikliği

Kayıt ekranındaki şehir listesi, kullanıcı henüz giriş yapmamışken okunur. Bu nedenle `cities` tablosu anonim kullanıcıya **yalnızca okuma** için açılır. Tabloda kişisel veri yoktur.

`supabase/migrations/002_cities_anon_read.sql` dosyası oluşturulur:

```sql
-- Kayıt ekranındaki şehir listesi için: giriş yapmamış kullanıcı şehirleri okuyabilir.
create policy "cities_select_anon" on public.cities for select to anon using (true);
```

## 3. Modeller

### 3.1 `AppRole` (`lib/models/app_role.dart`)
- `enum AppRole { admin, analyst, user, familyViewer }`
- Her değerin `code` (veritabanındaki kod: `admin`, `analyst`, `user`, `family_viewer`), `label` (Türkçe: `Admin`, `Analist`, `Kullanıcı`, `Aile Üyesi`) ve `homePath` (`/admin`, `/analyst`, `/home`, `/family`) alanı vardır.
- `static AppRole? fromCode(String? code)`: bilinmeyen veya `null` kodda `null` döndürür.

### 3.2 `RoleState` (`lib/models/role_state.dart`)
Kullanıcının rol durumu:
- `final AppRole? role`
- `final bool isActive`
- `bool get isSuspended => !isActive || role == null`

### 3.3 `UserProfile` (`lib/models/user_profile.dart`)
- Alanlar: `String id`, `String fullName`, `int? cityId`, `String? cityName`
- `factory UserProfile.fromJson(Map<String, dynamic> json)`: `cities` ilişkisinden gelen `name` değerini `cityName` alanına yazar.

### 3.4 `City` (`lib/models/city.dart`)
- Alanlar: `int id`, `String name`, `fromJson`.

## 4. Repository'ler

### 4.1 `AuthRepository` (`lib/repositories/auth_repository.dart`)
Yapıcıda `SupabaseClient` alır. Tüm metotlar hata durumunda `AppException(mapAuthError(error))` fırlatır.

| Metot | Ne yapar |
|---|---|
| `Stream<AuthState> authStateChanges()` | `client.auth.onAuthStateChange` akışını döndürür |
| `User? get currentUser` | `client.auth.currentUser` |
| `Future<void> signIn({required String email, required String password})` | `signInWithPassword` |
| `Future<void> signUp({required String fullName, required String email, required String password, required int cityId})` | `signUp`; `data` alanında `full_name` (trim edilmiş) ve `city_id` (metin olarak) gönderilir |
| `Future<void> signOut()` | `signOut` |
| `Future<void> sendPasswordResetCode(String email)` | `resetPasswordForEmail` |
| `Future<void> resetPassword({required String email, required String code, required String newPassword})` | Önce `verifyOTP(type: OtpType.recovery, email:, token: code)`, ardından `updateUser(UserAttributes(password: newPassword))`. `updateUser` başarısız olursa önce `signOut()` çağrılır (bu çağrının hatası yok sayılır), sonra hata fırlatılır (Bölüm 7.4) |
| `Future<RoleState> fetchRoleState()` | `user_roles` tablosundan giriş yapan kullanıcının satırını `is_active, roles(code)` alanlarıyla okur (`maybeSingle`). Satır yoksa `RoleState(role: null, isActive: false)` döndürür |
| `Future<UserProfile> fetchProfile()` | `profiles` tablosundan giriş yapan kullanıcının satırını `id, full_name, city_id, cities(name)` alanlarıyla okur |

E-posta adresleri gönderilmeden önce `trim()` ve `toLowerCase()` uygulanır.

### 4.2 `CityRepository` (`lib/repositories/city_repository.dart`)
- `Future<List<City>> fetchCities()`: `cities` tablosundan tüm şehirleri `name` alanına göre artan sırada okur. Hata durumunda `pdd/rule.md` Bölüm 7'ye göre `AppException` fırlatır.

## 5. Provider'lar

| Dosya | Provider | Türü | Görevi |
|---|---|---|---|
| `supabase_provider.dart` | `supabaseClientProvider` | `Provider<SupabaseClient>` | `Supabase.instance.client` |
| `auth_provider.dart` | `authRepositoryProvider` | `Provider<AuthRepository>` | |
| | `authStateProvider` | `StreamProvider<AuthState>` | Oturum değişikliklerini dinler |
| | `roleStateProvider` | `FutureProvider<RoleState?>` | `authStateProvider` değiştiğinde yeniden çalışır. Oturum yoksa `null`, varsa `fetchRoleState()` sonucunu döndürür |
| | `currentProfileProvider` | `FutureProvider<UserProfile?>` | Oturum yoksa `null`, varsa `fetchProfile()` |
| | `authControllerProvider` | `AsyncNotifierProvider<AuthController, void>` | `signIn`, `signUp`, `signOut`, `sendPasswordResetCode`, `resetPassword` işlemlerini yürütür; ekranlar yükleniyor ve hata durumunu buradan okur |
| `city_provider.dart` | `cityRepositoryProvider` | `Provider<CityRepository>` | |
| | `citiesProvider` | `FutureProvider<List<City>>` | Kayıt ekranındaki şehir listesi |

`AuthController` metotları `Future<bool>` döndürür: işlem başarılıysa `true`, hatalıysa `false`. Hata, `authControllerProvider` durumunda (`AsyncError`) tutulur ve ekran mesajı `errorMessage(...)` ile gösterir.

`authStateProvider`, `roleStateProvider`, `currentProfileProvider` ve `citiesProvider` için Riverpod'un otomatik yeniden deneme özelliği kapatılır (`retry: (retryCount, error) => null`).

## 6. Yönlendirme Kuralları

Yönlendirme kararı, test edilebilmesi için saf bir fonksiyonda verilir: `lib/core/router/redirect_rules.dart` dosyasında

```dart
String? resolveRedirect({
  required String location,       // gidilmek istenen yol, ör. '/admin'
  required bool isLoggedIn,
  required bool isRoleLoading,
  required RoleState? roleState,
  required bool isResettingPassword,
})
```

Fonksiyon `null` döndürürse gidilmek istenen yere izin verilir, bir yol döndürürse oraya yönlendirilir. Kurallar **bu sırayla** uygulanır:

| # | Koşul | Sonuç |
|---|---|---|
| 0 | `isResettingPassword` doğru ve yol `/forgot-password` | `null` |
| 1 | Oturum yok ve yol `/login`, `/register` veya `/forgot-password` | `null` |
| 2 | Oturum yok | `/login` |
| 3 | Oturum var ve rol yükleniyor | yol `/` ise `null`, değilse `/` |
| 4 | Oturum var ve `roleState.isSuspended` | yol `/suspended` ise `null`, değilse `/suspended` |
| 5 | Oturum var, hesap aktif ve yol `/`, `/login`, `/register`, `/forgot-password` veya `/suspended` | `role.homePath` |
| 6 | Oturum var, hesap aktif ve yol rolün izin verilen yolları arasında | `null` |
| 7 | Diğer tüm durumlar | `role.homePath` |

Rollerin izin verilen yolları: her rol için kendi `homePath` değeri ve bu yolla başlayan alt yollar (ör. `/admin` ve `/admin/...`). Sonraki modüller bu listeyi kendi route'larıyla genişletir.

Şifre sıfırlama sırasında `verifyOTP` oturum açar. Kullanıcının şifre güncellemesi tamamlanmadan ana sayfaya yönlendirilmemesi için `lib/providers/auth_provider.dart` içinde `passwordResetInProgressProvider` (`NotifierProvider<PasswordResetInProgress, bool>`, başlangıç değeri `false`) tanımlanır. `AuthController.resetPassword` işleme başlarken bu değeri `true`, işlem bitince (başarılı ya da hatalı) `false` yapar. Bu değer `resolveRedirect` fonksiyonuna `isResettingPassword` olarak verilir (kural 0).

`appRouterProvider` içindeki `GoRouter`:
- `redirect` fonksiyonunda `resolveRedirect` kullanılır.
- `isLoggedIn` değeri `authRepository.currentUser != null` ile belirlenir.
- `isRoleLoading` şu durumlarda `true` kabul edilir: rol ilk kez yükleniyorsa (önceki değer yoksa) veya rol okunurken hata olduysa. Rol arka planda yenilenirken (ör. oturum anahtarının yenilenmesi) önceki değer korunur ve yükleniyor sayılmaz; böylece kullanıcı açılış ekranına atılmaz. Hata durumunda kullanıcı `/` ekranında kalır ve orada `ErrorView` görür.
- `refreshListenable` olarak, `authStateProvider`, `roleStateProvider` ve `passwordResetInProgressProvider` değiştiğinde `notifyListeners()` çağıran bir `ChangeNotifier` kullanılır.

## 7. Akışlar

### 7.1 Açılış
1. Uygulama `/` (açılış ekranı) ile başlar.
2. Oturum yoksa `/login`'e gidilir.
3. Oturum varsa rol okunur; kural tablosuna göre rolün ana sayfasına veya `/suspended`'a gidilir.
4. Rol okunurken hata olursa açılış ekranında `ErrorView` ve "Tekrar dene" gösterilir; "Tekrar dene" `roleStateProvider`'ı yeniler.

### 7.2 Giriş
1. Form doğrulanır.
2. `signIn` çağrılır. Başarılıysa oturum açılır ve yönlendirme kuralları kullanıcıyı ana sayfasına götürür.
3. Hata varsa `SnackBar` ile Türkçe mesaj gösterilir, form temizlenmez.

### 7.3 Kayıt
1. Form doğrulanır.
2. `signUp` çağrılır. "Confirm email" kapalı olduğu için oturum hemen açılır.
3. `SnackBar`: `Hesabın oluşturuldu. Hoş geldin!` Yönlendirme kuralları kullanıcıyı `/home`'a götürür.

### 7.4 Şifre sıfırlama
1. **Aşama 1:** Kullanıcı e-postasını girer, "Kod gönder"e basar. `sendPasswordResetCode` çağrılır. Başarılıysa `SnackBar`: `Kod e-posta adresine gönderildi.` ve Aşama 2'ye geçilir. Güvenlik nedeniyle e-posta kayıtlı olmasa bile aynı mesaj gösterilir.
2. **Aşama 2:** Kullanıcı 6 haneli kodu, yeni şifreyi ve şifre tekrarını girer, "Şifreyi güncelle"ye basar. `resetPassword` çağrılır.
3. Başarılıysa `SnackBar`: `Şifren güncellendi.` ve kullanıcı oturum açmış olarak ana sayfasına yönlendirilir.
4. Kod doğrulanıp (`verifyOTP` başarılı, oturum açılmış) şifre güncellemesi (`updateUser`) başarısız olursa: `AuthRepository.resetPassword` oturumu kapatır (`signOut`, bu çağrının kendi hatası yok sayılır) ve hatayı fırlatır. Kullanıcı şifre sıfırlama ekranının Aşama 2'sinde kalır, hata mesajını görür. Kullanılan kod geçersiz olduğu için "Kodu tekrar gönder" ile yeni kod istemesi gerekir. Kullanıcı hiçbir durumda şifresi değişmeden ana sayfaya yönlendirilmez.
5. Aşama 2'de "Kodu tekrar gönder" butonu bulunur ve Aşama 1'deki isteği tekrarlar.

### 7.5 Çıkış
1. Kullanıcı ana sayfadaki çıkış ikonuna basar.
2. Onay penceresi: başlık `Çıkış yap`, metin `Hesabından çıkmak istediğine emin misin?`, butonlar `Vazgeç` ve `Çıkış yap`.
3. Onaylanırsa `signOut` çağrılır ve kullanıcı `/login`'e yönlendirilir.

## 8. Test Senaryoları

Testler `test/` klasöründe yazılır ve Supabase'e bağlanmaz.

| Dosya | Senaryolar |
|---|---|
| `validators_test.dart` | Bölüm 1'deki her kural için en az bir geçerli ve bir geçersiz değer (ör. `abc` geçersiz e-posta, `abcdefgh` rakamsız şifre, `abcd1234` geçerli şifre, ` Ay ` → 2 karakter, geçerli) |
| `app_role_test.dart` | `fromCode` dört kodu doğru role çevirir; bilinmeyen kod ve `null` için `null` döner; her rolün `homePath` değeri doğrudur |
| `auth_error_mapper_test.dart` | `rule.md` Bölüm 2'deki her hata kodu doğru mesaja çevrilir; bilinmeyen kod `genericError` döner |
| `redirect_rules_test.dart` | Bölüm 6'daki 8 kuralın (0–7) her biri için en az bir senaryo; ayrıca `user` rolündeki kullanıcının `/admin` yoluna gitmek istediğinde `/home`'a yönlendirilmesi |
