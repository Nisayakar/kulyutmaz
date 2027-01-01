# Modül 09 – Profil ve Bildirimler: İş Mantığı (logic.md)

## 1. Veritabanı (`supabase/migrations/009_notifications.sql`)

`supabase/migrations/009_notifications.sql` dosyası aşağıdaki içerikle **aynen** oluşturulur ve modül uygulandıktan sonra Supabase SQL Editor'de elle çalıştırılır (`base.md` Bölüm 7). Yeni tablo, kolon, politika veya fonksiyon eklenmez.

```sql
-- =====================================================================
-- Modül 09 – Profil ve Bildirimler
-- Supabase SQL Editor'de bir kez çalıştırılır.
-- =====================================================================

-- notifications tablosundaki yeni kayıtlar Supabase Realtime ile
-- uygulamaya anında iletilir. RLS geçerlidir: herkes yalnızca kendi
-- bildirimlerini alır (notifications_select politikası).
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'notifications'
  ) then
    alter publication supabase_realtime add table public.notifications;
  end if;
end;
$$;
```

- Supabase Realtime, bir tablodaki değişiklikleri yalnızca tablo `supabase_realtime` yayınına (publication) eklenmişse iletir. Blok tablo zaten ekliyse hiçbir şey yapmaz.
- Realtime, abonenin oturumuyla RLS'i uygular: `notifications_select` politikası (`user_id = auth.uid()`) yüzünden her hesap yalnızca kendi bildirimlerini alır. `supabase_flutter`, oturum değişince Realtime'a yeni oturumu kendisi iletir.

## 2. Modeller

| Dosya | Tür | İçerik |
|---|---|---|
| `lib/models/app_notification_type.dart` | `enum AppNotificationType` | `reportResult('report_result')`, `appealResult('appeal_result')`, `familyAlert('family_alert')`, `roleChanged('role_changed')`, `suggestionResult('suggestion_result')`; alan `final String code`; `static AppNotificationType? fromCode(String? code)` (bilinmeyen kod → `null`) |
| `lib/models/app_notification.dart` | `class AppNotification` | `String id`, `AppNotificationType? type`, `String title`, `String body`, `String? relatedId` (`related_id`), `bool isRead` (`is_read`, eksikse `false`), `DateTime createdAt` (`created_at`, `toLocal()`); `factory AppNotification.fromJson(Map<String, dynamic> json)` |

`AppNotification.fromJson` hem sorgu satırını hem Realtime'ın `newRecord` haritasını okur (ikisinde de anahtarlar kolon adlarıdır).

## 3. Yardımcılar (`lib/services/notification_format.dart`)

```dart
/// Bildirime dokununca açılacak yol; tür rolle eşleşmiyorsa null (rule.md Bölüm 1).
String? notificationTarget(AppNotificationType? type, AppRole role);

/// Zil rozetinin metni: 1–99 → sayı, 99'dan büyük → '99+'.
String unreadBadgeLabel(int count);

/// SMS uyarı eşiği seçeneğinin metni: 40, 60, 70 (rule.md Bölüm 4).
String thresholdLabel(int threshold);
```

| Fonksiyon | Sonuç |
|---|---|
| `notificationTarget` | `reportResult` + `user` → `/home/reports`; `appealResult` + `user` → `/home/reports?tab=appeals`; `familyAlert` + `familyViewer` → `/family/alerts`; `suggestionResult` + `analyst` → `/analyst/suggestions`; diğer tüm durumlar (`roleChanged`, `null` tür, rol eşleşmiyor) → `null` |
| `thresholdLabel` | `40` → `Orta ve yüksek risk (40+)`; `60` → `Önerilen (60+)`; `70` → `Yalnızca yüksek risk (70+)` |

## 4. Repository'ler

### 4.1 `lib/repositories/notification_repository.dart`

`NotificationRepository`, yapıcıda `SupabaseClient` alır. Okuma ve yazma hataları `mapRpcError` ile çevrilir.

| Metot | Sorgu |
|---|---|
| `Future<List<AppNotification>> fetchNotifications()` | `from('notifications').select('id, type, title, body, related_id, is_read, created_at').order('created_at', ascending: false).limit(50)` |
| `Future<int> countUnread()` | `from('notifications').count(CountOption.exact).eq('is_read', false)` (RLS yalnızca kendi bildirimlerini sayar) |
| `Future<void> markRead(String id)` | `from('notifications').update({'is_read': true}).eq('id', id)` |
| `Future<void> markAllRead()` | `from('notifications').update({'is_read': true}).eq('is_read', false)` |
| `RealtimeChannel subscribeToNew(String userId, void Function(AppNotification) onInsert)` | Aşağıdaki kod |
| `Future<void> unsubscribe(RealtimeChannel channel)` | `_client.removeChannel(channel)` |

```dart
RealtimeChannel subscribeToNew(
  String userId,
  void Function(AppNotification notification) onInsert,
) {
  return _client
      .channel('notifications:$userId')
      .onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'notifications',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'user_id',
          value: userId,
        ),
        callback: (payload) {
          try {
            onInsert(AppNotification.fromJson(payload.newRecord));
          } catch (_) {
            // Okunamayan kayıt yok sayılır; liste bir sonraki yenilemede gelir.
          }
        },
      )
      .subscribe();
}
```

### 4.2 `lib/repositories/profile_repository.dart`

`ProfileRepository`, yapıcıda `SupabaseClient` alır.

| Metot | Davranış |
|---|---|
| `Future<void> updateProfile({required String fullName, required int cityId})` | Oturumdaki kullanıcı yoksa `AppException(AppStrings.notAllowed)`. `from('profiles').update({'full_name': fullName.trim(), 'city_id': cityId}).eq('id', userId).select('id')`; boş liste → `AppException(AppStrings.notFound)`. Hatalar `mapRpcError` ile çevrilir |
| `Future<void> changePassword({required String currentPassword, required String newPassword})` | Aşağıdaki adımlar |

`changePassword`:

1. Oturumdaki kullanıcının e-postası yoksa `AppException(AppStrings.notAllowed)`.
2. `auth.signInWithPassword(email: email, password: currentPassword)`. Hata olursa: `mapAuthError(error)` sonucu `AppStrings.noInternet` ise `AppException(AppStrings.noInternet)`, değilse `AppException(AppStrings.currentPasswordWrong)`. Bu adım oturumu aynı kullanıcıyla yeniler; rol ve sayfa değişmez.
3. `auth.updateUser(UserAttributes(password: newPassword))`. `AuthException` kodu `same_password` ise `AppException(AppStrings.samePassword)`; diğer hatalar `AppException(mapAuthError(error))`.


## 5. Ayarlar

### 5.1 `lib/services/app_settings_store.dart`

`AppSettingsStore`, `SharedPreferences` üzerinde çalışır:

| Metot | Anahtar | Varsayılan |
|---|---|---|
| `Future<ThemeMode> themeMode()` / `Future<void> setThemeMode(ThemeMode mode)` | `theme_mode` (`system`, `light`, `dark`) | `ThemeMode.system` |
| `Future<bool> accountNotificationsEnabled()` / `Future<void> setAccountNotificationsEnabled(bool value)` | `account_notifications_enabled` | `true` |
| `Future<bool> notificationPermissionAsked()` / `Future<void> setNotificationPermissionAsked(bool value)` | `notification_permission_asked` | `false` |

Aynı dosyada iki üst düzey fonksiyon: `ThemeMode themeModeFromCode(String? code)` (bilinmeyen veya `null` → `ThemeMode.system`) ve `String themeModeCode(ThemeMode mode)`.

### 5.2 SMS uyarı eşiği (Modül 03 değişikliği)

`SmsSettingsStore` (`lib/services/sms_settings_store.dart`) iki metot alır:

- `Future<int> notificationThreshold()`: `reload()` sonrası `notification_threshold` anahtarı; değer `notificationThresholdOptions` içinde değilse veya yoksa `notificationThreshold` (60). `reload()`, ayar ön planda değiştirildikten sonra arka plandaki SMS işleyicisinin yeni değeri görmesi içindir.
- `Future<void> setNotificationThreshold(int value)`: değer seçeneklerden biri değilse hiçbir şey yapmaz.

`lib/core/constants/risk_constants.dart` dosyasına eklenir: `const notificationThresholdOptions = [40, 60, 70];`. Modül 03'teki `notificationThreshold = 60` sabiti varsayılan olarak kalır.

`SmsProcessor.process` (Modül 03 `logic.md` Bölüm 6.4) 5. adımı değişir: `record.result.score >= await settings.notificationThreshold()` ise `alertSink.showRiskAlert(record)`. Diğer adımlar değişmez.

## 6. Hesap Bildirimleri (`RiskNotificationService` değişikliği)

`lib/services/risk_notification_service.dart` dosyasındaki `RiskNotificationService`'e yeni metot eklenir:

`Future<void> showAccountNotification(AppNotification notification)`:

| Alan | Değer |
|---|---|
| `id` | `notification.id.hashCode & 0x7fffffff` |
| `title` | `notification.title` |
| `body` | `notification.body` |
| `payload` | Yok (`null`); dokunmak yalnızca uygulamayı açar ve mevcut `onTap` çağrılmaz |
| Kanal | `AndroidNotificationDetails('account_updates', 'Hesap bildirimleri', channelDescription: 'İhbar, itiraz, aile uyarısı ve rol değişikliği bildirimleri', importance: Importance.high, priority: Priority.high, color: AppColors.brandOrange, styleInformation: BigTextStyleInformation(notification.body))` |

Risk uyarılarının kanalı (`risk_alerts`) ve davranışı değişmez.

## 7. İzinler (`PermissionService` değişikliği)

`lib/services/permission_service.dart` dosyasına eklenir:

| Metot | Görevi |
|---|---|
| `Future<bool> isNotificationGranted()` | `Permission.notification.isGranted` |
| `Future<bool> isBatteryOptimizationIgnored()` | `Permission.ignoreBatteryOptimizations.isGranted` |
| `Future<bool> requestIgnoreBatteryOptimization()` | `Permission.ignoreBatteryOptimizations.request()` sonucu `isGranted` |

`android/app/src/main/AndroidManifest.xml` dosyasına, mevcut izinlerin yanına eklenir:

```xml
<uses-permission android:name="android.permission.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS" />
```

## 8. Uygulama Başlangıcı

### 8.1 `lib/main.dart`

`Supabase.initialize` çağrısına `realtimeLifecycleOptions: const RealtimeLifecycleOptions.manual()` eklenir. `supabase_flutter` varsayılan olarak uygulama arka plana geçer geçmez Realtime bağlantısını kapatır; bu seçenekle bağlantı arka planda da açık kalır ve uygulama arka plandayken bildirim gelir. Android uygulama sürecini sonlandırınca bağlantı yine kapanır (`base.md` Bölüm 3).

`runApp`'ten önce kayıtlı tema okunur: `final themeMode = await AppSettingsStore().themeMode();`. `ProviderScope`'a `initialThemeModeProvider.overrideWithValue(themeMode)` eklenir. Böylece uygulama açılırken tema bir kare bile yanlış görünmez.

### 8.2 `lib/app.dart`

- `MaterialApp.router`'daki `themeMode: ThemeMode.system` yerine `themeMode: ref.watch(themeModeProvider)` kullanılır (`pdd/tasarim.md` Bölüm 6).
- `build` içinde `ref.watch(notificationRealtimeProvider);` çağrılır. Bu provider oturuma göre Realtime aboneliğini kurar ve kapatır (Bölüm 9).
- Modül 03'teki `AppLifecycleListener`'ın `onResume` adımında `analysisHistoryProvider`'a ek olarak `notificationsProvider` ve `unreadNotificationCountProvider` da geçersiz kılınır.

## 9. Provider'lar

### 9.1 `lib/providers/notification_provider.dart`

| Provider | Türü | Görevi |
|---|---|---|
| `notificationRepositoryProvider` | `Provider<NotificationRepository>` | `supabaseClientProvider` ile |
| `notificationsProvider` | `FutureProvider.autoDispose<List<AppNotification>>` | `fetchNotifications()` |
| `unreadNotificationCountProvider` | `FutureProvider.autoDispose<int>` | `countUnread()` |
| `notificationRealtimeProvider` | `Provider<void>` | Aşağıda |

`notificationRealtimeProvider`:

1. `final userId = ref.watch(authStateProvider.select((state) => state.value?.session?.user.id));` Yalnızca kullanıcı değişince yeniden kurulur; oturum yenilemelerinde kurulmaz.
2. `userId == null` ise hiçbir şey yapmaz.
3. `final channel = repository.subscribeToNew(userId, (notification) => _onIncoming(ref, notification));` ve `ref.onDispose(() => repository.unsubscribe(channel));`
4. `unawaited(_askNotificationPermissionOnce(ref));`

`_onIncoming(Ref ref, AppNotification notification)` (`async`, tüm hataları yakalar ve yok sayar):

1. `notificationsProvider` ve `unreadNotificationCountProvider` geçersiz kılınır.
2. `type == AppNotificationType.roleChanged` ise `roleStateProvider` geçersiz kılınır.
3. `type == AppNotificationType.familyAlert` ise `receivedFamilyAlertsProvider` ve `unreadFamilyAlertCountProvider` (Modül 08) geçersiz kılınır.
4. `await appSettingsStore.accountNotificationsEnabled()` `true` ise `riskNotificationServiceProvider` ile `showAccountNotification(notification)`.

`_askNotificationPermissionOnce(Ref ref)` (`async`, hataları yok sayar): telefon bildirimleri açıksa ve `notificationPermissionAsked()` `false` ise önce `setNotificationPermissionAsked(true)`, sonra `permissionService.requestNotification()`.

Okunmamış sayı ve liste provider'larında otomatik yeniden deneme kapalıdır (`retry: (retryCount, error) => null`).

### 9.2 `lib/providers/settings_provider.dart`

| Provider | Türü | Görevi |
|---|---|---|
| `appSettingsStoreProvider` | `Provider<AppSettingsStore>` | |
| `initialThemeModeProvider` | `Provider<ThemeMode>` | Varsayılan `ThemeMode.system`; `main.dart`'ta kayıtlı değerle değiştirilir |
| `themeModeProvider` | `NotifierProvider<ThemeModeNotifier, ThemeMode>` | `build` → `ref.read(initialThemeModeProvider)`; `Future<void> set(ThemeMode mode)`: `state = mode`, ardından `setThemeMode(mode)` |
| `accountNotificationsProvider` | `AsyncNotifierProvider<AccountNotificationsNotifier, bool>` | `build` → `accountNotificationsEnabled()`; `Future<bool> set(bool value)`: kaydeder, `state = AsyncData(value)`; `value` `true` ise `requestNotification()` sonucunu, değilse `true` döndürür |
| `notificationThresholdProvider` | `AsyncNotifierProvider<NotificationThresholdNotifier, int>` | `build` → `smsSettingsStoreProvider` ile `notificationThreshold()`; `Future<void> set(int value)`: kaydeder ve `state = AsyncData(value)` |
| `batteryOptimizationIgnoredProvider` | `FutureProvider.autoDispose<bool>` | `isBatteryOptimizationIgnored()` |

### 9.3 `lib/providers/profile_provider.dart`

| Provider | Türü |
|---|---|
| `profileRepositoryProvider` | `Provider<ProfileRepository>` (`supabaseClientProvider` ile) |

Profil kaydedilince `currentProfileProvider` (Modül 01) geçersiz kılınır.

## 10. Hatalar ve Metinler

| Durum | Metin |
|---|---|
| `AppStrings.currentPasswordWrong` | `Mevcut şifren hatalı.` |
| `AppStrings.samePassword` | `Yeni şifren mevcut şifrenle aynı olamaz.` |

Diğer hatalar önceki modüllerdeki `mapRpcError` ve `mapAuthError` ile çevrilir.

## 11. Test Senaryoları

Testler `test/` klasöründe yazılır, Supabase'e ve telefona bağlanmaz. `SharedPreferences` gerektiren testlerde `SharedPreferences.setMockInitialValues` kullanılır.

| Dosya | Senaryolar |
|---|---|
| `app_notification_test.dart` | `AppNotificationType.fromCode`: beş kod doğru değere, `'x'` ve `null` → `null`. `AppNotification.fromJson`: tüm alanlar; `related_id` `null`; `is_read` eksik → `false`; bilinmeyen `type` → `null` |
| `notification_format_test.dart` | `notificationTarget`: tablodaki dört eşleşme; `roleChanged` + `user` → `null`; `reportResult` + `familyViewer` → `null`; `familyAlert` + `user` → `null`; `null` tür → `null`. `unreadBadgeLabel`: `1` → `'1'`, `99` → `'99'`, `100` → `'99+'`. `thresholdLabel`: üç değer |
| `app_settings_store_test.dart` | Boş ayarlarda tema `system`, telefon bildirimleri `true`, izin sorulmadı `false`. `setThemeMode(dark)` sonrası `dark`. Kayıtlı `'mavi'` → `system`. `themeModeFromCode` ve `themeModeCode` karşılıklı tutarlı |
| `sms_settings_store_test.dart` | Boş ayarda eşik `60`; `setNotificationThreshold(70)` sonrası `70`; kayıtlı `55` → `60`; `setNotificationThreshold(55)` değeri değiştirmez |
| `sms_processor_test.dart` | Mevcut senaryolar eşik `60` ile geçmeye devam eder. Eşik `70` iken 65 puanlık kayıt için bildirim gösterilmez ama kayıt döner; eşik `40` iken 45 puanlık kayıt için bildirim gösterilir |

Realtime, profil güncelleme ve şifre değiştirme Supabase'e bağlı olduğu için telefonda `base.md` Bölüm 8'deki adımlarla denenir.
| `notification_format_test.dart` (ek) | `notificationDisplayId` aynı UUID için her zaman aynı, iki farklı UUID için farklı, sonuç pozitif; tiresiz ve bozuk metinde de pozitif sayı |
| `push_messages_test.dart` | Doğru kullanıcı ve açık ayarla mesaj döner; ayar kapalı, kullanıcı farklı, kullanıcı `null`, başlık ya da metin boş → `null`. `handlePushData` sahte bildirim servisiyle doğru numara ve metni gösterir, gösterilmeyecek mesajda hiçbir şey göstermez |
| `push_store_test.dart` | Kaydet/oku/temizle |
| `push_registration_test.dart` | `pushServiceProvider` `null` iken hiçbir şey yapılmaz; ayar açıkken token alınıp `register` çağrılır ve `push_user_id` yazılır; token yenilenince yeniden `register`; ayar kapatılınca `unregister` ve store temizlenir; `register` hata verince provider hata durumuna düşmez; ön plan mesajı gösterilir |
| `auth_controller_test.dart` (ek) | Çıkışta önce `unregister`, sonra çıkış; ardından `PushStore` temizlenir ve `deleteToken` çağrılır; `unregister` internet hatası verse de çıkış başarılıdır |

FCM testleri (Bölüm 12) Firebase'e bağlanmaz; `PushService` sahte bir sınıfla verilir.

## 12. Uygulama Kapalıyken Bildirim (FCM)

Realtime bağlantısı yalnızca uygulama çalışırken açıktır. Android uygulamanın sürecini sonlandırınca bağlantı da kapanır ve ihbar sonucu ya da aile uyarısı ancak uygulama yeniden açılınca görünürdü. Android'de uygulama kapalıyken mesaj alabilmenin yolu Google'ın Firebase Cloud Messaging (FCM) servisidir: telefonda Google Play Hizmetleri sürekli çalışır ve FCM mesajlarını uygulama adına alır. Bu bölüm, Bölüm 6'daki hesap bildirimlerini uygulama **tamamen kapalıyken** de telefona ulaştırır; zil, Bildirimler ekranı, okundu bilgisi ve Realtime aynen kalır. Modül 01 Bölüm 9'daki çıkış akışına eklendiği için ondan sonra uygulanır (`pdd/README.md` Adım 9.1).

### 12.1 Akış

1. Kullanıcı giriş yapınca uygulama Firebase'den bu telefona özel bir adres (**token**) alır ve `register_device_token` fonksiyonuyla Supabase'e kaydeder (`device_tokens` tablosu).
2. Herhangi bir modül `notifications` tablosuna kayıt ekleyince `notifications_push` tetikleyicisi, `pg_net` ile `send-push` Edge Function'ını çağırır.
3. `send-push`, kullanıcının token'larını okur ve her birine FCM üzerinden **yalnızca veri içeren** (data-only) bir mesaj gönderir.
4. Telefonda mesaj gelince uygulama (kapalıysa arka planda kısa süreliğine başlatılır) bildirimi **kendisi** gösterir. Göstermeden önce mesajın bu telefonda şu an giriş yapmış kullanıcıya ait olduğunu ve **Telefon bildirimleri** ayarının açık olduğunu kontrol eder.

Bildirim yalnızca uygulama tarafından gösterildiği için:

- Çıkış yapılmış telefonda eski hesabın bildirimi görünmez (internetsiz çıkışta bile; Bölüm 12.6.6).
- Uygulama açıkken hem Realtime hem FCM aynı bildirimi getirse de ikisi **aynı bildirim numarasını** kullanır; Android ikincisini birincinin üstüne yazar ve ses yalnızca bir kez çıkar (Bölüm 12.6.1).

### 12.2 Gizlilik ve Güvenlik

- **Ne gider:** Bildirimin başlığı ve metni (ör. `İhbarın doğrulandı`, `Ayşe seni bir dolandırıcılık mesajına karşı uyardı.`), bildirim türü ve iki kimlik numarası. Bu bilgiler Google'ın FCM sunucularından geçer. SMS metinleri, analiz sonuçları ve ihbar içerikleri bildirim metinlerinde yer almaz ve FCM'e gitmez.
- **Token'lar:** `device_tokens` tablosunda RLS açıktır ve hiçbir politika yoktur; uygulama tabloyu okuyamaz, yazamaz. Yalnızca `security definer` fonksiyonlar (`register_device_token`, `unregister_device_token`) kendi satırlarını ekler ve siler. `send-push` tabloyu sunucu anahtarıyla okur.
- **`send-push` kimin çağırabileceği:** Fonksiyon kullanıcı oturumu beklemez (veritabanı çağırdığı için "Verify JWT" kapalıdır). Bunun yerine her istekte `x-push-secret` başlığında Vault'taki paylaşılan secret aranır; yoksa ya da yanlışsa `401` döner. Böylece dışarıdan kimse bu fonksiyonla bildirim gönderemez.
- **Anahtarlar:** Firebase hizmet hesabı (`FCM_SERVICE_ACCOUNT`) ve paylaşılan secret (`PUSH_WEBHOOK_SECRET`) yalnızca Supabase secret olarak durur. Fonksiyon adresi ve secret, veritabanı tarafında Vault'ta durur. `google-services.json` repoya eklenmez (`.gitignore`, Bölüm 12.5).
- Bir hesap en fazla 5 telefonda kayıtlı kalır. Aynı telefonda başka hesapla giriş yapılınca token yeni hesaba geçer. FCM'in geçersiz dediği token'lar `send-push` tarafından silinir. Hesap silinince token'ları da silinir.

### 12.3 Veritabanı (`supabase/migrations/012_push.sql`)

Dosya **hazır gelir**; Claude Code oluşturmaz ve değiştirmez. Supabase SQL Editor'de elle çalıştırılır (Bölüm 12.9). İçeriği:

| Öğe | Görevi |
|---|---|
| `pg_net` eklentisi | Veritabanından HTTP isteği. İstek, bildirimi ekleyen işlem tamamlandıktan sonra arka planda gider |
| `device_tokens (token text pk, user_id uuid → auth.users on delete cascade, updated_at)` | 23. tablo. Token 20–4096 karakter |
| `register_device_token(p_token text)` | Oturum yoksa `not_authenticated`, token geçersizse `invalid_token`. Token'ı ekler ya da giriş yapan kullanıcıya geçirir; kullanıcının en yeni 5 token'ı dışındakileri siler |
| `unregister_device_token(p_token text)` | Giriş yapan kullanıcının bu token'ını siler; başkasınınkine dokunmaz |
| `notify_push()` + `notifications_push` tetikleyicisi | `notifications`'a her eklemede, kullanıcının kayıtlı telefonu varsa `send-push`'a `{notification_id, user_id, type, title, body}` gönderir. Vault'ta `push_function_url` ya da `push_webhook_secret` yoksa hiçbir şey yapmaz. Hiçbir hata bildirimin eklenmesini engellemez |

Yerel PostgreSQL'de (pg_net ve Vault taklit edilerek) denendi: oturumsuz ve kısa token reddedilir; aynı token iki kez kaydedilince tek satır kalır; 6. telefonda en eski silinir; token başka hesaba geçer; başkasının token'ı silinemez; kullanıcı tabloyu okuyamaz; secret yokken istek gitmez; secret varken tek istek doğru başlıkla gider; telefonu olmayan kullanıcı için istek gitmez; ağ hatasında bildirim yine eklenir.

### 12.4 Sunucu Fonksiyonu (`supabase/functions/send-push/index.ts`)

Dosya **hazır gelir**; Claude Code oluşturmaz ve değiştirmez. Supabase panelinden elle kurulur (Bölüm 12.9).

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
- Mesaj: `{message: {token, data: {notification_id, user_id, type, title, body}, android: {priority: "HIGH", ttl: "86400s"}}}`. `notification` alanı **yoktur** (Bölüm 12.1).
- FCM `404` ya da `UNREGISTERED` dönerse token silinir; geçici hatalarda (ör. `503`) silinmez.
- Sunucu anahtarı Supabase'in fonksiyonlara kendiliğinden verdiği `SUPABASE_SERVICE_ROLE_KEY`'dir; yoksa `SUPABASE_SECRET_KEYS` içindeki `default` anahtarı kullanılır.
- Bildirim içeriği log'a yazılmaz.

Taklit ağla 25 test geçti: JWT imzası ve alanları, veri mesajı biçimi, anahtar önbelleği ve yenilenmesi, geçersiz token silme, tüm hata durumları.

### 12.5 Paketler ve Android Ayarı

`pubspec.yaml`'da:

| Paket | Sürüm | Kullanım |
|---|---|---|
| `firebase_core` | 5.1.0 | Firebase'in başlatılması (`firebase_messaging` 17.0.1 en az bunu ister) |
| `firebase_messaging` | 17.0.1 | FCM token'ı ve mesajların alınması |

Bu sürümler Flutter 3.41.9 / Dart 3.11.5 ile çözülür; Flutter, Kotlin veya Android Gradle Plugin yükseltmesi gerekmez. Sürümler değiştirilmez.

Android:

- `android/settings.gradle.kts` `plugins` bloğuna `id("com.google.gms.google-services") version "4.6.0" apply false` (Firebase konsolunun Aralık 2026'da önerdiği sürüm), `android/app/build.gradle.kts` `plugins` bloğuna `id("com.google.gms.google-services")` eklenir. Firebase konsolunun önerdiği `firebase-bom` ve `firebase-analytics` bağımlılıkları **eklenmez**; Firebase'i Flutter paketleri getirir, Analytics kullanılmaz. Proje Groovy (`.gradle`) kullanıyorsa aynı satırlar Groovy biçiminde eklenir.
- `android/app/google-services.json` dosyasını geliştirici Firebase konsolundan indirip koyar (Bölüm 12.9). Kodda Firebase ayarı (`firebase_options.dart`) **oluşturulmaz**; Android ayarı bu dosyadan okunur. FlutterFire CLI kullanılmaz.
- `.gitignore`'da: `android/app/google-services.json` ve `*firebase-adminsdk*.json` (hizmet hesabı dosyası yanlışlıkla klasöre düşerse diye).
- `minSdk` 24 olarak kalır (`firebase_messaging` 17 de 24 ister).

### 12.6 Uygulama Tarafı

#### 12.6.1 Ortak bildirim numarası

`lib/services/notification_format.dart` dosyasına:

`int notificationDisplayId(String uuid)`: UUID'deki tireler atılır, ilk 8 onaltılık karakter tamsayıya çevrilir ve `& 0x7fffffff` uygulanır. Çevrilemezse `uuid.hashCode & 0x7fffffff`. Dart'ın `String.hashCode` değeri ayrı çalışan arka plan işleminde aynı çıkacağı garanti olmadığı için numara metnin kendisinden hesaplanır.

`RiskNotificationService` (Bölüm 6) için:

- Yeni metot `Future<void> showAccountMessage({required String id, required String title, required String body})`: numara `notificationDisplayId(id)`; kanal ve görünüm Bölüm 6'daki `account_updates` ile aynıdır, ek olarak `onlyAlertOnce: true`.
- `showAccountNotification(AppNotification notification)`, `showAccountMessage(id: notification.id, title: notification.title, body: notification.body)` çağırır; böylece Realtime ve FCM aynı numarayı kullanır.

#### 12.6.2 `PushStore` (`lib/services/push_store.dart`)

`SharedPreferences` üzerinde; hataları yakalar (okuma hatasında `null`).

| Metot | Anahtar |
|---|---|
| `Future<String?> userId()` / `Future<void> setUserId(String id)` | `push_user_id`: bu telefonda bildirim gösterilecek hesap |
| `Future<String?> token()` / `Future<void> setToken(String token)` | `push_token`: en son kaydedilen token |
| `Future<void> clear()` | İkisini de siler |

`userId()` okunmadan önce `reload()` çağrılır; arka plandaki işlem ön plandaki değişikliği görmelidir.

#### 12.6.3 Gösterim kararı (`lib/services/push_messages.dart`)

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

#### 12.6.4 Arka plan işleyicisi (`lib/services/push_background.dart`)

```dart
@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async
```

Modül 03'teki arka plan SMS işleyicisiyle aynı kalıp: `DartPluginRegistrant.ensureInitialized()`, `await Firebase.initializeApp()` (hata yok sayılır), yeni bir `RiskNotificationService` oluşturup dokunma dinleyicisi olmadan `initialize()`, sonra `handlePushData(message.data, store: PushStore(), settings: AppSettingsStore(), notifier: service)`. Tüm hatalar yakalanır.

#### 12.6.5 Firebase'e erişim (`lib/services/push_service.dart`)

Testlerde Firebase'e bağlanmamak için ince bir arayüz:

```dart
abstract class PushService {
  Future<String?> getToken();
  Stream<String> get onTokenRefresh;
  Stream<Map<String, dynamic>> get onForegroundMessage; // onMessage → message.data
  Future<void> deleteToken();
}
```

`FirebasePushService implements PushService`, `FirebaseMessaging.instance` ile çalışır. `pushServiceProvider` (`Provider<PushService?>`) varsayılan olarak `null` döner; `main.dart` Firebase başarıyla başlatılırsa `FirebasePushService()` ile değiştirir (`overrideWithValue`). `null` iken push tamamen kapalıdır ve uygulama yalnızca Realtime ile çalışır (ör. Google Play Hizmetleri olmayan telefon, testler). `google-services.json` olmadan ise uygulama **derlenmez** (Google Services Gradle eklentisi dosyayı arar); dosya `.env` gibi repoya girmez ve projeyi derleyecek kişiye ayrıca verilir.

`PushRepository` (`lib/repositories/push_repository.dart`): `Future<void> register(String token)` → `rpc('register_device_token', params: {'p_token': token})`, `Future<void> unregister(String token)` → `rpc('unregister_device_token', ...)`. Hatalar `mapDatabaseError` ile çevrilir.

#### 12.6.6 Kayıt ve çıkış

`lib/providers/notification_provider.dart` içine `pushRegistrationProvider` (`Provider<void>`):

1. `final push = ref.watch(pushServiceProvider);` `null` ise hiçbir şey yapmaz.
2. `userId`, `notificationRealtimeProvider` gibi `authStateProvider.select(...)` ile izlenir; yalnızca kullanıcı değişince yeniden kurulur. `null` ise hiçbir şey yapmaz.
3. `final enabled = ref.watch(accountNotificationsProvider).value;` `null` ise (yükleniyor) bekler.
4. `enabled == false`: kayıtlı token varsa `unregister` çağrılır; `PushStore.clear()`. Bitti.
5. `enabled == true`: `await store.setUserId(userId)`; `getToken()`; token doluysa `register(token)` ve `setToken(token)`. `onTokenRefresh` dinlenir; yeni token gelince aynı kayıt yapılır (`ref.onDispose` ile abonelik kapanır). `onForegroundMessage` dinlenir; her mesaj `handlePushData` ile işlenir (uygulama açıkken Realtime aynı bildirimi getirmişse aynı numarayla üstüne yazılır).
6. Tüm hatalar yakalanır ve yok sayılır; kayıt bir sonraki açılışta yeniden denenir.

`lib/app.dart`: `build` içinde `ref.watch(pushRegistrationProvider);` (Realtime provider'ının yanında). Modül 03'teki `onResume` adımında `pushRegistrationProvider` da geçersiz kılınır; böylece internetsizken yapılamayan kayıt uygulama öne gelince tekrar denenir.

`AuthController.signOut()` (Modül 01 `logic.md` Bölüm 9.11) push için şu adımları da yapar:

1. **Çıkıştan önce** (oturum hâlâ açıkken): `PushStore.token()` doluysa `unregister(token)` 3 saniyelik zaman sınırıyla çağrılır; hatası yok sayılır.
2. Çıkış yapılır (Modül 01).
3. Cihaz verileri temizlenirken (`_clearDeviceData`) ek olarak `PushStore.clear()` ve `pushService?.deleteToken()` (hatası yok sayılır). Token silinince FCM eski token'ı geçersiz sayar ve `send-push` onu tablodan siler.

İnternet yokken 1. ve 3. adımdaki sunucu işleri başarısız olabilir; ama `push_user_id` silindiği için telefona gelen eski hesabın mesajları gösterilmez (Bölüm 12.6.3).

#### 12.6.7 `lib/main.dart`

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

#### 12.6.8 Metin

Ayarlar ekranındaki **Telefon bildirimleri** anahtarının alt yazısı (`screen.md`) uygulama kapalıyken de bildirim geldiğini söyler: `İhbar sonucu, itiraz, aile uyarısı ve rol değişikliği bildirimlerini, uygulama kapalıyken de telefonun bildirim çubuğunda göster.`

### 12.7 Uygulama Sırasında Verilen Kararlar

- **Token metotları:** `firebase_messaging` 17, `getToken`, `onTokenRefresh` ve `deleteToken` metotlarını kullanımdan kalkacak olarak işaretler. Yerlerine gelen `register()` / `onRegistered` FCM token'ı yerine Firebase Installation ID verir; `send-push` FCM token'ıyla gönderdiği için eski metotlar kullanılır ve uyarı yalnızca `push_service.dart` dosyasında susturulur.
- **Ayar kapatılınca sıra:** Önce telefondaki kayıt (`PushStore.clear()`), sonra sunucudaki token silinir. Yavaş bağlantıda da bildirim hemen kesilir.
- **Çıkış:** `deleteToken` için de 3 saniyelik sınır vardır; çıkış düğmesi bu sırada yükleniyor durumundadır.
- **Provider'ların yeri:** `pushServiceProvider`, `pushStoreProvider` ve `pushRepositoryProvider`, dosyalar birbirini döngüyle içe aktarmasın diye `lib/providers/push_provider.dart` dosyasındadır; `pushRegistrationProvider` `notification_provider.dart` içindedir.

### 12.8 Kapsam Dışı

- Bildirime dokununca belirli bir ekranın açılması (Realtime bildiriminde olduğu gibi dokunmak yalnızca uygulamayı açar).
- iOS.
- Risk uyarıları (otomatik SMS koruması) FCM kullanmaz; onlar telefonda üretilir.

### 12.9 Elle Yapılacaklar

Uygulama kodundan **önce** (1–3), sonra (4–7):

1. **Paket adını bul:** `android/app/build.gradle.kts` içindeki `applicationId` değeri.
2. **Firebase projesi:** console.firebase.google.com → **Proje oluştur** (Google Analytics gerekmez) → **Android uygulaması ekle** → paket adı 1. adımdaki değer → `google-services.json` dosyasını indir ve `android/app/` klasörüne koy. Konsolun gösterdiği Gradle ve SDK adımlarını atla; gerekli satırlar Bölüm 12.5'tedir.
3. **Hizmet hesabı:** Firebase → Proje ayarları → **Hizmet hesapları** → **Yeni özel anahtar oluştur**. İnen JSON dosyasını Not Defteri ile aç, tamamını kopyala; Supabase → Edge Functions → **Secrets** → `FCM_SERVICE_ACCOUNT` adıyla yapıştır. Sonra JSON dosyasını bilgisayardan sil. Bu dosya kimseyle paylaşılmaz, repoya ve sohbete girmez.
4. **Paylaşılan secret:** PowerShell'de rastgele bir değer üret: `[guid]::NewGuid().ToString('N') + [guid]::NewGuid().ToString('N')`. Supabase → Edge Functions → Secrets → `PUSH_WEBHOOK_SECRET` adıyla ekle.
5. **Vault:** Supabase SQL Editor'de, 4. adımdaki değeri ve proje adresini yazarak çalıştır (bu iki satır repoya eklenmez):
   ```sql
   select vault.create_secret('<4. adımdaki değer>', 'push_webhook_secret');
   select vault.create_secret('https://<proje-ref>.supabase.co/functions/v1/send-push', 'push_function_url');
   ```
6. **Fonksiyon:** Supabase → Edge Functions → **Deploy a new function** → **Via Editor**; ad tam olarak `send-push`; `supabase/functions/send-push/index.ts` içeriğini yapıştır ve kur. Fonksiyonun ayarlarında **Verify JWT** kapatılır (veritabanı oturum anahtarı göndermez; güvenlik `x-push-secret` ile sağlanır).
7. **SQL:** `supabase/migrations/012_push.sql` dosyasını SQL Editor'de çalıştır.

### 12.10 Telefonda Deneme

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
