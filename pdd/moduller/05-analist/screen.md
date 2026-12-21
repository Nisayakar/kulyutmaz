# Modül 05 – Analist: Ekranlar (screen.md)

Kullanıcı ekranları `lib/screens/appeal/`, analist ekranları `lib/screens/analyst/` klasöründedir. Genel arayüz kuralları `pdd/rule.md` Bölüm 6'da, renkler ve ortak parçalar `pdd/tasarim.md` dosyasındadır. Modül 04'teki `MaskedText`, `ScoreBadge`, `CampaignStatusChip` ve `formatPoints` kullanılır.

## 0. Ortak Parçalar

| Parça | Dosya | Görevi |
|---|---|---|
| `StatusChip` | `lib/widgets/status_chip.dart` | `String label` ve `RiskLevel tone` alır. Modül 04'teki `CampaignStatusChip` görünümünün aynısı (renk `riskLevelColor(context, tone)`). `CampaignStatusChip` bu widget'ı kullanacak şekilde değiştirilir; görünümü değişmez |
| `AppealStatusChip` | `lib/widgets/appeal_status_chip.dart` | `AppealStatus status`: `open` → `medium`, `accepted` → `low`, `rejected` → `high` tonuyla `StatusChip` |
| `SuggestionStatusChip` | `lib/widgets/suggestion_status_chip.dart` | `SuggestionStatus status`: `pending` → `medium`, `approved` → `low`, `rejected` → `high` tonuyla `StatusChip` |
| `SectionTitle` | `lib/widgets/section_title.dart` | `String text`: üstte 24, altta 8 piksel boşlukla `titleMedium` başlık |

---

## 1. Analiz Sonucu Ekranı Değişikliği (`/home/result/:id`)

Modül 04'teki ihbar bölümünün **hemen altına** eklenir (`record` = gösterilen kayıt):

- `canAppeal(record)` doğruysa: 8 piksel boşluk, ortalanmış `TextButton.icon` (`Icons.feedback_outlined`, `Yanlış alarm mı? İtiraz et`), `onPressed` → `context.push('/home/appeal/${record.id}')`.
- `record.appealedAt` doluysa: 16 piksel boşluk, `Card` içinde `ListTile`: `leading` `Icon(Icons.feedback_outlined)` (`riskLevelColor(context, RiskLevel.medium)`), `title` `İtiraz edildi`, `subtitle` `formatDateTime(appealedAt)`, `trailing` `Icons.chevron_right`, `onTap` → `context.push('/home/reports?tab=appeals')`.
- Diğer durumda hiçbir şey eklenmez.

İtiraz edilmiş kayıtta `canReport` yanlış olduğu için "İhbar Et" düğmesi de görünmez.

---

## 2. İtiraz Ekranı

- **Route:** `/home/appeal/:id` · **Sınıf:** `AppealScreen` (parametre `String id`) · **Dosya:** `lib/screens/appeal/appeal_screen.dart`
- **AppBar:** `İtiraz et`, geri butonu.
- **Veri:** `analysisRecordProvider(id)`; taslak `buildReportDraft(record)`.

### 2.1 Durumlar

| Durum | Gösterilen |
|---|---|
| Yükleniyor / Hata / Kayıt yok | Modül 04'teki ihbar önizleme ekranıyla aynı (`LoadingView`, `ErrorView`, `EmptyView` + `Bu analiz bulunamadı. Geçmiş temizlenmiş olabilir.`) |
| Kayıt zaten itiraz edilmiş | `EmptyView(message: 'Bu mesaja zaten itiraz ettin.', icon: Icons.feedback_outlined)` |
| Kayıt ihbar edilmiş | `EmptyView(message: 'İhbar ettiğin bir mesaja itiraz edemezsin.', icon: Icons.flag)` |
| Kayıt düşük riskli | `EmptyView(message: 'Düşük riskli mesajlar zaten güvenli kabul edilir.', icon: Icons.info_outline)` |

### 2.2 İçerik

`SingleChildScrollView` içinde `Form` (16 piksel kenar boşluğu):

1. `Bu mesajın dolandırıcılık olmadığını düşünüyorsan bir analist inceleyecek. Mesaj, kişisel bilgilerin gizlenerek gönderilir.` (`bodyMedium`, `onSurfaceVariant`)
2. 16 piksel boşluk, `Gönderilecek mesaj` (`titleMedium`), 8 piksel boşluk, `Card` (16 piksel iç boşluk) içinde `MaskedText(text: draft.maskedText)`.
3. 16 piksel boşluk, **İtiraz nedeni** alanı: `minLines: 3`, `maxLines: 6`, `maxLength: 500` (sayaç görünür), `hintText: 'Örn. Bu mesaj gerçekten okulumdan geldi, linki tanıyorum.'`, `helperText: 'Kişisel bilgi (telefon, IBAN, TC kimlik) yazma.'`, doğrulama `Validators.appealReason`. Gönderme sürerken devre dışı.
4. 24 piksel boşluk, `LoadingButton` (`İtirazı gönder`).

### 2.3 Gönderme

Modül 04'teki ihbar gönderimiyle aynı yapı (`ProviderScope.containerOf` ile geçersiz kılma, `ModalRoute.isCurrent` kontrolü, gönderme sürerken içeriğin sabit kalması):

1. Form doğrulanır.
2. `await ref.read(appealServiceProvider).submit(record, reason)`.
3. `analysisRecordProvider(id)`, `analysisHistoryProvider`, `myAppealsProvider` geçersiz kılınır.
4. SnackBar `İtirazın gönderildi. Bir analist inceleyecek.` ve `context.pop()`.

`AlreadyAppealedException`: 3. adımdaki provider'lar geçersiz kılınır, SnackBar `errorMessage(error)`, `context.pop()`. Diğer hatalar: SnackBar `errorMessage(error)`, ekranda kalınır.

---

## 3. İhbarlarım Ekranı Değişikliği (`/home/reports`)

- `MyReportsScreen` bir `DefaultTabController` (2 sekme) ile sarılır. Route'taki `tab` sorgu parametresi `appeals` ise ikinci sekmeyle açılır (`MyReportsScreen(initialTab: ...)`).
- **AppBar:** başlık `İhbarlarım` (değişmez), `bottom: TabBar` sekmeleri: `İhbarlar`, `İtirazlar`.
- **İhbarlar sekmesi:** Modül 04'teki içerik, değişmeden.
- **İtirazlar sekmesi** (`lib/screens/report/my_appeals_tab.dart`, `MyAppealsTab`), veri `myAppealsProvider`:
  - Yükleniyor `LoadingView`; hata `ErrorView` (`onRetry` → `ref.invalidate(myAppealsProvider)`); boş `EmptyView(message: 'Henüz itiraz göndermedin.', icon: Icons.feedback_outlined)`.
  - Veri: `RefreshIndicator` içinde liste. Her itiraz için `Card` içinde `ListTile`: `leading` `ScoreBadge(riskScore, riskLevel)`, `title` maskelenmiş metin (en fazla 2 satır, `…`), `subtitle` `formatDateTime(createdAt)`, `trailing` `AppealStatusChip(status)`, `onTap` → itiraz ayrıntısı.
- **İtiraz ayrıntısı** (`lib/screens/report/appeal_detail_sheet.dart`, `AppealDetailSheet`, alttan açılan panel, Modül 04'teki `ReportDetailSheet` ile aynı yapı):
  1. `Row`: `AppealStatusChip`, `Spacer`, `ScoreBadge`.
  2. 12 piksel boşluk, durum açıklaması (`bodyMedium`): `open` → `İtirazın bir analist tarafından inceleniyor.`; `accepted` → `İtirazın kabul edildi: mesaj güvenli bulundu.`; `rejected` → `İtirazın reddedildi: mesaj dolandırıcılık işaretleri taşıyor. Linke tıklama ve bilgi verme.`
  3. 16 piksel boşluk, `İtiraz nedeni` (`titleSmall`), 8 piksel boşluk, neden (`bodyMedium`).
  4. 16 piksel boşluk, `Gönderilen mesaj` (`titleSmall`), 8 piksel boşluk, `Card` içinde `MaskedText`.
  5. `resolutionNote` doluysa: 16 piksel boşluk, `Analist notu` (`titleSmall`), 8 piksel boşluk, not (`bodyMedium`).
  6. 8 piksel boşluk, `'İtiraz tarihi: ${formatDateTime(createdAt)}'` (`bodySmall`); `resolvedAt` doluysa altında `'Sonuçlanma: ${formatDateTime(resolvedAt)}'`.

Açıklama metni `lib/screens/report/report_messages.dart` dosyasına eklenen `String appealStatusExplanation(AppealStatus status)` fonksiyonundan gelir.

`UserHomeScreen`'deki İhbarlarım kartının alt yazısı `İhbarların, itirazların ve durumları` olur.

---

## 4. Analist Ana Sayfası (`/analyst`)

`AnalystHomeScreen`, `RoleHomeScaffold(title: 'Analist Paneli', children: [...])` ile üç kart verir. Hepsi `Card` içinde `ListTile`, `trailing` `Icons.chevron_right`:

| # | `leading` | `title` | `subtitle` | `onTap` |
|---|---|---|---|---|
| 1 | `IconBadge(icon: Icons.inbox_outlined)` | `İnceleme kuyruğu` | `pendingCampaignCountProvider`: `{n} kampanya bekliyor` / 0 ise `Bekleyen kampanya yok` | `/analyst/queue` |
| 2 | `IconBadge(icon: Icons.feedback_outlined)` | `İtirazlar` | `openAppealCountProvider`: `{n} açık itiraz` / 0 ise `Açık itiraz yok` | `/analyst/appeals` |
| 3 | `IconBadge(icon: Icons.verified_outlined)` | `Alan adı önerilerim` | `Önerdiğin güvenilir alan adları` | `/analyst/suggestions` |

Sayılar yüklenirken veya hatada `subtitle` gösterilmez. Analist bir alt ekrandan döndüğünde sayılar güncel olmalıdır: kararlar `invalidateAnalystData` ile sayıları da geçersiz kılar.

---

## 5. İnceleme Kuyruğu

- **Route:** `/analyst/queue` · **Sınıf:** `CampaignQueueScreen` · **Dosya:** `lib/screens/analyst/campaign_queue_screen.dart`
- **AppBar:** `İnceleme kuyruğu`.
- **Veri:** `campaignQueueProvider`.
- Yükleniyor `LoadingView`; hata `ErrorView` (`onRetry`); boş `EmptyView(message: 'Bekleyen kampanya yok.', icon: Icons.inbox_outlined)`.
- Veri: `RefreshIndicator` içinde liste. Her kampanya için `Card` içinde `ListTile`:
  - `leading`: `ScoreBadge(score: avgRiskScore.round(), level: RiskLevel.fromScore(avgRiskScore.round()))`
  - `title`: `sampleText` (en fazla 2 satır, `…`); `null` ise `Örnek metin yok`
  - `subtitle`: `'${uniqueReporterCount} kişi ihbar etti · ${primaryDomain ?? 'Link yok'}'`
  - `trailing`: `Icons.chevron_right`; `onTap` → `context.push('/analyst/campaign/${id}')`

---

## 6. Kampanya İncelemesi

- **Route:** `/analyst/campaign/:id` · **Sınıf:** `CampaignReviewScreen` (parametre `String id`) · **Dosya:** `lib/screens/analyst/campaign_review_screen.dart`
- **AppBar:** `Kampanya incelemesi`.
- **Veri:** `campaignDetailProvider(id)`. Yükleniyor, hata (`onRetry`), `null` → `EmptyView(message: 'Kampanya bulunamadı.', icon: Icons.search_off)`.
- **İçerik:** `ListView` (16 piksel kenar boşluğu):
  1. **Özet kartı** (`Card`, 16 piksel iç boşluk): `Row` (`CampaignStatusChip(status)`, `Spacer`, `ScoreBadge(avg)`), 12 piksel boşluk, ardından alt alta `bodyMedium` satırlar:
     - `Ortalama risk: {avg, tek ondalık}/100`
     - `{uniqueReporterCount} kişi ihbar etti ({reportCount} ihbar)`
     - `Alan adı: {primaryDomain}` (yoksa `Alan adı: –`)
     - `Marka: {brandName}` ve `Kategori: {categoryName}` (yalnızca doluysa)
     - `İlk görülme: {formatDateTime(firstSeenAt)}` · `Son görülme: {formatDateTime(lastSeenAt)}`
     - `verifiedBy` doluysa: `Karar: Topluluk` / `Karar: Analist`
  2. `SectionTitle('Örnek ihbarlar')`. Her `CampaignReport` için `Card` (16 piksel iç boşluk): `MaskedText`, 8 piksel boşluk, `Row` (`ScoreBadge`, 12 piksel, `Expanded` içinde kural adları ve puanları virgülle: `Taklit alan adı +40, Şüpheli uzantı +15`, `bodySmall`).
  3. `reviews` boş değilse `SectionTitle('Geçmiş kararlar')`; her karar için `ListTile` (`dense`): `title` `Dolandırıcılık` / `Güvenli`, `subtitle` not (varsa) ve `formatDateTime(createdAt)`.
  4. 24 piksel boşluk, karar düğmeleri `Row` (aralarında 12 piksel, ikisi de `Expanded`):
     - `FilledButton.icon` (`Icons.gpp_bad_outlined`, `Dolandırıcılık`)
     - `OutlinedButton.icon` (`Icons.verified_user_outlined`, `Güvenli`)
- **Karar:** düğmeye basılınca karar penceresi (Bölüm 8) açılır:
  - Dolandırıcılık: başlık `Dolandırıcılık olarak işaretle`, metin `Kampanya doğrulanmış dolandırıcılık olur ve ihbar edenlere bildirim gider.`
  - Güvenli: başlık `Güvenli olarak işaretle`, metin `Kampanya güvenli olur, topluluk ihbarlarıyla tekrar doğrulanmaz ve ihbar edenlere bildirim gider.`
  - Onaylanırsa `reviewCampaign(id, 'scam' | 'safe', note)`; işlem sürerken iki düğme de devre dışı ve veri yeniden yüklenirken yükleniyor göstergesi gösterilmez (`skipLoadingOnReload` işlem süresince `true`; İtiraz incelemesi ekranında da aynı). Başarıda `invalidateAnalystData`, SnackBar `Karar kaydedildi.`, ekran en üstteyse `context.pop()`. Hata: SnackBar `errorMessage(error)`.

---

## 7. İtirazlar ve İtiraz İncelemesi

### 7.1 İtirazlar

- **Route:** `/analyst/appeals` · **Sınıf:** `AppealQueueScreen` · **Dosya:** `lib/screens/analyst/appeal_queue_screen.dart`
- **AppBar:** `İtirazlar`. **Veri:** `openAppealsProvider`. Boş: `EmptyView(message: 'Açık itiraz yok.', icon: Icons.feedback_outlined)`.
- Her itiraz için `Card` içinde `ListTile`: `leading` `ScoreBadge`, `title` maskelenmiş metin (2 satır, `…`), `subtitle` `'Neden: {reason}'` (1 satır, `…`) ve altında `formatDateTime(createdAt)`, `onTap` → `/analyst/appeal/:id`.

### 7.2 İtiraz incelemesi

- **Route:** `/analyst/appeal/:id` · **Sınıf:** `AppealReviewScreen` · **Dosya:** `lib/screens/analyst/appeal_review_screen.dart`
- **AppBar:** `İtiraz incelemesi`. **Veri:** `staffAppealProvider(id)`; `null` → `EmptyView(message: 'İtiraz bulunamadı.', icon: Icons.search_off)`.
- **İçerik:** `ListView` (16 piksel kenar boşluğu):
  1. `Row`: `AppealStatusChip`, `Spacer`, `ScoreBadge`.
  2. `SectionTitle('İtiraz nedeni')`, `Card` (16 piksel iç boşluk) içinde neden (`bodyMedium`).
  3. `SectionTitle('Mesaj')`, `Card` içinde `MaskedText`.
  4. `SectionTitle('Bağlı kampanya')`: `campaignId` doluysa `Card` içinde `ListTile` (`title` `campaignDomain ?? 'Alan adı yok'`, `subtitle` `campaignBrandName` (varsa), `trailing` `CampaignStatusChip(campaignStatus)`, `onTap` → `/analyst/campaign/{campaignId}`); değilse `Bu mesaj daha önce ihbar edilmemiş.` (`bodyMedium`).
  5. Durum `open` ise 24 piksel boşluk ve `Row` (iki `Expanded`, aralarında 12 piksel): `FilledButton.icon` (`Icons.check`, `Kabul et`), `OutlinedButton.icon` (`Icons.close`, `Reddet`). Durum `open` değilse düğmeler yerine `resolutionNote` (varsa) `Analist notu` başlığıyla gösterilir.
- **Karar:**
  - Kabul et: başlık `İtirazı kabul et`, metin `Mesaj güvenli kabul edilir. Bağlı bir kampanya varsa o da güvenli olarak işaretlenir.`, alan adı önerisi `appeal.suggestedDomain` ile açık.
  - Reddet: başlık `İtirazı reddet`, metin `Mesajın dolandırıcılık işaretleri taşıdığı onaylanır. Kampanyanın durumu değişmez.`, alan adı önerisi yok.
  - Onaylanırsa `resolveAppeal(id, accept: ..., note: input.note, suggestDomain: input.suggestDomain)`. Başarıda `invalidateAnalystData`, SnackBar `İtiraz sonuçlandırıldı.`; öneri kaydedildiyse `İtiraz sonuçlandırıldı. Alan adı önerin admin onayına gönderildi.`; ekran en üstteyse `context.pop()`. Hata: SnackBar `errorMessage(error)`; `already_resolved` hatasında ayrıca `invalidateAnalystData` (ekran güncel durumu gösterir).

---

## 8. Karar Penceresi (`showDecisionDialog`)

`Future<DecisionInput?> showDecisionDialog(BuildContext context, {required String title, required String message, required String confirmLabel, String? suggestedDomain})` — `lib/screens/analyst/decision_dialog.dart`.

`AlertDialog` (içerik `SingleChildScrollView` + `Form`):
1. `message` (`bodyMedium`).
2. 16 piksel boşluk, **Not (isteğe bağlı)** alanı: `maxLength: 500`, `minLines: 1`, `maxLines: 4`.
3. `suggestedDomain` `null` değilse: `CheckboxListTile` (`Alan adını güvenilir olarak öner`, başlangıçta işaretsiz, `contentPadding: EdgeInsets.zero`); işaretliyken altında **Alan adı** alanı (`suggestedDomain` ile dolu, `keyboardType: TextInputType.url`, doğrulama `Validators.domain`).
4. Butonlar: `Vazgeç` (`TextButton`, `null` döner) ve `confirmLabel` (`FilledButton`; form geçerliyse `DecisionInput` döner).

`confirmLabel`: kampanya için `Onayla`, itiraz kabulünde `Kabul et`, reddinde `Reddet`.

---

## 9. Alan Adı Önerilerim

- **Route:** `/analyst/suggestions` · **Sınıf:** `MySuggestionsScreen` · **Dosya:** `lib/screens/analyst/my_suggestions_screen.dart`
- **AppBar:** `Alan adı önerilerim`. **Veri:** `mySuggestionsProvider`.
- Boş: `EmptyView(message: 'Henüz alan adı önermedin. Bir itirazı kabul ederken önerebilirsin.', icon: Icons.verified_outlined)`.
- Her öneri için `Card` içinde `ListTile`: `leading` `IconBadge(icon: Icons.language)`, `title` alan adı, `subtitle` `'{brandName ?? 'Marka yok'} · {formatDateTime(createdAt)}'`, `trailing` `SuggestionStatusChip(status)`.

---

## 10. Route'lar ve Metinler

`lib/core/router/app_router.dart` dosyasına eklenir: `/home/appeal/:id`, `/analyst/queue`, `/analyst/campaign/:id`, `/analyst/appeals`, `/analyst/appeal/:id`, `/analyst/suggestions`. `/home/reports` route'u `MyReportsScreen(initialTab: state.uri.queryParameters['tab'] == 'appeals' ? 1 : 0)` olur.

Bu dosyadaki, `logic.md` ve `rule.md` dosyalarındaki tüm sabit metinler `AppStrings` sınıfına eklenir. Sabit adları: `AppStrings.alreadyAppealed`, `AppStrings.alreadyResolved`, `AppStrings.notFound` ve `rule.md` Bölüm 5'teki diğer mesajlar; geri kalanlar açıklayıcı İngilizce adlarla.

`appeal_models_test.dart` dosyasına eklenir: `appealStatusExplanation` için üç durum.
