# Modül 10 – Kül'e Sor: Ekranlar (screen.md)

Kullanıcı ekranı `lib/screens/kul/`, admin ekranları `lib/screens/admin/` klasöründedir. Genel arayüz kuralları `pdd/rule.md` Bölüm 6'da, görünüm kuralları `pdd/tasarim-2/` dosyalarındadır (20 piksel kenar boşluğu, 12 piksel kart aralığı, Plus Jakarta Sans, Kül maskotu). Önceki adımlardan `KulMascot`, `KulBubble`, `PulseDot`, `RoundIconButton`, `HomeNavTile`, `HomeNavGrid`, `IconBadge`, `LoadingView`, `ErrorView`, `EmptyView`, `LoadingButton`, `showAppSnackBar`, `errorMessage`, `SectionTitle`, `AdminRefreshList` ve `ListItemEditor` kullanılır. Tüm metinler `AppStrings`'ten gelir (`rule.md` Bölüm 6).

---

## 1. Kül'e Sor (`/home/kul`, `/family/kul`)

> Kap ve başlık `ek-1-karakter-ve-ses.md` Bölüm 3 ile değişti: sohbet alttan açılan panelde, AppBar yerine panelin üstünde oturan büyük Kül ile gösterilir. İçerik ve davranış bu bölümdeki gibidir.

- **Sınıf:** `KulChatScreen` (`ConsumerStatefulWidget`), parametre `String basePath` · **Dosya:** `lib/screens/kul/kul_chat_screen.dart`
- `basePath` `/family` ise gövde `MediaQuery.withClampedTextScaling(minScaleFactor: 1.15, child: ...)` içindedir (`tasarim-2/03-diger-ekranlar.md` Bölüm 3.3 ile aynı).
- Alt menü **yoktur** (ekran üstte açılır, geri düğmesiyle kapanır).

### 1.1 AppBar

- `title`: `Row` → `KulMascot(mood: state.mood, size: 36, showHalo: false)`, 10 piksel, `Column` (sola hizalı): `Kül` (16 punto `w800`) ve altında küçük satır: Kül yazıyorsa `yazıyor…`, değilse `PulseDot(riskLevelColor(context, RiskLevel.low), 8)` + 6 piksel + `çevrimiçi` (12 punto `onSurfaceVariant`).
- `actions`: hoparlör düğmesi (`IconButton`): ikon ve ipucu `rule.md` Bölüm 4.2 madde 4'teki gibi; `kulVoiceEnabledProvider` yüklenirken devre dışı.

### 1.2 Gövde durumları

Ekran `kulAnswersProvider`'ı izler:

- **Yükleniyor:** `LoadingView`.
- **Hata** (önbellek de yok): `ErrorView` (`errorMessage(error)`, **Tekrar dene** → `ref.invalidate(kulAnswersProvider)`).
- **Veri:** ilk veride bir kez `kulChatProvider.notifier.start(answers: ..., firstName: ..., role: ...)` çağrılır (`firstName`: `currentProfileProvider` verisindeki `fullName`'in ilk kelimesi; profil yüklenemezse `null`; rol `roleStateProvider`). Liste boşsa sohbet yine açılır, Kül yalnızca karşılama mesajını ve "bilmiyorum" cevabını verir.

### 1.3 Yerleşim (veri gelince)

`Column`:

1. **Yazışma** (`Expanded`): `ListView.builder` (`reverse: true`, böylece yeni mesaj altta görünür ve liste kendiliğinden aşağı kayar), yatay 20, dikey 16 piksel, mesajlar arasında 12 piksel. Listenin en üstünde (en eski mesajın üstünde) gizlilik notu: ortalanmış, `Icons.lock_outline` (14) + 6 piksel + `kulPrivacyNote` (12 punto, `onSurfaceVariant`), altında 12 piksel.
2. **Öneri çipleri:** 44 piksel yüksekliğinde yatay `ListView` (yatay 20 piksel kenar, çipler arasında 8 piksel). Her çip `ActionChip` (köşe 999, zemin `surfaceContainerHigh`, kenarlık yok, yazı 13 punto `w700`) → `choose(answer)`. Kül yazarken veya dinleme sürerken çipler devre dışıdır. Çip yoksa satır gizlenir.
3. **Giriş çubuğu** (Bölüm 1.6), `SafeArea(top: false)` içinde.

### 1.4 Mesaj balonları

**Kül'ün balonu** (`KulMessageBubble`, `lib/screens/kul/kul_message_bubble.dart`):
- Mesajın `mood` değeriyle `KulBubble(mood, mascotSize: 40, text: ...)` görünümü. Balon en fazla ekran genişliğinin %78'i kadardır.
- `action` doluysa balonun altında, balonla aynı sol hizada (Kül'ün genişliği + 10 piksel içeride), 8 piksel boşlukla `FilledButton.tonalIcon(icon: Icon(Icons.arrow_forward), label: Text(kulActionLabel(action)))` → `context.push(kulActionPath(action, role)!)`.
- `choices` doluysa aynı hizada, 8 piksel boşlukla `Wrap` (aralık 8): her biri `OutlinedButton` (başlık) → `choose(answer)`.

**Kullanıcının balonu:** sağa hizalı, en fazla %78 genişlik; zemin `colorScheme.primary`, yazı `onPrimary` 15 punto `w600`; köşeler 18-18-4-18 (sağ alt sivri); iç boşluk yatay 14, dikey 12.

**Yazıyor göstergesi:** Kül'ün balonu yerine `KulMascot(scan, 40)` ve balon içinde üç nokta (8 piksel daireler, `onSurfaceVariant`); noktalar sırayla 150 ms arayla soluklaşıp belirginleşir (`Motion.enabled` yanlışsa sabit). `Semantics(label: AppStrings.kulTyping)`.

Yeni mesajlar `FadeSlideIn` ile gelir.

### 1.5 Ekranın üstündeki Kül

AppBar'daki Kül'ün ifadesi `state.mood` değeridir: karşılamada `happy`, eşleşen cevapta cevabın `mood`'u, "emin değilim"de `alert`, "bilmiyorum"da `calm`, Kül yazarken `scan`, dinleme sürerken `scan`.

### 1.6 Giriş çubuğu (`KulInputBar`, `lib/screens/kul/kul_input_bar.dart`)

Üstte `Divider(height: 1)`; içerik yatay 12, dikey 10 piksel; `Row(crossAxisAlignment: end)`:

1. **Mikrofon düğmesi:** 48×48 `IconButton` (`icon: Icons.mic_none`, `tooltip: kulMicTooltip`, zemin `surfaceContainerHigh`). Dinlerken zeminin rengi değişebilsin diye `RoundIconButton` kullanılmaz. Dinleme sürerken ikon `Icons.mic`, zemin `colorScheme.primary`, ikon `onPrimary`, ipucu `kulMicStopTooltip`; çevresinde `PulseDot` benzeri halka nabzı (56 piksel, `primary` `alpha: 0.25`). Kül yazarken devre dışı.
2. 8 piksel, `Expanded` → `TextField`: `maxLength: 200` (sayaç gizli), `minLines: 1`, `maxLines: 4`, `textInputAction: TextInputAction.send`, `onSubmitted` → gönder; ipucu dinlerken `kulListeningHint`, değilken `kulInputHint`; dolgu `surfaceContainerHigh`, kenarlık yok, köşe 24, iç boşluk yatay 16 dikey 12.
3. 8 piksel, **gönder düğmesi:** `IconButton.filled(icon: Icon(Icons.arrow_upward), tooltip: kulSendTooltip)`, 48×48. Alan boşsa (trim sonrası), Kül yazıyorsa veya dinleme sürüyorsa devre dışı.

**Gönderme:** metin `ask(text)`'e verilir, alan boşaltılır, klavye açık kalır.

**Sesli soru akışı** (`rule.md` Bölüm 4.1):
1. Dokununca `kulVoiceProvider.prepareMic()`. Sonuca göre SnackBar veya pencere (`denied` / `permanentlyDenied` → `AlertDialog`, **Ayarlara git** → `PermissionService.openSettings()` / `unavailable`).
2. `ready` ise: `stopSpeaking()`, alan boşaltılır, `_listening = true`, `listen(onResult: ..., onDone: ...)`. `onResult` alanın metnini günceller (imleç sona).
3. `onDone`: `_listening = false`; metin boş değilse gönderilir, boşsa `Seni duyamadım, bir daha dener misin?`.
4. Dinlerken düğmeye basılırsa `stopListening()` (sonrası `onDone` ile aynı).

**Ekrandan çıkış** (`dispose`) ve **cevaptaki düğmeyle başka ekrana geçiş:** `stopListening()` ve `stopSpeaking()`.

**Sesli cevap:** `kulVoiceEnabledProvider` değeri her değiştiğinde `setVoiceEnabled(value)` çağrılır (ilk değer dahil). `state.ttsUnavailable` `true` olunca SnackBar `Telefonunda Türkçe ses paketi yok, Kül yazıyla cevap verecek.` ve `acknowledgeTtsWarning()`.

---

## 2. Ana Sayfa Kartları

> `ek-1-karakter-ve-ses.md` Bölüm 2 ile **kaldırıldı**; yerine ana sayfada duran Kül (`KulBuddy`) gelir. Aşağıdaki metin geçmiş için bırakılmıştır.

`KulHomeCard` (`lib/screens/kul/kul_home_card.dart`), parametre `String basePath`:

- `Card` (köşe 24), içinde 16 piksel boşluklu `Row`: `KulMascot(mood: KulMood.happy, size: 56, showHalo: false)`, 12 piksel, `Expanded` `Column`: `kulHomeCardTitle` (`titleMedium` `w800`) ve `kulHomeCardSubtitle` (`bodySmall`, `onSurfaceVariant`); sağda `Icons.mic_none` taşıyan 40×40 `IconBadge` (zemin `primaryContainer`, ikon `primary`).
- Kartın tamamı dokunulabilir (`InkWell`, aynı köşe) → `context.push('$basePath/kul')`. `Semantics(button: true, label: 'Kül'e sor')`.

Yerleşim:
- `UserHomeScreen`: `children` listesinin **ilk** öğesi, **Son kontroller**'in üstü (`tasarim-2/02-kullanici-akisi.md` Bölüm 4.2).
- `FamilyHomeScreen`: `FeedHomeCard`'ın üstü.

---

## 3. Yönlendirme (`app_router.dart`)

| Route | Ekran | Not |
|---|---|---|
| `/home/kul` | `KulChatScreen(basePath: '/home')` | `/home` altında |
| `/family/kul` | `KulChatScreen(basePath: '/family')` | `/family` altında |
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
