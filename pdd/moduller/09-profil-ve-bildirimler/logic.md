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
