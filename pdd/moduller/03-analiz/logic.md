# Modül 03 – Analiz: İş Mantığı (logic.md)

## 1. Android Ayarları

### 1.1 İzinler (`android/app/src/main/AndroidManifest.xml`)

`<manifest>` içinde, mevcut `INTERNET` izninin altına eklenir:

```xml
<uses-permission android:name="android.permission.RECEIVE_SMS" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

`READ_SMS` ve `SEND_SMS` eklenmez: uygulama SMS kutusunu okumaz ve SMS göndermez, yalnızca yeni gelen SMS'i alır.

`another_telephony` paketi kendi manifestiyle yaklaşık konum iznini de ekler. Uygulama konum kullanmadığı için bu izin birleştirilmiş manifestten çıkarılır. `<manifest>` etiketine `xmlns:tools="http://schemas.android.com/tools"` eklenir ve izinlerin altına şu satır yazılır:

```xml
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" tools:node="remove" />
```

### 1.2 Paylaş menüsü

`MainActivity` etiketinde `android:launchMode` değeri `singleTask` yapılır (paylaşım her seferinde yeni bir uygulama kopyası açmasın diye). Aynı `<activity>` içine, mevcut `MAIN/LAUNCHER` filtresinin altına eklenir:

```xml
<intent-filter>
    <action android:name="android.intent.action.SEND" />
    <category android:name="android.intent.category.DEFAULT" />
    <data android:mimeType="text/*" />
</intent-filter>
```

### 1.3 SMS alıcısı

`<application>` içine (`<activity>` etiketinin dışına) eklenir:

```xml
<receiver
    android:name="com.shounakmulay.telephony.sms.IncomingSmsReceiver"
    android:permission="android.permission.BROADCAST_SMS"
    android:exported="true">
    <intent-filter>
        <action android:name="android.provider.Telephony.SMS_RECEIVED" />
    </intent-filter>
</receiver>
```

### 1.4 Desugaring (`android/app/build.gradle.kts`)

`flutter_local_notifications` paketi bunu gerektirir. `android { compileOptions { ... } }` bloğuna eklenir:

```kotlin
isCoreLibraryDesugaringEnabled = true
```

Dosyanın sonuna (yoksa yeni bir blok olarak) eklenir:

```kotlin
dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
```

`android { }` bloğunda `compileSdk = flutter.compileSdkVersion` satırı `compileSdk = 37` olur: `permission_handler` ve `receive_sharing_intent` paketlerinin Android tarafı 37 ile derlenmeyi ister. `minSdk = 24`, `applicationId` ve diğer ayarlar değişmez.

### 1.5 Kotlin eklentisi (`android/build.gradle.kts`)

`permission_handler_android` ve `receive_sharing_intent` paketleri Kotlin kodlarının Android Gradle Plugin 9 tarafından derlenmesini bekler; proje Android Gradle Plugin 8 kullanır. Paket sürümleri değiştirilmeden, var olan `subprojects { project.evaluationDependsOn(":app") }` bloğunun **önüne** şu blok eklenir:

```kotlin
// Bu iki eklenti Kotlin'i Android Gradle Plugin 9'un kendisinin derlemesini bekler.
// Proje AGP 8 kullandığı için Kotlin eklentisi onlara burada uygulanır.
subprojects {
    if (name == "permission_handler_android" || name == "receive_sharing_intent") {
        pluginManager.withPlugin("com.android.library") {
            pluginManager.apply("org.jetbrains.kotlin.android")
        }
    }
}
```

### 1.6 Bildirim ikonunun korunması (`android/app/src/main/res/raw/keep.xml`)

Release derlemesinde kaynak küçültme (resource shrinking) açıktır. `flutter_local_notifications` ikonu kodda değil, çalışma anında adıyla (`@drawable/ic_notification`) aradığı için küçültücü ikonu kullanılmıyor sanıp siler. Sonuç: release sürümünde `invalid_icon` hatası, arka planda gelen SMS'ler hiç işlenmez. Küçültme kapatılmadan, şu yeni dosya eklenir:

```xml
<?xml version="1.0" encoding="utf-8"?>
<!-- Bildirim eklentisi ikonu adıyla arar; kaynak küçültme bu kullanımı
     göremediği için release sürümünde ikonu silmemesi istenir. -->
<resources xmlns:tools="http://schemas.android.com/tools"
    tools:keep="@drawable/ic_notification" />
```

ProGuard/R8 sınıf kuralı eklenmez: `another_telephony` alıcısı paketin kendi kuralıyla korunur ve release sürümünde SMS alımı bu haliyle çalışır.

## 2. Modeller (`lib/models/`)

| Dosya | Sınıf | Alanlar |
|---|---|---|
| `analysis_source.dart` | `AnalysisSource` (enum) | `manual`, `share`, `sms` |
| `analysis_record.dart` | `AnalysisRecord` | `String id`, `DateTime analyzedAt`, `AnalysisSource source`, `String text`, `AnalysisResult result` |

- `AnalysisSource` her değer için `String code` (`manual`, `share`, `sms`; `reports.source` kolonuyla aynı) ve `String label` (`Elle girildi`, `Paylaşıldı`, `Gelen SMS`) taşır. `static AnalysisSource fromCode(String code)` bilinmeyen kodda `manual` döner.
- `AnalysisRecord` JSON anahtarları: `id`, `analyzed_at` (ISO 8601), `source` (kod), `text`, `result`.
- Modül 02'deki modellere `toJson` / `fromJson` eklenir:
  - `AnalysisResult`: `score`, `level` (kod), `hits`, `link_hosts`, `brand_id`, `category_id`, `rule_set_version`
  - `RuleHit`: `rule_id`, `code`, `name`, `description`, `points`, `evidence`

## 3. Mesaj Metninin Hazırlanması

`lib/core/utils/message_text.dart`:

```dart
String prepareMessageText(String text)
```

1. Baştaki ve sondaki boşluklar silinir (`trim`).
2. Sonuç `maxMessageLength` (2000) karakterden uzunsa ilk 2000 karakter alınır. Kesme noktası bir emojinin (iki parçalı karakterin) ortasına denk gelirse o karakter tamamen atılır; metin bozuk karakterle bitmez.

`Validators.messageText(String? value)` (Modül 01'deki `Validators` sınıfına eklenir):

| Durum | Mesaj |
|---|---|
| Boş veya yalnızca boşluk | `Mesaj metni boş olamaz.` |
| `trim` sonrası 2000 karakterden uzun | `Mesaj en fazla 2000 karakter olabilir.` |
| Diğer | `null` |

## 4. Analiz Geçmişi (`lib/services/analysis_history_store.dart`)

`AnalysisHistoryStore`, geçmişi `SharedPreferences` içinde `analysis_history` anahtarında JSON listesi olarak tutar.

| Metot | Görevi |
|---|---|
| `Future<List<AnalysisRecord>> loadAll()` | `reload()` sonrası listeyi okur. Kayıt yoksa boş liste. JSON okunamazsa anahtarı siler, boş liste döner |
| `Future<AnalysisRecord?> findById(String id)` | `loadAll()` içinde `id` ile arar. Yoksa `null` |
| `Future<void> add(AnalysisRecord record)` | `loadAll()` sonucunu `addToHistory` ile günceller ve yazar |
| `Future<void> clear()` | Anahtarı siler |

Aynı dosyada saf yardımcı fonksiyon:

```dart
List<AnalysisRecord> addToHistory(List<AnalysisRecord> current, AnalysisRecord record)
```

Yeni kaydı listenin **başına** ekler ve listeyi `maxHistoryEntries` (50) kayıtla sınırlar; fazlası sondan (en eski) atılır.

## 5. Analizin Yapılması (`lib/services/analysis_runner.dart`)

`AnalysisRunner`, `AnalysisHistoryStore` ve `DetectionEngine` ile oluşturulur:

```dart
Future<AnalysisRecord> run({
  required String text,
  required AnalysisSource source,
  required RuleSet ruleSet,
})
```

1. `prepared = prepareMessageText(text)`. Boşsa `AppException(AppStrings.emptyMessage)` fırlatılır.
2. `result = engine.analyze(prepared, ruleSet)`.
3. `now = DateTime.now()`; kayıt: `id = now.microsecondsSinceEpoch.toString()`, `analyzedAt = now`, `source`, `text = prepared`, `result`.
4. `await store.add(record)`, kayıt döndürülür.

## 6. Otomatik SMS Koruması

### 6.1 Ayar (`lib/services/sms_settings_store.dart`)

`SmsSettingsStore`: `Future<bool> isEnabled()` (`reload()` sonrası `sms_protection_enabled` anahtarı, yoksa `false`) ve `Future<void> setEnabled(bool value)`.

### 6.2 İzinler (`lib/services/permission_service.dart`)

`PermissionService`, `permission_handler` paketini sarar:

| Metot | Görevi |
|---|---|
| `Future<PermissionStatus> requestSms()` | `Permission.sms.request()` |
| `Future<bool> requestNotification()` | `Permission.notification.request()` sonucu `isGranted` |
| `Future<bool> isSmsGranted()` | `Permission.sms.isGranted` |
| `Future<void> openSettings()` | `openAppSettings()` |

### 6.3 SMS dinleme (`lib/services/sms_monitor_service.dart`)

`SmsMonitorService`, ön plandaki `RiskNotificationService` örneğiyle oluşturulur. `void start({required void Function() onProcessed})`:

- Aynı uygulama çalışması içinde yalnızca bir kez dinlemeye başlar (ikinci çağrı hiçbir şey yapmaz).
- `Telephony.instance.listenIncomingSms(onNewMessage: ..., onBackgroundMessage: onBackgroundSms, listenInBackground: true)` çağrılır.
- `onNewMessage` (uygulama açıkken): `await buildSmsProcessor(<bu RiskNotificationService örneği>).process(message.body)`; sonuç `null` değilse `onProcessed()` çağrılır.

### 6.4 Gelen SMS'in işlenmesi (`lib/services/sms_processor.dart`)

`SmsProcessor`, dışarıdan verilen `SmsSettingsStore`, `RuleSetCache`, `AnalysisRunner` ve `RiskAlertSink` ile oluşturulur. `RiskAlertSink` aynı dosyada tanımlı bir arayüzdür: `Future<void> showRiskAlert(AnalysisRecord record)`. `RiskNotificationService` bu arayüzü uygular.

`Future<AnalysisRecord?> process(String? body)`:

1. `text = prepareMessageText(body ?? '')`. Boşsa `null`.
2. `settings.isEnabled()` `false` ise `null`.
3. `ruleSet = await ruleSetCache.load()`. `null` ise `null` (kural seti hiç indirilmemiş).
4. `record = await runner.run(text: text, source: AnalysisSource.sms, ruleSet: ruleSet)`.
5. `record.result.score >= notificationThreshold` (60) ise `alertSink.showRiskAlert(record)`. Bu çağrının hatası yakalanır ve yok sayılır.
6. `record` döndürülür.

Tüm adımlar bir `try/catch` içindedir: hata olursa `null` döner, hata fırlatılmaz.

Aynı dosyada iki üst düzey fonksiyon:

```dart
SmsProcessor buildSmsProcessor(RiskAlertSink alertSink)
```
Varsayılan bağımlılıklarla (`SmsSettingsStore()`, `RuleSetCache()`, `AnalysisRunner(AnalysisHistoryStore(), const DetectionEngine())`) bir `SmsProcessor` oluşturur.

```dart
@pragma('vm:entry-point')
Future<void> onBackgroundSms(SmsMessage message) async
```
Uygulama kapalı veya arka plandayken çalışır: `DartPluginRegistrant.ensureInitialized()` (`dart:ui`), yeni bir `RiskNotificationService` oluşturup dokunma dinleyicisi olmadan `initialize()`, sonra `buildSmsProcessor(service).process(message.body)`. Tüm hatalar yakalanır.

## 7. Yerel Risk Bildirimi (`lib/services/risk_notification_service.dart`)

`RiskNotificationService implements RiskAlertSink`, `flutter_local_notifications` paketinin `FlutterLocalNotificationsPlugin` nesnesini sarar. Paket 20.0.0 ve sonrasında metot parametreleri **isimlidir**.

| Metot | Görevi |
|---|---|
| `Future<void> initialize({void Function(String resultId)? onTap})` | `plugin.initialize(settings: InitializationSettings(android: AndroidInitializationSettings('@drawable/ic_notification')), onDidReceiveNotificationResponse: ...)`. `ic_notification` tasarım adımında eklenen beyaz baykuş ikonudur (`pdd/tasarim.md` Bölüm 2). Dokunulan bildirimin `payload` değeri boş değilse `onTap` çağrılır |
| `Future<String?> launchResultId()` | `plugin.getNotificationAppLaunchDetails()`; uygulama bir bildirime dokunularak açıldıysa (`didNotificationLaunchApp`) `notificationResponse?.payload` değerini döndürür, değilse `null` |
| `Future<void> showRiskAlert(AnalysisRecord record)` | Aşağıdaki bildirimi gösterir |

Bildirim:

| Alan | Değer |
|---|---|
| `id` | `record.id.hashCode & 0x7fffffff` |
| `title` | `'${level.label} · ${score}/100'` (ör. `Yüksek risk · 90/100`) |
| `body` | `Gelen bir SMS dolandırıcılık işaretleri taşıyor. Ayrıntılar için dokun.` |
| `payload` | `record.id` |
| Kanal | `AndroidNotificationDetails('risk_alerts', 'Riskli mesaj uyarıları', channelDescription: 'Dolandırıcılık işareti taşıyan SMS'ler için uyarılar', importance: Importance.high, priority: Priority.high, color: AppColors.brandOrange)` |

Mesajın metni bildirime yazılmaz (`rule.md` Bölüm 1).

## 8. Paylaşılan Metin (`lib/services/shared_text_service.dart`)

| Üye | Görevi |
|---|---|
| `String? extractSharedText(List<SharedMediaFile> files)` (üst düzey, saf) | Listede `type` değeri `SharedMediaType.text` veya `SharedMediaType.url` olan ilk öğenin `path` değerini `trim` ederek döndürür (bu paket metni `path` alanında verir). Öğe yoksa veya metin boşsa `null` |
| `Stream<String> textStream()` | `ReceiveSharingIntent.instance.getMediaStream()` akışını `extractSharedText` ile metne çevirir, `null` sonuçları atar |
| `Future<String?> initialText()` | `ReceiveSharingIntent.instance.getInitialMedia()` sonucunu `extractSharedText` ile çevirir, ardından `ReceiveSharingIntent.instance.reset()` çağırır |

## 9. Uygulamanın Dış Girdileri Karşılaması

### 9.1 Bekleyen işler (`lib/providers/analysis_provider.dart`)

`PendingValueNotifier extends Notifier<String?>`: başlangıç değeri `null`; `void set(String value)` ve `String? take()` (değeri döndürür ve `null` yapar).

| Provider | Anlamı |
|---|---|
| `pendingSharedTextProvider` | Paylaş menüsünden gelmiş, henüz analiz edilmemiş metin |
| `pendingResultIdProvider` | Bildirime dokunulmuş, henüz açılmamış analiz kaydının `id` değeri |

### 9.2 `lib/app.dart`

`KulyutmazApp` bir `ConsumerStatefulWidget` olur. `initState` içinde (bir kez):

1. `riskNotificationServiceProvider` ile servis alınır ve `initialize(onTap: (id) => pendingResultIdProvider.set(id))` çağrılır.
2. `launchResultId()` `null` değilse `pendingResultIdProvider` ayarlanır (uygulama bildirime dokunularak açıldı).
3. `sharedTextServiceProvider` ile `textStream()` dinlenir; her metin `pendingSharedTextProvider`'a yazılır. Abonelik `dispose` içinde iptal edilir.
4. `initialText()` `null` değilse `pendingSharedTextProvider`'a yazılır (uygulama paylaş menüsüyle açıldı).

5. `AppLifecycleListener` ile uygulama ön plana döndüğünde (`onResume`) `analysisHistoryProvider` geçersiz kılınır. Böylece uygulama arka plandayken gelen SMS'ler son analizler listesinde görünür. Dinleyici `dispose` içinde kapatılır.

`build` metodu Adım 0'daki `MaterialApp.router` yapısını aynen döndürür.

### 9.3 Karşılama

Bekleyen işler yalnızca `UserHomeScreen` tarafından karşılanır (`screen.md` Bölüm 1.3). Kullanıcı giriş yapmamışsa iş bekler; giriş yapıp kullanıcı ana sayfasına gelince karşılanır. `user` dışındaki rollerde bekleyen işler karşılanmaz.

## 10. Çıkışta Gizlilik

Modül 01'deki `AuthController.signOut()` metodu, Supabase'den çıkış **başarılı olduktan sonra** şunları da yapar:

1. `AnalysisHistoryStore().clear()`
2. `SmsSettingsStore().setEnabled(false)`
3. `analysisHistoryProvider` ve `smsProtectionProvider` geçersiz kılınır (`ref.invalidate`).

Bu adımlardaki hatalar yakalanır ve yok sayılır; çıkışın sonucunu değiştirmez.

## 11. Provider'lar

`lib/providers/analysis_provider.dart`:

| Provider | Türü | Görevi |
|---|---|---|
| `analysisHistoryStoreProvider` | `Provider<AnalysisHistoryStore>` | |
| `analysisRunnerProvider` | `Provider<AnalysisRunner>` | Store ve `detectionEngineProvider` ile |
| `analysisHistoryProvider` | `FutureProvider<List<AnalysisRecord>>` | `store.loadAll()` |
| `analysisRecordProvider` | `FutureProvider.autoDispose.family<AnalysisRecord?, String>` | `store.findById(id)`. `autoDispose`: sonuç ekranı kapanınca bellekten silinir, böylece geçmiş temizlendikten sonra eski kayıt gösterilmez |
| `pendingSharedTextProvider`, `pendingResultIdProvider` | `NotifierProvider<PendingValueNotifier, String?>` | Bölüm 9.1 |

`lib/providers/sms_protection_provider.dart`:

| Provider | Türü | Görevi |
|---|---|---|
| `permissionServiceProvider` | `Provider<PermissionService>` | |
| `smsSettingsStoreProvider` | `Provider<SmsSettingsStore>` | |
| `smsMonitorServiceProvider` | `Provider<SmsMonitorService>` | `riskNotificationServiceProvider` ile |
| `riskNotificationServiceProvider` | `Provider<RiskNotificationService>` | Ön planda tek örnek |
| `sharedTextServiceProvider` | `Provider<SharedTextService>` | |
| `smsProtectionProvider` | `AsyncNotifierProvider<SmsProtectionNotifier, bool>` | Otomatik koruma açık mı (aşağıda) |

Tüm `FutureProvider` ve `AsyncNotifierProvider`'larda otomatik yeniden deneme kapalıdır (`retry: (retryCount, error) => null`).

### 11.1 `SmsProtectionNotifier`

`build()`:
1. `enabled = await settings.isEnabled()`, `granted = await permissions.isSmsGranted()`.
2. İkisi de doğruysa `monitor.start(onProcessed: ref.read(_historyRefreshProvider))` ve `true`.

`_historyRefreshProvider` aynı dosyada tanımlı, dosyaya özel bir provider'dır: `Provider<void Function()>((ref) => () => ref.invalidate(analysisHistoryProvider))`. Neden: SMS dinleme bir kez başlar ve uygulama boyunca sürer; `SmsProtectionNotifier` ise çıkışta geçersiz kılınıp yeniden oluşturulur. Geri çağırma notifier'ın `ref`'ini kullansaydı çıkıştan sonra geçersiz bir `ref`'e dokunurdu. Bu provider hiç izlemediği için yeniden oluşturulmaz ve `ref`'i hep geçerli kalır.
3. Ayar açık ama izin geri alınmışsa ayar kapatılır (`setEnabled(false)`) ve `false`.
4. Diğer durumda `false`.

`Future<SmsProtectionOutcome> enable()`. `SmsProtectionOutcome` aynı dosyada bir enum'dur: `enabled`, `enabledWithoutNotifications`, `smsDenied`, `smsPermanentlyDenied`.

1. `status = await permissions.requestSms()`.
2. `status.isPermanentlyDenied` ise `smsPermanentlyDenied`; başka bir şekilde verilmediyse `smsDenied` döner (durum değişmez).
3. `notificationsGranted = await permissions.requestNotification()`.
4. `settings.setEnabled(true)`, `monitor.start(onProcessed: ref.read(_historyRefreshProvider))`, durum `AsyncData(true)`.
5. `notificationsGranted` ise `enabled`, değilse `enabledWithoutNotifications` döner.

`Future<void> disable()`: `settings.setEnabled(false)`, durum `AsyncData(false)`. Dinleme sürer ama `SmsProcessor` ayar kapalı olduğu için SMS'i işlemez.

## 12. Test Senaryoları

Testler `test/` klasöründe yazılır, Supabase'e ve telefona bağlanmaz. `SharedPreferences` için `SharedPreferences.setMockInitialValues({})` kullanılır. Kural seti olarak Modül 02'deki `buildTestRuleSet()` kullanılır.

| Dosya | Senaryolar |
|---|---|
| `analysis_record_test.dart` | `AnalysisResult`, `RuleHit` ve `AnalysisRecord` JSON'a çevrilip geri okunduğunda tüm alanlar aynı (`brandId` `null` iken de); `AnalysisSource.fromCode` üç kodu çevirir, bilinmeyen kodda `manual` |
| `message_text_test.dart` | `prepareMessageText`: `'  merhaba  '` → `'merhaba'`; 2500 karakter → 2000 karakter; `'   '` → `''`. `Validators.messageText`: boş, yalnızca boşluk ve 2001 karakter hata mesajı döndürür; normal metin `null` |
| `analysis_history_store_test.dart` | Eklenen kayıt listenin başında; 51 kayıt eklendiğinde 50 kalır ve ilk eklenen atılmıştır; `findById` doğru kaydı, olmayan `id` için `null` döner; `clear` sonrası boş; bozuk JSON'da boş liste ve anahtar silinmiş |
| `analysis_runner_test.dart` | Modül 02 test setinin 1. mesajı: `score` 90, `source` `manual`, kayıt geçmişte; baştaki/sondaki boşluklar kayıttaki metinde yok; boş metin `AppException` fırlatır |
| `sms_processor_test.dart` | Sahte `RiskAlertSink` (çağrı sayısını tutar) ile: koruma kapalıyken `null` ve kayıt yok; kural seti kaydı yokken `null`; test setinin 1. mesajı (90) kayıt oluşturur, kaynak `sms`, bildirim 1 kez; test setinin 24. mesajı (0) kayıt oluşturur, bildirim gösterilmez; test setinin 9. mesajı (45) bildirim göstermez; `null` ve boş gövde `null` döner; `RiskAlertSink` hata fırlatsa da kayıt döner |
| `shared_text_test.dart` | `extractSharedText`: `text` türünde `'  metin '` → `'metin'`; `url` türünde adres döner; yalnızca `image` türünde öğe → `null`; boş liste → `null`; yalnızca boşluk → `null` |
| `pending_value_test.dart` | `set` sonrası `take` değeri döndürür, ikinci `take` `null` döner |
