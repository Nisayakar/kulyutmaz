# Modül 04 – İhbar ve Doğrulama: Ekranlar (screen.md)

Bu modülün ekranları `lib/screens/report/` klasöründedir. Genel arayüz kuralları `pdd/rule.md` Bölüm 6'da, renkler ve ortak tasarım parçaları (`riskLevelColor(context, level)`, `IconBadge`) `pdd/tasarim.md` dosyasındadır. Tüm route'lar `/home` altındadır ve yalnızca `user` rolü erişir (`authorization.md`).

## 0. Ortak Parçalar

| Parça | Dosya | Görevi |
|---|---|---|
| `CampaignStatusChip` | `lib/widgets/campaign_status_chip.dart` | `CampaignStatus status` alır. Görünümü Modül 02'deki `RiskLevelChip` ile aynıdır (`Container`, kenar yuvarlaklığı 16, iç boşluk yatayda 12 ve dikeyde 6 piksel, yazı `status.label`, `labelLarge`, kalın). Renk: `pending` → `riskLevelColor(context, RiskLevel.medium)`, `verified` → `riskLevelColor(context, RiskLevel.high)`, `safe` → `riskLevelColor(context, RiskLevel.low)`. Arka plan rengin `withValues(alpha: 0.12)` hali |
| `MaskedText` | `lib/widgets/masked_text.dart` | `String text` alır. `SelectableText.rich` ile gösterir. Metin `RegExp(r'\[(IBAN\|KART\|TCKN\|TELEFON\|İSİM)\]')` eşleşmelerinden bölünür (kodda düz `\|`); işaretler kalın, yazı rengi `colorScheme.onPrimaryContainer`, arka planı `colorScheme.primaryContainer` olan bir `TextSpan` ile, diğer parçalar normal `bodyMedium` ile yazılır |
| `reportOutcomeMessage` | `lib/screens/report/report_messages.dart` | `String reportOutcomeMessage(ReportOutcome outcome)`, Bölüm 3.3'teki tablo |
| `campaignStatusExplanation` | `lib/screens/report/report_messages.dart` | `String campaignStatusExplanation(CampaignStatus status, String? verifiedBy)`, Bölüm 4.2'deki tablo |

---

## 1. Kullanıcı Ana Sayfası (`/home`)

`UserHomeScreen`'deki kartların **sonuna** (Modül 03'teki "Son analizler" kartından sonra) dördüncü kart eklenir:

- **İhbarlarım kartı:** `Card` içinde `ListTile`: `leading` `IconBadge(icon: Icons.flag_outlined)`, `title` `İhbarlarım`, `subtitle` `Gönderdiğin ihbarlar ve durumları`, `trailing` `Icons.chevron_right`, `onTap` → `context.push('/home/reports')`.

Diğer kartlar ve bekleyen işlerin karşılanması (Modül 03) değişmez.

---

## 2. Analiz Sonucu Ekranı Değişikliği (`/home/result/:id`)

Modül 03'teki `AnalysisResultScreen` içeriğinde **özet kartından hemen sonra** 16 piksel boşluk ve aşağıdakilerden biri eklenir (`record` = gösterilen analiz kaydı):

- `canReport(record)` doğruysa:
  - Tam genişlikte `FilledButton.icon` (`Icons.flag_outlined`, `İhbar Et`), `onPressed` → `context.push('/home/report/${record.id}')`.
  - 8 piksel boşluk, `Mesaj, kişisel bilgilerin gizlenerek gönderilir. Göndermeden önce göreceksin.` (`bodySmall`, `onSurfaceVariant`, ortalanmış).
- `record.reportedAt` doluysa: `Card` içinde `ListTile`: `leading` `Icon(Icons.check_circle_outline)` (`riskLevelColor(context, RiskLevel.low)`), `title` `İhbar edildi`, `subtitle` `formatDateTime(reportedAt)`, `trailing` `Icons.chevron_right`, `onTap` → `context.push('/home/reports')`.
- Diğer durumda (düşük risk, ihbar edilmemiş) hiçbir şey eklenmez; 16 piksel boşluk da eklenmez.

Ekranın geri kalanı değişmez.

---

## 3. İhbar Önizleme Ekranı

- **Route:** `/home/report/:id` · **Sınıf:** `ReportPreviewScreen` (parametre `String id`, analiz kaydının `id` değeri) · **Dosya:** `lib/screens/report/report_preview_screen.dart`
- **AppBar:** `İhbar et`, geri butonu.
- **Veri:** `analysisRecordProvider(id)` (Modül 03). Taslak `buildReportDraft(record)` ile `build` içinde oluşturulur.

### 3.1 Durumlar

| Durum | Gösterilen |
|---|---|
| Yükleniyor | `LoadingView` |
| Hata | `ErrorView`, `onRetry` ile `ref.invalidate(analysisRecordProvider(id))` |
| Kayıt yok (`null`) | `EmptyView(message: 'Bu analiz bulunamadı. Geçmiş temizlenmiş olabilir.', icon: Icons.search_off)` |
| Kayıt zaten ihbar edilmiş | `EmptyView(message: 'Bu mesajı zaten ihbar ettin.', icon: Icons.flag)` |
| Kayıt düşük riskli | `EmptyView(message: 'Düşük riskli mesajlar ihbar edilemez.', icon: Icons.info_outline)` |

### 3.2 İçerik

`ListView` (16 piksel kenar boşluğu):

1. `Gönderilecek mesaj` (`titleMedium`), 8 piksel boşluk, `Card` (16 piksel iç boşluk) içinde `MaskedText(text: draft.maskedText)`.
2. 12 piksel boşluk:
   - `draft.maskedCount > 0` ise: `Row`: `Icon(Icons.shield_outlined)` (`riskLevelColor(context, RiskLevel.low)`), 8 piksel boşluk, `'${draft.maskedCount} kişisel bilgi gizlendi'` (`bodyMedium`). 8 piksel boşluk, `Wrap` (`spacing: 8`, `runSpacing: 8`) içinde `MaskType` sırasıyla, sayısı olan her tür için `Chip(label: Text('${type.label} · $count'))`.
   - Değilse: `Row`: `Icon(Icons.info_outline)`, 8 piksel boşluk, `Mesajda gizlenecek kişisel bilgi bulunamadı.` (`bodyMedium`).
3. 24 piksel boşluk, `Neler gönderilir?` (`titleMedium`), 8 piksel boşluk, `Card` içinde üç `ListTile` (`dense: true`):
   - `leading` `Icons.check`, `title` `Gönderilir: maskelenmiş mesaj, risk puanı ve tetiklenen kurallar.`
   - `leading` `Icons.block`, `title` `Gönderilmez: mesajı gönderen numara ve gizlenen kişisel bilgiler.`
   - `leading` `Icons.groups_outlined`, `title` `Aynı mesajı başka kullanıcılar da ihbar ederse dolandırıcılık topluluk tarafından doğrulanır.`
4. 24 piksel boşluk, `LoadingButton` (`Gönder`).

### 3.3 Gönderme

`ReportPreviewScreen` bir `ConsumerStatefulWidget`'tır ve gönderme süresince `LoadingButton`'ı yükleniyor durumunda tutar. "Gönder"e basılınca:

1. `ScaffoldMessenger` önceden alınır.
2. `outcome = await ref.read(reportServiceProvider).submit(record)`.
3. `analysisRecordProvider(id)`, `analysisHistoryProvider` ve `myReportsProvider` geçersiz kılınır (`ref.invalidate`).
4. SnackBar ile `reportOutcomeMessage(outcome)` gösterilir; `context.mounted` ise `context.pop()` (sonuç ekranına dönülür, orada "İhbar edildi" kartı görünür).

Hata olursa:
- `AlreadyReportedException`: 3. adımdaki provider'lar geçersiz kılınır, SnackBar ile `errorMessage(error)` gösterilir ve `context.pop()`.
- Diğer hatalar: SnackBar ile `errorMessage(error)`; ekranda kalınır, düğme tekrar etkin olur.

Ek kurallar:
- Provider'lar, ekran gönderme sırasında kapanmış olabileceği için `ref` ile değil `ProviderScope.containerOf(context, listen: false)` ile geçersiz kılınır.
- `context.pop()` yalnızca ekran hâlâ açıksa ve en üstteyse (`ModalRoute.of(context)?.isCurrent`) çağrılır. Kullanıcı gönderme sırasında geri döndüyse ihbar yine tamamlanır ama alttaki ekran kapatılmaz.
- Gönderme sürerken kayıt "ihbar edildi" olsa bile içerik değişmez; ekran kapanırken "Bu mesajı zaten ihbar ettin." görünümü bir an belirmez.

`reportOutcomeMessage` tablosu:

| Durum | Mesaj |
|---|---|
| `newlyVerified` | `İhbarın gönderildi. Bu kampanya artık doğrulanmış bir dolandırıcılık.` |
| `status` = `verified` (yeni değil) | `İhbarın gönderildi. Bu mesaj zaten doğrulanmış bir dolandırıcılık.` |
| `status` = `safe` | `İhbarın gönderildi. Bu mesaj daha önce incelenip güvenli bulunmuştu.` |
| `status` = `pending` | `İhbarın gönderildi. Teşekkürler!` |

---

## 4. İhbarlarım Ekranı

- **Route:** `/home/reports` · **Sınıf:** `MyReportsScreen` · **Dosya:** `lib/screens/report/my_reports_screen.dart`
- **AppBar:** `İhbarlarım`, geri butonu.
- **Veri:** `myReportsProvider`.

### 4.1 Durumlar ve içerik

| Durum | Gösterilen |
|---|---|
| Yükleniyor | `LoadingView` |
| Hata | `ErrorView`, mesaj `errorMessage(error)`, `onRetry` ile `ref.invalidate(myReportsProvider)`. "Tekrar dene"ye basılınca yükleniyor göstergesi görünür (`skipLoadingOnRefresh: false` hata durumunda) |
| Boş | `EmptyView(message: 'Henüz ihbar göndermedin. Riskli bir mesajın sonuç ekranından ihbar edebilirsin.', icon: Icons.flag_outlined)` |

Veri durumunda `RefreshIndicator` (aşağı çekince `ref.refresh(myReportsProvider.future)`, hatası yakalanır) içinde `ListView` (16 piksel kenar boşluğu). Her ihbar için `Card` içinde `ListTile`:

- `leading`: `ScoreBadge(score: riskScore, level: riskLevel)` (Modül 03)
- `title`: `maskedText`, en fazla 2 satır, taşan kısım `…`
- `subtitle`: `'${uniqueReporterCount} kişi ihbar etti · ${formatDateTime(createdAt)}'`
- `trailing`: `CampaignStatusChip(status: status)`
- `onTap`: ihbar ayrıntısı (Bölüm 4.2)

### 4.2 İhbar ayrıntısı

`showModalBottomSheet` (`isScrollControlled: true`, `showDragHandle: true`) içinde `ReportDetailSheet` (`lib/screens/report/report_detail_sheet.dart`, parametre `MyReport report`). Ayrı bir route değildir. `SafeArea` ve `SingleChildScrollView` (16 piksel kenar boşluğu) içinde:

1. `Row`: `CampaignStatusChip(status)`, `Spacer`, `ScoreBadge(score, level)`.
2. 12 piksel boşluk, `campaignStatusExplanation(status, verifiedBy)` (`bodyMedium`).
3. 16 piksel boşluk, `Gönderilen mesaj` (`titleSmall`), 8 piksel boşluk, `Card` (16 piksel iç boşluk) içinde `MaskedText(text: maskedText)`.
4. 16 piksel boşluk, `Tetiklenen kurallar` (`titleSmall`), 8 piksel boşluk. Her kural için `ListTile` (`dense: true`): `title` kural adı, `trailing` `formatPoints(points)` (`titleSmall`, kalın; pozitif `riskLevelColor(context, RiskLevel.high)`, negatif `riskLevelColor(context, RiskLevel.low)`). Liste boşsa `Kural bilgisi yok.` (`bodySmall`).
5. 8 piksel boşluk, `'İhbar tarihi: ${formatDateTime(createdAt)}'` (`bodySmall`).

`campaignStatusExplanation` tablosu:

| Durum | Metin |
|---|---|
| `pending` | `Bu kampanya henüz sonuçlanmadı. Yeterli sayıda farklı kullanıcı ihbar ettiğinde ya da bir analist incelediğinde sonuçlanacak.` |
| `verified`, `verifiedBy` = `analyst` | `Bu kampanya bir analist tarafından dolandırıcılık olarak doğrulandı.` |
| `verified`, diğer | `Bu kampanya, farklı kullanıcıların ihbarlarıyla dolandırıcılık olarak doğrulandı.` |
| `safe` | `Bu kampanya bir analist tarafından incelendi ve güvenli bulundu.` |

---

## 5. Route'lar ve Metinler

`lib/core/router/app_router.dart` dosyasına iki `GoRoute` eklenir: `/home/report/:id` (`state.pathParameters['id']!`) ve `/home/reports`.

Bu bölümdeki, `logic.md` ve `rule.md` dosyalarındaki tüm sabit metinler `AppStrings` sınıfına eklenir. Sabit adları İngilizce ve açıklayıcıdır (ör. `reportButton`, `reportPreviewTitle`, `myReportsTitle`, `reportSentPending`, `campaignPendingExplanation`). Şu adlar sabittir çünkü başka dosyalarda geçer: `AppStrings.alreadyReported` = `Bu mesajı zaten ihbar ettin.`, `AppStrings.reportRateLimited` = `Bugün çok fazla ihbar gönderdin. Yarın tekrar dene.`, `AppStrings.notAllowed` = `Bu işlem için yetkin yok.`

`report_models_test.dart` dosyasına eklenir: `reportOutcomeMessage` için Bölüm 3.3'teki dört satır, `campaignStatusExplanation` için Bölüm 4.2'deki dört satır.
