# Modül 03 – Analiz: Ekranlar (screen.md)

Bu modülün ekranları `lib/screens/analysis/` klasöründedir. Genel arayüz kuralları `pdd/rule.md` Bölüm 6'da, renkler ve ortak tasarım parçaları (`riskLevelColor(context, level)`, `IconBadge`, `HeroCard`) `pdd/tasarim.md` dosyasındadır. Bu modüldeki tüm risk renkleri `riskLevelColor(context, level)` ile alınır. Tüm route'lar `/home` altındadır ve yalnızca `user` rolü erişir (`authorization.md`).

## 0. Ortak Parçalar

| Parça | Dosya | Görevi |
|---|---|---|
| `String formatPoints(int points)` | `lib/core/utils/points_formatter.dart` | `0` ve pozitif → `+40`, negatif → `−30` (U+2212). Modül 02'deki "Tespit nasıl çalışır?" ekranı da bu fonksiyonu kullanacak şekilde değiştirilir |
| `ScoreBadge` | `lib/widgets/score_badge.dart` | `int score` ve `RiskLevel level` alır. `CircleAvatar` (yarıçap 22), arka plan `riskLevelColor(context, level).withValues(alpha: 0.12)`, ortada puan (`titleMedium`, kalın, seviye renginde) |
| `RuleHitTile` | `lib/widgets/rule_hit_tile.dart` | `RuleHit hit` alır. `Card` içinde `ListTile`: `title` kural adı; `subtitle` iki satır: açıklama ve `Bulunan: {evidence}`; `trailing` `formatPoints(points)` (`titleMedium`, kalın; pozitif `riskLevelColor(context, RiskLevel.high)`, negatif `riskLevelColor(context, RiskLevel.low)`) |
| `runAnalysisAndOpenResult` | `lib/screens/analysis/analysis_actions.dart` | Bölüm 5 |

---

## 1. Kullanıcı Ana Sayfası (`/home`)

### 1.1 `RoleHomeScaffold` değişikliği

`RoleHomeScaffold` isteğe bağlı `List<Widget> children` parametresi alır (varsayılan boş liste). Veri durumunda sıra şöyledir: karşılama kartı, `children` içindeki widget'lar (her birinden önce 16 piksel boşluk), 16 piksel boşluk, Modül 02'deki "Tespit nasıl çalışır?" kartı. Diğer rollerin ana sayfaları değişmez.

### 1.2 Kartlar

`UserHomeScreen`, `RoleHomeScaffold(title: 'Külyutmaz', children: [...])` ile şu üç kartı verir:

1. **Mesaj analizi kartı:** `Card` içinde `ListTile`: `leading` `IconBadge(icon: Icons.manage_search)`, `title` `Mesaj analiz et`, `subtitle` `Şüpheli bir mesajı yapıştır, risk puanını öğren`, `trailing` `Icons.chevron_right`, `onTap` → `context.push('/home/analyze')`.
2. **Otomatik SMS koruması kartı** (`lib/widgets/sms_protection_card.dart`, `SmsProtectionCard`): `Card` içinde `SwitchListTile`:
   - `secondary`: `IconBadge(icon: Icons.sms_outlined)`
   - `title`: `Otomatik SMS koruması`
   - `subtitle`: açıkken `Açık. Gelen SMS'ler cihazında analiz edilir.`, kapalıyken `Kapalı. Gelen SMS'ler analiz edilmez.`
   - `value`: `smsProtectionProvider` değeri. Yüklenirken veya işlem sürerken anahtar devre dışıdır.
   - Açılınca `enable()` çağrılır, sonucu Bölüm 1.4'teki gibi gösterilir. Kapatılınca `disable()` ve SnackBar `Otomatik SMS koruması kapatıldı.`
3. **Son analizler kartı:** `Card` içinde `ListTile`: `leading` `IconBadge(icon: Icons.history)`, `title` `Son analizler`, `subtitle` `analysisHistoryProvider` verisine göre `{n} analiz` ya da liste boşsa `Henüz analiz yok` (yüklenirken ve hatada `subtitle` gösterilmez), `trailing` `Icons.chevron_right`, `onTap` → `context.push('/home/history')`.

### 1.3 Bekleyen işlerin karşılanması

`UserHomeScreen` bir `ConsumerStatefulWidget` olur:

- İlk çizimden sonra (`addPostFrameCallback`) ve her değişiklikte iki provider kontrol edilir. Değişiklikler `ref.listen` ile değil, `initState` içinde `ProviderScope.containerOf(context, listen: false).listen(...)` ile dinlenir: Riverpod, üstünde başka bir ekran açık olan ekranın `ref.listen` dinleyicisini duraklatır; oysa sonuç ekranı açıkken gelen paylaşım veya bildirim dokunuşu da karşılanmalıdır. Abonelikler `dispose` içinde kapatılır:
  - `pendingSharedTextProvider`: değer varsa `take()` ile alınır ve `runAnalysisAndOpenResult(context, ref, text: ..., source: AnalysisSource.share)` çağrılır.
  - `pendingResultIdProvider`: değer varsa `take()` ile alınır ve `context.push('/home/result/$id')`.
- Aynı anda ikisi de varsa önce paylaşılan metin işlenir.

### 1.4 Otomatik koruma sonuçları

| `SmsProtectionOutcome` | Gösterilen |
|---|---|
| `enabled` | SnackBar: `Otomatik SMS koruması açıldı.` |
| `enabledWithoutNotifications` | SnackBar: `Koruma açıldı ama bildirim izni verilmedi. Riskli mesajlar yalnızca son analizlerde görünecek.` |
| `smsDenied` | SnackBar: `SMS izni verilmedi. Otomatik koruma için bu izin gerekli.` |
| `smsPermanentlyDenied` | `AlertDialog`: başlık `SMS izni gerekli`, metin `SMS izni daha önce reddedildi. Otomatik korumayı açmak için uygulama ayarlarından SMS iznini ver.`, butonlar `Vazgeç` (`TextButton`) ve `Ayarları aç` (`FilledButton`, `openSettings()`) |

---

## 2. Mesaj Analizi Ekranı

- **Route:** `/home/analyze` · **Sınıf:** `AnalyzeScreen` · **Dosya:** `lib/screens/analysis/analyze_screen.dart`
- **AppBar:** `Mesaj analizi`, geri butonu.
- **İçerik:** `SingleChildScrollView` içinde `Form` (16 piksel kenar boşluğu):
  1. `Şüpheli bulduğun SMS'i aşağıya yapıştır. Mesaj yalnızca cihazında incelenir.` (`bodyMedium`, `onSurfaceVariant`)
  2. 16 piksel boşluk, **Mesaj** alanı: `minLines: 6`, `maxLines: 12`, `maxLength: 2000` (sayaç görünür), `keyboardType: TextInputType.multiline`, `hintText: 'Mesajı buraya yapıştır'`, `alignLabelWithHint: true`, doğrulama `Validators.messageText`. İşlem sürerken devre dışı.
  3. Sağa hizalı `TextButton.icon` (`Icons.content_paste`, `Panodan yapıştır`): `Clipboard.getData(Clipboard.kTextPlain)`. Metin varsa alanın içeriği bu metinle değiştirilir (2000 karakterden uzunsa ilk 2000 karakter). Yoksa SnackBar `Panoda metin yok.`
  4. 16 piksel boşluk, `LoadingButton` (`Analiz et`): form doğrulanır, geçerliyse `runAnalysisAndOpenResult(..., source: AnalysisSource.manual)`.
- Sonuç ekranından geri dönüldüğünde alandaki metin durur.

---

## 3. Analiz Sonucu Ekranı

- **Route:** `/home/result/:id` · **Sınıf:** `AnalysisResultScreen` (parametre `String id`) · **Dosya:** `lib/screens/analysis/analysis_result_screen.dart`
- **AppBar:** `Analiz sonucu`, geri butonu.
- **Veri:** `analysisRecordProvider(id)`.
- **Durumlar:**
  - Yükleniyor: `LoadingView`
  - Hata: `ErrorView`, `onRetry` ile `ref.invalidate(analysisRecordProvider(id))`
  - Kayıt yok (`null`): `EmptyView(message: 'Bu analiz bulunamadı. Geçmiş temizlenmiş olabilir.', icon: Icons.search_off)`
- **İçerik:** `ListView` (16 piksel kenar boşluğu):
  1. **Özet kartı** (`Card`, 16 piksel iç boşluk, ortalanmış `Column`):
     - `RiskLevelChip(level: result.level)`
     - 12 piksel boşluk, `'${score}/100'` (`headlineLarge`, kalın, `riskLevelColor(context, level)`)
     - 8 piksel boşluk, seviyeye göre öneri metni (`bodyMedium`, ortalanmış):
       - `low`: `Bu mesajda belirgin bir dolandırıcılık işareti bulunmadı. Yine de tanımadığın linklere dikkat et.`
       - `medium`: `Bu mesaj bazı şüpheli işaretler taşıyor. Linke tıklamadan ve bilgi vermeden önce kurumu resmi kanallarından doğrula.`
       - `high`: `Bu mesaj büyük olasılıkla dolandırıcılık. Linke tıklama, bilgi verme ve ödeme yapma.`
     - 12 piksel boşluk, `'${source.label} · ${formatDateTime(analyzedAt)}'` (`bodySmall`)
  2. 24 piksel boşluk, `Neden bu sonuç?` (`titleMedium`), 8 piksel boşluk:
     - `hits` boşsa: `Card` içinde `ListTile` (`leading` `Icons.check_circle_outline`, `riskLevelColor(context, RiskLevel.low)`; `title` `Hiçbir kural tetiklenmedi.`)
     - Değilse her `RuleHit` için `RuleHitTile` (Modül 02'deki sırayla)
  3. `linkHosts` boş değilse: 24 piksel boşluk, `Mesajdaki alan adları` (`titleMedium`), 8 piksel boşluk, `Wrap` (aralık 8) içinde her alan adı için `Chip(label: Text(host))`.
  4. 24 piksel boşluk, `Mesaj` (`titleMedium`), 8 piksel boşluk, `Card` (16 piksel iç boşluk) içinde `SelectableText(text)`.
  5. 16 piksel boşluk, ortalanmış `'Kural seti sürümü: ${ruleSetVersion}'` (`bodySmall`).

---

## 4. Son Analizler Ekranı

- **Route:** `/home/history` · **Sınıf:** `AnalysisHistoryScreen` · **Dosya:** `lib/screens/analysis/analysis_history_screen.dart`
- **AppBar:** `Son analizler`, geri butonu. Liste boş değilse sağda `IconButton` (`Icons.delete_sweep_outlined`, ipucu `Geçmişi temizle`).
- **Veri:** `analysisHistoryProvider`.
- **Durumlar:**
  - Yükleniyor: `LoadingView`
  - Hata: `ErrorView`, `onRetry` ile `ref.invalidate(analysisHistoryProvider)`
  - Boş: `EmptyView(message: 'Henüz analiz yapmadın.', icon: Icons.history)`
- **İçerik:** `RefreshIndicator` (aşağı çekince `ref.refresh(analysisHistoryProvider.future)`, hatası yakalanır) içinde `ListView` (16 piksel kenar boşluğu). Her kayıt için `Card` içinde `ListTile`:
  - `leading`: `ScoreBadge(score, level)`
  - `title`: mesaj metni, en fazla 2 satır, taşan kısım `…` (`TextOverflow.ellipsis`)
  - `subtitle`: `'${level.label} · ${source.label} · ${formatDateTime(analyzedAt)}'`
  - `onTap`: `context.push('/home/result/${id}')`
- **Geçmişi temizle:** `AlertDialog`: başlık `Geçmişi temizle`, metin `Cihazındaki tüm analizler silinecek. Emin misin?`, butonlar `Vazgeç` ve `Temizle` (`FilledButton`). Onaylanırsa `store.clear()`, `ref.invalidate(analysisHistoryProvider)`, SnackBar `Geçmiş temizlendi.`

---

## 5. Ortak Analiz Eylemi

```dart
Future<void> runAnalysisAndOpenResult(
  BuildContext context,
  WidgetRef ref, {
  required String text,
  required AnalysisSource source,
})
```

1. `ScaffoldMessenger` önceden alınır.
2. `ruleSetProvider` hata durumundaysa (kural seti daha önce indirilemediyse) önce `ref.invalidate(ruleSetProvider)` ile yeniden denenir. Sonra `ruleSet = await ref.read(ruleSetProvider.future)`.
3. `record = await ref.read(analysisRunnerProvider).run(text: text, source: source, ruleSet: ruleSet)`.
4. `ref.invalidate(analysisHistoryProvider)`.
5. `context.mounted` ise `context.push('/home/result/${record.id}')`.
6. 2. veya 3. adımda hata olursa SnackBar ile `errorMessage(error)` gösterilir.

`AnalyzeScreen` bu fonksiyon çalışırken düğmeyi yükleniyor durumunda tutar.

---

## 6. Route'lar ve Metinler

`lib/core/router/app_router.dart` dosyasına üç `GoRoute` eklenir: `/home/analyze`, `/home/result/:id` (`state.pathParameters['id']!`), `/home/history`.

Bu bölümdeki ve `logic.md`'deki tüm sabit metinler `AppStrings` sınıfına eklenir. Sabit adları İngilizce ve açıklayıcıdır (ör. `analyzeTitle`, `verdictHigh`, `smsProtectionOn`, `emptyMessage`). `AppStrings.emptyMessage` = `Mesaj metni boş olamaz.`
