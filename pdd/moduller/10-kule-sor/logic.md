# Modül 10 – Kül'e Sor: İş Mantığı (logic.md)

## 1. Veritabanı (`supabase/migrations/010_kul.sql`)

Dosya bu dokümanla birlikte **hazır gelir**; uygulama adımında değiştirilmez. İçeriği:

- **`kul_answers` tablosu** (21. tablo):

| Kolon | Tür | Kural |
|---|---|---|
| `id` | `integer` identity | birincil anahtar |
| `title` | `text` | 3–60 karakter. Öneri çipinde ve admin listesinde görünen soru |
| `category` | `text` | `sohbet`, `uygulama`, `dolandiricilik` |
| `mood` | `text` | `calm`, `scan`, `alert`, `alarm`, `happy`, `sleepy` (varsayılan `calm`); `KulMood` adlarıyla aynı |
| `action` | `text` null | `analyze`, `history`, `reports`, `feed`, `family`, `join_family`, `family_alerts`, `settings`, `profile`, `how_it_works` (Bölüm 4) |
| `roles` | `text[]` | `user` ve/veya `family_viewer`; en az biri |
| `sort_order` | `smallint` | 0–999 (varsayılan 100); küçük olan önce |
| `examples` | `text[]` | 1–20 örnek soru |
| `keywords` | `text[]` | 0–20 anahtar kelime |
| `answer` | `text` | 10–600 karakter; `{ad}` ve `{selam}` yer tutucuları kullanılabilir |
| `is_active` | `boolean` | varsayılan `true` |

- **RLS:** `kul_answers_select`: admin her satırı; diğer roller yalnızca `is_active` olan ve `current_role_code()` değeri `roles` içinde geçen satırları okur (analist hiçbir satırı görmez). `kul_answers_admin_write`: ekleme, güncelleme ve silme yalnızca admin.
- **37 başlangıç cevabı:** 11 sohbet, 15 uygulama, 11 dolandırıcılık. İkisi yalnızca aile üyesine (`Bu mesaj dolandırıcı mı?`, `Gelen uyarıları nerede görürüm?`), yedisi yalnızca kullanıcıya özeldir.
- **`kul_answers_audit`** tetikleyicisi (`write_audit_log`); başlangıç cevaplarından **sonra** eklenir, böylece başlangıç satırları denetim kaydına yazılmaz.

Dosya yerel bir PostgreSQL 16 veritabanında Adım 0–9 migration'larının üstünde çalıştırılıp RLS ile denenmiştir: kullanıcı 34 (37 − 1 pasif − 2 aile üyesine özel), aile üyesi 29, analist 0, admin 37 satır görür; kullanıcının yazması RLS ile, `roles` dışında bir rol kısıtla reddedilir.

## 2. Model (`lib/models/kul_answer.dart`)

```dart
enum KulCategory { sohbet, uygulama, dolandiricilik }   // kod = name
enum KulAction { analyze, history, reports, feed, family, joinFamily, familyAlerts, settings, profile, howItWorks }

class KulAnswer {
  final int id;
  final String title;
  final KulCategory category;
  final KulMood mood;              // widgets/kul_mascot.dart
  final KulAction? action;
  final List<AppRole> roles;
  final int sortOrder;
  final List<String> examples;
  final List<String> keywords;
  final String answer;
  final bool isActive;

  factory KulAnswer.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();   // önbellek ve yazma için, aynı kolon adları
}
```

- `KulAction` kodları: `joinFamily` → `join_family`, `familyAlerts` → `family_alerts`, `howItWorks` → `how_it_works`, diğerleri adıyla aynı. Her enum'un `code` alanı ve `fromCode` fonksiyonu bulunur (`RiskLevel` gibi).
- Bilinmeyen `category` veya `mood` kodu gelirse satır **atlanır** (repository, hata fırlatmaz). Bilinmeyen `action` kodu `null` sayılır. `roles` içindeki bilinmeyen roller atılır.

## 3. Eşleştirici (`lib/services/kul_matcher.dart`)

Saf Dart; Flutter'a ve Supabase'e bağımlı değildir. Aynı soru ve aynı cevap listesi her zaman aynı sonucu verir.

### 3.1 Metnin sadeleştirilmesi

```dart
List<String> kulTokens(String text);
```

1. `foldText(text)` (Modül 02, `text_normalizer.dart`): Türkçe küçük harf ve `ç ğ ı ö ş ü â î û` → `c g i o s u a i u`.
2. `[a-z0-9]` dışındaki her karakter boşluk sayılır; metin boşluklardan bölünür, boş parçalar atılır.
3. **Durak kelimeler** atılır (anlam taşımayan sık kelimeler, sadeleştirilmiş hâlleriyle):
   `ve ile bir bu su o mi mu da de ki icin ama ya cok gibi acaba lutfen kul ben sen bana sana beni seni ne nasil`

Örnek: `"Kül, ailemi nasıl eklerim?"` → `["ailemi", "eklerim"]`.

> `nasil` durak kelimedir; aksi hâlde `nasilsin` kelimesiyle ön ek benzerliği yüzünden "Nasılsın?" cevabı her "nasıl" sorusuna karışırdı.

### 3.2 İki kelimenin benzerliği

```dart
double kulWordSimilarity(String a, String b);
```

| Durum | Puan |
|---|---|
| `a == b` | 1,0 |
| **Kelime ortasında yazım hatası:** ikisi de en az 5 harf, aralarında **tek harf** eksik ya da fazla (uzunlukları farklı, Levenshtein ≤ 1) ve hiçbiri ötekinin başı değil. Örnek: `merhba` ~ `merhaba` | 0,8 |
| **Ortak kök:** yukarıdaki durum değilse, ikisi de en az 4 harf; ortak ön ek en az 4 harf **ve** kısa kelimenin uzunluğunun en az %60'ı (Türkçe ekleri yakalar: `aileme` ~ `ailemi`, `sifremi` ~ `sifre`, `kargo` ~ `karga`) | 0,9 |
| **Diğer yazım hatası:** yukarıdakiler değilse, ikisi de en az 5 harf ve aralarında en fazla bir harf farkı (ekleme, silme veya değiştirme; Levenshtein ≤ 1) | 0,8 |
| Diğer | 0 |

Kurallar tablodaki sırayla denenir. İlk satır olmasaydı ön ek kuralı `merhba` ~ `merhaba` çiftine de 0,9 verirdi; ortadaki eksik harf ek değil yazım hatasıdır. Levenshtein hesabı, uzunluk farkı 1'den büyükse hiç yapılmadan 2 kabul edilir (hızlı çıkış). Bu kural 37 başlangıç cevabı ve Bölüm 9'daki sorularla denenmiştir; yalnızca `merhba` sorusunun puanı 0,9'dan 0,8'e iner, sonucu değişmez.

### 3.3 İki cümlenin benzerliği

```dart
double kulPhraseSimilarity(List<String> query, List<String> phrase);
```

Biri boşsa 0. Sorunun her kelimesi sırayla, cümlenin **henüz eşleşmemiş** kelimeleri içinden en yüksek puanlısıyla eşleşir (puanı 0 olan eşleşme sayılmaz, kelime bir kez kullanılır). Toplam puan `s` ise sonuç **Dice katsayısıdır**:

```
2 × s / (sorunun kelime sayısı + cümlenin kelime sayısı)
```

Böylece hem sorudaki hem örnekteki fazla kelimeler puanı düşürür. Örnek: soru `aileme kod yollamak istiyorum` → `[aileme, kod, yollamak, istiyorum]`, örnek `aileme kod göndermek istiyorum` → `[aileme, kod, gondermek, istiyorum]`: `s = 3`, sonuç `2 × 3 / 8 = 0,75`.

### 3.4 Bir cevabın puanı

```dart
double kulAnswerScore(List<String> query, KulAnswer answer);
```

1. `best` = cevabın **örnek sorularının ve başlığının** her biriyle `kulPhraseSimilarity` sonuçlarının en yükseği.
2. **Anahtar kelime katkısı:** her anahtar kelimenin ilk kelimesi (`kulTokens(keyword).first`) sorunun herhangi bir kelimesiyle `kulWordSimilarity ≥ 0,9` veriyorsa +0,1; toplam katkı en fazla 0,2.
3. Sonuç `min(1, best + katkı)`.

### 3.5 Eşleştirme

```dart
class KulMatch {
  final KulAnswer answer;
  final double score;
}

class KulMatchResult {
  final KulMatch? best;                 // puan ≥ matchThreshold ise dolu
  final List<KulMatch> suggestions;     // best null iken, puanı ≥ suggestThreshold olan en fazla 3 cevap
}

class KulMatcher {
  static const matchThreshold = 0.60;
  static const suggestThreshold = 0.35;

  const KulMatcher();

  /// [answers] zaten rol ve etkinliğe göre süzülmüş liste.
  KulMatchResult match(String question, List<KulAnswer> answers);
}
```

1. `tokens = kulTokens(question)`; boşsa `best = null`, `suggestions = []`.
2. Her cevabın puanı hesaplanır. Sıralama: puan büyükten küçüğe; **eşit puanda** `sortOrder` küçük olan, o da eşitse `id` küçük olan önce. (Örnek: "Merhaba Kül nasılsın" sorusunda "Nasılsın?" ve "Merhaba" 0,67 ile eşittir; "Nasılsın?" cevabının sırası 890, "Merhaba"nınki 900 olduğu için "Nasılsın?" seçilir.)
3. İlk cevabın puanı `≥ 0,60` ise `best` odur. Değilse `suggestions` = puanı `≥ 0,35` olan ilk üç cevap.

Kullanıcı tarafı bu sonucu `rule.md` Bölüm 2'ye göre gösterir.

### 3.6 Yer tutucular

```dart
String kulGreeting(DateTime now);                       // rule.md Bölüm 1, madde 3
String kulFillTemplate(String text, {required String? firstName, required DateTime now});
```

- `{selam}` → `kulGreeting(now)`.
- `{ad}` → `firstName`. `firstName` null veya boşsa `{ad}` ile **önündeki tek boşluk** silinir (`Merhaba {ad}!` → `Merhaba!`, `Sakin ol {ad}, …` → `Sakin ol, …`).
- Metindeki diğer süslü parantezler olduğu gibi kalır.

## 4. Eylemler (`lib/services/kul_actions.dart`)

```dart
String? kulActionPath(KulAction action, AppRole role);
String kulActionLabel(KulAction action);
```

| Eylem | Düğme metni | `user` | `family_viewer` |
|---|---|---|---|
| `analyze` | `Mesajı analiz et` | `/home/analyze` | — |
| `history` | `Geçmişi aç` | `/home/history` | — |
| `reports` | `İhbarlarımı aç` | `/home/reports` | — |
| `feed` | `Listeyi aç` | `/home/feed` | `/family/feed` |
| `family` | `Ailemi aç` | `/home/family` | — |
| `joinFamily` | `Kodu gir` | `/home/join-family` | `/family/join` |
| `familyAlerts` | `Uyarıları aç` | — | `/family/alerts` |
| `settings` | `Ayarları aç` | `/home/settings` | `/family/settings` |
| `profile` | `Profili aç` | `/home/profile` | `/family/profile` |
| `howItWorks` | `Nasıl çalıştığını gör` | `/how-it-works` | `/how-it-works` |

"—" olan durumda `null` döner ve düğme gösterilmez. Diğer roller için her zaman `null`. Düğmeye basılınca `context.push(path)`.

## 5. Cevap Listesinin Yüklenmesi

### 5.1 `KulAnswerRepository` (`lib/repositories/kul_answer_repository.dart`)

| Metot | Supabase işlemi |
|---|---|
| `Future<List<KulAnswer>> fetchActive()` | `kul_answers` tablosundan `is_active = true` satırlar, `sort_order` ve `id` sırasıyla. Rol süzmesini RLS yapar |
| `Future<List<KulAnswer>> fetchAll()` | (admin) Tüm satırlar, aynı sıra |
| `Future<KulAnswer?> fetchById(int id)` | (admin) `maybeSingle` |
| `Future<void> save(KulAnswerInput input, {int? id})` | (admin) `id` yoksa `insert`, varsa `update ... eq('id', id).select('id')`; satır dönmezse `Kayıt bulunamadı.` (Modül 07 kuralı) |
| `Future<void> delete(int id)` | (admin) `delete ... eq('id', id).select('id')`; satır dönmezse `Kayıt bulunamadı.` |

`KulAnswerInput` (`lib/models/kul_answer_input.dart`): `id` ve `isActive` dışında `KulAnswer` alanları ile `isActive`; `toJson()` yalnızca yazılabilir kolonları üretir. Tüm hatalar `mapDatabaseError` ile çevrilir.

### 5.2 `KulAnswerCache` (`lib/services/kul_answer_cache.dart`)

Modül 02'deki `RuleSetCache` ile aynı yapı: anahtar `kul_answers_cache`, `load()` bozuk JSON'da anahtarı siler ve `null` döner, `save()` hatayı yutar. **Çıkış yapılınca silinir** (Modül 01'deki çıkış temizliğine eklenir), çünkü cevaplar role göre değişir.

### 5.3 Provider'lar (`lib/providers/kul_provider.dart`)

| Provider | Türü | Görevi |
|---|---|---|
| `kulAnswerRepositoryProvider` | `Provider` | |
| `kulAnswerCacheProvider` | `Provider` | |
| `kulMatcherProvider` | `Provider<KulMatcher>` | `const KulMatcher()` |
| `kulAnswersProvider` | `FutureProvider.autoDispose<List<KulAnswer>>` | Önce `fetchActive()`; başarılıysa önbelleğe yazar ve döner. Hata olursa önbellek varsa onu döner, yoksa hatayı fırlatır. Otomatik yeniden deneme kapalı |
| `adminKulAnswersProvider` | `FutureProvider.autoDispose<List<KulAnswer>>` | `fetchAll()` |
| `adminKulAnswerProvider` | `FutureProvider.autoDispose.family<KulAnswer?, int>` | `fetchById` |
| `kulChatProvider` | `NotifierProvider.autoDispose<KulChatController, KulChatState>` | Bölüm 6 |
| `kulVoiceProvider` | `Provider<KulVoice>` | Bölüm 7; testlerde sahte sınıfla değiştirilir |
| `kulVoiceSettingsProvider` | `AsyncNotifierProvider<KulVoiceSettingsNotifier, KulVoiceSettings>` | Seçilen ses ve ton (Bölüm 6.3) |
| `kulAiProvider` | `Provider<KulAi>` | `SupabaseKulAi` (Bölüm 10.3); testlerde `FakeKulAi` |
| `kulAiEnabledProvider` | `AsyncNotifierProvider<KulAiEnabledNotifier, bool>` | Akıllı cevaplar ayarı (Bölüm 6.3) |
| `kulVoiceModeProvider` | `NotifierProvider.autoDispose<KulVoiceModeController, KulVoiceModeState>` | Sesli mod döngüsü (Bölüm 11), `lib/providers/kul_voice_mode_controller.dart` |

`kulAnswersProvider`'ı ana sayfadaki Kül (`KulBuddy`) izler; ana sayfa açılınca cevaplar indirilip önbelleğe yazılır ve ana sayfa açıkken provider ayakta kalır. Yazışma paneli açılınca provider arka planda yenilenir (`screen.md` Bölüm 1.7); admin'in eklediği cevap böylece hemen kullanılır.

## 6. Sohbet

### 6.1 Durum (`lib/models/kul_chat.dart`)

```dart
class KulChatMessage {
  final int id;                       // artan sayı
  final bool fromUser;
  final String text;                  // doldurulmuş metin
  final KulMood? mood;                // yalnızca Kül'ün mesajında
  final KulAction? action;            // yalnızca kullanıcının rolünde yolu varsa
  final List<KulAnswer> choices;      // "Bunu mu sormak istedin?" çipleri
  final bool fromAi;                  // yapay zekâ cevabı mı (ekranda gösterilmez)
  final int maskedCount;              // gizlenen kişisel bilgi sayısı (ekranda gösterilmez)
  final int? remaining;               // günlük kalan soru (ekranda gösterilmez)
}

class KulChatState {
  final List<KulChatMessage> messages;
  final bool isTyping;
  final bool isThinking;              // yapay zekâ bekleniyor; bu sırada isTyping de true
  final List<KulAnswer> suggestions;  // giriş alanının üstündeki çipler (rule.md Bölüm 3)
  final KulMood mood;                 // üstteki Kül'ün ifadesi
}
```

### 6.2 `KulChatController` (`lib/providers/kul_chat_controller.dart`)

| Metot | Görevi |
|---|---|
| `void start({required List<KulAnswer> answers, required String? firstName, required AppRole role})` | Bir kez çalışır. Cevapları **role göre yeniden süzerek** (`is_active` ve `roles`) saklar; önbellekte başka role ait cevap kalmış olabilir (ör. aileye katıldıktan sonra internetsiz açılış). Karşılama mesajını ekler (`rule.md` Bölüm 1, madde 1–3), ilk öneri çiplerini kurar |
| `void updateAnswers(List<KulAnswer> answers)` | Yeni listeyi aynı biçimde süzer ve sıralar; eşleştirme bundan sonra yeni listeyle yapılır. Yazışmada yalnızca karşılama mesajı varsa öneri çipleri de yeniden kurulur |
| `void setAiEnabled(bool value)` | Akıllı cevaplar ayarının o anki değeri. Ekran bunu çağırana kadar yapay zekâya hiçbir şey gönderilmez |
| `Future<void> ask(String text, {bool voice = false})` | `rule.md` Bölüm 1 madde 4–7 ve Bölüm 2. Eşleştirme `kulMatcherProvider` ile yapılır. Yapay zekâ gerekiyorsa çağrı ile `typingDelay` beklemesi birlikte başlar; ikisi de bitince cevap eklenir. `voice: true` ise bekleme 0'dır ve yapay zekâya `voice: true` gönderilir |
| `Future<void> choose(KulAnswer answer)` | Çipe dokunma: kullanıcının balonu olarak `answer.title`, ardından yazıyor göstergesi ve doğrudan bu cevap |
| `Future<void> get idle` | Süren cevabın bittiği an (testler ve sesli mod için) |

- Bekleme `Timer` ile yapılır; `ref.onDispose` içinde iptal edilir. Bekleme süresi constructor'a verilebilen `typingDelay` (varsayılan 600 ms; ekran `Motion.enabled` yanlışsa `Duration.zero` verir). Denetleyici kapanırsa (`ref.mounted` yanlış) gelen yapay zekâ cevabı atılır.
- **Yapay zekâ cevabında:** metin `kulFillTemplate` ile doldurulur (`{ad}`); ifade `reply.mood ?? (action == analyze ? scan : calm)`; `action` kullanıcının rolünde yolu yoksa `null`; `fromAi: true`, `maskedCount` (`kulAiMaskedCount(question, firstName:)`, kullanıcının kendi adı sayılmaz), `remaining`. Öneri çipleri yapay zekâ cevabından sonra değişmez.
- Denetleyici mesajları **okumaz**; okuma yalnızca sesli moddadır (Bölüm 11).
- Mesaj listesi değiştirilemez (`List.unmodifiable`) olarak yeni durum içinde verilir.

### 6.3 Cihaz ayarları (`AppSettingsStore`)

| Metot | Anahtar | Varsayılan | Not |
|---|---|---|---|
| `kulAiEnabled()` / `setKulAiEnabled(bool)` | `kul_ai_enabled` | `true` | Çıkışta silinmez |
| `kulVoiceName()` / `setKulVoiceName(String?)` | `kul_voice_name` | `null` (telefonun varsayılan sesi) | |
| `kulVoicePitch()` / `setKulVoicePitch(double)` | `kul_voice_pitch` | `0.95` | 0,7–1,3 arasına kırpılır |
| `kulBuddyPosition()` / `setKulBuddyPosition(...)` | `kul_buddy_position` | ilk konum | JSON; bozuksa ilk konum. Çıkışta silinir |

`kulVoiceSettingsProvider` ses ve tonu birlikte okur ve yazar; `kulAiEnabledProvider` akıllı cevaplar ayarını.

## 7. Ses (`lib/services/kul_voice.dart`)

```dart
enum KulMicStatus { ready, denied, permanentlyDenied, unavailable }

class KulVoiceOption {
  final String name;        // Android ses adı, ör. 'tr-tr-x-...-local'
  final String locale;      // 'tr-TR'
  final bool needsNetwork;  // adında 'network' geçiyorsa true
}

abstract class KulVoice {
  Future<KulMicStatus> prepareMic();          // izin + ses tanımanın başlatılması
  Future<void> listen({
    required void Function(String words, bool isFinal) onResult,
    required VoidCallback onDone,
    void Function(double level)? onSoundLevel,
  });
  Future<void> stopListening();
  Future<bool> speak(String text);            // Türkçe ses yoksa false
  Future<void> stopSpeaking();
  Future<List<KulVoiceOption>> turkishVoices();
  Future<void> applyVoice({String? name, required double pitch});
  ValueListenable<bool> get isSpeaking;
}

class DeviceKulVoice implements KulVoice { … }  // speech_to_text + flutter_tts
```

**`DeviceKulVoice` ayrıntıları:**

- `prepareMic()`: `PermissionService.requestMicrophone()` (`Permission.microphone.request()`). Reddedildiyse `denied`, kalıcı reddedildiyse `permanentlyDenied`. İzin varsa `SpeechToText.initialize()` (bir kez; sonucu saklanır); `false` ise `unavailable`.
- `listen`: Türkçe yerel ayar `locales()` içinde `tr` ile başlayan ilk `localeId`, yoksa `null` (telefonun varsayılanı). `listenFor: 20 s`, `pauseFor: 3 s`, kısmi sonuçlar açık, dinleme modu `confirmation`. `onResult` her sonuçta (`recognizedWords`, `finalResult`) çağrılır; `onSoundLevel` `onSoundLevelChange` değerini iletir (Android'de yaklaşık −2 ile 10 arası). Durum `done` veya `notListening` olduğunda ya da hata geldiğinde `onDone` bir kez çağrılır. Eklenti "bitti" durumunu son sonuçtan önce gönderebildiği için, son sonuç (`finalResult`) henüz gelmediyse `onDone` en fazla **2,5 saniye** bekletilir.
- `speak`: `setLanguage('tr-TR')`, `setSpeechRate(0.5)`, kayıtlı ses ve ton; `isLanguageAvailable('tr-TR')` `false` ise `false` döner ve konuşmaz. Her `speak` önce `stop()` çağırır.
- `isSpeaking`: `flutter_tts` `setStartHandler`, `setCompletionHandler`, `setCancelHandler`, `setErrorHandler` ile güncellenir.
- `turkishVoices()`: `getVoices` içinden locale'i `tr` ile başlayanlar, ada göre sıralı.
- `applyVoice`: `name` doluysa `setVoice({'name': name, 'locale': locale})`; listede yoksa yok sayılır ve telefonun varsayılan Türkçe sesi kullanılır. `setPitch(pitch)`. Uygulama ve sesli mod ilk açıldığında ayar bir kez uygulanır.
- Hiçbir metot fırlatmaz; plugin hataları yakalanır (`speak` `false`, `listen` → `onDone`, `turkishVoices` boş liste).

**Android (`AndroidManifest.xml`):**

- `<uses-permission android:name="android.permission.RECORD_AUDIO"/>`
- `<queries>` içine (Android 11+ için gerekli):
  ```xml
  <intent><action android:name="android.speech.RecognitionService"/></intent>
  <intent><action android:name="android.intent.action.TTS_SERVICE"/></intent>
  ```
- Birleşen manifestte (`build/app/intermediates/merged_manifests/...`) `BLUETOOTH`, `BLUETOOTH_ADMIN` veya `BLUETOOTH_CONNECT` izni görünürse Modül 03'teki konum izni gibi `tools:node="remove"` ile kaldırılır; uygulama Bluetooth kullanmaz.

`PermissionService`'in `requestMicrophone()` ve `openSettings()` metotları kullanılır.

## 8. Admin Yardımcıları

- `lib/services/admin_input.dart`: `ListItemKind`'a `phrase` eklenir. `normalizeListItem` bu türde: trim, art arda boşlukları teke indirme, **harf büyüklüğü korunur**; uzunluk 3–120, dışındaysa `Öğe 3–120 karakter olmalı.` Tekrar kontrolü `foldText` ile yapılır (`Merhaba` ile `merhaba` aynı sayılır).
- `Validators`'a eklenir: `kulTitle` (3–60, `Başlık 3–60 karakter olmalı.`), `kulAnswer` (10–600, `Cevap 10–600 karakter olmalı.`), `kulSortOrder` (`int.tryParse`, 0–999, `Sıra 0–999 arasında bir tam sayı olmalı.`).
- `lib/services/kul_format.dart`: `kulCategoryLabel`, `kulMoodLabel` (`rule.md` Bölüm 6), `kulTryResultText(KulMatchResult)` (`rule.md` Bölüm 5 "Soru dene"; yüzde `(score * 100).round()`).

## 9. Test Senaryoları

Testler Supabase'e, Gemini'ye ve telefonun ses servislerine bağlanmaz; `FakeKulVoice` (`test/helpers/fake_kul_voice.dart`: `spoken` listesi, `completeSpeaking()`, `emitSoundLevel(double)`) ve `FakeKulAi` (`test/helpers/fake_kul_ai.dart`) kullanılır. Test cevapları `test/helpers/test_kul_answers.dart` dosyasındadır (37 satır).

| Dosya | Senaryolar |
|---|---|
| `kul_matcher_test.dart` | Test içinde tanımlanan 8–10 cevaplık bir liste ile: `kulTokens` durak kelimeleri ve noktalamayı atar, Türkçe harfleri sadeleştirir; `kulWordSimilarity`: eşit 1,0; `aileme`/`ailemi` 0,9; `merhba`/`merhaba` 0,8; `hava`/`kod` 0; `kulPhraseSimilarity` Bölüm 3.3'teki örnekte 0,75; `match`: "selam" → Merhaba; "merhba" → Merhaba; "Merhaba Kül nasılsın" → Nasılsın (eşitlikte sıra); "anneme davet nasıl gönderirim" ve "aileme kod yollamak istiyorum" → Ailemi nasıl eklerim; "yarın hava nasıl olacak" → `best` null ve `suggestions` boş; 0,35–0,60 arasındaki bir soruda `best` null ve en fazla 3 öneri; boş metin; aynı soru iki kez aynı sonucu verir |
| `kul_template_test.dart` | `kulGreeting` dört saat aralığı ve sınırlar (04:59, 05:00, 10:59, 11:00, 16:59, 17:00, 21:59, 22:00); `kulFillTemplate` ad ile, ad null iken (`Merhaba!`), `{selam}` ile |
| `kul_answer_test.dart` | `fromJson`/`toJson` gidiş-dönüş; bilinmeyen `action` → null; bilinmeyen rol atılır; `kulActionPath` tablodaki her satır ve `null` durumlar |
| `kul_answer_cache_test.dart` | `RuleSetCache` testiyle aynı üç senaryo |
| `admin_input_test.dart` (güncellenir) | `phrase`: `'  Ailemi   nasıl eklerim '` → `'Ailemi nasıl eklerim'`; 2 karakter hata; 121 karakter hata; `Merhaba` varken `merhaba` eklenemez |
| `kul_answers_provider_test.dart` | Önce başarılı indirme, sonra `fetchActive()` `AppException(noInternet)` fırlatır → önbellekteki liste döner; önbellek yokken hata fırlatılır; gerçek `KulAnswerCache` ile 37 satır gidip gelir |
| `kul_chat_controller_test.dart` | `typingDelay: Duration.zero` ile: `start` karşılama mesajını adla ekler; güçlü eşleşmede hazır cevap gelir, ifadesi duruma geçer, yapay zekâ çağrılmaz; zayıf eşleşmede yapay zekâ çağrılır, giden soru maskelenmiş ve ad yok; cevap `fromAi` ile eklenir; yapay zekâ `mood` verdiyse mesajın ifadesi odur, vermediyse `analyze` → `scan`, değilse `calm`; 0,35–0,59 bölgesindeki hazır cevaplar seçenek olur; `quota` → `kulAiQuota` (`sleepy`) ve seçenekler; `offline` ve `unavailable` → "emin değilim"/"bilmiyorum"; akıllı cevaplar kapalıyken ve `setAiEnabled` çağrılmadan yapay zekâ çağrılmaz; beklerken `isThinking` ve `isTyping` true, yeni soru alınmaz; `ask(voice: true)` yapay zekâya `voice: true` gönderir; `choose` doğrudan cevap verir; 61. mesajda en eski silinir; boş soru eklenmez; denetleyici hiçbir mesajı okumaz; aile üyesinde `analyze` eylemli cevabın düğmesi çıkmaz; `updateAnswers` sonrası yeni eklenen soru hazır cevapla eşleşir |
| `kul_ai_payload_test.dart` | Ad `{ad}` olur (büyük-küçük harf, tam kelime: "Elif" ve "elif" değişir, "Elifnur" değişmez); telefon ve IBAN gizlenir, sayı doğru; geçmiş son 6 mesajla sınırlı, eskiden yeniye, 600 karaktere kırpılmış |
| `kul_ai_service_test.dart` | `kulAiFailureFor`: 429 → `quota`, `SocketException` ve `TimeoutException` → `offline`, 500 → `unavailable`; `KulAiReply.fromJson`: eylem kodu ve `mood` çözülür, bilinmeyen kod `null`, boş cevap hata |
| `kul_buddy_test.dart` | Kül ana sayfada görünür; ilk açılışta balon çıkar ve 6 saniye sonra kaybolur, ikinci açılışta çıkmaz; dokununca `/home/kul` açılır; sürükleyip bırakınca en yakın kenara yapışır ve konum saklanır; kayıtlı konumla açılınca o kenarda durur; bozuk kayıtta ilk konum; koruma kapalıyken `sleepy` |
| `kul_chat_panel_test.dart` | Panel açılınca üstte 96 piksellik Kül; karşılama mesajı ve öneri çipleri görünür, ilk mesaj gizlilik notunun hemen altındadır; çipe dokununca cevap ve eylem düğmesi çıkar; hoparlör ve ayar düğmesi yoktur; alan boşken `Sesli konuş`, metin yazınca `Gönder`; `Sesli konuş` `/home/kul/sesli`'yi açar; Kül'ün cevabı okunmaz (`FakeKulVoice.spoken` boş); yapay zekâ cevabında etiket görünmez; düşünürken durum satırı `düşünüyor…`; ayar kapalıyken gizlilik notu `kulPrivacyNoteOffline`; aşağı oku paneli kapatır; art arda iki Kül mesajında yalnızca sonuncusunda küçük Kül |
| `kul_voice_mode_test.dart` | Açılışta selam okunur ve `Seni dinliyorum…`; konuşma bitince `Düşünüyorum…`, cevap gelince `Konuşuyorum…` ve cevap okunur; okuma bitince yeniden dinler; konuşulan soru ve cevap yazışmaya eklenir; iki boş dinlemede `Konuşmak için mikrofona dokun`; mikrofon düğmesi duraklatır ve sürdürür; konuşurken dokununca okuma kesilir; izin yokken `İzin ver`, kalıcı retteyse `Ayarlara git`; ses tanıma yoksa uyarı; Türkçe ses yoksa cevap altyazıda ve SnackBar bir kez; ✕ ve `Yazışmaya dön` ekranı kapatır, dinleme ve okuma durur; eylemli cevapta düğme ve dokununca yol açılır; aile üyesinde analiz düğmesi çıkmaz; ses düzeyi halkaları büyütür; hareketler kapalıyken animasyon çalışmaz |
| `kul_voice_sheet_test.dart` | Sahte seslerle `Telefonun varsayılan sesi`, `Ses 1`, `Ses 2` listelenir; seçim kaydedilir; `Dinle` örnek cümleyi o sesle okur; liste boşken uyarı metni; `Varsayılana dön` |
| `kul_mascot_test.dart` | `speaking` ve `waving` ile hatasız çizilir; `waving` bitince `onWaveEnd` çağrılır; hareketler kapalıyken (`Motion.debugDisableLoops`) duruk çizilir |
| `settings_screen_test.dart` | Kullanıcı ve aile üyesinde `Kül` bölümü ve `Akıllı cevaplar` anahtarı vardır, admin ve analistte yoktur; anahtar kaydedilir |
| `app_settings_store_test.dart` | `kul_ai_enabled`, `kul_voice_name`, `kul_voice_pitch`, `kul_buddy_position`: varsayılanlar, kaydet-oku, ton kırpma, bozuk konum kaydı |

## 10. Akıllı Cevaplar (Yapay Zekâ)

### 10.1 Veritabanı (`supabase/migrations/011_kul_ai.sql`)

Dosya **hazır gelir**; uygulama adımında değiştirilmez.

- **`kul_ai_usage`** (22. tablo): `user_id` (`auth.users`, silinince silinir), `day` (date), `count` (smallint, 0–1000). Birincil anahtar (`user_id`, `day`). RLS açık; herkes yalnızca **kendi** satırını okuyabilir, yazma politikası yoktur.
- **`kul_ai_take_quota()`** (`security definer`): giriş yapmamışsa `not_authenticated`, rolü `user` veya `family_viewer` değilse `not_allowed` hatası verir. Kullanıcının o günkü (Türkiye saati) sayacını 1 artırır ve **kalan hakkı** döndürür; günlük sınır **30**'dur ve doluysa sayaç artmaz, **-1** döner. Önceki günlerin satırları silinir. Yalnızca `authenticated` çalıştırabilir.
- İki hazır cevabın metni güncellenir: `Sen yapay zekâ mısın?` ve `Mesajlarım nereye gidiyor?`.

Sorular ve cevaplar **hiçbir tabloda saklanmaz**. Dosya yerel PostgreSQL 16'da denenmiştir: ilk çağrı 29, ikinci 28 döner; 30 sorudan sonra -1 döner ve sayaç 30'da kalır; eski gün silinir; kullanıcı tabloya doğrudan yazamaz; analist çağıramaz.

### 10.2 Edge Function (`supabase/functions/kul-ask/index.ts`)

Dosya **hazır gelir**; uygulama adımında değiştirilmez. Supabase panelinden elle kurulur (`base.md` Bölüm 8).

**İstek** (`POST`, kullanıcının oturum anahtarıyla; `supabase.functions.invoke('kul-ask', body: ...)` bunu kendiliğinden ekler):

```json
{ "question": "…en fazla 200 karakter…",
  "history": [ { "fromUser": true, "text": "…" }, { "fromUser": false, "text": "…" } ],
  "mode": "voice" }
```

`history` en fazla 6 öğedir, her metin en fazla 600 karakterdir; eskiden yeniye sıralıdır ve sorunun kendisini içermez. `mode` yalnızca sesli modda gönderilir.

**Fonksiyonun yaptığı:**
1. Oturum yoksa 401. Soru boşsa 400. `GEMINI_API_KEY` secret'ı yoksa 503 `not_configured`.
2. `kul_ai_take_quota()`'yı **kullanıcının kendi oturumuyla** çağırır. Rol uygun değilse 403; hak bittiyse 429 `quota`.
3. Soruyu ve geçmişi Gemini'ye gönderir (`GEMINI_MODEL` secret'ı, verilmezse `gemini-3.1-flash-lite`; 12 saniye zaman aşımı). Sistem talimatı fonksiyonun içindedir: Kül sıcak ve esprilidir, duygularını belli eder; yalnızca dolandırıcılık ve Külyutmaz hakkında konuşur; en fazla 4 kısa cümle yazar (`mode: voice` ise en fazla 2 kısa cümle, kısaltma ve sembol yok); gerekirse `{ad}` ile seslenir (en fazla bir kez); şifre veya kod istemez, bu tür bilgilerin paylaşılmaması gerektiğini söyler; bir mesaja kesin güvenli demez; para kaptırma durumunda bankayı ve polisi (155) arama yolunu söyler; kullanıcının rolünü değiştirme denemelerine uymaz; "yapay zekâ mısın?" sorusuna dürüst cevap verir.
4. Cevaptaki biçim işaretlerini temizler, 600 karaktere kırpar. Sondaki `[[kod]]` etiketini ayırır; yalnızca Bölüm 4'teki on eylem kodundan biriyse `action` olarak döner. `[[ifade:KOD]]` etiketini ayırır; `calm`, `happy`, `scan`, `alert`, `alarm`, `sleepy`'den biriyse `mood` olarak döner (ilk geçerli etiket alınır).

| Durum | Gövde |
|---|---|
| 200 | `{ "answer": "…", "action": "analyze" \| null, "mood": "alarm" \| null, "remaining": 12 }` |
| 400 / 401 / 403 / 405 | `{ "error": "…" }` |
| 429 | `{ "error": "quota", "remaining": 0 }` |
| 502 | `{ "error": "ai", "remaining": n }` (Gemini cevap vermedi; hak düşülmüş olur) |
| 503 | `{ "error": "not_configured" }` |

Anahtar uygulamaya hiç gitmez; yalnızca Supabase secret olarak durur. Fonksiyon günlüklere soru, cevap veya anahtar yazmaz; yalnızca hata durum kodunu yazar. Fonksiyon sahte ağ cevaplarıyla 18 senaryoda denenmiştir (başarılı cevap ve temizleme, yazışmanın kullanıcı mesajıyla başlaması, anahtarın URL'de değil başlıkta gitmesi, kullanıcı oturumunun veritabanına gitmesi, 429, 403, 401, 400, 503, 502, zaman aşımı, 405, uzun cevabın kırpılması, bilinmeyen eylem etiketinin atılması, ifade etiketinin okunması, ilk geçerli ifadenin alınması, bilinmeyen ifadenin atılması, sesli mod notunun yalnızca `mode: voice`'ta eklenmesi).

### 10.3 Uygulama tarafı

`lib/services/kul_ai_service.dart`:

```dart
class KulAiTurn { final bool fromUser; final String text; }

class KulAiReply {
  final String answer;
  final KulAction? action;   // KulAction.fromCode
  final KulMood? mood;       // KulMood.values.asNameMap(); bilinmeyen null
  final int remaining;
}

enum KulAiFailure { quota, offline, unavailable }

class KulAiException implements Exception { final KulAiFailure failure; }

abstract class KulAi {
  /// Başarısızlıkta yalnızca [KulAiException] fırlatır.
  Future<KulAiReply> ask({required String question, required List<KulAiTurn> history, bool voice = false});
}

KulAiFailure kulAiFailureFor(Object error);
```

- `SupabaseKulAi implements KulAi` **`lib/repositories/kul_ai_repository.dart`** dosyasındadır (Supabase'e yalnızca repository katmanı erişir, `pdd/rule.md`). `functions.invoke('kul-ask', body: {...})`, **15 saniye** zaman aşımı (`.timeout`). 200 gövdesi `KulAiReply.fromJson` ile okunur; `answer` boşsa veya biçim bozuksa `unavailable`.
- `kulAiFailureFor`: `FunctionException` durum 429 → `quota`; `SocketException`, `TimeoutException` veya metninde `ClientException`, `SocketException`, `Failed host lookup` geçen hata → `offline` (ayrı paket eklememek için `ClientException` metinden tanınır); diğer her şey → `unavailable`.
- Yalnızca `kDebugMode` iken hata yakalanınca `debugPrint('Kül yapay zekâ: ${failure.name} (${status ?? '-'})')` yazılır (`status`: `FunctionException.status`). Soru, cevap, anahtar veya oturum bilgisi yazılmaz.

### 10.4 Gönderilen metin (`lib/services/kul_ai_payload.dart`)

Saf fonksiyonlar `String kulAiQuestion(...)`, `List<KulAiTurn> kulAiHistory(...)` ve `int kulAiMaskedCount(String question, {String? firstName})`. Her metin gönderilmeden önce şu sırayla hazırlanır:

1. Kullanıcının adı (`firstName`, büyük-küçük harf duyarsız, tam kelime) metinde geçiyorsa `{ad}` ile değiştirilir. Böylece Kül'ün "İyi günler Elif!" gibi kendi mesajlarında da ad gitmez.
2. `maskPersonalData(text).text` (Modül 04, `personal_data_masker.dart`): IBAN, kart, TC kimlik no, telefon ve hitaptan sonraki ad gizlenir.
3. Geçmiş: sorudan önceki **son 6** mesaj (kullanıcı ve Kül), eskiden yeniye; her biri 600 karaktere kırpılır. Seçenekler ve düğmeler gönderilmez, yalnızca metin.

### 10.5 Gizlilik ve güvenlik özeti

| Konu | Kural |
|---|---|
| Ne gönderilir | Yalnızca hazır cevabı olmayan bir soru sorulduğunda: o soru ve ondan önceki son 6 mesaj, ad ve kişisel bilgiler gizlenmiş olarak. Hazır cevapla karşılanmış eski sorular da bu 6 mesajın içinde olabilir |
| Ne gönderilmez | Hazır cevapla karşılanan soru kendi başına hiçbir zaman gönderilmez. Çipler, ses kaydı, kullanıcının adı, e-postası ve hesap kimliği de gönderilmez (oturum anahtarı yalnızca Supabase'de doğrulanır, Gemini'ye gitmez) |
| Maskelemenin sınırı | E-posta adresi, şifre, doğrulama kodu ve hitapsız yazılmış başka adlar gizlenmez; bu yüzden Kül'ün talimatında bu tür bilgileri istememesi ve paylaşılmaması gerektiğini söylemesi yer alır |
| Nerede saklanır | Hiçbir yerde. Yalnızca günlük soru sayısı (`kul_ai_usage`) |
| Anahtar | Yalnızca Supabase secret (`GEMINI_API_KEY`). `.env`'e, koda ve repoya yazılmaz |
| Kötüye kullanım | Kişi başına günde 30 soru; soru 200 karakter; yalnızca `user` ve `family_viewer` |
| Ücretsiz katman | Google, ücretsiz katmanda gönderilen metinleri ürün geliştirmek için kullanabilir. Bu yüzden metinler maskelenir, kullanıcıya gizlilik notunda söylenir ve kullanıcı akıllı cevapları Ayarlar'dan kapatabilir |

## 11. Sesli Mod Döngüsü (`KulVoiceModeController`)

`lib/providers/kul_voice_mode_controller.dart`; durum `lib/models/kul_voice_mode.dart`:

```dart
enum KulVoicePhase { starting, listening, thinking, speaking, paused, noPermission, unavailable }

class KulVoiceModeState {
  final KulVoicePhase phase;
  final String heardText;        // kullanıcının son söylediği
  final String replyText;        // Kül'ün son cevabı
  final KulAction? replyAction;
  final KulMood mood;
  final double soundLevel;       // 0–1
  final bool permissionBlocked;  // kalıcı ret: 'Ayarlara git'
  final bool ttsMissing;         // Türkçe ses yok uyarısı bir kez
}
```

Döngü (`rule.md` Bölüm 4):

1. Açılışta `prepareMic()`. `denied` → `noPermission`; `permanentlyDenied` → `noPermission` + `permissionBlocked`; `unavailable` → `unavailable`.
2. `starting`: `kulVoiceGreeting` okunur (yazışmaya eklenmez). Okuma bitince (`isSpeaking` false) veya `speak` `false` dönerse hemen `listening`.
3. `listening`: `listen(onResult, onDone, onSoundLevel)`. `onResult` `heardText`'i günceller; `onSoundLevel` değeri `((level + 2) / 12).clamp(0, 1)` ile `soundLevel` olur. Her dinlemeye bir oturum numarası verilir; önceki dinlemeden geç gelen `onDone` yeni dinlemeyi kapatmaz.
4. `onDone`: metin boş değilse `thinking` ve `kulChatProvider.notifier.ask(text, voice: true)`. Boşsa art arda ikinci boş dinlemede `paused`, ilkinde yeniden `listening`.
5. Yazışmaya yeni Kül mesajı eklenince (`messages` son öğesi, `fromUser: false`) `speaking`: `replyText`, `replyAction`, `mood` güncellenir ve mesaj okunur. Okuma bitince `listening`. `speak` `false` dönerse `ttsMissing` bir kez `true` olur ve hemen `listening`.
6. `open({firstName})`: ekran ilk çizildiğinde bir kez çağırır; adım 1–2'yi başlatır.
7. `toggleMic()`: `listening` → dinleme durur, `paused`; `starting`, `thinking`, `speaking`, `paused` veya `noPermission` → okuma kesilir ve izin hazırlanıp yeniden dinlemeye geçilir (izin yoksa yeniden istenir); `unavailable` → bir şey yapmaz.
8. `pause()`: dinleme ve okuma durur, `paused` olur; kendiliğinden yeniden başlamaz. Kül'ün sesi paneli açılırken ve uygulama arka plana geçince çağrılır; panel kapanınca ekran `toggleMic()` ile dinlemeyi sürdürür.
9. `leave()`: ekrandan çıkarken (ve `dispose` içinden) dinleme ve okuma durdurulur, durum değişmez.
10. `openSettings()`: `PermissionService.openSettings()` (kalıcı retteki `Ayarlara git`).
