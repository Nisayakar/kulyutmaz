# Modül 09 – Ek 1: Push Bildirimleri (FCM)

Bu ek, Modül 09'daki hesap bildirimlerini uygulama **tamamen kapalıyken** de telefona ulaştırır. Modül 09'un geri kalanı (zil, Bildirimler ekranı, okundu bilgisi, Realtime) aynen geçerlidir.

## 0. Sorun

Bildirimler şu an Supabase Realtime bağlantısıyla geliyor. Uygulama ön plandayken ya da arka plandayken bağlantı açık olduğu için bildirim geliyor. Android uygulamanın sürecini sonlandırınca bağlantı da kapanıyor; ihbar sonucu ya da aile uyarısı ancak uygulama yeniden açılınca görünüyor (`base.md` Bölüm 3).

Android'de uygulama kapalıyken mesaj alabilmenin yolu Google'ın Firebase Cloud Messaging (FCM) servisidir. Telefonda Google Play Hizmetleri sürekli çalışır ve FCM mesajlarını uygulama adına alır.

## 1. Akış

1. Kullanıcı giriş yapınca uygulama Firebase'den bu telefona özel bir adres (**token**) alır ve `register_device_token` fonksiyonuyla Supabase'e kaydeder (`device_tokens` tablosu).
2. Herhangi bir modül `notifications` tablosuna kayıt ekleyince `notifications_push` tetikleyicisi, `pg_net` ile `send-push` Edge Function'ını çağırır.
3. `send-push`, kullanıcının token'larını okur ve her birine FCM üzerinden **yalnızca veri içeren** (data-only) bir mesaj gönderir.
4. Telefonda mesaj gelince uygulama (kapalıysa arka planda kısa süreliğine başlatılır) bildirimi **kendisi** gösterir. Göstermeden önce mesajın bu telefonda şu an giriş yapmış kullanıcıya ait olduğunu ve **Telefon bildirimleri** ayarının açık olduğunu kontrol eder.

Bildirim yalnızca uygulama tarafından gösterildiği için:

- Çıkış yapılmış telefonda eski hesabın bildirimi görünmez (internetsiz çıkışta bile; Bölüm 6.6).
- Uygulama açıkken hem Realtime hem FCM aynı bildirimi getirse de ikisi **aynı bildirim numarasını** kullanır; Android ikincisini birincinin üstüne yazar ve ses yalnızca bir kez çıkar (Bölüm 6.1).

## 2. Gizlilik ve Güvenlik

- **Ne gider:** Bildirimin başlığı ve metni (ör. `İhbarın doğrulandı`, `Ayşe seni bir dolandırıcılık mesajına karşı uyardı.`), bildirim türü ve iki kimlik numarası. Bu bilgiler Google'ın FCM sunucularından geçer. SMS metinleri, analiz sonuçları ve ihbar içerikleri bildirim metinlerinde yer almaz ve FCM'e gitmez.
- **Token'lar:** `device_tokens` tablosunda RLS açıktır ve hiçbir politika yoktur; uygulama tabloyu okuyamaz, yazamaz. Yalnızca `security definer` fonksiyonlar (`register_device_token`, `unregister_device_token`) kendi satırlarını ekler ve siler. `send-push` tabloyu sunucu anahtarıyla okur.
- **`send-push` kimin çağırabileceği:** Fonksiyon kullanıcı oturumu beklemez (veritabanı çağırdığı için "Verify JWT" kapalıdır). Bunun yerine her istekte `x-push-secret` başlığında Vault'taki paylaşılan secret aranır; yoksa ya da yanlışsa `401` döner. Böylece dışarıdan kimse bu fonksiyonla bildirim gönderemez.
- **Anahtarlar:** Firebase hizmet hesabı (`FCM_SERVICE_ACCOUNT`) ve paylaşılan secret (`PUSH_WEBHOOK_SECRET`) yalnızca Supabase secret olarak durur. Fonksiyon adresi ve secret, veritabanı tarafında Vault'ta durur. `google-services.json` repoya eklenmez (`.gitignore`, Bölüm 5).
- Bir hesap en fazla 5 telefonda kayıtlı kalır. Aynı telefonda başka hesapla giriş yapılınca token yeni hesaba geçer. FCM'in geçersiz dediği token'lar `send-push` tarafından silinir. Hesap silinince token'ları da silinir.

## 3. Veritabanı (`supabase/migrations/012_push.sql`)

Dosya **hazır gelir**; Claude Code oluşturmaz ve değiştirmez. Supabase SQL Editor'de elle çalıştırılır (Bölüm 9). İçeriği:

| Öğe | Görevi |
|---|---|
| `pg_net` eklentisi | Veritabanından HTTP isteği. İstek, bildirimi ekleyen işlem tamamlandıktan sonra arka planda gider |
| `device_tokens (token text pk, user_id uuid → auth.users on delete cascade, updated_at)` | 23. tablo. Token 20–4096 karakter |
| `register_device_token(p_token text)` | Oturum yoksa `not_authenticated`, token geçersizse `invalid_token`. Token'ı ekler ya da giriş yapan kullanıcıya geçirir; kullanıcının en yeni 5 token'ı dışındakileri siler |
| `unregister_device_token(p_token text)` | Giriş yapan kullanıcının bu token'ını siler; başkasınınkine dokunmaz |
| `notify_push()` + `notifications_push` tetikleyicisi | `notifications`'a her eklemede, kullanıcının kayıtlı telefonu varsa `send-push`'a `{notification_id, user_id, type, title, body}` gönderir. Vault'ta `push_function_url` ya da `push_webhook_secret` yoksa hiçbir şey yapmaz. Hiçbir hata bildirimin eklenmesini engellemez |

Yerel PostgreSQL'de (pg_net ve Vault taklit edilerek) denendi: oturumsuz ve kısa token reddedilir; aynı token iki kez kaydedilince tek satır kalır; 6. telefonda en eski silinir; token başka hesaba geçer; başkasının token'ı silinemez; kullanıcı tabloyu okuyamaz; secret yokken istek gitmez; secret varken tek istek doğru başlıkla gider; telefonu olmayan kullanıcı için istek gitmez; ağ hatasında bildirim yine eklenir.

## 4. Sunucu Fonksiyonu (`supabase/functions/send-push/index.ts`)

Dosya **hazır gelir**; Claude Code oluşturmaz ve değiştirmez. Supabase panelinden elle kurulur (Bölüm 9).

| Durum | Cevap |
|---|---|
| `POST` değil | `405` |
| `PUSH_WEBHOOK_SECRET` tanımlı değil | `503 not_configured` |
| `x-push-secret` yok ya da yanlış (sabit süreli karşılaştırma) | `401` |
| Gövde geçersiz (kimlikler UUID değil, bilinmeyen tür, boş başlık/metin) | `400`. Başlık ve metin 500 karakterde kesilir |
| `FCM_SERVICE_ACCOUNT` yok ya da bozuk | `503 not_configured` |
| Token okunamadı | `502 database` |
| Google erişim anahtarı alınamadı | `502 oauth` |
| Başarılı | `200 {sent, removed, failed}` |

- Google erişim anahtarı, hizmet hesabının özel anahtarıyla imzalanan bir JWT (RS256) karşılığında alınır ve bir saat boyunca tekrar kullanılır.
- Mesaj: `{message: {token, data: {notification_id, user_id, type, title, body}, android: {priority: "HIGH", ttl: "86400s"}}}`. `notification` alanı **yoktur** (Bölüm 1).
- FCM `404` ya da `UNREGISTERED` dönerse token silinir; geçici hatalarda (ör. `503`) silinmez.
- Sunucu anahtarı Supabase'in fonksiyonlara kendiliğinden verdiği `SUPABASE_SERVICE_ROLE_KEY`'dir; yoksa `SUPABASE_SECRET_KEYS` içindeki `default` anahtarı kullanılır.
- Bildirim içeriği log'a yazılmaz.

Taklit ağla 25 test geçti: JWT imzası ve alanları, veri mesajı biçimi, anahtar önbelleği ve yenilenmesi, geçersiz token silme, tüm hata durumları.

## 5. Paketler ve Android Ayarı

`pubspec.yaml`'a eklenir:

| Paket | Sürüm | Kullanım |
|---|---|---|
| `firebase_core` | `firebase_messaging` 17.0.1 ile uyumlu en son 5.x sürüm (tam sürüm yazılır) | Firebase'in başlatılması |
| `firebase_messaging` | 17.0.1 | FCM token'ı ve mesajların alınması |

Bu sürümler Flutter 3.41.9 / Dart 3.11.5 ile çözülemezse ya da Flutter, Kotlin veya Android Gradle Plugin yükseltmesi gerektirirse **dur ve sor**; sürüm yükseltme. Seçilen `firebase_core` sürümü sonuç özetinde yazılır.

Android:

- `android/settings.gradle.kts` `plugins` bloğuna `id("com.google.gms.google-services") version "4.6.0" apply false` (Firebase konsolunun Aralık 2026'da önerdiği sürüm), `android/app/build.gradle.kts` `plugins` bloğuna `id("com.google.gms.google-services")` eklenir. Firebase konsolunun önerdiği `firebase-bom` ve `firebase-analytics` bağımlılıkları **eklenmez**; Firebase'i Flutter paketleri getirir, Analytics kullanılmaz. Proje Groovy (`.gradle`) kullanıyorsa aynı satırlar Groovy biçiminde eklenir.
- `android/app/google-services.json` dosyasını geliştirici Firebase konsolundan indirip koyar (Bölüm 9). Kodda Firebase ayarı (`firebase_options.dart`) **oluşturulmaz**; Android ayarı bu dosyadan okunur. FlutterFire CLI kullanılmaz.
- `.gitignore`'a eklenir: `android/app/google-services.json` ve `*firebase-adminsdk*.json` (hizmet hesabı dosyası yanlışlıkla klasöre düşerse diye).
- `minSdk` 24 olarak kalır (`firebase_messaging` 17 de 24 ister).

## 6. Uygulama Tarafı

### 6.1 Ortak bildirim numarası

`lib/services/notification_format.dart` dosyasına:

`int notificationDisplayId(String uuid)`: UUID'deki tireler atılır, ilk 8 onaltılık karakter tamsayıya çevrilir ve `& 0x7fffffff` uygulanır. Çevrilemezse `uuid.hashCode & 0x7fffffff`. Dart'ın `String.hashCode` değeri ayrı çalışan arka plan işleminde aynı çıkacağı garanti olmadığı için numara metnin kendisinden hesaplanır.

`RiskNotificationService` (Modül 09 `logic.md` Bölüm 6) değişir:

- Yeni metot `Future<void> showAccountMessage({required String id, required String title, required String body})`: numara `notificationDisplayId(id)`; kanal ve görünüm Modül 09 Bölüm 6'daki `account_updates` ile aynıdır, ek olarak `onlyAlertOnce: true`.
- `showAccountNotification(AppNotification notification)` artık `showAccountMessage(id: notification.id, title: notification.title, body: notification.body)` çağırır.

### 6.2 `PushStore` (`lib/services/push_store.dart`)

`SharedPreferences` üzerinde; hataları yakalar (okuma hatasında `null`).

| Metot | Anahtar |
|---|---|
| `Future<String?> userId()` / `Future<void> setUserId(String id)` | `push_user_id`: bu telefonda bildirim gösterilecek hesap |
| `Future<String?> token()` / `Future<void> setToken(String token)` | `push_token`: en son kaydedilen token |
| `Future<void> clear()` | İkisini de siler |

`userId()` okunmadan önce `reload()` çağrılır; arka plandaki işlem ön plandaki değişikliği görmelidir.

### 6.3 Gösterim kararı (`lib/services/push_messages.dart`)

```dart
/// FCM veri mesajından gösterilecek bildirim; gösterilmeyecekse null.
PushMessage? pushMessageToShow(
  Map<String, dynamic> data, {
  required String? currentUserId,
  required bool notificationsEnabled,
})
```

`PushMessage` aynı dosyada: `id`, `title`, `body`. `null` döndüğü durumlar: `notificationsEnabled` `false`; `currentUserId` `null` ya da `data['user_id']` ile aynı değil; `notification_id`, `title` veya `body` boş ya da metin değil.

`Future<void> handlePushData(Map<String, dynamic> data, {required PushStore store, required AppSettingsStore settings, required RiskNotificationService notifier})`: `pushMessageToShow(data, currentUserId: await store.userId(), notificationsEnabled: await settings.accountNotificationsEnabled())` doluysa `notifier.showAccountMessage(...)`. Tüm hatalar yakalanır.

### 6.4 Arka plan işleyicisi (`lib/services/push_background.dart`)

```dart
@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async
```

Modül 03'teki arka plan SMS işleyicisiyle aynı kalıp: `DartPluginRegistrant.ensureInitialized()`, `await Firebase.initializeApp()` (hata yok sayılır), yeni bir `RiskNotificationService` oluşturup dokunma dinleyicisi olmadan `initialize()`, sonra `handlePushData(message.data, store: PushStore(), settings: AppSettingsStore(), notifier: service)`. Tüm hatalar yakalanır.

### 6.5 Firebase'e erişim (`lib/services/push_service.dart`)

Testlerde Firebase'e bağlanmamak için ince bir arayüz:

```dart
abstract class PushService {
  Future<String?> getToken();
  Stream<String> get onTokenRefresh;
  Stream<Map<String, dynamic>> get onForegroundMessage; // onMessage → message.data
  Future<void> deleteToken();
}
```

`FirebasePushService implements PushService`, `FirebaseMessaging.instance` ile çalışır. `pushServiceProvider` (`Provider<PushService?>`) varsayılan olarak `null` döner; `main.dart` Firebase başarıyla başlatılırsa `FirebasePushService()` ile değiştirir (`overrideWithValue`). `null` iken push tamamen kapalıdır ve uygulama eskisi gibi yalnızca Realtime ile çalışır (ör. Google Play Hizmetleri olmayan telefon, testler). `google-services.json` olmadan ise uygulama **derlenmez** (Google Services Gradle eklentisi dosyayı arar); dosya `.env` gibi repoya girmez ve projeyi derleyecek kişiye ayrıca verilir.

`PushRepository` (`lib/repositories/push_repository.dart`): `Future<void> register(String token)` → `rpc('register_device_token', params: {'p_token': token})`, `Future<void> unregister(String token)` → `rpc('unregister_device_token', ...)`. Hatalar `mapDatabaseError` ile çevrilir.

### 6.6 Kayıt ve çıkış

`lib/providers/notification_provider.dart` içine `pushRegistrationProvider` (`Provider<void>`):

1. `final push = ref.watch(pushServiceProvider);` `null` ise hiçbir şey yapmaz.
2. `userId`, `notificationRealtimeProvider` gibi `authStateProvider.select(...)` ile izlenir; yalnızca kullanıcı değişince yeniden kurulur. `null` ise hiçbir şey yapmaz.
3. `final enabled = ref.watch(accountNotificationsProvider).value;` `null` ise (yükleniyor) bekler.
4. `enabled == false`: kayıtlı token varsa `unregister` çağrılır; `PushStore.clear()`. Bitti.
5. `enabled == true`: `await store.setUserId(userId)`; `getToken()`; token doluysa `register(token)` ve `setToken(token)`. `onTokenRefresh` dinlenir; yeni token gelince aynı kayıt yapılır (`ref.onDispose` ile abonelik kapanır). `onForegroundMessage` dinlenir; her mesaj `handlePushData` ile işlenir (uygulama açıkken Realtime aynı bildirimi getirmişse aynı numarayla üstüne yazılır).
6. Tüm hatalar yakalanır ve yok sayılır; kayıt bir sonraki açılışta yeniden denenir.

`lib/app.dart`: `build` içinde `ref.watch(pushRegistrationProvider);` (Realtime provider'ının yanında). Modül 03'teki `onResume` adımında `pushRegistrationProvider` da geçersiz kılınır; böylece internetsizken yapılamayan kayıt uygulama öne gelince tekrar denenir.

`AuthController.signOut()` (Modül 01 Ek 1 Bölüm 7.1'deki hâli) değişir:

1. **Çıkıştan önce** (oturum hâlâ açıkken): `PushStore.token()` doluysa `unregister(token)` 3 saniyelik zaman sınırıyla çağrılır; hatası yok sayılır.
2. Çıkış eskisi gibi yapılır.
3. Cihaz verileri temizlenirken (`_clearDeviceData`) ek olarak `PushStore.clear()` ve `pushService?.deleteToken()` (hatası yok sayılır). Token silinince FCM eski token'ı geçersiz sayar ve `send-push` onu tablodan siler.

İnternet yokken 1. ve 3. adımdaki sunucu işleri başarısız olabilir; ama `push_user_id` silindiği için telefona gelen eski hesabın mesajları gösterilmez (Bölüm 6.3).

### 6.7 `lib/main.dart`

`Supabase.initialize`'dan sonra:

```dart
PushService? push;
try {
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
  push = FirebasePushService();
} catch (_) {
  // Firebase yoksa uygulama yalnızca Realtime bildirimleriyle çalışır.
}
```

`ProviderScope` override'larına `if (push != null) pushServiceProvider.overrideWithValue(push)` eklenir.

### 6.8 Metin

Ayarlar ekranındaki **Telefon bildirimleri** anahtarının alt yazısı (Modül 09 `screen.md`) değişir: `İhbar sonucu, itiraz, aile uyarısı ve rol değişikliği bildirimlerini, uygulama kapalıyken de telefonun bildirim çubuğunda göster.`

## 6.9 Uygulama Sırasında Verilen Kararlar

- **Token metotları:** `firebase_messaging` 17, `getToken`, `onTokenRefresh` ve `deleteToken` metotlarını kullanımdan kalkacak olarak işaretler. Yerlerine gelen `register()` / `onRegistered` FCM token'ı yerine Firebase Installation ID verir; `send-push` FCM token'ıyla gönderdiği için eski metotlar kullanılır ve uyarı yalnızca `push_service.dart` dosyasında susturulur.
- **Ayar kapatılınca sıra:** Önce telefondaki kayıt (`PushStore.clear()`), sonra sunucudaki token silinir. Yavaş bağlantıda da bildirim hemen kesilir.
- **Çıkış:** `deleteToken` için de 3 saniyelik sınır vardır; çıkış düğmesi bu sırada yükleniyor durumundadır.
- **Provider'ların yeri:** `pushServiceProvider`, `pushStoreProvider` ve `pushRepositoryProvider`, dosyalar birbirini döngüyle içe aktarmasın diye `lib/providers/push_provider.dart` dosyasındadır; `pushRegistrationProvider` `notification_provider.dart` içindedir.
- **Sürümler:** `firebase_core` 5.1.0 (`firebase_messaging` 17.0.1 en az bunu ister). Flutter, Kotlin ve Gradle yükseltmesi gerekmedi.

## 7. Kapsam Dışı

- Bildirime dokununca belirli bir ekranın açılması (Modül 09'daki gibi dokunmak yalnızca uygulamayı açar).
- iOS.
- Risk uyarıları (otomatik SMS koruması) değişmez; onlar zaten telefonda üretilir.

## 8. Testler

Testler Firebase'e ve Supabase'e bağlanmaz; `PushService` sahte bir sınıfla verilir.

| Dosya | Senaryolar |
|---|---|
| `test/notification_format_test.dart` (ek) | `notificationDisplayId` aynı UUID için her zaman aynı, iki farklı UUID için farklı, sonuç pozitif; tiresiz ve bozuk metinde de pozitif sayı |
| `test/push_messages_test.dart` | Doğru kullanıcı ve açık ayarla mesaj döner; ayar kapalı, kullanıcı farklı, kullanıcı `null`, başlık ya da metin boş → `null`. `handlePushData` sahte bildirim servisiyle doğru numara ve metni gösterir, gösterilmeyecek mesajda hiçbir şey göstermez |
| `test/push_store_test.dart` | Kaydet/oku/temizle |
| `test/push_registration_test.dart` | `pushServiceProvider` `null` iken hiçbir şey yapılmaz; ayar açıkken token alınıp `register` çağrılır ve `push_user_id` yazılır; token yenilenince yeniden `register`; ayar kapatılınca `unregister` ve store temizlenir; `register` hata verince provider hata durumuna düşmez; ön plan mesajı gösterilir |
| `test/auth_controller_test.dart` (ek) | Çıkışta önce `unregister`, sonra çıkış; ardından `PushStore` temizlenir ve `deleteToken` çağrılır; `unregister` internet hatası verse de çıkış başarılıdır |
| `test/risk_notification_service_test.dart` (varsa ek) | `showAccountNotification` ile `showAccountMessage` aynı numarayı kullanır |

## 9. Elle Yapılacaklar

Claude Code'u çalıştırmadan **önce** (1–3), sonra (4–7):

1. **Paket adını bul:** `android/app/build.gradle.kts` içindeki `applicationId` değeri.
2. **Firebase projesi:** console.firebase.google.com → **Proje oluştur** (Google Analytics gerekmez) → **Android uygulaması ekle** → paket adı 1. adımdaki değer → `google-services.json` dosyasını indir ve `android/app/` klasörüne koy. Konsolun gösterdiği Gradle ve SDK adımlarını atla; onları Claude Code yapar.
3. **Hizmet hesabı:** Firebase → Proje ayarları → **Hizmet hesapları** → **Yeni özel anahtar oluştur**. İnen JSON dosyasını Not Defteri ile aç, tamamını kopyala; Supabase → Edge Functions → **Secrets** → `FCM_SERVICE_ACCOUNT` adıyla yapıştır. Sonra JSON dosyasını bilgisayardan sil. Bu dosya kimseyle paylaşılmaz, repoya ve sohbete girmez.
4. **Paylaşılan secret:** PowerShell'de rastgele bir değer üret: `[guid]::NewGuid().ToString('N') + [guid]::NewGuid().ToString('N')`. Supabase → Edge Functions → Secrets → `PUSH_WEBHOOK_SECRET` adıyla ekle.
5. **Vault:** Supabase SQL Editor'de, 4. adımdaki değeri ve proje adresini yazarak çalıştır (bu iki satır repoya eklenmez):
   ```sql
   select vault.create_secret('<4. adımdaki değer>', 'push_webhook_secret');
   select vault.create_secret('https://<proje-ref>.supabase.co/functions/v1/send-push', 'push_function_url');
   ```
6. **Fonksiyon:** Supabase → Edge Functions → **Deploy a new function** → **Via Editor**; ad tam olarak `send-push`; `supabase/functions/send-push/index.ts` içeriğini yapıştır ve kur. Fonksiyonun ayarlarında **Verify JWT** kapatılır (veritabanı oturum anahtarı göndermez; güvenlik `x-push-secret` ile sağlanır).
7. **SQL:** `supabase/migrations/012_push.sql` dosyasını SQL Editor'de çalıştır.

## 10. Telefonda Deneme

1. Uygulamayı derle, `user` hesabıyla giriş yap. Supabase → Table Editor → `device_tokens` tablosunda bir satır görünmeli.
2. Uygulamayı son uygulamalar listesinden **tamamen kapat**.
3. Başka bir telefondan ya da analist hesabıyla bu kullanıcının bir ihbarını sonuçlandır, ya da SQL Editor'de kendine deneme bildirimi ekle:
   ```sql
   insert into public.notifications (user_id, type, title, body)
   values ('<kullanıcının id'si>', 'report_result', 'Deneme', 'Uygulama kapalıyken gelen bildirim');
   ```
4. Birkaç saniye içinde bildirim çubuğunda bildirim görünmeli. Dokununca uygulama açılmalı; zil düğmesinde de görünmeli.
5. Uygulama açıkken aynı denemeyi yap: bildirim **bir kez** görünmeli.
6. Ayarlar → **Telefon bildirimleri**'ni kapat, uygulamayı kapat, deneme bildirimi ekle: bildirim **gelmemeli** (uygulama içi listede görünür). Ayarı geri aç.
7. Çıkış yap ve deneme bildirimi ekle: bildirim gelmemeli; `device_tokens` satırı silinmiş olmalı.
8. Supabase → Edge Functions → `send-push` → Logs: hata satırı olmamalı.
