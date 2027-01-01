# Modül 10 – Ek 3: Yazışma ve Sesli Mod Ayrımı, Sade Arayüz

Bu ek, Ek 2'den sonra telefonda yapılan denemelere göre yazılmıştır. Modülün diğer dosyalarıyla, Ek 1 ve Ek 2 ile çeliştiği yerde **bu dosya geçerlidir**.

Amaç: Kül, bir yapay zekâ arkadaşı gibi davranır. Yazışma sade bir mesajlaşma ekranıdır ve Kül orada konuşmaz. Sesli konuşmak için ayrı, tam ekran bir **sesli mod** vardır; ekranın ortasında kocaman Kül durur, dinler, düşünür ve konuşur. Kullanıcıya "hak", "ayar", "yapay zekâ cevabı" gibi teknik şeyler gösterilmez.

Değişiklikler:

1. Yazışma ekranı sadeleşir; Kül yazışmada sesli konuşmaz (Bölüm 1).
2. Yeni **sesli mod** ekranı (Bölüm 2–3).
3. Kül'ün ruh hâlini yapay zekâ seçer; kişiliği daha canlıdır (Bölüm 4).
4. Akıllı cevaplar anahtarı uygulamanın **Ayarlar** ekranına taşınır (Bölüm 5).
5. Ek 2 Bölüm 13'teki mimari düzeltme ve hata ayıklama satırı (Bölüm 6).

---

## 1. Yazışma Ekranı (`KulChatPanel`)

### 1.1 Kaldırılanlar

- **Sesli cevap:** Yazışmada Kül'ün mesajları **okunmaz**. Hoparlör düğmesi, `kul_voice_enabled` ayarı, `kulVoiceEnabledProvider`, `setVoiceEnabled` çağrıları ve "Türkçe ses yok" SnackBar'ı yazışmadan kaldırılır. (`AppSettingsStore`'daki `kulVoiceEnabled` metotları ve testleri silinir; `kul_voice_enabled` anahtarı artık okunmaz.)
- **Ayar düğmesi** (`Icons.tune`) yazışmanın üst satırından kalkar; ses ayarı sesli moda taşınır (Bölüm 2.4).
- **Giriş çubuğundaki mikrofon düğmesi** kalkar (dikte yerine sesli mod kullanılır).
- **Yapay zekâ etiketi** (Ek 2 Bölüm 6.3: `Yapay zekâ cevabı · … gizlendi · … hakkın kaldı`) kalkar. `KulChatMessage`'daki `fromAi`, `maskedCount`, `remaining` alanları kalabilir ama ekranda gösterilmez.

### 1.2 Üst satır

Panelin üst satırında solda yalnızca kapatma düğmesi (`Icons.keyboard_arrow_down`, `Kapat`) kalır. Sağda düğme yoktur. Büyük Kül, ad ve durum satırı aynı kalır (durum: `düşünüyor…` → `yazıyor…` → `çevrimiçi`; `seni dinliyor…` ve `konuşuyor…` yazışmada artık görünmez).

### 1.3 Giriş çubuğu

`Row`: `Expanded` `TextField` (değişmedi) ve sağda 48×48 tek düğme:

- Alan **boşken**: **Sesli konuş** düğmesi: `IconButton.filled(icon: Icon(Icons.graphic_eq_rounded), tooltip: 'Sesli konuş')` → sesli modu açar (Bölüm 2). Kül yazarken de açılabilir.
- Alanda **metin varken**: gönder düğmesi (`Icons.arrow_upward`, `Gönder`), değişmedi. Kül yazarken devre dışı.
- İki düğme arasındaki geçiş 150 ms `AnimatedSwitcher` (ölçek + saydamlık) ile olur.

### 1.4 Gizlilik notu

Tek satır, ortalanmış (`Icons.lock_outline` 14 + 6 piksel + metin, 12 punto):
- Akıllı cevaplar açıkken: `Kül bilmediği soruları, kişisel bilgilerin gizlenerek yapay zekâya sorar.`
- Kapalıyken: `Kül hazır cevaplarla konuşur. Yazdıkların telefonundan çıkmaz.`

### 1.5 Günlük sınır dolunca

`kulAiQuota` metni değişir: `Bugün epey konuştuk {ad}, biraz dinlenmem lazım. Yarın yine buradayım! Bu arada şunlara göz atabilirsin:` (ifade `sleepy`, seçenekler Ek 2 Bölüm 1'deki gibi). Kullanıcıya sayı veya "hak" kelimesi gösterilmez.

---

## 2. Sesli Mod (`{basePath}/kul/sesli`)

- **Sınıf:** `KulVoiceModeScreen` (`ConsumerStatefulWidget`), parametre `String basePath` · **Dosya:** `lib/screens/kul/kul_voice_mode_screen.dart`
- **Route:** `/home/kul/sesli` ve `/family/kul/sesli` (normal tam ekran sayfa; `/home/kul` panelinin üstüne açılır). Rol koruması `resolveRedirect` ile sağlanır. Ekran sayısı **45** olur.
- Yazışmayla **aynı** `kulChatProvider`'ı kullanır: sesli konuşulanlar yazışmaya da eklenir; sesli moddan çıkınca yazışmada görünür.
- Aile üyesinde `MediaQuery.withClampedTextScaling(minScaleFactor: 1.15)`.

### 2.1 Görünüm

Tema ne olursa olsun koyu ve sade bir sahne:

- **Zemin:** dikey degrade `#1E1D1B` → `#2B2622`. Kül'ün arkasında 320 piksel çaplı, `primary` (`#E8784B`) `alpha: 0.18` renkli, yumuşak kenarlı radyal parıltı (ruh hâli `alarm` iken `riskLevelColor(high)` tonunda).
- Durum çubuğu simgeleri açık renkli (`SystemUiOverlayStyle.light`).
- **Üst satır** (güvenli alanın içinde, 16 piksel): solda boşluk, sağda `IconButton(Icons.tune, tooltip: 'Kül'ün sesi', renk beyaz alpha 0.8)` → `KulVoiceSheet` (Ek 1 Bölüm 5.3; Ek 2'deki akıllı cevaplar anahtarı bu panelden kaldırılır, başlık yine `Kül'ün sesi`).
- **Orta:** `KulMascot(size: 220, showHalo: false, mood: …, speaking: …)` ekranın dikeyde %38'inde. Arkasında **dinleme halkaları** (Bölüm 2.2).
- Kül'ün 28 piksel altında **durum yazısı**: 22 punto `w800`, beyaz (Bölüm 2.2'deki metinler); 200 ms `AnimatedSwitcher`.
- **Altyazı alanı** (durum yazısının 20 piksel altı, yatay 32 piksel, ortalanmış, en fazla ekranın %22'si yüksekliğinde, taşarsa üstten solarak kesilir):
  - Kullanıcının son söylediği: 15 punto, beyaz `alpha: 0.6`, en fazla 2 satır.
  - 8 piksel, Kül'ün son cevabı: 18 punto `w600`, beyaz, en fazla 5 satır.
  - Kül'ün son cevabında ekran düğmesi (`action`) varsa altında 12 piksel boşlukla `FilledButton.tonalIcon` (`kulActionLabel`): dokununca sesli mod kapanır (`pop`) ve o ekran yazışma panelinin üstüne açılır (`context.push(path)`, yazışmadaki düğmeyle aynı davranış). Geri tuşu yazışmaya döner; `context.go` kullanılmaz, çünkü ana sayfa yığından düşer ve geri tuşu uygulamadan çıkar.
- **Alt kontrol satırı** (alttan 32 piksel, güvenli alan içinde): ortada 80×80 **mikrofon düğmesi**; solunda 56×56 **yazışmaya dön** düğmesi (`Icons.chat_bubble_outline`, ipucu `Yazışmaya dön`); sağında 56×56 **kapat** düğmesi (`Icons.close`, ipucu `Sesli modu kapat`). Yan düğmeler: beyaz `alpha: 0.12` dolgu, beyaz ikon. İkisi de sesli modu kapatıp yazışmaya döner (aynı davranış; biri kullanıcının alışkın olduğu ✕, diğeri açık anlamlı).
- **Mikrofon düğmesi:** dinlerken `primary` dolgu ve beyaz `Icons.mic` (ipucu `Dinlemeyi durdur`); duraklatılmışken beyaz `alpha: 0.12` dolgu ve `Icons.mic_off` (ipucu `Dinlemeye başla`); Kül düşünürken veya konuşurken beyaz `alpha: 0.12` dolgu ve `Icons.mic` (dokununca konuşma kesilir ve dinlemeye geçilir).

### 2.2 Durumlar

| Durum | Durum yazısı | Kül | Halkalar / ses dalgası |
|---|---|---|---|
| `starting` (açılış) | `Merhaba {ad}!` (ad yoksa `Merhaba!`) | `happy`, el sallar | yok |
| `listening` | `Seni dinliyorum…` | `calm` | Kül'ün arkasında üç halka; ses düzeyine göre büyür (2.3) |
| `thinking` | `Düşünüyorum…` | `scan` | Halkalar yavaşça (1600 ms) dönerek soluklaşır |
| `speaking` | `Konuşuyorum…` | cevabın ifadesi, `speaking: true` | Kül'ün altında 5 çubuklu ses dalgası (her biri 120–260 ms rastgele yükselip alçalır) |
| `paused` | `Konuşmak için mikrofona dokun` | son ifade | yok |
| `noPermission` | `Sesli konuşmak için mikrofon izni gerekiyor` | `alert` | yok; altyazı yerine `FilledButton('Ayarlara git')` (kalıcı ret) veya `FilledButton('İzin ver')` |
| `unavailable` | `Bu telefonda ses tanıma yok, yazışmadan devam edebilirsin` | `sleepy` | yok |

`Motion.loopsEnabled` yanlışsa halkalar, dönme ve ses dalgası duruk çizilir (halkalar orta boyda sabit, dalga çubukları eşit).

### 2.3 Ses düzeyi

`KulVoice.listen`'e `void Function(double level)? onSoundLevel` eklenir (`speech_to_text`'in `onSoundLevelChange`'i; Android'de yaklaşık −2 ile 10 arası değer verir). Ekran değeri `((level + 2) / 12).clamp(0, 1)` ile 0–1'e çevirir, 120 ms ile yumuşatır. Üç halkanın çapı: Kül çapının `1.15 + 0.25 × düzey`, `1.35 + 0.35 × düzey`, `1.55 + 0.45 × düzey` katı; renk `primary`, saydamlık sırasıyla 0.35, 0.22, 0.12.

### 2.4 Konuşma döngüsü (eller serbest)

1. Ekran açılınca yazışmada Kül konuşuyorsa susturulur. Mikrofon izni hazırlanır (`prepareMic`). İzin yoksa `noPermission`, ses tanıma yoksa `unavailable`.
2. `starting`: Kül el sallar ve `Merhaba {ad}! Seni dinliyorum.` der (sesli; yazışmaya **eklenmez**). Okuma bitince (veya Türkçe ses yoksa hemen) `listening`.
3. `listening`: dinleme başlar (`rule.md` Bölüm 4.1'deki süreler; 3 saniye sessizlik, en fazla 20 saniye). Söylenenler anlık olarak kullanıcı altyazısında görünür.
4. Konuşma bitince metin boş değilse `thinking` ve `KulChatController.ask(text, voice: true)` (Bölüm 3). Boşsa: art arda **ikinci** boş dinlemede `paused`; ilkinde yeniden `listening`.
5. Kül'ün cevabı yazışmaya eklenince `speaking`: cevap okunur, ifade ve altyazı güncellenir. Okuma bitince otomatik olarak `listening`'e dönülür.
6. Mikrofon düğmesi: `listening` iken dinlemeyi durdurup `paused`; `paused` iken `listening`; `thinking`/`speaking` iken konuşmayı kesip `listening`.
7. Türkçe ses yoksa (`speak` `false` döner) Kül'ün cevabı yalnızca altyazıda görünür ve hemen `listening`'e geçilir; ekranda bir kez SnackBar: `Telefonunda Türkçe ses paketi yok, cevaplarımı yazıyla göstereceğim.`
8. Ekrandan çıkılınca (✕, yazışmaya dön, geri tuşu, uygulama arka plana geçince) dinleme ve okuma durur. Uygulama arka plana geçince `paused` olur ve geri gelince kendiliğinden dinlemeye başlamaz.

Döngü `KulVoiceModeController` (`NotifierProvider.autoDispose<KulVoiceModeController, KulVoiceModeState>`, `lib/providers/kul_voice_mode_controller.dart`) içindedir; ekran yalnızca çizer. `KulVoiceModeState`: `phase` (yukarıdaki durumlar), `heardText`, `replyText`, `replyAction`, `mood`, `soundLevel`.

---

## 3. Denetleyici Değişiklikleri (`KulChatController`)

- `ask(String text, {bool voice = false})`: `voice: true` ise yapay zekâ isteğine `mode: 'voice'` eklenir (`KulAi.ask(..., voice: true)` → gövdede `"mode": "voice"`); sunucu sesli modda daha kısa cevap verir.
- Hazır cevaplar sesli modda da aynen verilir.
- Kül mesajlarını okuma işi denetleyiciden **çıkar**; `KulVoiceModeController` yeni Kül mesajını (`messages` son öğesi, `fromUser: false`) dinleyip kendisi okur. `ttsUnavailable` durumu denetleyiciden kaldırılır.
- `typingDelay` sesli modda 0'dır (bekleme sesli modda yapay hissettirir).

---

## 4. Kül'ün Kişiliği ve Ruh Hâli

`supabase/functions/kul-ask/index.ts` bu dokümanla birlikte **güncel hâliyle hazır gelir**; Supabase panelinden yeniden yüklenir (Bölüm 8).

- Sistem talimatı daha sıcak ve esprilidir; Kül duygularını belli eder (kötü bir şey olduysa üzülür, tehlikede telaşlanır, iyi bir şeye sevinir). Gerekirse `{ad}` ile seslenir (cevapta en fazla bir kez); uygulama bunu kullanıcının adıyla doldurur.
- Cevabın sonunda `[[ifade:KOD]]` etiketi bulunur; fonksiyon bunu ayırıp `mood` olarak döndürür (`calm`, `happy`, `scan`, `alert`, `alarm`, `sleepy`; bilinmeyen kod `null`).
- İstekte `"mode": "voice"` varsa talimata "en fazla 2 kısa cümle, kısaltma ve sembol yok" notu eklenir.
- **Yanıt:** `{ "answer": "…", "action": "…" | null, "mood": "alarm" | null, "remaining": n }`.

Uygulamada: `KulAiReply`'a `KulMood? mood` (`KulMood.values.asNameMap()`; bilinmeyen `null`). Yapay zekâ cevabının ifadesi `mood ?? (action == analyze ? scan : calm)`.

Fonksiyon sahte ağ cevaplarıyla 18 senaryoda denenmiştir (Ek 2'deki 14 senaryo, ifade etiketinin okunması ve ilk geçerli etiketin alınması, bilinmeyen ifadenin atılması, sesli mod notunun yalnızca `mode: voice`'ta eklenmesi).

---

## 5. Akıllı Cevaplar Ayarı → Ayarlar Ekranı

- Ek 2 Bölüm 8'deki **Kül ayarları** paneli kalkar; `KulVoiceSheet` yalnızca ses seçimidir (başlık `Kül'ün sesi`) ve sesli moddan açılır.
- `SettingsScreen` (Modül 09, `lib/screens/account/settings_screen.dart`): yalnızca `user` ve `familyViewer` için, **Bildirimler** bölümünden sonra `SectionTitle('Kül')` ve `Card` içinde `SwitchListTile`:
  - `title`: `Akıllı cevaplar`
  - `subtitle`: `Kül bilmediği soruları, kişisel bilgilerin gizlenerek yapay zekâya sorar.`
  - değer ve kayıt `kulAiEnabledProvider` (değişmedi; varsayılan açık).

---

## 6. Ek 2'den Kalan ve Bakım

1. **Mimari:** `SupabaseKulAi` `lib/repositories/kul_ai_repository.dart` dosyasına taşınır (Ek 2 Bölüm 13).
2. **Hata ayıklama satırı:** `SupabaseKulAi.ask` bir hata yakaladığında, yalnızca `kDebugMode` iken `debugPrint('Kül yapay zekâ: ${failure.name} (${status ?? '-'})')` yazar (`status`: `FunctionException.status`). Soru, cevap, anahtar veya oturum bilgisi yazılmaz. Böylece `flutter run` çıktısında sebep görülür.

---

## 7. Metinler (`AppStrings`)

| Anahtar | Metin |
|---|---|
| `kulPrivacyNote` | `Kül bilmediği soruları, kişisel bilgilerin gizlenerek yapay zekâya sorar.` |
| `kulPrivacyNoteOffline` | `Kül hazır cevaplarla konuşur. Yazdıkların telefonundan çıkmaz.` |
| `kulAiQuota` | `Bugün epey konuştuk {ad}, biraz dinlenmem lazım. Yarın yine buradayım! Bu arada şunlara göz atabilirsin:` |
| `kulVoiceModeTooltip` | `Sesli konuş` |
| `kulVoiceGreeting` | `Merhaba {ad}! Seni dinliyorum.` |
| `kulVoiceStarting` | `Merhaba {ad}!` |
| `kulVoiceListening` | `Seni dinliyorum…` |
| `kulVoiceThinking` | `Düşünüyorum…` |
| `kulVoiceSpeaking` | `Konuşuyorum…` |
| `kulVoicePaused` | `Konuşmak için mikrofona dokun` |
| `kulVoiceNoPermission` | `Sesli konuşmak için mikrofon izni gerekiyor` |
| `kulVoiceAllow` | `İzin ver` |
| `kulVoiceUnavailable` | `Bu telefonda ses tanıma yok, yazışmadan devam edebilirsin` |
| `kulVoiceNoTts` | `Telefonunda Türkçe ses paketi yok, cevaplarımı yazıyla göstereceğim.` |
| `kulVoiceMicStop` | `Dinlemeyi durdur` |
| `kulVoiceMicStart` | `Dinlemeye başla` |
| `kulVoiceBackToChat` | `Yazışmaya dön` |
| `kulVoiceClose` | `Sesli modu kapat` |
| `settingsKulSection` | `Kül` |
| `settingsKulAiTitle` | `Akıllı cevaplar` |
| `settingsKulAiSubtitle` | `Kül bilmediği soruları, kişisel bilgilerin gizlenerek yapay zekâya sorar.` |

Kullanılmayan metinler silinir: `kulAiLabel`, `kulAiMasked`, `kulAiRemaining`, `kulSettingsTitle`, `kulAiSwitchTitle`, `kulAiSwitchSubtitle`, `kulVoiceOnTooltip`, `kulVoiceOffTooltip`, `kulTtsUnavailable`, `kulMicTooltip`, `kulMicStopTooltip`, `kulListeningHint`, `kulStatusListening`, `kulStatusSpeaking` (sesli mod kendi metinlerini kullanır).

---

## 8. Elle Yapılacaklar

1. Supabase panelinde **Edge Functions → kul-ask → Code**: kod tamamen silinir, güncel `supabase/functions/kul-ask/index.ts` yapıştırılır → **Deploy**. (Fonksiyon adı değişmez; secret yeniden girilmez.)
2. Veritabanı değişmez.

## 9. Değişen Dosyalar

| Dosya | Değişiklik |
|---|---|
| `supabase/functions/kul-ask/index.ts` | Hazır gelir (Bölüm 4) |
| `lib/screens/kul/kul_voice_mode_screen.dart`, `lib/providers/kul_voice_mode_controller.dart`, `lib/models/kul_voice_mode.dart` | Yeni |
| `lib/repositories/kul_ai_repository.dart` | Yeni (taşınan `SupabaseKulAi`) |
| `lib/core/router/app_router.dart` | İki yeni route |
| `lib/screens/kul/kul_chat_panel.dart`, `kul_input_bar.dart`, `kul_message_bubble.dart`, `kul_voice_sheet.dart` | Bölüm 1, 2.1 |
| `lib/providers/kul_chat_controller.dart`, `kul_provider.dart` | Bölüm 1.1, 3 |
| `lib/services/kul_ai_service.dart`, `kul_voice.dart` | `mood`, `voice`, `onSoundLevel`, hata ayıklama satırı |
| `lib/services/app_settings_store.dart` | `kulVoiceEnabled` metotları silinir |
| `lib/screens/account/settings_screen.dart` | Kül bölümü (Bölüm 5) |
| `lib/core/constants/app_strings.dart` | Bölüm 7 |
| `test/helpers/fake_kul_voice.dart`, `fake_kul_ai.dart` | Yeni parametreler; `FakeKulVoice`'a `completeSpeaking()` (okumanın bittiğini bildirmek için) ve `emitSoundLevel(double)` |

## 10. Testler

| Dosya | Senaryolar |
|---|---|
| `test/kul_chat_panel_test.dart` (güncellenir) | Hoparlör ve ayar düğmesi yoktur; alan boşken `Sesli konuş`, metin yazınca `Gönder` görünür; Kül'ün cevabı okunmaz (`FakeKulVoice.spoken` boş); yapay zekâ etiketi görünmez; `Sesli konuş`'a dokununca `/home/kul/sesli` açılır; eski ses ve etiket testleri kaldırılır |
| `test/kul_voice_mode_test.dart` (yeni) | Açılışta selam okunur ve `Seni dinliyorum…` olur; konuşma bitince `Düşünüyorum…`, cevap gelince `Konuşuyorum…` ve cevap okunur; okuma bitince yeniden dinler; konuşulan soru ve cevap yazışmaya eklenir; iki boş dinlemede `Konuşmak için mikrofona dokun`; mikrofon düğmesi duraklatır ve sürdürür; konuşurken dokununca okuma kesilir; izin yokken `İzin ver`, kalıcı retteyse `Ayarlara git`; ses tanıma yoksa uyarı; Türkçe ses yoksa cevap altyazıda ve SnackBar bir kez; ✕ ve `Yazışmaya dön` ekranı kapatır, dinleme ve okuma durur; eylemli cevapta düğme ve dokununca yol açılır; aile üyesinde analiz düğmesi çıkmaz; ses düzeyi halkaları büyütür (halka boyutu ölçülür); hareketler kapalıyken animasyon çalışmaz |
| `test/kul_chat_controller_test.dart` (güncellenir) | Sesli cevap testleri kaldırılır; `ask(voice: true)` yapay zekâya `voice: true` gönderir; yapay zekâ `mood` verdiyse mesajın ifadesi odur, vermediyse eski kural; hak dolunca yeni metin |
| `test/kul_ai_service_test.dart` (güncellenir) | `mood` çözülür, bilinmeyen `null` |
| `test/settings_screen_test.dart` (yeni veya eklenir) | Kullanıcı ve aile üyesinde `Kül` bölümü ve `Akıllı cevaplar` anahtarı vardır, admin ve analistte yoktur; anahtar kaydedilir |
| `test/app_settings_store_test.dart` (güncellenir) | `kulVoiceEnabled` testleri kaldırılır |

## 11. Uygulamadan Sonra Netleşenler

İlk uygulamada (27.12.2026) şu kararlar verildi; kod bunlara uygundur:

- Ses paneli (`Kül'ün sesi`) açıkken dinleme duraklar, panel kapanınca sürer; mikrofon örnek cümleleri duymaz.
- İzin yokken mikrofon düğmesi de izin istemeyi yeniden dener. Kullanıcı Ayarlar'dan izin verip dönünce mikrofona dokunarak devam eder.
- Kısa ekranlarda büyük Kül 220 pikselden küçülür; alttaki düğmeler taşmaz.
- Eski mikrofon uyarı metinleri de kullanılmadığı için silinmiştir.
- Önceki dinlemeden geç gelen "bitti" bildirimi yeni dinlemeyi kapatmaz (dinleme oturumu numarası ile ayırt edilir).

## 12. Kabul Kriterleri

- `flutter analyze` temiz, `flutter test` tamamı geçer.
- Yazışmada Kül hiç sesli konuşmaz; üstte hoparlör ve ayar düğmesi yoktur; yapay zekâ cevaplarının altında etiket yoktur.
- Yazı alanı boşken sağdaki ses dalgası düğmesi sesli modu açar; yazı yazınca gönder düğmesine döner.
- Sesli modda koyu ekranın ortasında büyük Kül el sallayıp adıyla selam verir, dinlerken halkaları sesle büyür, düşünürken büyüteçle bakar, konuşurken gagası oynar. Cevap bitince kendiliğinden yeniden dinler; kullanıcı eli telefona değmeden art arda soru sorabilir.
- Sesli moddan çıkınca konuşulanlar yazışmada görünür.
- "Annem dolandırıldı, 5000 lira gönderdi" gibi bir soruda Kül alarm ifadesine geçer; "Teşekkürler, sayende kurtuldum" gibi bir cümlede sevinir.
- Akıllı cevaplar anahtarı Ayarlar ekranındadır; sohbet içinde ayar yoktur.
- Günlük sınır dolunca Kül "Bugün epey konuştuk…" der; sayı veya "hak" görünmez.
