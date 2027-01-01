# Modül 01 – Kimlik Doğrulama: İş Mantığı (logic.md)

## 1. Supabase Ayarları (geliştirici tarafından elle yapılır)

Bu adımdan **önce** Supabase panelinde:

1. **Authentication → Sign In / Providers → Email**
   - **Confirm email:** açık. Kayıt olan kullanıcı, e-postasına gönderilen 6 haneli kodu girmeden giriş yapamaz.
   - **Email OTP Length:** `6`
   - E-postalar projenin kendi SMTP sunucusuyla gönderilir (**Authentication → Emails → SMTP Settings**). Supabase'in varsayılan e-posta servisi yalnızca proje ekibinin adreslerine ve saatte birkaç e-posta gönderebildiği için gerçek kullanıcılar için yeterli değildir.
2. **Authentication → Emails → Templates → Reset Password**
   - **Subject:** `Külyutmaz şifre sıfırlama kodu`
   - **Body:**
     ```html
     <h2>Külyutmaz</h2>
     <p>Şifre sıfırlama kodun:</p>
     <h1>{{ .Token }}</h1>
     <p>Bu kodu uygulamadaki şifre sıfırlama ekranına gir. Bu isteği sen yapmadıysan bu e-postayı yok sayabilirsin.</p>
     ```
3. **Authentication → Emails → Templates → Confirm signup**
   - **Subject:** `Külyutmaz e-posta doğrulama kodu`
   - **Body:**
     ```html
     <h2>Külyutmaz</h2>
     <p>Hesabını doğrulamak için kodun:</p>
     <h1>{{ .Token }}</h1>
     <p>Bu kodu uygulamadaki "E-postanı doğrula" ekranına gir. Bu hesabı sen açmadıysan bu e-postayı yok sayabilirsin.</p>
     ```
4. **SQL Editor**'de Bölüm 2'deki SQL çalıştırılır.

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
| `Future<void> signIn({required String email, required String password})` | `signInWithPassword`. Hata kodu `email_not_confirmed` ise `EmailNotConfirmedException` fırlatılır (`rule.md` Bölüm 2) |
| `Future<bool> signUp({required String fullName, required String email, required String password, required int cityId})` | `signUp`; `data` alanında `full_name` (trim edilmiş) ve `city_id` (metin olarak) gönderilir. Yanıttaki kullanıcının `identities` listesi boşsa, e-posta zaten kayıtlı demektir (Supabase doğrulama açıkken bu durumda hata döndürmez ve e-posta göndermez): `AppException('Bu e-posta adresiyle zaten bir hesap var.')` fırlatılır. Aksi halde yanıtta oturum yoksa (`session == null`, e-posta doğrulaması gerekiyor) `true`, oturum açıldıysa `false` döndürür |
| `Future<void> verifySignupCode({required String email, required String code})` | `verifyOTP(type: OtpType.signup, email:, token: code)`. Başarılıysa oturum açılır |
| `Future<void> resendSignupCode(String email)` | `resend(type: OtpType.signup, email:)` |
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
| | `authStateProvider` | `StreamProvider<AuthState>` | Oturum değişikliklerini dinler; akıştaki internet hatalarını yok sayar (Bölüm 9.7) |
| | `roleStateProvider` | `FutureProvider<RoleState?>` | `authStateProvider` değiştiğinde yeniden çalışır. Oturum yoksa `null`, varsa `fetchRoleState()` sonucunu döndürür. İnternet yokken kayıtlı rolü kullanır (Bölüm 9.6) |
| | `currentProfileProvider` | `FutureProvider<UserProfile?>` | Oturum yoksa `null`, varsa `fetchProfile()`; 3 saniyelik zaman sınırı ve internet hatasında 30 saniyede bir yeniden okuma (Bölüm 9.8, 9.9) |
| | `authControllerProvider` | `AsyncNotifierProvider<AuthController, void>` | `signIn`, `signUp`, `verifySignupCode`, `resendSignupCode`, `signOut`, `sendPasswordResetCode`, `resetPassword` işlemlerini yürütür; ekranlar yükleniyor ve hata durumunu buradan okur |
| `city_provider.dart` | `cityRepositoryProvider` | `Provider<CityRepository>` | |
| | `citiesProvider` | `FutureProvider<List<City>>` | Kayıt ekranındaki şehir listesi |

`AuthController` metotları `Future<bool>` döndürür: işlem başarılıysa `true`, hatalıysa `false`. Hata, `authControllerProvider` durumunda (`AsyncError`) tutulur ve ekran mesajı `errorMessage(...)` ile gösterir. İstisna: `AuthController.signUp` `Future<SignUpOutcome?>` döndürür. `SignUpOutcome` aynı dosyada bir enum'dur: `needsVerification` (kod gönderildi), `signedIn` (doğrulama kapalı, oturum açıldı); hata durumunda `null`.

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
| 1 | Oturum yok ve yol `/login`, `/register`, `/forgot-password` veya `/verify-email` | `null` |
| 2 | Oturum yok | `/login` |
| 3 | Oturum var ve rol yükleniyor | yol `/` ise `null`, değilse `/` |
| 4 | Oturum var ve `roleState.isSuspended` | yol `/suspended` ise `null`, değilse `/suspended` |
| 5 | Oturum var, hesap aktif ve yol `/`, `/login`, `/register`, `/forgot-password`, `/verify-email` veya `/suspended` | `role.homePath` |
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
4. Rol okunurken hata olursa açılış ekranında `ErrorView` ve "Tekrar dene" gösterilir; "Tekrar dene" `roleStateProvider`'ı yeniler. İstisna: hata internet hatasıysa ve aynı kullanıcının kayıtlı rolü varsa kullanıcı o rolle ana sayfasına gider (Bölüm 9).

### 7.2 Giriş
1. Form doğrulanır.
2. `signIn` çağrılır. Başarılıysa oturum açılır ve yönlendirme kuralları kullanıcıyı ana sayfasına götürür.
3. Hata `EmailNotConfirmedException` ise: `resendSignupCode(email)` çağrılır (hatası yok sayılır), `SnackBar`: `E-posta adresin henüz doğrulanmadı. Yeni bir kod gönderdik.` ve kullanıcı `/verify-email?email=...` ekranına götürülür (`context.go`).
4. Diğer hatalarda `SnackBar` ile Türkçe mesaj gösterilir, form temizlenmez.

### 7.3 Kayıt
1. Form doğrulanır.
2. `signUp` çağrılır.
3. Sonuç `needsVerification` ise: `SnackBar`: `Doğrulama kodu e-posta adresine gönderildi.` ve kullanıcı `/verify-email?email=...` ekranına götürülür (`context.go`). E-posta adresi baştaki ve sondaki boşluklar silinerek `Uri(path: '/verify-email', queryParameters: {'email': email})` ile yola eklenir; doğrulama ekranındaki metinde de bu hali gösterilir.
4. Sonuç `signedIn` ise (Supabase'de "Confirm email" kapalıysa): `SnackBar`: `Hesabın oluşturuldu. Hoş geldin!` Yönlendirme kuralları kullanıcıyı `/home`'a götürür.

### 7.3.1 E-posta doğrulama
1. Kullanıcı e-postasına gelen 6 haneli kodu girer, "Doğrula"ya basar. `verifySignupCode` çağrılır.
2. Başarılıysa oturum açılır, `SnackBar`: `E-postan doğrulandı. Hoş geldin!` ve yönlendirme kuralları kullanıcıyı ana sayfasına götürür.
3. Kod hatalıysa veya süresi dolmuşsa `SnackBar` ile `Kod hatalı veya süresi dolmuş.` gösterilir.
4. "Kodu tekrar gönder" `resendSignupCode` çağırır; başarılıysa `SnackBar`: `Yeni kod gönderildi.` Buton, ekran açıldıktan ve her **başarılı** gönderimden sonra **60 saniye** devre dışıdır ve kalan süreyi gösterir (`Kodu tekrar gönder (45)`). Gönderim hata verirse sayaç başlamaz, buton açık kalır. Supabase aynı adrese 60 saniyeden sık e-posta göndermez.
5. Yoldaki `email` parametresi yoksa veya boşsa kullanıcı `/login`'e yönlendirilir (route'un kendi `redirect` fonksiyonuyla).

### 7.4 Şifre sıfırlama
1. **Aşama 1:** Kullanıcı e-postasını girer, "Kod gönder"e basar. `sendPasswordResetCode` çağrılır. Başarılıysa `SnackBar`: `Kod e-posta adresine gönderildi.` ve Aşama 2'ye geçilir. Güvenlik nedeniyle e-posta kayıtlı olmasa bile aynı mesaj gösterilir.
2. **Aşama 2:** Kullanıcı 6 haneli kodu, yeni şifreyi ve şifre tekrarını girer, "Şifreyi güncelle"ye basar. `resetPassword` çağrılır.
3. Başarılıysa `SnackBar`: `Şifren güncellendi.` ve kullanıcı oturum açmış olarak ana sayfasına yönlendirilir.
4. Kod doğrulanıp (`verifyOTP` başarılı, oturum açılmış) şifre güncellemesi (`updateUser`) başarısız olursa: `AuthRepository.resetPassword` oturumu kapatır (`signOut`, bu çağrının kendi hatası yok sayılır) ve hatayı fırlatır. Kullanıcı şifre sıfırlama ekranının Aşama 2'sinde kalır, hata mesajını görür. Kullanılan kod geçersiz olduğu için "Kodu tekrar gönder" ile yeni kod istemesi gerekir. Kullanıcı hiçbir durumda şifresi değişmeden ana sayfaya yönlendirilmez.
5. Aşama 2'de "Kodu tekrar gönder" butonu bulunur ve Aşama 1'deki isteği tekrarlar.

### 7.5 Çıkış
1. Kullanıcı ana sayfadaki çıkış ikonuna basar.
2. Onay penceresi: başlık `Çıkış yap`, metin `Hesabından çıkmak istediğine emin misin?`, butonlar `Vazgeç` ve `Çıkış yap`.
3. Onaylanırsa `signOut` çağrılır ve kullanıcı `/login`'e yönlendirilir. Cihazdaki veriler internet yokken de silinir (Bölüm 9.11).

## 8. Test Senaryoları

Testler `test/` klasöründe yazılır ve Supabase'e bağlanmaz.

| Dosya | Senaryolar |
|---|---|
| `validators_test.dart` | Bölüm 1'deki her kural için en az bir geçerli ve bir geçersiz değer (ör. `abc` geçersiz e-posta, `abcdefgh` rakamsız şifre, `abcd1234` geçerli şifre, ` Ay ` → 2 karakter, geçerli) |
| `app_role_test.dart` | `fromCode` dört kodu doğru role çevirir; bilinmeyen kod ve `null` için `null` döner; her rolün `homePath` değeri doğrudur |
| `auth_error_mapper_test.dart` | `rule.md` Bölüm 2'deki her hata kodu doğru mesaja çevrilir; bilinmeyen kod `genericError` döner |
| `redirect_rules_test.dart` | Bölüm 6'daki 8 kuralın (0–7) her biri için en az bir senaryo; ayrıca `user` rolündeki kullanıcının `/admin` yoluna gitmek istediğinde `/home`'a yönlendirilmesi; oturumu olmayan kullanıcı `/verify-email`'e erişir, oturumu olan kullanıcı `/verify-email`'den ana sayfasına yönlendirilir |
| `auth_error_mapper_test.dart` (ek) | `email_not_confirmed` kodu Bölüm 2'deki mesaja çevrilir |
| `role_cache_store_test.dart` | `save` sonrası `load` aynı rolü ve aktiflik bilgisini döner; başka kullanıcı kimliğiyle `load` `null` döner; bilinmeyen rol kodu `null` döner; `role == null` ile `save` kaydı siler; `clear` sonrası `load` `null` döner |
| `network_error_test.dart` | `AppException(AppStrings.noInternet)`, `SocketException`, `TimeoutException` ve metninde `Failed host lookup` geçen hata `true`; `AppException(AppStrings.genericError)` ve `PostgrestException` `false` |
| `role_state_provider_test.dart` | Başarılı okuma rolü döndürür ve kaydeder; internet hatasında aynı kullanıcının kaydı varsa kayıtlı rol döner; internet hatasında kayıt yoksa hata fırlatılır; kayıt başka kullanıcıya aitse hata fırlatılır; internet dışı hatada kayıt olsa bile hata fırlatılır; kayıtlı rolle açıldıktan sonra 30 saniye geçince (`fakeAsync`) rol yeniden okunur ve başarılı sonuç yerine geçer; Kayıt varken `fetchRoleState()` 3 saniyeden uzun sürerse (`fakeAsync`) kayıtlı rol döner; kayıt yokken uzun süren okuma beklenir ve sonucu döner; profil okuması 3 saniyeyi aşarsa internet hatası verir |
| `auth_controller_test.dart` | `signOut` başarılı olunca rol kaydı silinir; `signOut` internet hatası verip oturum cihazdan silinmişse sonuç `true` olur, rol kaydı ve analiz geçmişi silinir, denetleyici hata durumunda kalmaz; internet dışı hatada sonuç `false` olur |
| `offline_session_test.dart` | Ağı kesen sahte `http` istemcisiyle gerçek `SupabaseClient`: geçerli anahtarla ve **süresi dolmuş** anahtarla internetsiz açılışta `authStateProvider` hata vermez, `roleStateProvider` kayıtlı rolü döner. İnternet dışı bir akış hatası (`AuthException`) `authStateProvider`'da hata olarak kalır |
| `role_home_scaffold_offline_test.dart` | Profil internet hatası verince içerik, adsız selam, uyarı kartı ve kişi ikonu görünür, `ErrorView` görünmez; internet dışı hatada `ErrorView` görünür; uyarıdaki **Tekrar dene** profili yeniden okur |

Kayıtlı e-postayla tekrar kayıt (`identities` boş) Supabase'e bağlı olduğu için birim testiyle değil, cihazda elle denenir.

İnternetsiz açılış testleri (Bölüm 9) Supabase'e bağlanmaz: `SharedPreferences.setMockInitialValues({})` kullanılır; `AuthRepository` sahte bir sınıfla ya da provider geçersiz kılınarak değiştirilir; `offline_session_test.dart` ağı kesen sahte bir `http` istemcisiyle gerçek `SupabaseClient` kullanır.

## 9. İnternetsiz Açılış ve Çıkış

Daha önce giriş yapmış bir kullanıcı uygulamayı internet yokken açabilir ve cihazda çalışan özellikleri (analiz, Kül'ün hazır cevapları) kullanabilir. Bu bölüm açılış akışını (Bölüm 6 ve 7.1) ve çıkışı (Bölüm 7.5) bu duruma göre tamamlar. Ana sayfayı (`RoleHomeScaffold`) ve Modül 03, 09, 10'un cihaz verilerini kullandığı için modülün geri kalanıyla birlikte değil, o modüllerden sonra uygulanır (`pdd/README.md` Adım 1.1).

### 9.1 Neden

İnternetsiz açılışa özel bir kural olmasaydı, kullanıcı açılış ekranında kalıp yalnızca `ErrorView` ile **Tekrar dene** görürdü. Çünkü: oturum cihazda kayıtlı olduğu hâlde rol her açılışta veritabanından okunuyor (`rule.md` Bölüm 5) ve okunamayınca yönlendirici kullanıcıyı açılış ekranında tutar.

Oysa uygulamanın ana işi internetsiz de çalışır: analiz tamamen cihazda yapılıyor, kural seti ve Kül'ün cevapları önbellekte duruyor. Kullanıcı bu özelliklere internet yokken de ulaşabilmeli.

### 9.2 Özet

- Rol her başarılı okumada cihaza kaydedilir. Kayıt, kullanıcının kimliğiyle (`user.id`) birlikte tutulur.
- Açılışta rol okunamazsa ve hata **internet hatasıysa**, aynı kullanıcıya ait kayıtlı rol kullanılır. Kullanıcı rolünün ana sayfasına gider.
- Kayıtlı rolle açıldıysa rol 30 saniyede bir arka planda yeniden okunur. İnternet gelince güncel rol yerine geçer; rol değişmişse yönlendirici kullanıcıyı yeni ana sayfasına götürür.
- İnternet dışındaki hatalarda, kayıt yoksa veya kayıt başka kullanıcıya aitse açılış ekranında `ErrorView` ve **Tekrar dene** görünür.
- Oturum akışı, süresi dolmuş anahtar internetsiz yenilenemediğinde gelen internet hatasını yok sayar (Bölüm 9.7).
- Ana sayfa, profil internetsiz okunamazsa hata kutusu yerine normal içeriğini adsız bir selamla ve küçük bir internet uyarısıyla gösterir (Bölüm 9.9).

### 9.3 Güvenlik

Cihazdaki rol yalnızca **hangi ekranın açılacağına** karar vermek için kullanılır. Veriye erişimi belirlemez: her sorgu sunucuda RLS ile ve veritabanındaki gerçek role göre denetlenir (`pdd/veritabani.md`). Kayıt elle değiştirilse bile, örneğin `user` hesabı kaydı `admin` yapsa, admin ekranları açılır ama hiçbir admin verisi gelmez ve hiçbir işlem yapılamaz. İnternet gelince de rol sunucudan okunup kayıt düzelir.

Yalnızca rol kodu ve hesabın aktif olup olmadığı saklanır. Ad, e-posta ve benzeri kişisel bilgiler bu kayda yazılmaz.

### 9.4 `RoleCacheStore` (`lib/services/role_cache_store.dart`)

Projedeki diğer store'lar gibi (`AnalysisHistoryStore`, `SmsSettingsStore`) `SharedPreferences` kullanır.

| Anahtar | Tür | İçerik |
|---|---|---|
| `role_cache_user_id` | `String` | Kaydın ait olduğu kullanıcının kimliği |
| `role_cache_code` | `String` | `roles.code` (ör. `user`, `family_viewer`) |
| `role_cache_active` | `bool` | `user_roles.is_active` |

| Metot | Ne yapar |
|---|---|
| `Future<void> save(String userId, RoleState state)` | `state.role` `null` ise `clear()` çağırır. Değilse üç anahtarı yazar |
| `Future<RoleState?> load(String userId)` | Üç anahtar da varsa, `role_cache_user_id` verilen kimlikle aynıysa ve kod `AppRole.fromCode` ile bir role çevrilebiliyorsa `RoleState` döndürür; aksi hâlde `null` |
| `Future<void> clear()` | Üç anahtarı siler |

Store'un hataları yakalanır ve yok sayılır: `save` ve `clear` hata fırlatmaz, `load` hata durumunda `null` döndürür. Kayıt okunamazsa internetsiz açılış kuralı devreye girmez (açılışta `ErrorView`); başka bir şey bozulmaz.

`lib/providers/auth_provider.dart` içinde `roleCacheStoreProvider` (`Provider<RoleCacheStore>`) tanımlanır. Testler bunu geçersiz kılabilir.

### 9.5 İnternet Hatasını Tanıma

`lib/core/utils/network_error.dart` dosyasında `bool isNetworkError(Object error)` tanımlanır. Şu durumlarda `true` döner:

- `AppException` ve mesajı `AppStrings.noInternet` (`fetchRoleState` hataları bu biçimde fırlatır, Bölüm 4.1)
- `SocketException`, `TimeoutException` veya `AuthRetryableFetchException`
- `error.toString()` içinde `SocketException`, `Failed host lookup` veya `ClientException` geçiyorsa


### 9.6 `roleStateProvider`

Bölüm 5'teki tanım şöyle genişler (türü `FutureProvider<RoleState?>` olarak kalır, otomatik yeniden deneme yine kapalıdır):

1. Oturum yoksa `null` döner.
2. `fetchRoleState()` çağrılır.
   - **Başarılıysa:** sonuç `roleCacheStore.save(user.id, sonuç)` ile kaydedilir ve döndürülür. Satır yoksa (`role == null`) kayıt silinir.
   - **Hata internet hatasıysa** (`isNetworkError`): `roleCacheStore.load(user.id)` çağrılır. Kayıt varsa:
     - 30 saniyelik bir `Timer` kurulur; süre dolunca provider kendini yeniler (`ref.invalidateSelf()`). `ref.onDispose` içinde zamanlayıcı iptal edilir.
     - Kayıtlı `RoleState` döndürülür.
   - **Diğer durumlarda** (internet dışı hata ya da kayıt yok) hata aynen fırlatılır.
3. Kayıt kaydedilirken ya da okunurken oluşan hata sonucu değiştirmez (Bölüm 9.4).

Arka plandaki yenileme sırasında provider'ın önceki değeri korunur. Bölüm 6'ya göre bu durumda rol "yükleniyor" sayılmaz ve kullanıcı açılış ekranına atılmaz. Yenileme yine internet hatası verirse kayıtlı rol yeniden döner ve 30 saniye sonra tekrar denenir.

`RoleState` modelinde bunun için ayrı bir alan yoktur; `resolveRedirect` kayıtlı rolü de sunucudan okunmuş gibi kullanır.

### 9.7 Oturum Akışında İnternet Hatası

Paketin davranışı (kodu ve geçici bir testle doğrulandı `supabase_flutter` 2.18.5, `gotrue` 2.27.3):

- Cihazda kayıtlı oturum internetsiz açılışta da geri yüklenir; `currentUser` dolu kalır, kullanıcı çıkışa atılmaz.
- Oturum anahtarının süresi dolmuşsa (Supabase'de varsayılan 1 saat) paket anahtarı yenilemeye çalışır. Yenileme internet yüzünden başarısız olunca `AuthRetryableFetchException` hatasını `onAuthStateChange` akışına ekler. Bu yüzden `authStateProvider` hata durumuna geçer ve `roleStateProvider`, `fetchRoleState()` çağrısına gelmeden `ref.watch(authStateProvider.future)` satırında hata verir.

Düzeltme: `authStateProvider`, `authRepository.authStateChanges()` akışını kullanırken **yalnızca internet hatalarını** (`isNetworkError`, Bölüm 9.5) yok sayar; örneğin `stream.handleError((_) {}, test: isNetworkError)`. Diğer hatalar akışta aynen kalır. Böylece provider son oturum bilgisini korur, paket arka planda yenilemeyi denemeye devam eder ve internet gelince `tokenRefreshed` olayı normal biçimde gelir.

Bu süzme `AuthRepository`'de değil, yalnızca provider tanımındadır.

### 9.8 Zaman Sınırı

Ölçüm (ağı kesen testte): Supabase paketi başarısız sorguyu 3 kez daha dener; süresi dolmuş anahtarda her denemede anahtar yenilemesi de tekrarlanır. Zaman sınırı olmadan internetsiz açılışta açılış ekranı geçerli anahtarla yaklaşık 7, süresi dolmuş anahtarla yaklaşık 57 saniye sürüyor; ana sayfa içeriği bunun iki katı sürede geliyor.

Bu yüzden iki okuma provider içinde **3 saniyelik** zaman sınırıyla yapılır (`.timeout(const Duration(seconds: 3))`, süre bir sabitte tutulur):

- `roleStateProvider`: zaman sınırı **yalnızca cihazda aynı kullanıcının kaydı varsa** uygulanır. Kayıt okuması `fetchRoleState()`'ten önce yapılır. Kayıt yoksa (ör. ilk giriş) okuma eskisi gibi sınırsız beklenir; çünkü gösterilecek başka rol yoktur.
- `currentProfileProvider`: her zaman uygulanır.

`TimeoutException` internet hatası sayılır (`isNetworkError`). Böylece çok yavaş bağlantıda da kayıtlı rol ve adsız ana sayfa görünür, 30 saniyelik yeniden okumayla (Bölüm 9.6 ve 9.9) kendiliğinden düzelir. Zaman aşımına uğrayan istek arka planda bitebilir; sonucu kullanılmaz.

Zaman sınırı `AuthRepository`'de değil provider'lardadır; diğer ekranların okumalarında zaman sınırı yoktur.

### 9.9 Ana Sayfada Profil

`RoleHomeScaffold` (`lib/widgets/role_home_scaffold.dart`) profil okunurken hata olursa gövdede yalnızca `ErrorView` gösterseydi internetsiz açılışta ana sayfanın içeriği gizlenirdi. Bu yüzden:

- **Hata internet hatasıysa** (`isNetworkError`): ana sayfa normal içeriğiyle çizilir (`_content`). Ad bilinmediği için:
  - Selam adsız olur: `AppStrings.homeGreetingNoName` = `Merhaba!` . Rol kartındaki ve diğer yerlerdeki ad gerektiren metinler de adsız biçimiyle gösterilir; adsız biçimi olmayan bir metin varsa o parça gizlenir.
  - Profil düğmesinde baş harfler yerine `Icons.person_outline` görünür.
  - İçeriğin en üstüne (selamın altına, `hero`'nun üstüne) küçük bir uyarı kartı eklenir: `Icons.wifi_off_rounded`, metin `AppStrings.offlineHomeNotice` = `Bağlantı yok ya da çok yavaş. Bazı bilgiler bağlantı düzelince yüklenecek.` (zaman sınırı yavaş bağlantıda da devreye girdiği için metin yalnızca "internet yok" demez) ve sağda `Tekrar dene` (`TextButton`). `Tekrar dene` `currentProfileProvider` ve `roleStateProvider`'ı yeniler.
- **İnternet dışındaki hatalarda**: `ErrorView` ve `Tekrar dene`.

`currentProfileProvider` da internet hatası verdiğinde `roleStateProvider` gibi 30 saniye sonra kendini yeniler (`Timer` + `ref.invalidateSelf()`, `ref.onDispose` ile iptal); hatayı yine fırlatır. Böylece internet gelince ad ve uyarının kalkması kendiliğinden olur.

Kül'ün sohbeti ve sesli modu profil yoksa adsız karşılama yapar (`firstName == null`).

### 9.10 Kaydın Silinmesi

- `AuthController.signOut()`, Supabase'den çıkış başarılı olduktan sonra Modül 03'teki çıkış adımlarıyla birlikte `RoleCacheStore().clear()` (ya da `roleCacheStoreProvider` üzerinden `clear()`) çağırır. Hatası yok sayılır.
- Rol değişince (Modül 08 aileye katılma, Modül 09 rol bildirimi) `roleStateProvider` zaten geçersiz kılınıyor. Yeni okuma başarılı olunca kayıt kendiliğinden güncellenir; ayrıca bir şey yapılmaz.

### 9.11 İnternetsiz Çıkış

`gotrue` çıkışta önce oturumu cihazdan siler, sonra sunucuya haber vermeye çalışır. İnternet yoksa bu ikinci adım hata verir; yalnızca bu hataya bakılsaydı cihazdaki veriler (son analizler, SMS koruması ayarı, Kül önbelleği, rol kaydı) silinmeden kullanıcı giriş ekranına giderdi. Telefonu başka biri kullanabileceği için bu kabul edilmez.

Bu yüzden `AuthController.signOut()` şöyle çalışır:

1. `signOut` çağrılır.
2. Sonuç ne olursa olsun, çağrıdan sonra `authRepository.currentUser == null` ise cihazdaki veriler temizlenir (`_clearDeviceData`, rol kaydı dahil).
3. Dönüş değeri: işlem başarılıysa ya da hata **internet hatasıysa** ve oturum cihazdan silinmişse `true`. Bu durumda `authControllerProvider` hata durumunda bırakılmaz (`AsyncData`), ekranda hata mesajı çıkmaz. Diğer hatalarda `false`.

Sunucudaki oturum anahtarı kendi süresi dolunca geçersiz olur; ayrıca bir şey yapılmaz.

### 9.12 Bilinen Sınırlar

- İnternetsiz açılan ana sayfada sunucudan veri isteyen kartlar ve ekranlar kendi modüllerindeki internet yok durumunu gösterir (örneğin Bildirimler hata ve **Tekrar dene**). Bu bölüm onları değiştirmez.
- Hesap internet yokken askıya alınmışsa kullanıcı kayıtlı rolle ana sayfaya girer. Sunucuya giden her işlem RLS nedeniyle başarısız olur; internet gelince rol yeniden okunur ve kullanıcı `/suspended` ekranına yönlendirilir.

### 9.13 Telefonda Deneme

1. İnternet açıkken `user` hesabıyla giriş yap, ana sayfayı gör.
2. Uygulamayı son uygulamalar listesinden tamamen kapat.
3. Uçak modunu aç, uygulamayı başlat. Birkaç saniye içinde **ana sayfa** açılmalı: adsız selam, üstte internet uyarısı ve kartlar.
4. Asıl durum, anahtarın süresinin dolması: uygulamayı kapalı tutup **en az 1 saat** bekle, sonra uçak modunda aç. Yine ana sayfa açılmalı.
5. Bir SMS metnini analiz et: sonuç çıkmalı. Kül'e yazılı bir soru sor: hazır cevap gelmeli.
6. Uçak modunu kapat, yaklaşık 30 saniye bekle. Bildirimler gibi sunucu isteyen bir ekranı aç (hata görürsen **Tekrar dene**): veri gelmeli. Ana sayfada adın görünmeli, uyarı kartı kalkmalı.
7. İnternet açıkken çıkış yap. Uçak modunu aç, uygulamayı kapatıp aç: giriş ekranı görünmeli.
8. Tekrar giriş yap, bir mesaj analiz et. Uçak modunu aç ve **Çıkış yap**'a bas: hata mesajı çıkmadan giriş ekranına gidilmeli. İnternetle yeniden giriş yapınca **Son kontroller** boş olmalı.
