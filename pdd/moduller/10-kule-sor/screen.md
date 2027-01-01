# Modül 10 – Kül'e Sor: Ekranlar (screen.md)

Kullanıcı ekranı `lib/screens/kul/`, admin ekranları `lib/screens/admin/` klasöründedir. Genel arayüz kuralları `pdd/rule.md` Bölüm 6'da, görünüm kuralları `pdd/tasarim-2/` dosyalarındadır (20 piksel kenar boşluğu, 12 piksel kart aralığı, Plus Jakarta Sans, Kül maskotu). Önceki adımlardan `KulMascot`, `KulBubble`, `PulseDot`, `RoundIconButton`, `HomeNavTile`, `HomeNavGrid`, `IconBadge`, `LoadingView`, `ErrorView`, `EmptyView`, `LoadingButton`, `showAppSnackBar`, `errorMessage`, `SectionTitle`, `AdminRefreshList` ve `ListItemEditor` kullanılır. Tüm metinler `AppStrings`'ten gelir (`rule.md` Bölüm 6).

---

## 1. Yazışma Paneli (`/home/kul`, `/family/kul`)

- **Sınıflar:** `KulSheetPage` (`lib/screens/kul/kul_sheet_page.dart`) ve içeriği `KulChatPanel` (`ConsumerStatefulWidget`, parametre `String basePath`, `lib/screens/kul/kul_chat_panel.dart`).
- Aile üyesinde (`basePath` `/family`) içerik `MediaQuery.withClampedTextScaling(minScaleFactor: 1.15, child: ...)` içindedir (`tasarim-2/03-diger-ekranlar.md` Bölüm 3.3 ile aynı).

### 1.1 Kap

- Route'lar `builder` yerine `pageBuilder` kullanır ve sayfa bir **alt panel sayfası** olur: `KulSheetPage extends Page<void>`, `createRoute` içinde `ModalBottomSheetRoute` döndürür (`isScrollControlled: true`, `useSafeArea: true`, `showDragHandle: false`, `backgroundColor: Colors.transparent`, `barrierColor` `Colors.black` `alpha: 0.4`, `enableDrag: true`). `capturedThemes` için `InheritedTheme.capture(from: context, to: Navigator.of(context).context)` kullanılır.
- Böylece `context.push('$basePath/kul')` paneli açar; geri tuşu, aşağı çekme ve arka plana dokunma paneli kapatır; rol yönlendirmesi (`resolveRedirect`) aynen çalışır.
- Panel yüksekliği `min(ekran yüksekliği × 0,92, kullanılabilir yükseklik − 48)`; kısa ekranlarda büyük Kül durum çubuğuna taşmaz. Klavye açılınca içerik `MediaQuery.viewInsetsOf(context).bottom` kadar yukarı kalkar.
- SnackBar'lar panelin içindeki `ScaffoldMessenger` + şeffaf `Scaffold` ile panelin üstünde gösterilir. Alt menü yoktur.

### 1.2 Görünüm

`Stack(clipBehavior: Clip.none)`:

1. **Panel:** üst köşeleri 32 piksel yuvarlak, zemin `colorScheme.surface`, üst kenarda açık temada yukarı doğru hafif gölge, koyu temada `outlineVariant` 1 piksel kenar. İçerik panelin üst kenarından 52 piksel aşağıdan başlar (Kül'e yer).
2. **Kül panelin üstünde oturur:** `KulMascot(size: 96, showHalo: true)` yatayda ortada, gövdesinin yarısı panelin dışında kalacak şekilde (`Positioned(top: -48)`). İfade Bölüm 1.5'e göre değişir.
3. **Üst satır** (panelin üst kenarından 14 piksel aşağıda, yatay 16 piksel): solda yalnızca `IconButton(Icons.keyboard_arrow_down, tooltip: 'Kapat')` → paneli kapatır. Sağda düğme yoktur.
4. **Kül'ün altında** ortalanmış: `Kül` (18 punto `w800`) ve durum satırı (13 punto, `onSurfaceVariant`). Öncelik: `düşünüyor…` (yapay zekâ bekleniyor) → `yazıyor…` → `PulseDot(riskLevelColor(context, RiskLevel.low), 8)` + `çevrimiçi`. Değişim 200 ms `AnimatedSwitcher`.
5. Altında `Column`: yazışma (Bölüm 1.3), öneri çipleri, giriş çubuğu (Bölüm 1.6).

### 1.3 Yazışma listesi

- `ListView.builder` (`reverse: false`), yatay 20, dikey 16 piksel, mesajlar arasında 12 piksel. İlk öğe **gizlilik notu**: tek satır, ortalanmış, `Icons.lock_outline` (14) + 6 piksel + metin (12 punto, `onSurfaceVariant`); akıllı cevaplar açıkken `kulPrivacyNote`, kapalıyken `kulPrivacyNoteOffline`. Mesajlar onun altından sırayla dizilir; az mesaj varken boşluk listenin altında kalır.
- Yeni mesaj eklenince, "yazıyor" göstergesi açılıp kapanınca veya klavye açılınca liste bir sonraki karede 250 ms `Curves.easeOut` ile en alta kaydırılır, ardından son konuma `jumpTo` yapılır (tembel listede son konum kaydırdıkça kesinleşir). `Motion.enabled` yanlışsa yalnızca `jumpTo`.
- **Öneri çipleri:** 44 piksel yüksekliğinde yatay `ListView` (yatay 20 piksel kenar, çipler arasında 8 piksel). Her çip `ActionChip` (köşe 999, zemin `surfaceContainerHigh`, kenarlık yok, yazı 13 punto `w700`) → `choose(answer)`. Kül yazarken çipler devre dışıdır. Çip yoksa satır gizlenir.
- Giriş çubuğu `SafeArea(top: false)` içindedir.

### 1.4 Mesaj balonları

**Kül'ün balonu** (`KulMessageBubble`, `lib/screens/kul/kul_message_bubble.dart`):
- Mesajın `mood` değeriyle `KulBubble(mood, mascotSize: 40, text: ...)` görünümü. Balon en fazla ekran genişliğinin %78'i kadardır. Art arda gelen Kül mesajlarında yalnızca **sonuncusunun** yanında küçük Kül görünür; öncekilerde aynı genişlikte boşluk bırakılır.
- `action` doluysa balonun altında, balonla aynı sol hizada (Kül'ün genişliği + 10 piksel içeride), 8 piksel boşlukla `FilledButton.tonalIcon(icon: Icon(Icons.arrow_forward), label: Text(kulActionLabel(action)))` → `context.push(kulActionPath(action, role)!)`.
- `choices` doluysa aynı hizada, 8 piksel boşlukla `Wrap` (aralık 8): her biri `OutlinedButton` (başlık) → `choose(answer)`.
- Yapay zekâdan gelen cevap da aynı görünür; ayrıca etiket, sayı veya "hak" bilgisi gösterilmez.

**Kullanıcının balonu:** sağa hizalı, en fazla %78 genişlik; zemin `colorScheme.primary`, yazı `onPrimary` 15 punto `w600`; köşeler 18-18-4-18 (sağ alt sivri); iç boşluk yatay 14, dikey 12.

**Yazıyor göstergesi** (`KulTypingBubble`, `lib/screens/kul/kul_typing_bubble.dart`): `KulMascot(scan, 40)` ve balon içinde üç nokta (8 piksel daireler, `onSurfaceVariant`); noktalar sırayla 150 ms arayla soluklaşıp belirginleşir (`Motion.enabled` yanlışsa sabit). `Semantics(label: AppStrings.kulTyping)`.

Yeni mesajlar `FadeSlideIn` ile gelir.

### 1.5 Üstteki Kül'ün ifadesi

`state.mood`: karşılamada `happy`, hazır cevapta cevabın `mood`'u, yapay zekâ cevabında yapay zekânın seçtiği ifade, "emin değilim"de `alert`, "bilmiyorum"da `calm`, günlük sınır dolunca `sleepy`, Kül yazarken veya düşünürken `scan`.

### 1.6 Giriş çubuğu (`KulInputBar`, `lib/screens/kul/kul_input_bar.dart`)

Üstte `Divider(height: 1)`; içerik yatay 12, dikey 10 piksel; `Row(crossAxisAlignment: end)`:

1. `Expanded` → `TextField`: `maxLength: 200` (sayaç gizli), `minLines: 1`, `maxLines: 4`, `textInputAction: TextInputAction.send`, `onSubmitted` → gönder; ipucu `kulInputHint`; dolgu `surfaceContainerHigh`, kenarlık yok, köşe 24, iç boşluk yatay 16 dikey 12.
2. 8 piksel, sağda 48×48 **tek düğme**:
   - Alan boşken (trim sonrası): `IconButton.filled(icon: Icon(Icons.graphic_eq_rounded), tooltip: 'Sesli konuş')` → `context.push('$basePath/kul/sesli')`. Kül yazarken de açılabilir.
   - Alanda metin varken: `IconButton.filled(icon: Icon(Icons.arrow_upward), tooltip: 'Gönder')`. Kül yazarken devre dışı.
   - İki düğme arasındaki geçiş 150 ms `AnimatedSwitcher` (ölçek + saydamlık).

**Gönderme:** metin `ask(text)`'e verilir, alan boşaltılır, klavye açık kalır.

### 1.7 Açılış ve veri

- Panel `kulAnswersProvider`'ı izler. **Yükleniyor:** `LoadingView`. **Hata** (önbellek de yok): `ErrorView` (`errorMessage(error)`, **Tekrar dene** → `ref.invalidate(kulAnswersProvider)`).
- **Veri:** ilk veride bir kez `kulChatProvider.notifier.start(answers: ..., firstName: ..., role: ...)` çağrılır (`firstName`: `currentProfileProvider` verisindeki `fullName`'in ilk kelimesi; profil yüklenemezse `null`; rol `roleStateProvider`). Liste boşsa sohbet yine açılır.
- Panel açılınca `kulAnswersProvider` **arka planda** yenilenir (`ref.invalidate`); eldeki liste gösterilmeye devam eder, yükleniyor görünümü çıkmaz. Yeni liste gelince `updateAnswers(...)` çağrılır (`logic.md` Bölüm 6.2). Böylece admin'in eklediği cevap hemen kullanılır ve ana sayfadaki indirme hatayla bittiyse yeniden denenmiş olur.
- `kulAiEnabledProvider` değeri her değiştiğinde (ilk değer dahil) `setAiEnabled(value)` çağrılır.
- Cevaptaki düğmeyle başka ekrana geçildiğinde ve panel kapanırken sesli moddan kalan dinleme veya okuma varsa durdurulur.

---

## 2. Ana Sayfadaki Kül (`KulBuddy`)

- **Sınıf:** `KulBuddy` (`ConsumerStatefulWidget`), parametre `String basePath` · **Dosya:** `lib/screens/kul/kul_buddy.dart`
- **Nerede:** yalnızca `UserHomeScreen` (`/home`) ve `FamilyHomeScreen` (`/family`); `RoleHomeScaffold`'un `overlay` parametresiyle verilir. Diğer sekmelerde ve diğer rollerde yoktur.
- `kulAnswersProvider`'ı izler: ana sayfa açılınca cevaplar indirilir ve önbelleğe yazılır; kullanıcı sohbeti ilk kez internetsiz açsa bile liste hazırdır. Hata olursa ana sayfada hiçbir şey gösterilmez (Kül yine görünür).

### 2.1 Yerleşim

- `RoleHomeScaffold`'un isteğe bağlı `Widget? overlay` parametresi verilirse gövde `Stack` olur: altta içerik, üstte `Positioned.fill` içinde overlay. Overlay varken listenin alt boşluğuna **96 piksel** eklenir; en alttaki kart Kül'ün arkasında kalmaz.
- **Boyut:** `KulMascot(size: 76, showHalo: false)`. Ayaklarının altında 44×8 piksel, `Colors.black` `alpha: 0.12` (koyu temada `0.35`), bulanıklığı 6 olan elips gölge; Kül süzülürken gölge yerinde kalır.
- **İlk konum:** sağ kenardan 12 piksel içeride. Alt kenarı, kullanıcı ana sayfasında `UserBottomNav.contentSpace(context) - 24` (alt menünün üst kenarına oturur), aile ana sayfasında alt güvenli alanından 20 piksel yukarıda.
- **Sürükleme:** Kül parmakla sürüklenebilir. Bırakılınca yatayda en yakın kenara (sol veya sağ, 12 piksel içeride) 280 ms `Curves.easeOutBack` ile yapışır. Dikeyde güvenli alanın üstünden 80 piksel ile ilk konumun arasında sınırlanır.
- **Konumun saklanması:** taraf (`left` / `right`) ve dikey konumun izin verilen aralıktaki oranı (0–1) `kul_buddy_position` anahtarında JSON olarak saklanır (`KulBuddyPosition`, `lib/models/kul_buddy_position.dart`). Çıkış yapılınca silinir. Bozuk kayıtta ilk konuma dönülür.

### 2.2 Davranış

| Durum | Kül |
|---|---|
| Normal | `KulMood.calm`, süzülür ve göz kırpar |
| Ana sayfa ilk açılınca (uygulama açık kaldığı sürece **bir kez**) | 900 ms sonra el sallar (Bölüm 9) ve yanında konuşma balonu çıkar, ifadesi `happy` olur. Balon 6 saniye sonra 250 ms'de solarak kaybolur, ifade `calm`'a döner |
| Kullanıcı ana sayfasında SMS koruması kapalıysa | `KulMood.sleepy` (`smsProtectionProvider`) |
| Aile ana sayfasında okunmamış uyarı varsa | `KulMood.alert` |
| Dokununca | 120 ms'de %90'a küçülüp geri büyür, ifade `happy` olur ve yazışma paneli açılır (`context.push('$basePath/kul')`). Panel kapanınca ifade önceki duruma döner |
| Sürüklenirken | %108 büyür ve süzülme durur |

- "Bir kez" bilgisi bellekteki statik bir bayrakta tutulur; uygulama yeniden başlatılınca Kül yine bir kez selam verir.
- `Motion.enabled(context)` yanlışsa el sallama, basılma ve yapışma animasyonu yapılmaz (konum doğrudan değişir); balon yine görünür.
- **Erişilebilirlik:** `Semantics(button: true, label: 'Kül'e sor')`; ekran okuyucuda dokunma sohbeti açar, sürükleme sunulmaz. Dokunma alanı en az 76×76 pikseldir.

### 2.3 Konuşma balonu

- Kül hangi taraftaysa ekranın ortasına doğru, Kül'ün göğüs hizasında çıkar; en fazla 220 piksel genişliktedir.
- Görünüm `KulBubble`'daki balonla aynıdır (kart rengi, köşeler 18; sivri köşe Kül'e bakan alt köşe). Yazı `bodyMedium` `w600`.
- Metin `kulBuddyGreeting` (`{selam}` ve `{ad}` `kulFillTemplate` ile doldurulur, ad `currentProfileProvider`'dan).
- Balona dokunmak da sohbeti açar. Kül sürüklenmeye başlayınca balon hemen kapanır.

---

## 3. Yönlendirme (`app_router.dart`)

| Route | Ekran | Not |
|---|---|---|
| `/home/kul` | `pageBuilder: KulSheetPage(key: state.pageKey, basePath: '/home')` | `/home` altında |
| `/home/kul/sesli` | `KulVoiceModeScreen(basePath: '/home')` | `/home/kul` altında, tam ekran |
| `/family/kul` | `pageBuilder: KulSheetPage(key: state.pageKey, basePath: '/family')` | `/family` altında |
| `/family/kul/sesli` | `KulVoiceModeScreen(basePath: '/family')` | `/family/kul` altında, tam ekran |
| `/admin/kul` | `AdminKulAnswersScreen` | `/admin` altında |
| `/admin/kul/:id` | `AdminKulAnswerEditScreen(id: state.pathParameters['id']!)` | `/admin/kul` altında. `id == 'new'` ekleme kipidir; böylece `/admin/kul/new` de bu route ile açılır (Modül 07'deki `/admin/brand/:id` ile aynı yapı) |

Rol koruması Modül 01'deki `resolveRedirect` ile sağlanır; değişiklik gerekmez.

---

## 4. Admin Ana Sayfası

`AdminHomeScreen`'deki `HomeNavGrid`'e **yedinci** kutu eklenir: başlık `Kül'ün cevapları`, alt yazı `adminKulAnswersProvider` verisiyle `{n} cevap` (yüklenirken `…`, hatada boş), ikon `Icons.chat_bubble_outline` (zemin `primaryContainer`, ikon `primary`) → `context.push('/admin/kul')`; dönünce sayı yenilenir. Yedi kutu olduğundan sonuncusu tam genişlikte durur (`HomeNavGrid` kuralı).

---

## 5. Admin: Kül'ün Cevapları (`/admin/kul`)

- **Sınıf:** `AdminKulAnswersScreen` (`ConsumerStatefulWidget`) · **Dosya:** `lib/screens/admin/admin_kul_answers_screen.dart` · **AppBar:** `Kül'ün cevapları`
- **FAB:** `FloatingActionButton.extended(icon: Icon(Icons.add), label: Text('Yeni cevap'))` → `await context.push('/admin/kul/new')`; dönünce `adminKulAnswersProvider` geçersiz kılınır.
- **Veri:** `adminKulAnswersProvider`; yükleniyor / hata / boş (`EmptyView(message: 'Henüz cevap yok.')`) Modül 07 kuralı. Liste `AdminRefreshList` içindedir (20 piksel kenar, 12 piksel aralık).

İçerik sırası:

1. **Soru dene kartı** (`Card`, 16 piksel): `SectionTitle('Soru dene')`; `Row`: `Expanded` `TextField` (`hintText: 'Kullanıcı nasıl sorardı?'`, `maxLength: 200`, sayaç gizli, `textInputAction: search`), 8 piksel, `FilledButton('Dene')` (alan boşken devre dışı). Dokununca eşleştirici, listedeki **etkin** cevaplar üzerinde çalışır (`rule.md` Bölüm 5); sonuç kartın altında `kulTryResultText(result)` (12 piksel üstte, `bodyMedium` `w700`). Eşleşme varsa sonuç satırına dokununca o cevabın düzenleme ekranı açılır.
2. **Kategori grupları:** cevaplar kategoriye göre gruplanır (sıra: `Dolandırıcılık`, `Uygulama`, `Sohbet`); her grubun başında `SectionTitle('{kategori etiketi} · {n}')`, ardından tek `Card` içinde satırlar (`Divider(height: 1)` ile):
   - `ListTile`: `leading` `KulMascot(mood, size: 36, showHalo: false)`; `title` başlık (tek satır `…`); `subtitle` `'{örnek sayısı} örnek · sıra {sort_order}'` + rol kısaltmaları (`Kullanıcı`, `Aile`) virgülle; pasifse `trailing` `StatusChip(label: 'Kapalı', tone: RiskLevel.medium)` (Modül 07 Kategoriler ile aynı), değilse `Icons.chevron_right`.
   - Dokununca `await context.push('/admin/kul/$id')`; dönünce liste yenilenir.

---

## 6. Admin: Cevap Ekle / Düzenle (`/admin/kul/new`, `/admin/kul/:id`)

- **Sınıf:** `AdminKulAnswerEditScreen` (`ConsumerStatefulWidget`), parametre `String id` · **Dosya:** `lib/screens/admin/admin_kul_answer_edit_screen.dart`. `id == 'new'` → ekleme kipi; değilse `int.tryParse(id)` ile düzenleme kipi.
- **AppBar:** ekleme kipinde `Yeni cevap`, düzenlemede `Cevabı düzenle`; düzenlemede `actions`: `IconButton(Icons.delete_outline, tooltip: 'Sil')` → onay penceresi (`rule.md` Bölüm 5) → `delete(id)`; başarıda SnackBar ve `context.pop()`.
- Düzenlemede `adminKulAnswerProvider(id)`: yükleniyor / hata Modül 07 kuralı; `id` sayıya çevrilemezse veya veri `null` ise `EmptyView(message: 'Cevap bulunamadı.')`. Form alanları veri ilk geldiğinde bir kez doldurulur.
- **Form** (`SingleChildScrollView`, 20 piksel, `Column` `stretch`, alanlar arası 12 piksel):
  1. `TextFormField` **Başlık** (`maxLength: 60`, `validator: Validators.kulTitle`, `helperText: 'Öneri çipinde görünür'`).
  2. `DropdownButtonFormField<KulCategory>` **Kategori** (etiketler `kulCategoryLabel`). Yeni cevapta varsayılan `uygulama`.
  3. `SectionTitle('Örnek sorular')` + `ListItemEditor(kind: ListItemKind.phrase, maxItems: 20, ...)`. Kaydetmede liste boşsa düzenleyicinin `errorText`'i `En az bir örnek soru ekle.` olur ve kayıt yapılmaz.
  4. `SectionTitle('Anahtar kelimeler')` + `ListItemEditor(kind: ListItemKind.keyword, maxItems: 20, ...)`; boş olabilir.
  5. `TextFormField` **Cevap** (`minLines: 4`, `maxLines: 8`, `maxLength: 600`, sayaç görünür, `validator: Validators.kulAnswer`, `helperText: kulAnswerHelper`, `helperMaxLines: 2`).
  6. **Kül'ün ifadesi:** `SectionTitle('Kül'ün ifadesi')` + `Wrap` (aralık 8): altı `ChoiceChip`, her birinde `avatar` olarak `KulMascot(mood, size: 24, showHalo: false)` ve `kulMoodLabel`. Seçili ifadenin önizlemesi altında: `KulBubble(mood, mascotSize: 56, text: <cevap alanındaki metin, yer tutucular 'Elif' ve şimdiki saatle doldurulmuş; boşsa '…'>)`.
  7. `DropdownButtonFormField<KulAction?>` **Düğme**: ilk seçenek `Yok`, ardından on eylem (`kulActionLabel`).
  8. **Kimler görsün:** iki `FilterChip` (`Kullanıcı`, `Aile üyesi`); hiçbiri seçili değilse kaydette kırmızı `En az bir rol seç.`
  9. `TextFormField` **Sıra** (`keyboardType: number`, `validator: Validators.kulSortOrder`, `helperText: 'Küçük sayı önce gelir. Sohbet cevapları 900 civarındadır.'`). Yeni cevapta `100`.
  10. `SwitchListTile` **Etkin** (yeni cevapta açık).
  11. 8 piksel, `LoadingButton('Kaydet')` → doğrulama → `save(input, id: id)`; başarıda `Cevap kaydedildi.`, `adminKulAnswersProvider` geçersiz kılınır ve `context.pop()`; hatada `errorMessage(error)`.

`ListItemEditor`'daki `hintText` seçimine `phrase` → `Yeni örnek soru` eklenir.

---

## 7. Sesli Mod (`/home/kul/sesli`, `/family/kul/sesli`)

- **Sınıf:** `KulVoiceModeScreen` (`ConsumerStatefulWidget`), parametre `String basePath` · **Dosya:** `lib/screens/kul/kul_voice_mode_screen.dart`. Halkalar `kul_voice_rings.dart`, ses dalgası `kul_sound_wave.dart` dosyasındadır.
- Yazışmayla **aynı** `kulChatProvider`'ı kullanır; döngü `KulVoiceModeController`'dadır (`logic.md` Bölüm 11), ekran yalnızca çizer.
- Aile üyesinde `MediaQuery.withClampedTextScaling(minScaleFactor: 1.15)`.

### 7.1 Görünüm

Tema ne olursa olsun koyu ve sade bir sahne:

- **Zemin:** dikey degrade `#1E1D1B` → `#2B2622`. Kül'ün arkasında 320 piksel çaplı, `primary` (`#E8784B`) `alpha: 0.18` renkli, yumuşak kenarlı radyal parıltı (ifade `alarm` iken `riskLevelColor(high)` tonunda). Durum çubuğu simgeleri açık renkli (`SystemUiOverlayStyle.light`).
- **Üst satır** (güvenli alan içinde, 16 piksel): sağda `IconButton(Icons.tune, tooltip: 'Kül'ün sesi')`, beyaz `alpha: 0.8` → **Kül'ün sesi** paneli (Bölüm 8).
- **Orta:** `KulMascot(size: 220, showHalo: false, mood: …, speaking: …)` ekranın dikeyde %38'inde; kısa ekranlarda 220 pikselden küçülür, alttaki düğmeler taşmaz. Arkasında **dinleme halkaları** (Bölüm 7.3).
- Kül'ün 28 piksel altında **durum yazısı**: 22 punto `w800`, beyaz; 200 ms `AnimatedSwitcher`.
- **Altyazı alanı** (durum yazısının 20 piksel altı, yatay 32 piksel, ortalanmış, en fazla ekranın %22'si yüksekliğinde, taşarsa üstten solarak kesilir):
  - Kullanıcının son söylediği: 15 punto, beyaz `alpha: 0.6`, en fazla 2 satır.
  - 8 piksel, Kül'ün son cevabı: 18 punto `w600`, beyaz, en fazla 5 satır.
  - Kül'ün son cevabında ekran düğmesi (`action`) varsa 12 piksel altında `FilledButton.tonalIcon` (`kulActionLabel`): dokununca sesli mod kapanır (`pop`) ve o ekran yazışma panelinin üstüne açılır (`context.push(path)`). Geri tuşu yazışmaya döner; `context.go` kullanılmaz, çünkü ana sayfa yığından düşer ve geri tuşu uygulamadan çıkar.
- **Alt kontrol satırı** (alttan 32 piksel, güvenli alan içinde): ortada 80×80 **mikrofon düğmesi**; solunda 56×56 **Yazışmaya dön** (`Icons.chat_bubble_outline`); sağında 56×56 **Sesli modu kapat** (`Icons.close`). Yan düğmeler beyaz `alpha: 0.12` dolgu, beyaz ikon; ikisi de sesli modu kapatıp yazışmaya döner.
- **Mikrofon düğmesi:** dinlerken `primary` dolgu ve beyaz `Icons.mic` (ipucu `Dinlemeyi durdur`); duraklatılmışken beyaz `alpha: 0.12` dolgu ve `Icons.mic_off` (ipucu `Dinlemeye başla`); Kül düşünürken veya konuşurken beyaz `alpha: 0.12` dolgu ve `Icons.mic`. İzin yokken dokunmak izin istemeyi yeniden dener.

### 7.2 Durumlar

| Durum | Durum yazısı | Kül | Halkalar / ses dalgası |
|---|---|---|---|
| `starting` | `Merhaba {ad}!` (ad yoksa `Merhaba!`) | `happy`, el sallar | yok |
| `listening` | `Seni dinliyorum…` | `calm` | Kül'ün arkasında üç halka; ses düzeyine göre büyür |
| `thinking` | `Düşünüyorum…` | `scan` | Halkalar yavaşça (1600 ms) dönerek soluklaşır |
| `speaking` | `Konuşuyorum…` | cevabın ifadesi, `speaking: true` | Kül'ün altında 5 çubuklu ses dalgası (her biri 120–260 ms rastgele yükselip alçalır) |
| `paused` | `Konuşmak için mikrofona dokun` | son ifade | yok |
| `noPermission` | `Sesli konuşmak için mikrofon izni gerekiyor` | `alert` | yok; altyazı yerine `FilledButton('İzin ver')` veya kalıcı retteyse `FilledButton('Ayarlara git')` → `PermissionService.openSettings()` |
| `unavailable` | `Bu telefonda ses tanıma yok, yazışmadan devam edebilirsin` | `sleepy` | yok |

`Motion.loopsEnabled` yanlışsa halkalar, dönme ve ses dalgası duruk çizilir (halkalar orta boyda sabit, dalga çubukları eşit).

### 7.3 Ses düzeyi ve halkalar

Ekran denetleyicideki `soundLevel` değerini (0–1) 120 ms ile yumuşatır. Üç halkanın çapı: Kül çapının `1.15 + 0.25 × düzey`, `1.35 + 0.35 × düzey`, `1.55 + 0.45 × düzey` katı; renk `primary`, saydamlık sırasıyla 0.35, 0.22, 0.12.

Türkçe ses yoksa ekranda bir kez SnackBar: `kulVoiceNoTts`.

---

## 8. Kül'ün Sesi Paneli (`KulVoiceSheet`)

- **Dosya:** `lib/screens/kul/kul_voice_sheet.dart`. Sesli moddaki `Icons.tune` düğmesi `showModalBottomSheet` ile açar. Panel ekran sayılmaz. Panel açıkken sesli moddaki dinleme duraklar, kapanınca sürer.
- Başlık `Kül'ün sesi` (`titleLarge` `w800`), altında `kulVoiceSubtitle` (`bodySmall`).
- **Ses listesi** (`turkishVoices()`; yüklenirken `LinearProgressIndicator`):
  - İlk satır `Telefonun varsayılan sesi` (`name: null`).
  - Ardından her ses için `RadioListTile`: başlık `Ses {n}` (1'den başlayarak), alt yazı sesin adı (`bodySmall`, tek satır `…`); `needsNetwork` ise sonuna ` · internet gerekir`. Sağda `IconButton(Icons.play_arrow_rounded, tooltip: 'Dinle')`: o ses ve paneldeki tonla `kulVoiceSample` cümlesini okur.
  - Seçilen ses hemen kaydedilir ve uygulanır.
  - Liste boşsa `kulVoiceNone` metni. (Android'in ses ayarı ekranını açmak yeni bir paket gerektirdiği için düğme yoktur.)
- **Ses tonu:** `Slider` (0,7–1,3, 12 adım), solunda `Kalın`, sağında `İnce`. Bırakılınca kaydedilir ve seçili sesle örnek cümle okunur.
- `Varsayılana dön` (`TextButton`): ses `null`, ton 0,95.

---

## 9. `KulMascot` Hareketleri

`KulMascot`'un (`lib/widgets/kul_mascot.dart`) iki parametresi vardır: `bool speaking = false`, `bool waving = false`, ayrıca isteğe bağlı `VoidCallback? onWaveEnd`.

| Hareket | Ne zaman | Ayrıntı |
|---|---|---|
| **Konuşma** | `speaking: true` | Gaga ikiye ayrılır: üst yarı üçgen (54,68)–(60,60)–(66,68), alt yarı üçgen (54,68)–(60,76)–(66,68). Alt yarı 160 ms'lik `repeat(reverse: true)` ile 0 → 4 birim aşağı iner. Aynı anda gövde 1.0 → 1.03 ölçeğinde nefes alır ((60, 108) noktası çevresinde). `speaking` yanlışa dönünce alt gaga 120 ms'de kapanır |
| **El sallama** | `waving: true` olduğu an | Sağ kanat, (96, 66) noktası çevresinde 0° → −28° → 0° arasında **iki kez** sallanır (toplam 900 ms, `Curves.easeInOut`). Bitince `onWaveEnd` çalışır. `waving` yeniden `true` yapılınca tekrar sallar |

- `Motion.loopsEnabled(context)` yanlışsa iki hareket de yapılmaz; Kül duruk çizilir (gaga kapalı).
- Denetleyiciler `dispose` edilir; `shouldRepaint` yeni değerleri de karşılaştırır.
- `Semantics` etiketi konuşurken `Kül konuşuyor` olur.

---

## 10. Ayarlar Ekranında Kül Bölümü

`SettingsScreen` (Modül 09, `lib/screens/account/settings_screen.dart`): yalnızca `user` ve `familyViewer` için, **Bildirimler** bölümünden sonra `SectionTitle('Kül')` ve `Card` içinde `SwitchListTile`: `title` `Akıllı cevaplar`, `subtitle` `settingsKulAiSubtitle`, değer ve kayıt `kulAiEnabledProvider`.
