# Modül 08 – Aile: Ekranlar (screen.md)

Bu modülün ekranları `lib/screens/family/` klasöründedir. Genel arayüz kuralları `pdd/rule.md` Bölüm 6'da, renkler ve ortak parçalar `pdd/tasarim.md` dosyasındadır. Paylaşım için `shareServiceProvider` (`logic.md` Bölüm 4) kullanılır. Önceki modüllerden `IconBadge`, `LoadingView`, `ErrorView`, `EmptyView`, `LoadingButton`, `showAppSnackBar`, `errorMessage`, `formatDateTime`, `StatusChip` ve `SectionTitle` kullanılır.

Ortak parçalar `lib/screens/family/` içinde ayrı dosyalarda tutulabilir; davranışları aşağıdaki kurallara uyar.

Bütün liste ekranlarında ortak davranış (Modül 07 ile aynı):

- Yükleniyor → `LoadingView`; hata → `ErrorView` (`errorMessage(error)`, **Tekrar dene** → ilgili provider `invalidate`); veri → `RefreshIndicator` içinde `ListView` (`physics: const AlwaysScrollableScrollPhysics()`, 16 piksel kenar boşluğu, kartlar arasında 8 piksel).
- Bir yazma başarılı olunca `invalidateFamilyData(...)` çağrılır ve kısa bir `SnackBar` (`showAppSnackBar`) gösterilir. Hata olursa `SnackBar` ile `errorMessage(error)` gösterilir ve ekran yerinde kalır.
- Yazma sürerken ilgili düğmeler devre dışıdır (`LoadingButton` veya ekran durumundaki `_busy` değişkeni).
- Onay pencereleri `AlertDialog` ile açılır: başlık, açıklama, `Vazgeç` (`TextButton`) ve onay düğmesi (`FilledButton`).

---

## 1. Ana Sayfa Kartları

Kartların hepsi `Card` içinde `ListTile`'dır: `leading` `IconBadge`, `title`, `subtitle`, `trailing` `Icons.chevron_right`. Dokununca `await context.push(path)`; dönünce widget ekrandaysa kartın sayı provider'ı geçersiz kılınır.

### 1.1 Kullanıcı ana sayfası

`UserHomeScreen`'deki kartların **sonuna** (Modül 06'daki **Doğrulanmış dolandırıcılıklar** kartından sonra) `FamilyHomeCard` (`lib/screens/family/family_home_card.dart`) eklenir:

| Başlık | İkon | Alt yazı | Yol |
|---|---|---|---|
| `Ailem` | `Icons.family_restroom` | `familyMembersProvider` verisiyle `familyHomeSubtitle(list.length)`; yüklenirken ve hatada `familyHomeSubtitle(0)` | `/home/family` |

### 1.2 Aile ana sayfası

`FamilyHomeScreen`, `RoleHomeScaffold(title: 'Aile Ekranı', children: [...])` ile sırayla şu üç kartı verir:

| # | Kart | Başlık | İkon | Alt yazı | Yol |
|---|---|---|---|---|---|
| 1 | `FamilyAlertsHomeCard` | `Yakınlarından gelen uyarılar` | `Icons.notifications_active_outlined` | `unreadFamilyAlertCountProvider` verisiyle `familyAlertsSubtitle(n)`; yüklenirken ve hatada gösterilmez | `/family/alerts` |
| 2 | `FeedHomeCard(basePath: '/family')` | Modül 06'daki gibi | | | |
| 3 | `FamilyLinksCard` | `Bağlı olduğun yakınların` | `Icons.family_restroom` | `familyMembersProvider` verisiyle `familyLinksSubtitle(list)` (en fazla 2 satır, `…`); yüklenirken ve hatada gösterilmez | `/family/join` |

`FamilyAlertsHomeCard` ve `FamilyLinksCard` `lib/screens/family/` klasöründe ayrı dosyalardadır. 1 numaralı karttan dönünce `unreadFamilyAlertCountProvider`, 3 numaralı karttan dönünce `familyMembersProvider` geçersiz kılınır.

---

## 2. Ailem (`/home/family`)

- **Sınıf:** `FamilyScreen` (`ConsumerStatefulWidget`) · **Dosya:** `lib/screens/family/family_screen.dart` · **AppBar:** `Ailem`
- **Veri:** `familyMembersProvider` ve `familyInvitesProvider`. İkisinden biri yüklenirken `LoadingView`; biri hatalıysa `ErrorView` (**Tekrar dene** ikisini de geçersiz kılar). `RefreshIndicator` ikisini de yeniler.

İçerik (`ListView`, 16 piksel):

1. **Bilgi kartı** (`Card`, 16 piksel iç boşluk): `Davet kodu oluştur ve yakınına gönder. Yakının Külyutmaz'a kayıt olup kodu girince aile üyen olur. Doğrulanmış bir dolandırıcılığın ayrıntısından ona uyarı gönderebilirsin.` (`bodyMedium`).
2. `SectionTitle('Aile üyelerin ({n}/5)')` ve `Card`:
   - Her üye için `ListTile`: `leading` `IconBadge(icon: Icons.person_outline)`, `title` ad, `subtitle` `Eklenme: {formatDateTime(linkedAt)}`, `trailing` `IconButton(Icons.person_remove_outlined, tooltip: 'Çıkar')`.
   - **Çıkar:** onay penceresi (başlık `Aile üyesini çıkar`, metin `{ad} artık senin uyarılarını almayacak. Daha önce gönderdiğin uyarılar onda kalır.`, onay `Çıkar`) → `removeMember(linkId)`; başarıda `Aile üyesi çıkarıldı.`
   - Liste boşsa `ListTile(title: Text('Henüz aile üyen yok.'))`.
3. `SectionTitle('Davet kodların')` ve `Card`:
   - Her kod için `ListTile`: `title` kod (`titleMedium`, `letterSpacing: 2`), `subtitle` `inviteExpiryText(invite, DateTime.now())`, `trailing` `Row(mainAxisSize: MainAxisSize.min)`: süresi dolmamışsa `IconButton(Icons.share_outlined, tooltip: 'Paylaş')` ve `IconButton(Icons.copy, tooltip: 'Kopyala')`, ardından `IconButton(Icons.delete_outline, tooltip: 'Sil')`.
   - **Paylaş:** `ref.read(shareServiceProvider).shareText(inviteShareText(invite))` (`logic.md` Bölüm 4). Telefonun paylaşım menüsü açılır; başarı mesajı gösterilmez.
   - **Kopyala:** `Clipboard.setData(ClipboardData(text: invite.code))`; ardından `Kod kopyalandı: {code}`.
   - **Sil:** onay penceresi (başlık `Davet kodunu sil`, metin `{code} kodu artık kullanılamayacak.`, onay `Sil`) → `deleteInvite(id)`; başarıda `Davet kodu silindi.`
   - Liste boşsa `ListTile(title: Text('Geçerli davet kodun yok.'))`.
   - Kartın altında 16 piksel iç boşluklu `LoadingButton('Davet kodu oluştur')` → `createInvite()`; başarıda `Davet kodu oluşturuldu: {code}`. Üye sayısı 5 ise düğme devre dışıdır ve altında `En fazla 5 aile üyesi ekleyebilirsin.` (`bodySmall`) yazar.
4. 16 piksel, `Card` içinde `ListTile`: `leading` `IconBadge(icon: Icons.send_outlined)`, `title` `Gönderdiğim uyarılar`, `subtitle` `Yakınlarına gönderdiğin uyarılar ve okunma durumu`, `trailing` `Icons.chevron_right` → `context.push('/home/family/sent')`.
5. 8 piksel, `Card` içinde `ListTile`: `leading` `IconBadge(icon: Icons.key_outlined)`, `title` `Davet kodun mu var?`, `subtitle` `Bir yakının seni aile üyesi olarak eklemek istiyorsa kodunu buraya gir.`, `trailing` `Icons.chevron_right` → `context.push('/home/join-family')`.

---

## 3. Gönderdiğim Uyarılar (`/home/family/sent`)

- **Sınıf:** `SentFamilyAlertsScreen` · **Dosya:** `lib/screens/family/sent_family_alerts_screen.dart` · **AppBar:** `Gönderdiğim uyarılar` · **Veri:** `sentFamilyAlertsProvider`
- Boş: `EmptyView(message: 'Henüz uyarı göndermedin. Doğrulanmış bir dolandırıcılığın ayrıntısından gönderebilirsin.', icon: Icons.send_outlined)`.
- Her uyarı: `Card` içinde `ListTile`:
  - `title`: `recipientName ?? 'Bilinmeyen kişi'`
  - `subtitle` (`Column`, sola hizalı): `{brandName ?? 'Bilinmeyen kurum'} · {formatDateTime(createdAt)}`; `note` doluysa altında `"{note}"` (en fazla 2 satır, `…`).
  - `trailing`: okunduysa `StatusChip(label: 'Okundu', tone: RiskLevel.low)`, değilse `StatusChip(label: 'Okunmadı', tone: RiskLevel.medium)`.
  - Dokununca `context.push('/home/feed/${alert.campaignId}')`.

---

## 4. Davet Kodu Gir (`/home/join-family`, `/family/join`)

- **Sınıf:** `JoinFamilyScreen` (`ConsumerStatefulWidget`, parametre `String basePath`: `/home` veya `/family`) · **Dosya:** `lib/screens/family/join_family_screen.dart` · **AppBar:** `Davet kodu gir`
- `Form` içinde `SingleChildScrollView` (16 piksel) ve `Column` (`crossAxisAlignment: CrossAxisAlignment.stretch`):
  1. Açıklama (`bodyMedium`):
     - `/home`: `Yakının sana bir Külyutmaz davet kodu gönderdiyse buraya gir. Hesabın aile üyesi hesabına dönüşür: yakınının gönderdiği uyarıları ve doğrulanmış dolandırıcılıkları görürsün.`
     - `/family`: `Başka bir yakınının davet kodunu girerek ondan da uyarı alabilirsin.`
  2. 16 piksel, `TextFormField`: `labelText: 'Davet kodu'`, `hintText: 'ABCD2345'`, `textCapitalization: TextCapitalization.characters`, `autocorrect: false`, `enableSuggestions: false`, `maxLines: 1`, `maxLength` yok (davet metninin tamamı yapıştırılabilir), `validator: (v) => Validators.inviteCode(extractInviteCode(v ?? ''))`, `textInputAction: TextInputAction.done` (`onFieldSubmitted` göndermeyi başlatır).
  3. 24 piksel, `LoadingButton('Bağlan')`.
- **Bağlan:**
  1. Form doğrulanır.
  2. `basePath == '/home'` ise onay penceresi: başlık `Aile üyesi hesabına geç`, metin `Hesabın aile üyesi hesabına dönüşecek. Mesaj analizi, ihbar ve otomatik SMS koruması kapanır; son analizlerin bu telefondan silinir. Bu işlem uygulamadan geri alınamaz.`, onay `Devam et`. Vazgeçilirse hiçbir şey yapılmaz.
  3. `joinFamily(container, extractInviteCode(text))` çağrılır.
  4. Başarıda `{ownerName ?? 'Yakının'} ile bağlantı kuruldu.` gösterilir. `roleChanged` ise başka bir şey yapılmaz: yönlendirici kullanıcıyı `/family` ana sayfasına götürür. `roleChanged` değilse `context.pop()`.
  5. Hatada `SnackBar` ile `errorMessage(error)`; alan ve yazılan kod yerinde kalır.

---

## 5. Gelen Uyarılar (`/family/alerts`)

- **Sınıf:** `FamilyAlertsScreen` (`ConsumerStatefulWidget`) · **Dosya:** `lib/screens/family/family_alerts_screen.dart` · **AppBar:** `Gelen uyarılar` · **Veri:** `receivedFamilyAlertsProvider`
- Boş: `EmptyView(message: 'Henüz uyarı yok. Yakınların bir dolandırıcılık gördüğünde seni buradan uyarır.', icon: Icons.notifications_none)`.
- Her uyarı: `Card` içinde `ListTile`:
  - `leading`: `IconBadge(icon: Icons.gpp_bad_outlined)`
  - `title`: `{senderName ?? 'Bir yakının'} seni uyardı`; okunmadıysa kalın (`FontWeight.bold`).
  - `subtitle` (`Column`, sola hizalı): `brandName ?? 'Bilinmeyen kurum'` (`categoryName` doluysa sonuna ` · {categoryName}`); `note` doluysa `"{note}"` (en fazla 3 satır, `…`); `formatDateTime(createdAt)` (`bodySmall`).
  - `trailing`: okunmadıysa 10 piksellik dolu daire (`colorScheme.primary`), okunduysa yok.
  - **Dokununca:**
    1. Okunmadıysa `markAlertRead(id)` çağrılır; hata yakalanır ve gösterilmez. Ardından `receivedFamilyAlertsProvider` ve `unreadFamilyAlertCountProvider` geçersiz kılınır.
    2. `campaignVerified` ise `context.push('/family/feed/${alert.campaignId}')`; değilse `SnackBar`: `Bu kampanya artık doğrulanmış listede değil.`

---

## 6. Kampanya Ayrıntısı Değişikliği (`FeedDetailScreen`, Modül 06)

Modül 06 `screen.md` Bölüm 3.2'deki listede **Ne yapmalısın?** kartından sonra, liste sonundaki 16 piksel boşluktan önce eklenir:

- `final isUser = ref.watch(roleStateProvider).value?.role == AppRole.user;`
- `isUser` ise: 16 piksel boşluk ve tam genişlikte `FilledButton.icon(icon: Icon(Icons.family_restroom), label: Text('Ailemi uyar'))` → `showSendFamilyAlertSheet(context, campaignId: id)`.
- `isUser` değilse (aile üyesi) hiçbir şey eklenmez.

Ekranın geri kalanı değişmez.

---

## 7. Uyarı Gönderme Alt Sayfası

`lib/screens/family/send_family_alert_sheet.dart` dosyasında `Future<void> showSendFamilyAlertSheet(BuildContext context, {required String campaignId})` ve `SendFamilyAlertSheet` (`ConsumerStatefulWidget`).

- `showModalBottomSheet(isScrollControlled: true, showDragHandle: true)`. İçerik `SafeArea` ve klavye için alttan `MediaQuery.viewInsetsOf(context).bottom` boşluk; kaydırılabilir `Column` (16 piksel, `crossAxisAlignment: CrossAxisAlignment.stretch`):
  1. `Ailemi uyar` (`titleMedium`), 4 piksel, `Seçtiğin yakınlarına bu dolandırıcılık hakkında uyarı gider.` (`bodySmall`).
  2. 12 piksel, `familyMembersProvider`:
     - Yükleniyor: `LinearProgressIndicator`.
     - Hata: `errorMessage(error)` (`colorScheme.error`, `bodySmall`) ve `TextButton('Tekrar dene')` → `invalidate`.
     - Boş: `Henüz aile üyen yok. Önce Ailem ekranından bir yakınını ekle.` (`bodyMedium`), 12 piksel, `FilledButton.tonal('Ailem ekranına git')` → alt sayfa kapanır, ardından `context.push('/home/family')`.
     - Dolu: her üye için `CheckboxListTile` (`title` ad, `contentPadding: EdgeInsets.zero`). İlk veri geldiğinde **bir kez** tüm üyeler seçilir.
  3. Üye varsa: 8 piksel, `TextField` (`labelText: 'Not (isteğe bağlı)'`, `hintText: 'Bu mesaj sana da gelirse linke tıklama.'`, `minLines: 2`, `maxLines: 4`, `maxLength: 300`).
  4. 8 piksel, gönderim hatası varsa hata metni (`colorScheme.error`, `bodySmall`).
  5. 8 piksel, `LoadingButton('Uyarı gönder')`: hiç kişi seçili değilse devre dışı. Basınca `Validators.familyNote` kontrol edilir, ardından `sendAlert(campaignId: ..., recipientIds: seçili personId listesi, note: normalizeFamilyNote(not))`.
- Başarıda `invalidateFamilyData(...)`, alt sayfa kapanır ve açan ekranda `sendAlertResultMessage(result)` gösterilir.
- Hatada alt sayfa açık kalır ve hata metni 4. satırda gösterilir.

---

## 8. Route'lar ve Metinler

`lib/core/router/app_router.dart` dosyasına mevcut route'larla aynı biçimde eklenir:

| Route | Ekran |
|---|---|
| `/home/family` | `FamilyScreen()` |
| `/home/family/sent` | `SentFamilyAlertsScreen()` |
| `/home/join-family` | `JoinFamilyScreen(basePath: '/home')` |
| `/family/alerts` | `FamilyAlertsScreen()` |
| `/family/join` | `JoinFamilyScreen(basePath: '/family')` |

`resolveRedirect` değişmez: her rol yalnızca kendi ana yolunun alt yollarına girebildiği için `/home/...` yolları yalnızca `user`, `/family/...` yolları yalnızca `family_viewer` rolüne açıktır. Kod kabul edilip rol değişince `/home/join-family` artık izinli olmadığından kullanıcı kendiliğinden `/family`'ye yönlendirilir.

Bu dosyadaki, `logic.md` ve `rule.md` dosyalarındaki tüm sabit metinler `AppStrings` sınıfına açıklayıcı İngilizce adlarla eklenir.
