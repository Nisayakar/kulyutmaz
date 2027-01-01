# Modül 01 – Ek 1: İnternetsiz Açılış

Bu ek, Modül 01'deki açılış akışını (`logic.md` Bölüm 6 ve 7.1) değiştirir. Diğer bölümler aynen geçerlidir.

## 0. Sorun

Daha önce giriş yapmış bir kullanıcı, uygulamayı tamamen kapatıp internetsiz açtığında açılış ekranında kalıyor ve yalnızca `ErrorView` ile **Tekrar dene** görüyor. Bunun nedeni şu: oturum cihazda kayıtlı olduğu hâlde rol her açılışta veritabanından okunuyor (`rule.md` Bölüm 5) ve okunamayınca yönlendirici kullanıcıyı açılış ekranında tutuyor.

Oysa uygulamanın ana işi internetsiz de çalışıyor: analiz tamamen cihazda yapılıyor, kural seti ve Kül'ün cevapları önbellekte duruyor. Kullanıcı bu özelliklere internet yokken de ulaşabilmeli.

## 1. Çözüm Özeti

- Rol her başarılı okumada cihaza kaydedilir. Kayıt, kullanıcının kimliğiyle (`user.id`) birlikte tutulur.
- Açılışta rol okunamazsa ve hata **internet hatasıysa**, aynı kullanıcıya ait kayıtlı rol kullanılır. Kullanıcı rolünün ana sayfasına gider.
- Kayıtlı rolle açıldıysa rol 30 saniyede bir arka planda yeniden okunur. İnternet gelince güncel rol yerine geçer; rol değişmişse yönlendirici kullanıcıyı yeni ana sayfasına götürür.
- İnternet dışındaki hatalarda, kayıt yoksa veya kayıt başka kullanıcıya aitse eski davranış sürer: açılış ekranında `ErrorView` ve **Tekrar dene**.
- Oturum akışı, süresi dolmuş anahtar internetsiz yenilenemediğinde gelen internet hatasını yok sayar (Bölüm 5.1).
- Ana sayfa, profil internetsiz okunamazsa hata kutusu yerine normal içeriğini adsız bir selamla ve küçük bir internet uyarısıyla gösterir (Bölüm 6).

## 2. Güvenlik

Cihazdaki rol yalnızca **hangi ekranın açılacağına** karar vermek için kullanılır. Veriye erişimi belirlemez: her sorgu sunucuda RLS ile ve veritabanındaki gerçek role göre denetlenir (`pdd/veritabani.md`). Kayıt elle değiştirilse bile, örneğin `user` hesabı kaydı `admin` yapsa, admin ekranları açılır ama hiçbir admin verisi gelmez ve hiçbir işlem yapılamaz. İnternet gelince de rol sunucudan okunup kayıt düzelir.

Yalnızca rol kodu ve hesabın aktif olup olmadığı saklanır. Ad, e-posta ve benzeri kişisel bilgiler bu kayda yazılmaz.

## 3. `RoleCacheStore` (`lib/services/role_cache_store.dart`)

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

Store'un hataları yakalanır ve yok sayılır: `save` ve `clear` hata fırlatmaz, `load` hata durumunda `null` döndürür. Kaydın okunamaması uygulamayı eski davranışa döndürür, başka bir şeyi bozmaz.

`lib/providers/auth_provider.dart` içinde `roleCacheStoreProvider` (`Provider<RoleCacheStore>`) tanımlanır. Testler bunu geçersiz kılabilir.

## 4. İnternet Hatasını Tanıma

`lib/core/utils/network_error.dart` dosyasında `bool isNetworkError(Object error)` tanımlanır. Şu durumlarda `true` döner:

- `AppException` ve mesajı `AppStrings.noInternet` (`fetchRoleState` hataları bu biçimde fırlatır, `logic.md` Bölüm 4.1)
- `SocketException`, `TimeoutException` veya `AuthRetryableFetchException`
- `error.toString()` içinde `SocketException`, `Failed host lookup` veya `ClientException` geçiyorsa

Projede aynı işi yapan bir yardımcı zaten varsa yeni dosya açılmaz, o kullanılır ve eksik durumlar ona eklenir. Hangisinin kullanıldığı sonuç özetinde belirtilir.

## 5. `roleStateProvider` Değişikliği

`logic.md` Bölüm 5'teki tanım şöyle genişler (türü `FutureProvider<RoleState?>` olarak kalır, otomatik yeniden deneme yine kapalıdır):

1. Oturum yoksa `null` döner (eskisi gibi).
2. `fetchRoleState()` çağrılır.
   - **Başarılıysa:** sonuç `roleCacheStore.save(user.id, sonuç)` ile kaydedilir ve döndürülür. Satır yoksa (`role == null`) kayıt silinir.
   - **Hata internet hatasıysa** (`isNetworkError`): `roleCacheStore.load(user.id)` çağrılır. Kayıt varsa:
     - 30 saniyelik bir `Timer` kurulur; süre dolunca provider kendini yeniler (`ref.invalidateSelf()`). `ref.onDispose` içinde zamanlayıcı iptal edilir.
     - Kayıtlı `RoleState` döndürülür.
   - **Diğer durumlarda** (internet dışı hata ya da kayıt yok) hata aynen fırlatılır.
3. Kayıt kaydedilirken ya da okunurken oluşan hata sonucu değiştirmez (Bölüm 3).

Arka plandaki yenileme sırasında provider'ın önceki değeri korunur. `logic.md` Bölüm 6'ya göre bu durumda rol "yükleniyor" sayılmaz ve kullanıcı açılış ekranına atılmaz. Yenileme yine internet hatası verirse kayıtlı rol yeniden döner ve 30 saniye sonra tekrar denenir.

`RoleState` modeline yeni alan eklenmez. Yönlendirme kuralları (`resolveRedirect`) ve testleri değişmez.

## 5.1 Oturum Akışında İnternet Hatası

Paket kodu ve geçici bir testle doğrulandı (`supabase_flutter` 2.18.5, `gotrue` 2.27.3):

- Cihazda kayıtlı oturum internetsiz açılışta da geri yüklenir; `currentUser` dolu kalır, kullanıcı çıkışa atılmaz.
- Oturum anahtarının süresi dolmuşsa (Supabase'de varsayılan 1 saat) paket anahtarı yenilemeye çalışır. Yenileme internet yüzünden başarısız olunca `AuthRetryableFetchException` hatasını `onAuthStateChange` akışına ekler. Bu yüzden `authStateProvider` hata durumuna geçer ve `roleStateProvider`, `fetchRoleState()` çağrısına gelmeden `ref.watch(authStateProvider.future)` satırında hata verir.

Düzeltme: `authStateProvider`, `authRepository.authStateChanges()` akışını kullanırken **yalnızca internet hatalarını** (`isNetworkError`, Bölüm 4) yok sayar; örneğin `stream.handleError((_) {}, test: isNetworkError)`. Diğer hatalar akışta aynen kalır. Böylece provider son oturum bilgisini korur, paket arka planda yenilemeyi denemeye devam eder ve internet gelince `tokenRefreshed` olayı normal biçimde gelir.

Bu değişiklik `AuthRepository`'yi değiştirmez; yalnızca provider tanımına eklenir.

## 5.2 Zaman Sınırı

Ölçüm (ağı kesen testte): Supabase paketi başarısız sorguyu 3 kez daha dener; süresi dolmuş anahtarda her denemede anahtar yenilemesi de tekrarlanır. Zaman sınırı olmadan internetsiz açılışta açılış ekranı geçerli anahtarla yaklaşık 7, süresi dolmuş anahtarla yaklaşık 57 saniye sürüyor; ana sayfa içeriği bunun iki katı sürede geliyor.

Bu yüzden iki okuma provider içinde **3 saniyelik** zaman sınırıyla yapılır (`.timeout(const Duration(seconds: 3))`, süre bir sabitte tutulur):

- `roleStateProvider`: zaman sınırı **yalnızca cihazda aynı kullanıcının kaydı varsa** uygulanır. Kayıt okuması `fetchRoleState()`'ten önce yapılır. Kayıt yoksa (ör. ilk giriş) okuma eskisi gibi sınırsız beklenir; çünkü gösterilecek başka rol yoktur.
- `currentProfileProvider`: her zaman uygulanır.

`TimeoutException` internet hatası sayılır (`isNetworkError`). Böylece çok yavaş bağlantıda da kayıtlı rol ve adsız ana sayfa görünür, 30 saniyelik yeniden okumayla (Bölüm 5 ve 6) kendiliğinden düzelir. Zaman aşımına uğrayan istek arka planda bitebilir; sonucu kullanılmaz.

Zaman sınırı `AuthRepository`'ye değil provider'lara eklenir; diğer ekranların okumaları değişmez.

## 6. Ana Sayfada Profil

`RoleHomeScaffold` (`lib/widgets/role_home_scaffold.dart`) profil okunurken hata olursa şimdiye kadar gövdede yalnızca `ErrorView` gösteriyordu. İnternetsiz açılışta bu, ana sayfanın içeriğini gizler. Değişiklik:

- **Hata internet hatasıysa** (`isNetworkError`): ana sayfa normal içeriğiyle çizilir (`_content`). Ad bilinmediği için:
  - Selam adsız olur: `AppStrings.homeGreetingNoName` = `Merhaba!` (yeni metin). Rol kartındaki ve diğer yerlerdeki ad gerektiren metinler de adsız biçimiyle gösterilir; adsız biçimi olmayan bir metin varsa o parça gizlenir.
  - Profil düğmesinde baş harfler yerine `Icons.person_outline` görünür.
  - İçeriğin en üstüne (selamın altına, `hero`'nun üstüne) küçük bir uyarı kartı eklenir: `Icons.wifi_off_rounded`, metin `AppStrings.offlineHomeNotice` = `Bağlantı yok ya da çok yavaş. Bazı bilgiler bağlantı düzelince yüklenecek.` (zaman sınırı yavaş bağlantıda da devreye girdiği için metin yalnızca "internet yok" demez) ve sağda `Tekrar dene` (`TextButton`). `Tekrar dene` `currentProfileProvider` ve `roleStateProvider`'ı yeniler.
- **İnternet dışındaki hatalarda** eski davranış sürer: `ErrorView` ve `Tekrar dene`.

`currentProfileProvider` da internet hatası verdiğinde `roleStateProvider` gibi 30 saniye sonra kendini yeniler (`Timer` + `ref.invalidateSelf()`, `ref.onDispose` ile iptal); hatayı yine fırlatır. Böylece internet gelince ad ve uyarının kalkması kendiliğinden olur.

Kül'ün sohbeti ve sesli modu profil yoksa zaten adsız karşılama yapar (`firstName == null`); değişmez.

## 7. Kaydın Silinmesi

- `AuthController.signOut()`, Supabase'den çıkış başarılı olduktan sonra Modül 03'teki çıkış adımlarıyla birlikte `RoleCacheStore().clear()` (ya da `roleCacheStoreProvider` üzerinden `clear()`) çağırır. Hatası yok sayılır.
- Rol değişince (Modül 08 aileye katılma, Modül 09 rol bildirimi) `roleStateProvider` zaten geçersiz kılınıyor. Yeni okuma başarılı olunca kayıt kendiliğinden güncellenir; ayrıca bir şey yapılmaz.

## 7.1 İnternetsiz Çıkış

`gotrue` çıkışta önce oturumu cihazdan siler, sonra sunucuya haber vermeye çalışır. İnternet yoksa bu ikinci adım hata verir; `AuthController.signOut()` `false` döner ve cihazdaki veriler (son analizler, SMS koruması ayarı, Kül önbelleği, rol kaydı) **silinmez**, oysa kullanıcı giriş ekranına gider. Telefonu başka biri kullanabileceği için bu kabul edilmez.

Değişiklik (`AuthController.signOut()`):

1. `signOut` çağrılır (eskisi gibi).
2. Sonuç ne olursa olsun, çağrıdan sonra `authRepository.currentUser == null` ise cihazdaki veriler temizlenir (`_clearDeviceData`, rol kaydı dahil).
3. Dönüş değeri: işlem başarılıysa ya da hata **internet hatasıysa** ve oturum cihazdan silinmişse `true`. Bu durumda `authControllerProvider` hata durumunda bırakılmaz (`AsyncData`), ekranda hata mesajı çıkmaz. Diğer hatalarda eskisi gibi `false`.

Sunucudaki oturum anahtarı kendi süresi dolunca geçersiz olur; ayrıca bir şey yapılmaz.

## 8. Bilinen Sınırlar

- İnternetsiz açılan ana sayfada sunucudan veri isteyen kartlar ve ekranlar kendi modüllerindeki internet yok durumunu gösterir (örneğin Bildirimler hata ve **Tekrar dene**). Bu ek onları değiştirmez.
- Hesap internet yokken askıya alınmışsa kullanıcı kayıtlı rolle ana sayfaya girer. Sunucuya giden her işlem RLS nedeniyle başarısız olur; internet gelince rol yeniden okunur ve kullanıcı `/suspended` ekranına yönlendirilir.

## 9. Testler

Testler Supabase'e bağlanmaz. `SharedPreferences.setMockInitialValues({})` kullanılır; `AuthRepository` sahte bir sınıfla ya da provider geçersiz kılınarak değiştirilir.

| Dosya | Senaryolar |
|---|---|
| `test/role_cache_store_test.dart` | `save` sonrası `load` aynı rolü ve aktiflik bilgisini döner; başka kullanıcı kimliğiyle `load` `null` döner; bilinmeyen rol kodu `null` döner; `role == null` ile `save` kaydı siler; `clear` sonrası `load` `null` döner |
| `test/network_error_test.dart` | `AppException(AppStrings.noInternet)`, `SocketException`, `TimeoutException` ve metninde `Failed host lookup` geçen hata `true`; `AppException(AppStrings.genericError)` ve `PostgrestException` `false` |
| `test/role_state_provider_test.dart` | Başarılı okuma rolü döndürür ve kaydeder; internet hatasında aynı kullanıcının kaydı varsa kayıtlı rol döner; internet hatasında kayıt yoksa hata fırlatılır; kayıt başka kullanıcıya aitse hata fırlatılır; internet dışı hatada kayıt olsa bile hata fırlatılır; kayıtlı rolle açıldıktan sonra 30 saniye geçince (`fakeAsync`) rol yeniden okunur ve başarılı sonuç yerine geçer |
| `test/auth_controller_test.dart` (varsa ek, yoksa yeni) | `signOut` başarılı olunca rol kaydı silinir; `signOut` internet hatası verip oturum cihazdan silinmişse sonuç `true` olur, rol kaydı ve analiz geçmişi silinir, denetleyici hata durumunda kalmaz; internet dışı hatada sonuç `false` olur |
| `test/role_state_provider_test.dart` (ek) | Kayıt varken `fetchRoleState()` 3 saniyeden uzun sürerse (`fakeAsync`) kayıtlı rol döner; kayıt yokken uzun süren okuma beklenir ve sonucu döner; profil okuması 3 saniyeyi aşarsa internet hatası verir |
| `test/offline_session_test.dart` | Ağı kesen sahte `http` istemcisiyle gerçek `SupabaseClient`: geçerli anahtarla ve **süresi dolmuş** anahtarla internetsiz açılışta `authStateProvider` hata vermez, `roleStateProvider` kayıtlı rolü döner. İnternet dışı bir akış hatası (`AuthException`) `authStateProvider`'da hata olarak kalır |
| `test/role_home_scaffold_offline_test.dart` | Profil internet hatası verince içerik, adsız selam, uyarı kartı ve kişi ikonu görünür, `ErrorView` görünmez; internet dışı hatada `ErrorView` görünür; uyarıdaki **Tekrar dene** profili yeniden okur |

## 10. Telefonda Deneme

1. İnternet açıkken `user` hesabıyla giriş yap, ana sayfayı gör.
2. Uygulamayı son uygulamalar listesinden tamamen kapat.
3. Uçak modunu aç, uygulamayı başlat. Birkaç saniye içinde **ana sayfa** açılmalı: adsız selam, üstte internet uyarısı ve kartlar.
4. Asıl durum, anahtarın süresinin dolması: uygulamayı kapalı tutup **en az 1 saat** bekle, sonra uçak modunda aç. Yine ana sayfa açılmalı.
5. Bir SMS metnini analiz et: sonuç çıkmalı. Kül'e yazılı bir soru sor: hazır cevap gelmeli.
6. Uçak modunu kapat, yaklaşık 30 saniye bekle. Bildirimler gibi sunucu isteyen bir ekranı aç (hata görürsen **Tekrar dene**): veri gelmeli. Ana sayfada adın görünmeli, uyarı kartı kalkmalı.
7. İnternet açıkken çıkış yap. Uçak modunu aç, uygulamayı kapatıp aç: giriş ekranı görünmeli.
8. Tekrar giriş yap, bir mesaj analiz et. Uçak modunu aç ve **Çıkış yap**'a bas: hata mesajı çıkmadan giriş ekranına gidilmeli. İnternetle yeniden giriş yapınca **Son kontroller** boş olmalı.
