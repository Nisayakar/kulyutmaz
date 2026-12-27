# Modül 10 – Ek 1: Kül Karakteri, Ses Seçimi ve İnternetsiz Çalışma

Bu ek, Modül 10'un ilk uygulamasından sonra telefonda yapılan denemelere göre yazılmıştır. Modülün diğer dosyalarıyla çeliştiği yerde **bu dosya geçerlidir**. Değişmeyen her şey (eşleştirme, cevaplar, admin ekranları, yetkiler) aynen kalır. Görünüm kuralları `pdd/tasarim-2/` dosyalarındadır.

Üç değişiklik vardır:

1. **İnternetsiz çalışma güçlendirilir:** İlk denemede internetsiz açılan sohbet `İnternet bağlantısı yok` hatası verdi; ikinci denemede son indirilen cevaplarla açıldı. İlk denemede telefonda henüz kayıtlı liste olmadığı düşünülmektedir. Bu durumun tekrar yaşanmaması için cevaplar ana sayfada önceden indirilir (Bölüm 1).
2. **Kül ekranda bir karakter olarak durur:** Ana sayfadaki düz **Kül'e sor** kartı kaldırılır. Yerine ekranın köşesinde duran, süzülen, el sallayan ve konuşan bir Kül gelir. Ona dokununca sohbet alttan açılan büyük bir panelde açılır (Bölüm 2–4).
3. **Kül'ün sesi seçilebilir:** Telefondaki Türkçe sesler dinlenip biri seçilir, ses tonu ayarlanır (Bölüm 5).

---

## 1. İnternetsiz Çalışma

### 1.1 Durum

Mevcut önbellek kodu (`logic.md` Bölüm 5) dokümana uygundur ve telefonda çalışmaktadır; bu adımda değiştirilmez. Sorun, cevapların yalnızca sohbet ekranı açılınca indirilmesidir: kullanıcı sohbeti hiç internetle açmadan internetsiz açarsa kayıtlı liste yoktur.

### 1.2 Önceden indirme

Cevaplar yalnızca sohbet açılınca indirilmez. Ana sayfadaki Kül (Bölüm 2) `kulAnswersProvider`'ı izler. Böylece ana sayfa açılınca cevaplar indirilir ve önbelleğe yazılır; kullanıcı sohbeti ilk kez internetsiz açsa bile liste hazırdır. Ana sayfa açıkken provider ayakta kalır, sohbet paneli aynı veriyi yeniden indirmeden kullanır. Hata olursa ana sayfada hiçbir şey gösterilmez (Kül yine görünür).

### 1.3 Test

`test/kul_answers_provider_test.dart`: sahte repository ile:
- Önce başarılı indirme olur, sonra `fetchActive()` `AppException(noInternet)` fırlatır → provider önbellekteki listeyi döndürür.
- Önbellek yokken hata fırlatılır.
- Gerçek `SharedPreferences` (mock) ve gerçek `KulAnswerCache` kullanılır; önbellekteki liste 37 satırlık test verisiyle gidip gelir (`test/helpers/test_kul_answers.dart`).

---

## 2. Ana Sayfadaki Kül (`KulBuddy`)

- **Sınıf:** `KulBuddy` (`ConsumerStatefulWidget`), parametre `String basePath` · **Dosya:** `lib/screens/kul/kul_buddy.dart`
- **Nerede:** yalnızca `UserHomeScreen` (`/home`) ve `FamilyHomeScreen` (`/family`). Diğer sekmelerde ve diğer rollerde yoktur.
- `KulHomeCard` ve dosyası (`lib/screens/kul/kul_home_card.dart`) silinir; iki ana sayfanın `children` listesinden çıkarılır, testlerdeki kullanımları kaldırılır.

### 2.1 Yerleşim

`RoleHomeScaffold`'a isteğe bağlı `Widget? overlay` parametresi eklenir. Verilirse gövde `Stack` olur: altta mevcut içerik, üstte `Positioned.fill` içinde overlay. Overlay varken listenin alt boşluğuna **96 piksel** eklenir; böylece en alttaki kart Kül'ün arkasında kalmaz.

`KulBuddy` kendi içinde `LayoutBuilder` ile konumlanır:

- **Boyut:** Kül 76 piksel (`KulMascot(size: 76, showHalo: false)`). Ayaklarının altında 44×8 piksel, `Colors.black` `alpha: 0.12` (koyu temada `0.35`), bulanıklığı 6 olan elips gölge vardır; Kül süzülürken gölge yerinde kalır.
- **İlk konum:** sağ kenardan 12 piksel içeride. Alt kenarı, kullanıcı ana sayfasında alt menünün 12 piksel üstünde (`UserBottomNav.contentSpace(context) - 24`), aile ana sayfasında ekranın alt güvenli alanından 20 piksel yukarıda.
- **Sürükleme:** Kül parmakla sürüklenebilir. Bırakılınca yatayda en yakın kenara (sol veya sağ, 12 piksel içeride) 280 ms `Curves.easeOutBack` ile yapışır. Dikeyde güvenli alanın üstünden 80 piksel ile ilk konumun arasında sınırlanır.
- **Konumun saklanması:** taraf (`left` / `right`) ve dikey konumun izin verilen aralıktaki oranı (0–1) `SharedPreferences`'ta `kul_buddy_position` anahtarında JSON olarak saklanır (`AppSettingsStore.kulBuddyPosition()` / `setKulBuddyPosition(...)`). Çıkış yapılınca silinir. Bozuk kayıtta ilk konuma dönülür.

### 2.2 Davranış

| Durum | Kül |
|---|---|
| Normal | `KulMood.calm`, süzülür ve göz kırpar (mevcut hareketler) |
| Ana sayfa ilk açılınca (uygulama açık kaldığı sürece **bir kez**) | 900 ms sonra el sallar (Bölüm 4) ve yanında konuşma balonu çıkar (Bölüm 2.3), ifadesi `happy` olur. Balon 6 saniye sonra 250 ms'de solarak kaybolur, ifade `calm`'a döner |
| Kullanıcı ana sayfasında SMS koruması kapalıysa | `KulMood.sleepy` (koruma kartıyla aynı mantık, `smsProtectionProvider`) |
| Aile ana sayfasında okunmamış uyarı varsa | `KulMood.alert` |
| Dokununca | 120 ms'de %90'a küçülüp geri büyür (basılma hissi), ifade `happy` olur ve sohbet paneli açılır (Bölüm 3). Panel kapanınca ifade önceki duruma döner |
| Sürüklenirken | Hafifçe büyür (%108) ve süzülme durur |

- "Bir kez" bilgisi bellekteki statik bir bayrakta tutulur; uygulama yeniden başlatılınca Kül yine bir kez selam verir.
- `Motion.enabled(context)` yanlışsa el sallama, basılma ve yapışma animasyonu yapılmaz (konum doğrudan değişir); balon yine görünür.
- **Erişilebilirlik:** `Semantics(button: true, label: 'Kül'e sor')`. Ekran okuyucuda dokunma sohbeti açar; sürükleme ekran okuyucuya sunulmaz.
- Dokunma alanı en az 76×76 pikseldir.

### 2.3 Konuşma balonu

- Kül hangi taraftaysa ekranın ortasına doğru, Kül'ün göğüs hizasında çıkar. En fazla 220 piksel genişliktedir.
- Görünüm `KulBubble`'daki balonla aynıdır (kart rengi, köşeler 18; sivri köşe Kül'e bakan alt köşe). Yazı `bodyMedium` `w600`.
- Metin: `{selam} {ad}! Bir şey sormak ister misin?` (`kulBuddyGreeting`; `{selam}` ve `{ad}` `logic.md` Bölüm 3.6'daki `kulFillTemplate` ile doldurulur, ad `currentProfileProvider`'dan gelir).
- Balona dokunmak da sohbeti açar.
- Kül sürüklenmeye başlayınca balon hemen kapanır.

---

## 3. Sohbet Paneli

Kül'e dokununca sohbet **alttan açılan büyük bir panelde** açılır. Sohbetin içeriği, kuralları ve davranışı (`screen.md` Bölüm 1, `rule.md`) aynı kalır; yalnızca kabı ve başlığı değişir.

### 3.1 Route

`/home/kul` ve `/family/kul` route'ları kalır. Ancak `builder` yerine `pageBuilder` kullanılır ve sayfa bir **alt panel sayfası** olur:

- `KulSheetPage extends Page<void>` (`lib/screens/kul/kul_sheet_page.dart`): `createRoute` içinde `ModalBottomSheetRoute` döndürür (`isScrollControlled: true`, `useSafeArea: true`, `showDragHandle: false`, `backgroundColor: Colors.transparent`, `barrierColor` `Colors.black` `alpha: 0.4`, `enableDrag: true`). `capturedThemes` için `InheritedTheme.capture(from: context, to: Navigator.of(context).context)` kullanılır.
- Böylece `context.push('$basePath/kul')` paneli açar; geri tuşu, aşağı çekme ve arka plana dokunma paneli kapatır; rol yönlendirmesi (`resolveRedirect`) aynen çalışır.
- Panel yüksekliği ekranın **%92**'sidir (`MediaQuery.sizeOf(context).height * 0.92`). Klavye açılınca içerik `MediaQuery.viewInsetsOf(context).bottom` kadar yukarı kalkar.

`KulChatScreen` içeriği `KulChatPanel` (`lib/screens/kul/kul_chat_panel.dart`) olarak ayrılır. `KulSheetPage` bunu gösterir. `KulChatScreen` sınıfı ve `Scaffold`'u kaldırılır; SnackBar'lar panelin içindeki `ScaffoldMessenger` + şeffaf `Scaffold` ile panelin üstünde gösterilir.

Aile üyesindeki %15 büyük yazı kuralı panelde de geçerlidir.

### 3.2 Görünüm

`Stack(clipBehavior: Clip.none)`:

1. **Panel:** üst köşeleri 32 piksel yuvarlak, zemin `colorScheme.surface`, üst kenarda açık temada yukarı doğru hafif gölge, koyu temada `outlineVariant` 1 piksel kenar. İçerik panelin üst kenarından 52 piksel aşağıdan başlar (Kül'e yer).
2. **Kül panelin üstünde oturur:** `KulMascot(size: 96, showHalo: true)` yatayda ortada, gövdesinin yarısı panelin dışında kalacak şekilde panelin üst kenarından 48 piksel yukarıda (`Positioned(top: -48)`). İfade `screen.md` Bölüm 1.5'teki gibi değişir. Kül konuşurken `speaking: true` (Bölüm 4).
3. **Panelin üst satırı** (Kül'ün iki yanında, panelin üst kenarından 14 piksel aşağıda, yatay 16 piksel):
   - Solda `IconButton(Icons.keyboard_arrow_down, tooltip: 'Kapat')` → paneli kapatır.
   - Sağda iki düğme: Kül'ün sesi (`Icons.tune`, ipucu `Kül'ün sesi`, Bölüm 5) ve hoparlör (değişmedi).
4. **Kül'ün altında** ortalanmış: `Kül` (18 punto `w800`) ve durum satırı (13 punto, `onSurfaceVariant`): dinliyorsa `seni dinliyor…`, yazıyorsa `yazıyor…`, konuşuyorsa `konuşuyor…`, değilse `PulseDot` + `çevrimiçi`. Durum satırının değişimi 200 ms `AnimatedSwitcher` ile olur.
5. Altında yazışma, öneri çipleri ve giriş çubuğu `screen.md` Bölüm 1.3–1.6'daki gibi. AppBar artık yoktur.

Yazışmadaki Kül balonlarında küçük Kül (40 piksel) kalır. Ancak art arda gelen Kül mesajlarında yalnızca **sonuncusunun** yanında Kül görünür; öncekilerde aynı genişlikte boşluk bırakılır.

### 3.3 Konuşma durumu

`KulVoice`'a konuşmanın başlayıp bittiğini bildiren `ValueListenable<bool> isSpeaking` eklenir (`flutter_tts` `setStartHandler`, `setCompletionHandler`, `setCancelHandler`, `setErrorHandler`). Panel bunu izler ve üstteki Kül'e `speaking` olarak verir; durum satırı `konuşuyor…` olur.

---

## 4. `KulMascot`'a İki Yeni Hareket

`KulMascot`'a iki parametre eklenir: `bool speaking = false`, `bool waving = false`. Var olan çağrılar değişmez.

| Hareket | Ne zaman | Ayrıntı |
|---|---|---|
| **Konuşma** | `speaking: true` | Gaga ikiye ayrılır: üst yarı üçgen (54,68)–(60,60)–(66,68), alt yarı üçgen (54,68)–(60,76)–(66,68). Alt yarı 160 ms'lik `repeat(reverse: true)` ile 0 → 4 birim aşağı iner (ağız açılıp kapanır). Aynı anda gövde 1.0 → 1.03 ölçeğinde nefes alır ((60, 108) noktası çevresinde). `speaking` yanlışa dönünce alt gaga 120 ms'de kapanır |
| **El sallama** | `waving: true` olduğu an | Sağ kanat, (96, 66) noktası çevresinde 0° → −28° → 0° arasında **iki kez** sallanır (toplam 900 ms, `Curves.easeInOut`). Sallama bitince `onWaveEnd` geri çağrısı (isteğe bağlı) çalışır. `waving` yeniden `true` yapılınca tekrar sallar |

- Bu iki hareket de `Motion.loopsEnabled(context)` yanlışsa yapılmaz; Kül duruk çizilir (gaga kapalı).
- Yeni denetleyiciler `dispose` edilir. `shouldRepaint` yeni değerleri de karşılaştırır.
- `KulMascot`'un `Semantics` etiketi konuşurken `Kül konuşuyor` olur.

---

## 5. Kül'ün Sesi

Android, telefondaki seslerin kadın mı erkek mi olduğunu uygulamaya bildirmez. Bu yüzden ses otomatik seçilmez: kullanıcı telefondaki Türkçe sesleri **dinleyip** beğendiğini seçer ve ses tonunu kalınlaştırabilir.

### 5.1 `KulVoice` eklemeleri

```dart
class KulVoiceOption {
  final String name;      // Android ses adı, ör. 'tr-tr-x-...-local'
  final String locale;    // 'tr-TR'
  final bool needsNetwork; // adında 'network' geçiyorsa true
}

abstract class KulVoice {
  // ... mevcut metotlar
  Future<List<KulVoiceOption>> turkishVoices();   // getVoices; locale 'tr' ile başlayanlar, ada göre sıralı
  Future<void> applyVoice({String? name, required double pitch});
  ValueListenable<bool> get isSpeaking;
}
```

- `applyVoice`: `name` doluysa `setVoice({'name': name, 'locale': locale})`; listede yoksa yok sayılır ve telefonun varsayılan Türkçe sesi kullanılır. `setPitch(pitch)`. Hız 0,5 kalır.
- `speak` her çağrıda kayıtlı ses ve tonu kullanır. Uygulama ve sohbet ilk açıldığında ayar bir kez uygulanır.
- Hiçbir metot fırlatmaz; hatada boş liste veya etkisiz kalır.

### 5.2 Ayarlar

`AppSettingsStore`'a: `kulVoiceName()` / `setKulVoiceName(String?)` (anahtar `kul_voice_name`, varsayılan `null`) ve `kulVoicePitch()` / `setKulVoicePitch(double)` (anahtar `kul_voice_pitch`, varsayılan **0,95**, 0,7–1,3 arasına kırpılır). `kulVoiceSettingsProvider` (`AsyncNotifierProvider`) ikisini birlikte okur ve yazar. `rule.md` Bölüm 4.2'deki ses perdesi 1,05 yerine bu ayar kullanılır.

### 5.3 Ses seçme paneli

Panelin üst satırındaki `Icons.tune` düğmesi `showModalBottomSheet` ile **Kül'ün sesi** panelini açar (`KulVoiceSheet`, `lib/screens/kul/kul_voice_sheet.dart`). Panel ekran sayılmaz.

- Başlık `Kül'ün sesi` (`titleLarge` `w800`), altında `Telefonundaki Türkçe sesleri dinle, Kül'e en çok yakışanı seç.` (`bodySmall`).
- **Ses listesi** (`turkishVoices()`; yüklenirken `LinearProgressIndicator`):
  - İlk satır `Telefonun varsayılan sesi` (`name: null`).
  - Ardından her ses için `RadioListTile`: başlık `Ses {n}` (1'den başlayarak), alt yazı sesin adı (`bodySmall`, tek satır `…`); `needsNetwork` ise alt yazının sonuna ` · internet gerekir`. Sağda `IconButton(Icons.play_arrow_rounded, tooltip: 'Dinle')`: o ses ve paneldeki tonla örnek cümleyi okur: `Merhaba, ben Kül. Dolandırıcılara karşı seninle nöbetteyim.`
  - Seçilen ses hemen kaydedilir ve uygulanır.
  - Liste boşsa: `Telefonunda Türkçe ses bulunamadı. Ayarlar'dan Metin okuma çıkışı bölümüne girip Google'ın konuşma motoruna Türkçe ses paketini indir.`. (Android'in ses ayarı ekranını açmak yeni bir paket gerektirdiği için düğme yoktur.)
- **Ses tonu:** `Slider` (0,7–1,3, 12 adım), solunda `Kalın`, sağında `İnce` etiketi (sol kalın, sağ ince). Bırakılınca kaydedilir ve seçili sesle örnek cümle okunur.
- `Varsayılana dön` (`TextButton`): ses `null`, ton 0,95.

### 5.4 Elle yapılacak (telefonda)

Google'ın konuşma motorunda birden fazla Türkçe ses olabilir. Telefonda **Ayarlar → Metin okuma çıkışı → Google konuşma motoru → ayarlar → Ses verilerini yükle → Türkçe** bölümünden ses paketleri indirilir. Uygulamadaki **Kül'ün sesi** panelinde sesler tek tek dinlenip erkek sesi seçilir, ton biraz kalınlaştırılır. (Menü adları telefona göre değişebilir.)

---

## 6. Metinler (`AppStrings`)

| Anahtar | Metin |
|---|---|
| `kulBuddyGreeting` | `{selam} {ad}! Bir şey sormak ister misin?` |
| `kulBuddyLabel` | `Kül'e sor` |
| `kulPanelClose` | `Kapat` |
| `kulStatusListening` | `seni dinliyor…` |
| `kulStatusTyping` | `yazıyor…` |
| `kulStatusSpeaking` | `konuşuyor…` |
| `kulStatusOnline` | `çevrimiçi` |
| `kulVoiceTitle` | `Kül'ün sesi` |
| `kulVoiceSubtitle` | `Telefonundaki Türkçe sesleri dinle, Kül'e en çok yakışanı seç.` |
| `kulVoiceDefault` | `Telefonun varsayılan sesi` |
| `kulVoiceItem(n)` | `Ses {n}` |
| `kulVoiceNeedsNetwork` | `internet gerekir` |
| `kulVoicePreview` | `Dinle` |
| `kulVoiceSample` | `Merhaba, ben Kül. Dolandırıcılara karşı seninle nöbetteyim.` |
| `kulVoicePitch` | `Ses tonu` |
| `kulVoiceDeep` | `Kalın` |
| `kulVoiceHigh` | `İnce` |
| `kulVoiceReset` | `Varsayılana dön` |
| `kulVoiceNone` | `Telefonunda Türkçe ses bulunamadı. Ayarlar'dan Metin okuma çıkışı bölümüne girip Google'ın konuşma motoruna Türkçe ses paketini indir.` |
| `kulSpeakingLabel` | `Kül konuşuyor` |

`kulHomeCardTitle` ve `kulHomeCardSubtitle` kullanılmadıkları için silinir.

---

## 7. Değişen Dosyalar

| Dosya | Değişiklik |
|---|---|
| `lib/widgets/kul_mascot.dart` | `speaking`, `waving`, `onWaveEnd` (Bölüm 4) |
| `lib/widgets/role_home_scaffold.dart` | `overlay` parametresi ve alt boşluk (Bölüm 2.1) |
| `lib/screens/home/user_home_screen.dart`, `family_home_screen.dart` | `KulHomeCard` çıkar, `overlay: KulBuddy(basePath: ...)` |
| `lib/screens/kul/kul_home_card.dart` | Silinir |
| `lib/screens/kul/kul_buddy.dart` | Yeni (Bölüm 2) |
| `lib/screens/kul/kul_sheet_page.dart`, `kul_chat_panel.dart` | Yeni; `KulChatScreen`'in içeriği panele taşınır (Bölüm 3) |
| `lib/screens/kul/kul_voice_sheet.dart` | Yeni (Bölüm 5.3) |
| `lib/core/router/app_router.dart` | `/home/kul` ve `/family/kul` `pageBuilder: KulSheetPage` |
| `lib/services/kul_voice.dart` | `KulVoiceOption`, `turkishVoices`, `applyVoice`, `isSpeaking` |
| `lib/services/app_settings_store.dart` | `kul_voice_name`, `kul_voice_pitch`, `kul_buddy_position` |
| `lib/providers/kul_provider.dart` | `kulVoiceSettingsProvider`; Bölüm 1'deki düzeltme |
| `lib/providers/auth_provider.dart` | Çıkışta `kul_buddy_position` da silinir |
| `lib/core/constants/app_strings.dart` | Bölüm 6 |
| `test/helpers/fake_kul_voice.dart` | Yeni metotlar |

Ekran sayısı değişmez (44): sohbet ekranı artık panel olarak açılır, ses paneli ekran sayılmaz. Veritabanı değişmez.

## 8. Testler

| Dosya | Senaryolar |
|---|---|
| `test/kul_answers_provider_test.dart` | Bölüm 1.3 |
| `test/kul_buddy_test.dart` | Kül ana sayfada görünür, eski kart yoktur; ilk açılışta balon çıkar ve 6 saniye sonra kaybolur, ikinci açılışta çıkmaz; dokununca `/home/kul` açılır; sürükleyip bırakınca en yakın kenara yapışır ve konum saklanır; kayıtlı konumla açılınca o kenarda durur; bozuk kayıtta ilk konum; koruma kapalıyken `sleepy` |
| `test/kul_chat_panel_test.dart` | Mevcut `kul_chat_screen_test.dart` panele taşınır; ek olarak: panel açılınca üstte 96 piksellik Kül vardır; `isSpeaking` true iken Kül `speaking` ve durum satırı `konuşuyor…`; aşağı oku paneli kapatır; art arda iki Kül mesajında yalnızca sonuncusunda küçük Kül vardır |
| `test/kul_voice_sheet_test.dart` | Sahte seslerle `Telefonun varsayılan sesi` ve `Ses 1`, `Ses 2` listelenir; seçim kaydedilir; `Dinle` örnek cümleyi o sesle okur; liste boşken uyarı metni; `Varsayılana dön` |
| `test/kul_mascot_test.dart` | `speaking` ve `waving` ile hatasız çizilir; `waving` bitince `onWaveEnd` çağrılır; hareketler kapalıyken (`Motion.debugDisableLoops`) duruk çizilir |
| `test/app_settings_store_test.dart` | Yeni üç ayar: varsayılanlar, kaydet-oku, ton kırpma, bozuk konum kaydı |

## 9. Kabul Kriterleri

- `flutter analyze` temiz, `flutter test` tamamı geçer.
- Sohbet bir kez internetle açıldıktan sonra (veya yalnızca ana sayfa internetle açıldıktan sonra) internet kapalıyken sohbet açılır ve Kül soruları cevaplar.
- Kullanıcı ve aile ana sayfasında düz kart yoktur; sağ altta Kül süzülür. Uygulama açılınca el sallayıp adıyla selam verir.
- Kül sürüklenip ekranın soluna bırakılınca sola yapışır; uygulama kapatılıp açılınca solda durur.
- Kül'e dokununca sohbet alttan açılır; Kül panelin üst kenarında oturur. Konuşurken gagası açılıp kapanır. Panel aşağı çekilince veya geri tuşuyla kapanır.
- **Kül'ün sesi** panelinde telefondaki Türkçe sesler listelenir, her biri dinlenebilir. Seçilen ses ve ton uygulama kapanıp açılınca korunur.
- Aile üyesinde panelde yazılar büyüktür.
