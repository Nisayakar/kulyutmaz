# Modül 10 – Ek 2: Yapay Zekâ Destekli Cevaplar ve Sohbet Düzeni

Bu ek, Ek 1'den sonra telefonda yapılan denemelere göre yazılmıştır. Modülün diğer dosyalarıyla ve Ek 1 ile çeliştiği yerde **bu dosya geçerlidir**.

Dört değişiklik vardır:

1. **Karma cevap:** Hazır cevaplar kalır. Hazır cevabı olmayan sorular, kişisel bilgiler gizlenerek bir Supabase Edge Function üzerinden Google Gemini'ye sorulur (Bölüm 1–5).
2. **Sohbet düzeni:** Mesajlar panelin üstünden başlar; Kül'ün altındaki boşluk kalkar (Bölüm 6).
3. **Yeni cevapların hemen görünmesi:** Admin'in eklediği cevap, kullanıcı sohbeti açınca kullanılır (Bölüm 7).
4. **Gizlilik metinleri** yeni duruma göre değişir (Bölüm 8).

Ek 1'in uygulanmasından kalan iki düzeltme de bu dosyaya işlenmiştir (Bölüm 11).

---

## 1. Cevap Akışı

`KulChatController.ask(text)` şöyle çalışır (`rule.md` Bölüm 2'nin yerine geçer):

| Durum | Kül ne yapar |
|---|---|
| Eşleştiricinin en yüksek puanı **≥ 0,60** | Hazır cevabı verir (değişmedi). Yapay zekâya hiçbir şey gönderilmez |
| Puan < 0,60 **ve** akıllı cevaplar açık (Bölüm 4.3) | Soruyu yapay zekâya sorar (Bölüm 4). Cevap gelince onu verir. Puanı 0,35–0,59 olan hazır cevaplar varsa (en fazla 3), cevabın altında seçenek olarak gösterilir |
| Yapay zekâ **günlük hak doldu** cevabı verirse | `Bugünlük akıllı cevap hakkın doldu {ad}, yarın yine buradayım. Şimdilik şunlara bakabilirsin:` (ifade `sleepy`) ve `rule.md` Bölüm 2'deki gibi en fazla 3 seçenek |
| Yapay zekâ başka bir nedenle cevap veremezse (internet yok, zaman aşımı, sunucu hatası, fonksiyon kurulmamış) veya akıllı cevaplar kapalıysa | Eskisi gibi: `rule.md` Bölüm 2'deki "Tam emin olamadım…" veya "Bunu henüz bilmiyorum…" mesajı ve seçenekler. Kullanıcıya ayrıca hata gösterilmez |

- Çipe dokunmak (`choose`) her zaman hazır cevabı verir; yapay zekâya gitmez.
- Yapay zekâ beklenirken "yazıyor" göstergesi görünür, durum satırı `düşünüyor…` olur (Bölüm 6.2) ve yeni soru gönderilemez (`rule.md` Bölüm 1, madde 6 aynen geçerli). Bekleme en az `typingDelay` (600 ms) kadardır.
- Yapay zekâ cevabı da sesli cevap açıksa okunur.

---

## 2. Veritabanı (`supabase/migrations/011_kul_ai.sql`)

Dosya bu dokümanla birlikte **hazır gelir**; uygulama adımında değiştirilmez.

- **`kul_ai_usage`** (22. tablo): `user_id` (`auth.users`, silinince silinir), `day` (date), `count` (smallint, 0–1000). Birincil anahtar (`user_id`, `day`). RLS açık; herkes yalnızca **kendi** satırını okuyabilir, yazma politikası yoktur.
- **`kul_ai_take_quota()`** (`security definer`): giriş yapmamışsa `not_authenticated`, rolü `user` veya `family_viewer` değilse `not_allowed` hatası verir. Kullanıcının o günkü (Türkiye saati) sayacını 1 artırır ve **kalan hakkı** döndürür; günlük sınır **30**'dur ve doluysa sayaç artmaz, **-1** döner. Önceki günlerin satırları silinir. Yalnızca `authenticated` çalıştırabilir.
- İki hazır cevabın metni güncellenir: `Sen yapay zekâ mısın?` ve `Mesajlarım nereye gidiyor?` (yeni metinler dosyada).

Sorular ve cevaplar **hiçbir tabloda saklanmaz**; yalnızca kişi başına günlük soru sayısı tutulur.

Dosya yerel PostgreSQL 16'da denenmiştir: ilk çağrı 29, ikinci 28 döner; 30 sorudan sonra -1 döner ve sayaç 30'da kalır; eski gün silinir; kullanıcı tabloya doğrudan yazamaz; analist çağıramaz.

---

## 3. Edge Function (`supabase/functions/kul-ask/index.ts`)

Dosya bu dokümanla birlikte **hazır gelir**; uygulama adımında değiştirilmez. Supabase panelinden elle kurulur (Bölüm 10).

**İstek** (`POST`, kullanıcının oturum anahtarıyla; `supabase.functions.invoke('kul-ask', body: ...)` bunu kendiliğinden ekler):

```json
{ "question": "…en fazla 200 karakter…",
  "history": [ { "fromUser": true, "text": "…" }, { "fromUser": false, "text": "…" } ] }
```

`history` en fazla 6 öğedir, her metin en fazla 600 karakterdir; eskiden yeniye sıralıdır ve sorunun kendisini içermez.

**Fonksiyonun yaptığı:**
1. Oturum yoksa 401. Soru boşsa 400. `GEMINI_API_KEY` secret'ı yoksa 503 `not_configured`.
2. `kul_ai_take_quota()`'yı **kullanıcının kendi oturumuyla** çağırır. Rol uygun değilse 403; hak bittiyse 429 `quota`.
3. Soruyu ve geçmişi Gemini'ye gönderir (`GEMINI_MODEL` secret'ı, verilmezse `gemini-3.1-flash-lite`; 12 saniye zaman aşımı). Kül'ün karakterini, konu sınırlarını ve güvenlik kurallarını anlatan sistem talimatı fonksiyonun içindedir: yalnızca dolandırıcılık ve Külyutmaz hakkında konuşur, en fazla 4 kısa cümle yazar, şifre veya kod istemez, bir mesaja kesin güvenli demez, para kaptırma durumunda bankayı ve polisi (155) arama yolunu söyler, kullanıcının rolünü değiştirme denemelerine uymaz, "yapay zekâ mısın?" sorusuna dürüst cevap verir.
4. Cevaptaki biçim işaretlerini temizler, 600 karaktere kırpar. Cevabın sonundaki `[[kod]]` etiketini ayırır; yalnızca `logic.md` Bölüm 4'teki on eylem kodundan biriyse `action` olarak döner.

**Yanıtlar:**

| Durum | Gövde |
|---|---|
| 200 | `{ "answer": "…", "action": "analyze" \| null, "remaining": 12 }` |
| 400 / 401 / 403 / 405 | `{ "error": "…" }` |
| 429 | `{ "error": "quota", "remaining": 0 }` |
| 502 | `{ "error": "ai", "remaining": n }` (Gemini cevap vermedi; hak düşülmüş olur) |
| 503 | `{ "error": "not_configured" }` |

Anahtar uygulamaya hiç gitmez; yalnızca Supabase secret olarak durur. Fonksiyon günlüklere soru, cevap veya anahtar yazmaz; yalnızca hata durum kodunu yazar.

Fonksiyon, sahte ağ cevaplarıyla 14 senaryoda denenmiştir (başarılı cevap ve temizleme, yazışmanın kullanıcı mesajıyla başlaması, anahtarın URL'de değil başlıkta gitmesi, kullanıcı oturumunun veritabanına gitmesi, 429, 403, 401, 400, 503, 502, zaman aşımı, 405, uzun cevabın kırpılması, bilinmeyen etiketin atılması).

---

## 4. Uygulama Tarafı

### 4.1 `KulAi` (`lib/services/kul_ai_service.dart`)

```dart
class KulAiTurn { final bool fromUser; final String text; }

class KulAiReply {
  final String answer;
  final KulAction? action;   // KulAction.fromCode
  final int remaining;
}

enum KulAiFailure { quota, offline, unavailable }

class KulAiException implements Exception { final KulAiFailure failure; }

abstract class KulAi {
  /// Başarısızlıkta yalnızca [KulAiException] fırlatır.
  Future<KulAiReply> ask({required String question, required List<KulAiTurn> history});
}

class SupabaseKulAi implements KulAi { /* supabase.functions.invoke('kul-ask', ...) */ }
```

- `SupabaseKulAi.ask`: `functions.invoke('kul-ask', body: {...})`, **15 saniye** zaman aşımı (`.timeout`).
- Hata eşleme (`KulAiFailure kulAiFailureFor(Object error)`, ayrıca test edilir): `FunctionException` durum 429 → `quota`; `SocketException`, `TimeoutException`, `ClientException` veya metninde `SocketException`/`Failed host lookup` geçen hata → `offline`; diğer her şey → `unavailable`.
- 200 gövdesi `KulAiReply.fromJson` ile okunur; `answer` boşsa veya biçim bozuksa `unavailable`.
- `kulAiProvider` (`Provider<KulAi>`, `lib/providers/kul_provider.dart`); testlerde `FakeKulAi` (`test/helpers/fake_kul_ai.dart`) ile değiştirilir.

### 4.2 Gönderilen metin

Gönderilmeden önce **her metin** şu sırayla hazırlanır (`List<KulAiTurn> kulAiHistory(...)` ve `String kulAiQuestion(...)`, `lib/services/kul_ai_payload.dart`, saf fonksiyonlar):

1. Kullanıcının adı (`firstName`, büyük-küçük harf duyarsız, tam kelime) metinde geçiyorsa `{ad}` ile değiştirilir. Böylece Kül'ün "İyi günler Elif!" gibi kendi mesajlarında da ad gitmez.
2. `maskPersonalData(text).text` (Modül 04, `personal_data_masker.dart`): IBAN, kart, TC kimlik no, telefon ve hitaptan sonraki ad gizlenir.
3. Geçmiş: sorudan önceki **son 6** mesaj (kullanıcı ve Kül), eskiden yeniye; her biri 600 karaktere kırpılır. Yapay zekâ cevaplarındaki seçenekler ve düğmeler gönderilmez, yalnızca metin.

Gizlenen bilgi sayısı (`MaskResult.total`, soru için) cevabın etiketinde gösterilir (Bölüm 6.3).

### 4.3 Akıllı cevaplar ayarı

`AppSettingsStore`'a `kulAiEnabled()` / `setKulAiEnabled(bool)` (anahtar `kul_ai_enabled`, varsayılan **açık**). `kulAiEnabledProvider` (`AsyncNotifierProvider<…, bool>`). Çıkışta silinmez (cihaz ayarıdır).

### 4.4 Sohbet durumu ve denetleyici

`KulChatMessage`'a eklenir: `bool fromAi` (varsayılan `false`), `int maskedCount` (varsayılan 0), `int? remaining`.
`KulChatState`'e eklenir: `bool isThinking` (yapay zekâ beklenirken `true`; bu sırada `isTyping` de `true`'dur).

`KulChatController`:
- `setAiEnabled(bool)`: ekran, `kulAiEnabledProvider` değişince çağırır (sesli cevap ayarıyla aynı yöntem).
- `ask`: Bölüm 1'deki tablo. Yapay zekâ çağrısı ile `typingDelay` beklemesi birlikte başlar; ikisi de bitince cevap eklenir. Denetleyici kapanırsa (`ref.mounted` yanlış) gelen cevap atılır.
- Yapay zekâ cevabında: metin `kulFillTemplate` ile doldurulur (`{ad}`), ifade `action == analyze` ise `scan`, değilse `calm`; `action` kullanıcının rolünde yolu yoksa `null`; `fromAi: true`, `maskedCount`, `remaining`.
- Öneri çipleri yapay zekâ cevabından sonra değişmez.

---

## 5. Gizlilik ve Güvenlik Özeti

| Konu | Kural |
|---|---|
| Ne gönderilir | Yalnızca hazır cevabı olmayan bir soru sorulduğunda: o soru ve ondan önceki son 6 mesaj (Bölüm 4.2), ad ve kişisel bilgiler gizlenmiş olarak. Hazır cevapla karşılanmış eski sorular da bu 6 mesajın içinde olabilir |
| Ne gönderilmez | Hazır cevapla karşılanan soru, kendi başına hiçbir zaman gönderilmez. Çipler, ses kaydı, kullanıcının adı, e-postası ve hesap kimliği de gönderilmez (oturum anahtarı yalnızca Supabase'de doğrulanır, Gemini'ye gitmez) |
| Maskelemenin sınırı | Modül 04'teki maskeleyici IBAN, kart, TC kimlik no, telefon ve hitaptan ("Sayın" vb.) sonraki adı gizler. E-posta adresi, şifre, doğrulama kodu ve hitapsız yazılmış başka adlar gizlenmez. Bu yüzden Kül'ün talimatında bu tür bilgileri istememesi ve paylaşılmaması gerektiğini söylemesi yer alır |
| Nerede saklanır | Hiçbir yerde. Yalnızca günlük soru sayısı (`kul_ai_usage`) |
| Anahtar | Yalnızca Supabase secret (`GEMINI_API_KEY`). `.env`'e, koda ve repoya yazılmaz |
| Kötüye kullanım | Kişi başına günde 30 soru; soru 200 karakter; yalnızca `user` ve `family_viewer` |
| Ücretsiz katman | Google, ücretsiz katmanda gönderilen metinleri ürün geliştirmek için kullanabilir. Bu yüzden metinler maskelenir ve kullanıcıya gizlilik notunda söylenir; kullanıcı akıllı cevapları kapatabilir |

---

## 6. Sohbet Paneli Düzeni

### 6.1 Mesajlar üstten başlar

Yazışma listesi artık **ters değildir** (`reverse: false`). İlk öğe gizlilik notudur, mesajlar onun altından sırayla dizilir; az mesaj varken boşluk listenin altında kalır. Yeni mesaj, "yazıyor" göstergesi veya klavye açıldığında liste, bir sonraki karede 250 ms `Curves.easeOut` ile en alta kaydırılır (`Motion.enabled` yanlışsa `jumpTo`). Kullanıcı yukarı kaydırmışken (en alttan 120 pikselden uzaksa) yeni Kül mesajı geldiğinde de en alta kaydırılır; sohbet kısa olduğu için ayrı bir "yeni mesaj" düğmesi yoktur.

### 6.2 Durum satırı

Öncelik sırası: `seni dinliyor…` → `düşünüyor…` (`isThinking`) → `yazıyor…` → `konuşuyor…` → `çevrimiçi`. Üstteki büyük Kül `isThinking` iken `scan` ifadesindedir.

### 6.3 Yapay zekâ cevabının etiketi

`fromAi` olan Kül balonunun altında, balonla aynı sol hizada, 6 piksel boşlukla tek satır (12 punto, `onSurfaceVariant`): `Icons.auto_awesome` (13) + 4 piksel + `kulAiLabel`. `maskedCount > 0` ise sonuna ` · {n} kişisel bilgi gizlendi`; `remaining` 5 veya altındaysa ` · bugün {n} hakkın kaldı`. Etiket ekran okuyucuda da okunur.

---

## 7. Yeni Cevapların Hemen Görünmesi

- Panel açılınca `kulAnswersProvider` **arka planda** yenilenir (`ref.invalidate`); eldeki liste gösterilmeye devam eder, yükleniyor görünümü çıkmaz.
- Yeni liste geldiğinde `KulChatController.updateAnswers(List<KulAnswer>)` çağrılır: liste role ve etkinliğe göre yeniden süzülür ve sıralanır; eşleştirme bundan sonra yeni listeyle yapılır. Yazışmada yalnızca karşılama mesajı varsa öneri çipleri de yeni listeye göre yeniden kurulur.
- İnternet yoksa yenileme önbelleği döndürür (`logic.md` Bölüm 5.3); bir şey değişmez.

---

## 8. Metinler (`AppStrings`)

| Anahtar | Metin |
|---|---|
| `kulPrivacyNote` (akıllı cevaplar açık) | `Kül önce hazır cevaplarına bakar. Bulamazsa soruyu, kişisel bilgilerin gizlenerek yapay zekâya sorar. Yazışma saklanmaz.` |
| `kulPrivacyNoteOffline` (kapalı) | `Kül hazır cevaplarla konuşur. Yazdıkların telefonundan çıkmaz.` |
| `kulStatusThinking` | `düşünüyor…` |
| `kulAiLabel` | `Yapay zekâ cevabı` |
| `kulAiMasked(n)` | `{n} kişisel bilgi gizlendi` |
| `kulAiRemaining(n)` | `bugün {n} hakkın kaldı` |
| `kulAiQuota` | `Bugünlük akıllı cevap hakkın doldu {ad}, yarın yine buradayım. Şimdilik şunlara bakabilirsin:` |
| `kulSettingsTitle` | `Kül ayarları` |
| `kulAiSwitchTitle` | `Akıllı cevaplar` |
| `kulAiSwitchSubtitle` | `Hazır cevabım yoksa soruyu, kişisel bilgilerin gizlenerek Google'ın yapay zekâsına sorarım. Günde 30 soru.` |

**Ayarlar paneli:** Ek 1 Bölüm 5.3'teki **Kül'ün sesi** paneli **Kül ayarları** olur (başlık `kulSettingsTitle`, paneli açan düğmenin ipucu da `Kül ayarları`). En üstte `SwitchListTile` (`kulAiSwitchTitle`, `kulAiSwitchSubtitle`, `kulAiEnabledProvider`), `Divider`, ardından `SectionTitle('Kül'ün sesi')` ve mevcut ses listesi, ses tonu ve `Varsayılana dön`.

---

## 9. Değişen Dosyalar

| Dosya | Değişiklik |
|---|---|
| `supabase/migrations/011_kul_ai.sql`, `supabase/functions/kul-ask/index.ts` | Hazır gelir, değiştirilmez |
| `lib/services/kul_ai_service.dart`, `lib/services/kul_ai_payload.dart` | Yeni (Bölüm 4.1–4.2) |
| `lib/models/kul_chat.dart` | `fromAi`, `maskedCount`, `remaining`, `isThinking` |
| `lib/providers/kul_chat_controller.dart` | Bölüm 1, 4.4, 7 |
| `lib/providers/kul_provider.dart` | `kulAiProvider`, `kulAiEnabledProvider` |
| `lib/services/app_settings_store.dart` | `kul_ai_enabled` |
| `lib/screens/kul/kul_chat_panel.dart` | Bölüm 6, 7; gizlilik notu ayara göre |
| `lib/screens/kul/kul_message_bubble.dart` | Yapay zekâ etiketi (Bölüm 6.3) |
| `lib/screens/kul/kul_voice_sheet.dart` | Kül ayarları (Bölüm 8) |
| `lib/core/constants/app_strings.dart` | Bölüm 8 |
| `test/helpers/fake_kul_ai.dart` | Yeni |

Yeni paket yoktur (`functions.invoke`, `supabase_flutter` içindedir). Ekran sayısı değişmez (44), tablo sayısı **22** olur.

---

## 10. Elle Yapılacaklar

Menü adları zamanla değişebilir; aşağıdakiler yaklaşık yollardır.

1. **Gemini anahtarı:** `aistudio.google.com` → **Get API key** → **Create API key**. Anahtar kimseyle paylaşılmaz, sohbete, `.env`'e veya repoya yazılmaz.
2. **Fonksiyonu kurma:** Supabase panelinde proje → **Edge Functions** → **Deploy a new function** → **Via Editor**. Ad: `kul-ask`. Editördeki örnek kod silinir, `supabase/functions/kul-ask/index.ts` dosyasının tamamı yapıştırılır → **Deploy**. Fonksiyon ayarlarında **Verify JWT** açık kalır.
3. **Secret:** **Edge Functions → Secrets** (veya **Project Settings → Edge Functions**) → ad `GEMINI_API_KEY`, değer 1. adımdaki anahtar → **Save**. Model değiştirilmek istenirse ayrıca `GEMINI_MODEL`.
4. **Veritabanı:** SQL Editor'de `supabase/migrations/011_kul_ai.sql` çalıştırılır.
5. Fonksiyon kurulmadan da uygulama çalışır: Kül yapay zekâya ulaşamayınca eskisi gibi hazır cevaplarla devam eder.

---

## 11. Ek 1'den Kalan Düzeltmeler

1. **Kül'ün ana sayfadaki ilk konumu:** Ek 1 Bölüm 2.1'deki "alt menünün 12 piksel üstünde" ifadesi kaldırılır; geçerli olan `UserBottomNav.contentSpace(context) - 24` formülüdür (Kül alt menünün üst kenarına oturur). Telefonda denendi, kullanıcı Kül'ü istediği yere taşıyabildiği için sorun değil.
2. **Panel yüksekliği:** Kısa ekranlarda büyük Kül durum çubuğuna taşmasın diye panel, ekranın %92'sinden kısa olabilir (`min(ekran × 0,92, kullanılabilir yükseklik − 48)`).
3. **Dinlerken kapatma:** Panel kapanırken önce dinleme bayrağı kapatılır, sonra dinleme durdurulur; böylece kapanan ekranda `setState` çağrılmaz.
4. **İndirme yeniden denemesi:** Ana sayfadaki indirme hatayla bittiyse panel açılınca yeniden denenir (Bölüm 7 bunu kapsar).

---

## 12. Uygulamadan Sonra Netleşenler

İlk uygulamada (27.12.2026) şu kararlar verildi; kod bunlara uygundur:

- Akıllı cevaplar ayarı telefondan okunana kadar (`setAiEnabled` çağrılana kadar) yapay zekâya hiçbir şey gönderilmez.
- `ClientException` ayrı paket eklememek için hata metninden tanınır (`kulAiFailureFor`).
- Cevap etiketindeki "gizlendi" sayısı `kulAiMaskedCount(question, firstName:)` ile hesaplanır (`lib/services/kul_ai_payload.dart`); kullanıcının kendi adı bu sayıya girmez.
- Yapay zekâ etiketi dar ekranda kesilmez, ikinci satıra geçer.

## 13. Mimari Düzeltme

`pdd/rule.md`'ye göre Supabase'e yalnızca repository katmanı erişir. Bölüm 4.1'deki `SupabaseKulAi` sınıfı bu yüzden `lib/services/` yerine **`lib/repositories/kul_ai_repository.dart`** dosyasında olur. `KulAiTurn`, `KulAiReply`, `KulAiFailure`, `KulAiException`, `kulAiFailureFor` ve soyut `KulAi` sınıfı `lib/services/kul_ai_service.dart`'ta kalır. Davranış ve testler değişmez; yalnızca dosya yeri ve importlar değişir.

## 14. Testler

| Dosya | Senaryolar |
|---|---|
| `test/kul_ai_payload_test.dart` | Ad `{ad}` olur (büyük-küçük harf, tam kelime: "Elif" ve "elif" değişir, "Elifnur" değişmez); telefon ve IBAN gizlenir, sayı doğru; geçmiş son 6 mesajla sınırlı, eskiden yeniye, 600 karaktere kırpılmış |
| `test/kul_ai_service_test.dart` | `kulAiFailureFor`: 429 → `quota`, `SocketException` ve `TimeoutException` → `offline`, 500 → `unavailable`; `KulAiReply.fromJson`: eylem kodu çözülür, bilinmeyen kod `null`, boş cevap hata |
| `test/kul_chat_controller_test.dart` (eklenir) | `FakeKulAi` ile: güçlü eşleşmede yapay zekâ çağrılmaz; zayıf eşleşmede çağrılır, giden soru maskelenmiş, ad yok; cevap `fromAi` ve etiket bilgileriyle eklenir; 0,35–0,59 bölgesindeki hazır cevaplar seçenek olur; `quota` → hak doldu mesajı (`sleepy`) ve seçenekler; `offline` ve `unavailable` → eski "bilmiyorum" davranışı; akıllı cevaplar kapalıyken çağrılmaz; beklerken `isThinking` ve `isTyping` true, yeni soru alınmaz; `updateAnswers` sonrası yeni eklenen soru hazır cevapla eşleşir |
| `test/kul_chat_panel_test.dart` (eklenir) | İlk mesaj gizlilik notunun hemen altında, panelin üst tarafındadır; düşünürken durum satırı `düşünüyor…`; yapay zekâ cevabında etiket ve `2 kişisel bilgi gizlendi`; ayar kapalıyken gizlilik notu `kulPrivacyNoteOffline` |
| `test/kul_voice_sheet_test.dart` (eklenir) | Başlık `Kül ayarları`; akıllı cevaplar anahtarı kaydedilir |
| `test/app_settings_store_test.dart` (eklenir) | `kul_ai_enabled` varsayılanı ve kaydı |

## 15. Kabul Kriterleri

- `flutter analyze` temiz, `flutter test` tamamı geçer.
- "Merhaba", "anneme davet nasıl gönderirim" gibi sorular eskisi gibi anında hazır cevapla gelir; etiket yoktur.
- "Instagram hesabım çalındı, numaram 0532 123 45 67, ne yapmalıyım?" gibi hazır cevabı olmayan bir soruya Kül kısa, uygun bir cevap verir; altında `Yapay zekâ cevabı · 1 kişisel bilgi gizlendi` yazar; cevap sesli okunur.
- "Yarın hava nasıl olacak" sorusuna Kül, bunu bilmediğini ve dolandırıcılık hakkında sorulabileceğini söyler.
- İnternet kapalıyken hazır cevabı olmayan soruda eski "Bunu henüz bilmiyorum…" mesajı gelir; uygulama hata vermez.
- **Kül ayarları**'nda akıllı cevaplar kapatılınca yapay zekâya hiçbir şey gönderilmez ve gizlilik notu değişir.
- Admin yeni bir cevap ekleyince kullanıcı sohbeti açtığında o soru hazır cevapla eşleşir.
- Mesajlar panelin üstünden başlar; Kül'ün altında boşluk kalmaz.
