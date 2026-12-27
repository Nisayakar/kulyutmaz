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
| `kulVoiceEnabledProvider` | `AsyncNotifierProvider<…, bool>` | Sesli cevap ayarı (Bölüm 6.3) |

`kulAnswersProvider` her sohbet açılışında yeniden yüklenir; admin'in eklediği cevap böylece bir sonraki açılışta görünür.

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
}

class KulChatState {
  final List<KulChatMessage> messages;
  final bool isTyping;
  final List<KulAnswer> suggestions;  // giriş alanının üstündeki çipler (rule.md Bölüm 3)
  final KulMood mood;                 // ekranın üstündeki Kül'ün ifadesi (son Kül mesajının ifadesi)
  final bool ttsUnavailable;          // Türkçe ses yok uyarısı gösterilmeli mi (bir kez true olur)
}
```

Ekran, SnackBar'ı gösterdikten sonra `acknowledgeTtsWarning()` çağırır; bayrak `false` olur ve bir daha `true` olmaz.

### 6.2 `KulChatController` (`lib/providers/kul_chat_controller.dart`)

| Metot | Görevi |
|---|---|
| `void start({required List<KulAnswer> answers, required String? firstName, required AppRole role})` | Bir kez çalışır. Cevapları **role göre yeniden süzerek** (`is_active` ve `roles`) saklar; önbellekte başka role ait cevap kalmış olabilir (ör. aileye katıldıktan sonra internetsiz açılış). Ardından karşılama mesajını ekler (`rule.md` Bölüm 1, madde 1–3), ilk öneri çiplerini kurar |
| `Future<void> ask(String text)` | `rule.md` Bölüm 1 madde 4–7 ve Bölüm 2. Eşleştirme `kulMatcherProvider` ile, cevaplar `start`'ta verilen listeden yapılır |
| `Future<void> choose(KulAnswer answer)` | Çipe dokunma: kullanıcının balonu olarak `answer.title`, ardından yazıyor göstergesi ve doğrudan bu cevap |
| `void acknowledgeTtsWarning()` | `ttsUnavailable` bayrağını `false` yapar |
| `void setVoiceEnabled(bool value)` | Sesli cevabın o anki durumu (ekran `kulVoiceEnabledProvider` değişince çağırır); `false` olunca `stopSpeaking()` |

- Bekleme `Timer` ile yapılır; `ref.onDispose` içinde iptal edilir. Bekleme süresi constructor'a verilebilen `typingDelay` (varsayılan 600 ms; ekran `Motion.enabled` yanlışsa `Duration.zero` verir).
- Kül'ün her mesajı eklendiğinde, sesli cevap açıksa `kulVoiceProvider.speak(text)` çağrılır (`rule.md` Bölüm 4.2). `speak` `false` dönerse durumdaki `ttsUnavailable` bayrağı bir kez `true` olur; ekran bunu görünce bir kez SnackBar gösterir.
- Mesaj listesi değiştirilemez (`List.unmodifiable`) olarak yeni durum içinde verilir.

### 6.3 Sesli cevap ayarı

`AppSettingsStore`'a `kulVoiceEnabled()` / `setKulVoiceEnabled(bool)` eklenir (anahtar `kul_voice_enabled`, varsayılan `true`). `kulVoiceEnabledProvider` bunu okur ve yazar.

## 7. Ses (`lib/services/kul_voice.dart`)

```dart
enum KulMicStatus { ready, denied, permanentlyDenied, unavailable }

abstract class KulVoice {
  Future<KulMicStatus> prepareMic();          // izin + ses tanımanın başlatılması
  Future<void> listen({
    required void Function(String words, bool isFinal) onResult,
    required VoidCallback onDone,
  });
  Future<void> stopListening();
  Future<bool> speak(String text);            // Türkçe ses yoksa false
  Future<void> stopSpeaking();
}

class DeviceKulVoice implements KulVoice { … }  // speech_to_text + flutter_tts
```

**`DeviceKulVoice` ayrıntıları:**

- `prepareMic()`: `PermissionService.requestMicrophone()` (yeni; `Permission.microphone.request()`). Reddedildiyse `denied`, kalıcı reddedildiyse `permanentlyDenied`. İzin varsa `SpeechToText.initialize()` (bir kez; sonucu saklanır); `false` ise `unavailable`.
- `listen`: Türkçe yerel ayar `locales()` içinde `tr` ile başlayan ilk `localeId`, yoksa `null` (telefonun varsayılanı). `listenFor: 20 s`, `pauseFor: 3 s`, kısmi sonuçlar açık, dinleme modu `confirmation`. `onResult` her sonuçta (`recognizedWords`, `finalResult`) çağrılır. Durum `done` veya `notListening` olduğunda ya da hata geldiğinde `onDone` bir kez çağrılır. Eklenti "bitti" durumunu son sonuçtan önce gönderebildiği için, son sonuç (`finalResult`) henüz gelmediyse `onDone` en fazla **2,5 saniye** bekletilir; böylece cümlenin sonu kesilmez.
- `speak`: ilk çağrıda `setLanguage('tr-TR')`, `setSpeechRate(0.5)`, `setPitch(1.05)`; `isLanguageAvailable('tr-TR')` `false` ise `false` döner ve konuşmaz. Her `speak` önce `stop()` çağırır.
- Hiçbir metot fırlatmaz; plugin hataları yakalanır (`speak` `false`, `listen` → `onDone`).

**Android (`AndroidManifest.xml`):**

- `<uses-permission android:name="android.permission.RECORD_AUDIO"/>`
- `<queries>` içine (Android 11+ için gerekli):
  ```xml
  <intent><action android:name="android.speech.RecognitionService"/></intent>
  <intent><action android:name="android.intent.action.TTS_SERVICE"/></intent>
  ```
- Birleşen manifestte (`build/app/intermediates/merged_manifests/...`) `BLUETOOTH`, `BLUETOOTH_ADMIN` veya `BLUETOOTH_CONNECT` izni görünürse Modül 03'teki konum izni gibi `tools:node="remove"` ile kaldırılır; uygulama Bluetooth kullanmaz.

`PermissionService`'e `requestMicrophone()` ve `openSettings()` (zaten var) kullanılır.

## 8. Admin Yardımcıları

- `lib/services/admin_input.dart`: `ListItemKind`'a `phrase` eklenir. `normalizeListItem` bu türde: trim, art arda boşlukları teke indirme, **harf büyüklüğü korunur**; uzunluk 3–120, dışındaysa `Öğe 3–120 karakter olmalı.` Tekrar kontrolü `foldText` ile yapılır (`Merhaba` ile `merhaba` aynı sayılır).
- `Validators`'a eklenir: `kulTitle` (3–60, `Başlık 3–60 karakter olmalı.`), `kulAnswer` (10–600, `Cevap 10–600 karakter olmalı.`), `kulSortOrder` (`int.tryParse`, 0–999, `Sıra 0–999 arasında bir tam sayı olmalı.`).
- `lib/services/kul_format.dart`: `kulCategoryLabel`, `kulMoodLabel` (`rule.md` Bölüm 6), `kulTryResultText(KulMatchResult)` (`rule.md` Bölüm 5 "Soru dene"; yüzde `(score * 100).round()`).

## 9. Test Senaryoları

| Dosya | Senaryolar |
|---|---|
| `test/kul_matcher_test.dart` | Test içinde tanımlanan 8–10 cevaplık bir liste ile: `kulTokens` durak kelimeleri ve noktalamayı atar, Türkçe harfleri sadeleştirir; `kulWordSimilarity`: eşit 1,0; `aileme`/`ailemi` 0,9; `merhba`/`merhaba` 0,8; `hava`/`kod` 0; `kulPhraseSimilarity` Bölüm 3.3'teki örnekte 0,75; `match`: "selam" → Merhaba; "merhba" → Merhaba; "Merhaba Kül nasılsın" → Nasılsın (eşitlikte sıra); "anneme davet nasıl gönderirim" ve "aileme kod yollamak istiyorum" → Ailemi nasıl eklerim; "yarın hava nasıl olacak" → `best` null ve `suggestions` boş; 0,35–0,60 arasındaki bir soruda `best` null ve en fazla 3 öneri; boş metin; aynı soru iki kez aynı sonucu verir |
| `test/kul_template_test.dart` | `kulGreeting` dört saat aralığı ve sınırlar (04:59, 05:00, 10:59, 11:00, 16:59, 17:00, 21:59, 22:00); `kulFillTemplate` ad ile, ad null iken (`Merhaba!`), `{selam}` ile |
| `test/kul_answer_test.dart` | `fromJson`/`toJson` gidiş-dönüş; bilinmeyen `action` → null; bilinmeyen rol atılır; `kulActionPath` tablodaki her satır ve `null` durumlar |
| `test/kul_chat_controller_test.dart` | Sahte `KulVoice` ve `typingDelay: Duration.zero` ile: `start` karşılama mesajını adla ekler; `ask` kullanıcı ve Kül balonunu ekler, eşleşen cevabın ifadesi duruma geçer; öneri bölgesinde `choices` dolar; bilinmeyen soruda 3 çip gelir; `choose` doğrudan cevap verir; 61. mesajda en eski silinir; boş soru eklenmez; sesli cevap açıkken `speak` çağrılır, kapalıyken çağrılmaz; `speak` `false` dönünce `ttsUnavailable` bir kez `true` olur; aile üyesinde `analyze` eylemli bir cevabın düğmesi çıkmaz |
| `test/kul_answer_cache_test.dart` | `RuleSetCache` testiyle aynı üç senaryo |
| `test/admin_input_test.dart` (güncellenir) | `phrase`: `'  Ailemi   nasıl eklerim '` → `'Ailemi nasıl eklerim'`; 2 karakter hata; 121 karakter hata; `Merhaba` varken `merhaba` eklenemez |
| `test/kul_chat_screen_test.dart` | Sahte provider'larla: karşılama mesajı ve öneri çipleri görünür; çipe dokununca cevap ve eylem düğmesi çıkar; gönder düğmesi boş alanda devre dışı; hoparlör düğmesi ipucu açık/kapalı durumda doğru |
