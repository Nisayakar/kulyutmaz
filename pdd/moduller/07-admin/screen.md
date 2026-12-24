# Modül 07 – Admin Paneli: Ekranlar (screen.md)

Bu modülün ekranları `lib/screens/admin/` klasöründedir. Genel arayüz kuralları `pdd/rule.md` Bölüm 6'da, renkler ve ortak parçalar `pdd/tasarim.md` dosyasındadır. Önceki modüllerden `IconBadge`, `LoadingView`, `ErrorView`, `EmptyView`, `LoadingButton`, `showAppSnackBar`, `formatDateTime`, `formatPoints`, `StatusChip`, `SectionTitle` ve `SuggestionStatusChip` kullanılır.

Ortak parçalar `lib/screens/admin/` içinde tek dosyalarda tutulabilir (yüklenme/hata görünümü, yenilenen liste, onay penceresi, yazma yardımcısı, resmi alan adı kartı); davranışları aşağıdaki kurallara uyar.

Bütün liste ekranlarında ortak davranış:

- Yükleniyor → `LoadingView`; hata → `ErrorView` (`errorMessage(error)`, **Tekrar dene** → ilgili provider `invalidate`); veri → `RefreshIndicator` içinde `ListView` (`physics: const AlwaysScrollableScrollPhysics()`, 16 piksel kenar boşluğu, kartlar arasında 8 piksel).
- Bir yazma başarılı olunca `invalidateAdminData(...)` çağrılır ve kısa bir `SnackBar` (`showAppSnackBar`) gösterilir. Hata olursa `SnackBar` ile `errorMessage(error)` gösterilir ve ekran yerinde kalır.
- Yazma sürerken ilgili düğmeler devre dışıdır (`LoadingButton` veya ekran durumundaki `_saving` değişkeni).
- Onay pencereleri `AlertDialog` ile açılır: başlık, açıklama, `Vazgeç` (`TextButton`) ve onay düğmesi (`FilledButton`).

---

## 1. Admin Ana Sayfası (`/admin`)

`AdminHomeScreen`, `RoleHomeScaffold(title: 'Admin Paneli', children: [...])` kullanır. Çocuklar sırayla altı `AdminNavCard`'dır (`lib/screens/admin/admin_nav_card.dart`): `Card` içinde `ListTile` (`leading` `IconBadge`, `title`, `subtitle`, `trailing` `Icons.chevron_right`). Dokununca `await context.push(path)`; dönünce widget ekrandaysa sayı provider'ları geçersiz kılınır.

| Başlık | İkon | Alt yazı | Yol |
|---|---|---|---|
| `Kullanıcılar` | `Icons.people_outline` | `adminUserCountProvider`: `{n} kullanıcı` | `/admin/users` |
| `Alan adı önerileri` | `Icons.verified_outlined` | `pendingSuggestionCountProvider`: `n > 0` → `{n} öneri bekliyor`; `0` → `Bekleyen öneri yok` | `/admin/suggestions` |
| `Tespit kuralları` | `Icons.rule` | `adminRuleSetVersionProvider`: `Kural seti sürümü {v}` | `/admin/rules` |
| `Markalar ve resmi alan adları` | `Icons.business_outlined` | `adminBrandsProvider`: `{n} marka` | `/admin/brands` |
| `Kategoriler` | `Icons.category_outlined` | `adminCategoriesProvider`: `{n} kategori` | `/admin/categories` |
| `Denetim kayıtları` | `Icons.history_edu_outlined` | `Admin işlemlerinin geçmişi` (sabit) | `/admin/audit` |

Sayı yüklenirken veya hatada alt yazı gösterilmez (`subtitle: null`). Kartların altında `RoleHomeScaffold`'un **Tespit nasıl çalışır?** kartı kalır.

---

## 2. Kullanıcılar (`/admin/users`)

- **Sınıf:** `AdminUsersScreen` (`ConsumerStatefulWidget`) · **AppBar:** `Kullanıcılar`
- `SafeArea` içinde `Column`:
  1. Arama kutusu (16 piksel kenar, altta 0): Modül 06'daki akış aramasıyla aynı yapı (`prefixIcon: Icons.search`, `hintText: 'Ad veya e-posta ara'`, `maxLength: 100`, sayaç gizli, temizle düğmesi, 400 ms zamanlayıcı) → `setQuery`.
  2. 8 piksel, yatay kaydırılan `ChoiceChip` satırı (16 piksel yatay iç boşluk, 8 piksel aralık): `Tümü` (`null`), `Kullanıcı` (`user`), `Analist` (`analyst`), `Admin` (`admin`), `Aile Üyesi` (`family_viewer`) → `setRole`.
  3. 8 piksel, `Expanded` içinde sonuç alanı (`adminUsersProvider`).
- Boş: filtre doluysa `EmptyView(message: 'Aramana uygun kullanıcı bulunamadı.', icon: Icons.search_off)`, değilse `EmptyView(message: 'Henüz kullanıcı yok.', icon: Icons.people_outline)`.
- Her kullanıcı: `Card` içinde `ListTile`: `leading` `IconBadge(icon: Icons.person_outline)`, `title` ad, `subtitle` iki satır (`email`; `cityName ?? 'Şehir yok'`), `trailing` `AdminUserStatusChip`: hesap askıdaysa `StatusChip(label: 'Askıda', tone: RiskLevel.high)`, değilse rol etiketi (`admin` → `RiskLevel.high`, `analyst` → `RiskLevel.medium`, diğer → `RiskLevel.low`). Dokununca `await context.push('/admin/user/${user.id}')`.
- Liste 50 kullanıcıysa en altta `İlk 50 kullanıcı gösteriliyor. Aramayı daraltabilirsin.` (`bodySmall`, ortalı).

---

## 3. Kullanıcı Ayrıntısı (`/admin/user/:id`)

- **Sınıf:** `AdminUserDetailScreen` (`ConsumerStatefulWidget`, parametre `String id`) · **AppBar:** `Kullanıcı ayrıntısı`
- **Veri:** `adminUserProvider(id)`; `null` → `EmptyView(message: 'Kullanıcı bulunamadı.', icon: Icons.search_off)`.
- `isSelf` = `id`, oturumdaki kullanıcının `id` değerine eşit.

İçerik (`ListView`, 16 piksel):

1. **Özet kartı** (`Card`, 16 piksel iç boşluk): ad (`titleLarge`), e-posta (`bodyMedium`), 8 piksel, `bodySmall` satırlar: `Şehir: {cityName ?? 'Şehir yok'}`, `Kayıt: {formatDateTime(createdAt)}`, `Rol atanma: {formatDateTime(assignedAt)}` (`assignedByName` doluysa sonuna ` · {assignedByName}`), `{reportCount} ihbar · {appealCount} itiraz`. Sağ üstte `AdminUserStatusChip`.
2. `SectionTitle('Rol')`:
   - `isSelf` → `Card` içinde `Kendi hesabının rolünü ve durumunu buradan değiştiremezsin.` (`bodyMedium`). Bölüm 3 ve 4'teki denetimler gösterilmez.
   - Rol `family_viewer` → `Card` içinde `Aile üyesi hesabının rolü aile bağlantısıyla belirlenir.`
   - Diğer → `SegmentedButton<AppRole>` (tam genişlik): `Kullanıcı`, `Analist`, `Admin`; seçili olan mevcut rol; `_saving` iken devre dışı. Farklı bir rol seçilince onay penceresi: başlık `Rolü değiştir`, metin `{ad} adlı kullanıcının rolü "{rol etiketi}" olacak. Kullanıcıya bildirim gönderilir.`, onay `Değiştir`. Onaylanırsa `setUserRole`; başarıda `Rol güncellendi.`
3. `SectionTitle('Hesap durumu')` (`isSelf` değilse): `Card` içinde `SwitchListTile`: `title` `Hesap etkin`, `subtitle` etkinse `Kullanıcı uygulamayı kullanabilir.`, askıdaysa `Hesap askıda. Kullanıcı hiçbir ekrana erişemez.`; `_saving` iken devre dışı. Değiştirilince onay penceresi:
   - Askıya alma: başlık `Hesabı askıya al`, metin `Kullanıcı uygulamaya giremez ve askıya alındı ekranını görür.`, onay `Askıya al`.
   - Etkinleştirme: başlık `Hesabı etkinleştir`, metin `Kullanıcı uygulamayı yeniden kullanabilir.`, onay `Etkinleştir`.
   Onaylanırsa `setUserActive`; başarıda `Hesap durumu güncellendi.`

---

## 4. Alan Adı Önerileri (`/admin/suggestions`)

- **Sınıf:** `AdminSuggestionsScreen` (`ConsumerStatefulWidget`) · **AppBar:** `Alan adı önerileri`, `bottom: TabBar` (`Bekleyen`, `Sonuçlanan`), `DefaultTabController(length: 2)`.
- Her sekme `adminSuggestionsProvider(pending)` listesidir. Boş: `Bekleyen öneri yok.` / `Sonuçlanan öneri yok.` (`Icons.inbox_outlined`).
- Her öneri `Card` (16 piksel iç boşluk), `Column` sola hizalı:
  1. `Row`: `Icon(Icons.language)`, 12 piksel, `Expanded` içinde alan adı (`titleMedium`); sonuçlanan sekmede sağda `SuggestionStatusChip(status)`.
  2. 8 piksel, `bodySmall`: `Öneren: {suggestedByName ?? 'Bilinmiyor'} · {formatDateTime(createdAt)}`, `Marka: {brandName ?? 'Marka yok'}`; sonuçlananda `reviewedAt` doluysa `Karar: {formatDateTime(reviewedAt)}`.
  3. Bekleyen sekmede 12 piksel ve sağa hizalı `Row`: `TextButton('Reddet')`, 8 piksel, `FilledButton('Onayla')`. Herhangi bir öneri için işlem sürerken (`_busyId != null`) tüm kartlarda ikisi de devre dışı (`rule.md` Bölüm 3).
- **Onayla:** `ApproveSuggestionDialog` (`lib/screens/admin/approve_suggestion_dialog.dart`) açılır ve seçilen marka `id`'sini döndürür:
  - Başlık `Öneriyi onayla`, metin `{domain} seçilen markanın resmi alan adı olarak eklenir ve kural seti güncellenir.`
  - `DropdownButtonFormField<int>` (`labelText: 'Marka'`): `adminBrandsProvider` içindeki **etkin** markalar ada göre; başlangıç değeri önerinin `brandId` değeri (listede varsa). Markalar yüklenirken `LinearProgressIndicator`, hatada `errorMessage`.
  - Altında `bodySmall`: `Marka listede yoksa önce Markalar ekranından ekle.`
  - `Vazgeç` ve `Onayla` (marka seçilmeden devre dışı).
  - Dönen değer `null` değilse `reviewSuggestion(id, approve: true, brandId: ...)`; başarıda `Öneri onaylandı. Kullanıcılar yeni kuralları uygulamayı açınca alır.`
- **Reddet:** onay penceresi: başlık `Öneriyi reddet`, metin `{domain} resmi alan adı olarak eklenmeyecek. Öneren analiste bildirim gönderilir.`, onay `Reddet`; başarıda `Öneri reddedildi.`

---

## 5. Tespit Kuralları (`/admin/rules`)

- **Sınıf:** `AdminRulesScreen` · **AppBar:** `Tespit kuralları` · **Veri:** `adminRulesProvider`
- Listenin ilk öğesi bilgi kartı: `Card` içinde `ListTile` (`leading` `Icon(Icons.info_outline)`), metin `Kural değişiklikleri kural seti sürümünü artırır. Kullanıcılar yeni kuralları uygulamayı açınca alır.` (`bodySmall`).
- Her kural: `Card` içinde `ListTile`: `title` ad, `subtitle` kod (`bodySmall`), `trailing` `Row(mainAxisSize: MainAxisSize.min)`: kural kapalıysa `StatusChip(label: 'Kapalı', tone: RiskLevel.medium)` ve 8 piksel; `formatPoints(weight)` (`titleMedium`, kalın; pozitif `riskLevelColor(context, RiskLevel.high)`, negatif `riskLevelColor(context, RiskLevel.low)`, `0` varsayılan metin rengi). Dokununca `await context.push('/admin/rule/${rule.id}')`.

---

## 6. Kural Düzenle (`/admin/rule/:id`)

- **Sınıf:** `AdminRuleEditScreen` (`ConsumerStatefulWidget`, parametre `String id`) · **AppBar:** `Kural düzenle`
- `id` sayıya çevrilemezse veya veri `null` ise `EmptyView(message: 'Kural bulunamadı.', icon: Icons.search_off)`.
- Form alanları veri ilk geldiğinde **bir kez** doldurulur (sonraki yenilemeler kullanıcının yazdıklarını silmez).
- `Form` içinde `SingleChildScrollView` (16 piksel) ve `Column` (`crossAxisAlignment: CrossAxisAlignment.stretch`). `ListView` kullanılmaz: ekran dışına kayan alanlar ağaçtan çıkar ve doğrulanmaz.
  1. `Kod: {code}` (`bodySmall`, `onSurfaceVariant`).
  2. 16 piksel, `TextFormField` `Kural adı` (`Validators.ruleName`, `maxLength: 60`).
  3. 16 piksel, `TextFormField` `Açıklama` (`minLines: 2`, `maxLines: 4`, `maxLength: 300`, `Validators.ruleDescription`).
  4. 16 piksel, `TextFormField` `Puan` (`keyboardType: TextInputType.numberWithOptions(signed: true)`, `helperText: '−100 ile 100 arası'`, `Validators.ruleWeight`).
  5. 8 piksel, `SwitchListTile` `Etkin` (`subtitle`: `Kapalı kurallar tespitte kullanılmaz.`).
  6. `editableParameterKeys(parameters)` içindeki her anahtar için `SectionTitle(parameterLabel(key))` ve `ListItemEditor` (Bölüm 10), tür `listItemKindForKey(key)`, `maxItems: 200`.
  7. 24 piksel, `LoadingButton('Kaydet')`: form geçerliyse `updateRule(id, RuleInput(...))`; başarıda `Kaydedildi. Kullanıcılar yeni kuralları uygulamayı açınca alır.` Ekran açık kalır.

---

## 7. Markalar (`/admin/brands`)

- **Sınıf:** `AdminBrandsScreen` · **AppBar:** `Markalar` · **Veri:** `adminBrandsProvider`
- `floatingActionButton`: `FloatingActionButton.extended` (`Icons.add`, `Marka ekle`) → `await context.push('/admin/brand/new')`. Liste altında FAB'ın kartları kapatmaması için 80 piksel boşluk.
- Boş: `EmptyView(message: 'Henüz marka yok.', icon: Icons.business_outlined)`.
- Her marka: `Card` içinde `ListTile`: `title` ad, `subtitle` iki satır (`{categoryName ?? 'Kategori yok'} · {domains.length} resmi alan adı`; `Anahtar kelimeler: {keywords.join(', ')}` tek satır `…`), `trailing` marka kapalıysa `StatusChip(label: 'Kapalı', tone: RiskLevel.medium)`, değilse `Icons.chevron_right`. Dokununca `await context.push('/admin/brand/${brand.id}')`.

---

## 8. Marka Ekle / Düzenle (`/admin/brand/:id`)

- **Sınıf:** `AdminBrandEditScreen` (`ConsumerStatefulWidget`, parametre `String id`). `id == 'new'` → ekleme kipi; değilse `int.tryParse(id)` ile düzenleme kipi (çevrilemezse veya veri `null` ise `EmptyView(message: 'Marka bulunamadı.', icon: Icons.search_off)`).
- **AppBar:** ekleme `Marka ekle`, düzenleme `Marka düzenle`.
- Form alanları veri ilk geldiğinde bir kez doldurulur. `Form` içinde `SingleChildScrollView` (16 piksel) ve `Column` (`crossAxisAlignment: CrossAxisAlignment.stretch`); `ListView` kullanılmaz (Bölüm 6).
  1. `TextFormField` `Marka adı` (`Validators.brandName`, `maxLength: 60`).
  2. 16 piksel, `DropdownButtonFormField<int>` `Kategori`: `adminCategoriesProvider` içindeki etkin kategoriler ve (düzenlemede) markanın mevcut kategorisi; ada göre. Seçim zorunlu (`Bir kategori seç.`). Kategoriler yüklenirken `LinearProgressIndicator`.
  3. `SectionTitle('Anahtar kelimeler')`, `bodySmall` açıklama `Mesajda ve linkte bu markayı tanımak için kullanılır.`, 8 piksel, `ListItemEditor` (tür `keyword`, `maxItems: 20`). Kaydetmede liste boşsa düzenleyicinin altında `En az bir anahtar kelime ekle.` gösterilir ve kayıt yapılmaz.
  4. 8 piksel, `SwitchListTile` `Etkin` (`subtitle`: `Kapalı markalar tespitte kullanılmaz.`).
  5. 24 piksel, `LoadingButton('Kaydet')`:
     - Ekleme: `createBrand(...)`; başarıda `Marka eklendi.` ve `context.replace('/admin/brand/$newId')` (resmi alan adları eklenebilsin diye düzenleme kipine geçer).
     - Düzenleme: `updateBrand(...)`; başarıda `Kaydedildi. Kullanıcılar yeni kuralları uygulamayı açınca alır.`
  6. Yalnızca düzenleme kipinde: `SectionTitle('Resmi alan adları')` ve `Card`:
     - Her alan adı için `ListTile`: `leading` `Icon(Icons.verified_outlined)` (`riskLevelColor(context, RiskLevel.low)`), `title` alan adı, `trailing` `IconButton(Icons.delete_outline, tooltip: 'Sil')` → onay penceresi (başlık `Alan adını sil`, metin `{domain} artık resmi alan adı sayılmayacak.`, onay `Sil`) → `deleteBrandDomain`; başarıda `Alan adı silindi.`
     - Liste boşsa `ListTile(title: Text('Henüz resmi alan adı yok.'))`.
     - En altta 16 piksel iç boşluklu `Row`: `Expanded` içinde `TextField` (`labelText: 'Alan adı ekle'`, `hintText: 'ornek.gov.tr'`, `keyboardType: TextInputType.url`, otomatik düzeltme kapalı), 8 piksel, `FilledButton.tonal('Ekle')`. Basınca metin `trim().toLowerCase()` ile küçültülür (Türkçe kural kullanılmaz; `INONU.EDU.TR` → `inonu.edu.tr`) ve `Validators.domain` ile doğrulanır; hata metni alanın `errorText`'inde gösterilir. Geçerliyse `addBrandDomain`; başarıda alan temizlenir ve `Alan adı eklendi.`

---

## 9. Kategoriler (`/admin/categories`)

- **Sınıf:** `AdminCategoriesScreen` · **AppBar:** `Kategoriler` · **Veri:** `adminCategoriesProvider`
- `floatingActionButton`: `FloatingActionButton.extended` (`Icons.add`, `Kategori ekle`) → `CategoryDialog` (ekleme). Liste altında 80 piksel boşluk.
- Liste başında `bodySmall` not: `Kategoriler silinmez; kullanılmayan kategoriyi kapatabilirsin.`
- Her kategori: `Card` içinde `ListTile`: `title` ad, `subtitle` açıklama (yoksa gösterilmez, en fazla 2 satır), `trailing` kapalıysa `StatusChip(label: 'Kapalı', tone: RiskLevel.medium)`, değilse `Icons.edit_outlined`. Dokununca `CategoryDialog` (düzenleme).
- **`CategoryDialog`** (`lib/screens/admin/category_dialog.dart`, `ConsumerStatefulWidget`, isteğe bağlı `AdminCategory? category`): `AlertDialog`, başlık `Kategori ekle` / `Kategori düzenle`; `Form` içinde `TextFormField` `Kategori adı` (`Validators.categoryName`), 12 piksel, `TextFormField` `Açıklama (isteğe bağlı)` (`maxLines: 3`, `maxLength: 200`, `Validators.categoryDescription`), `SwitchListTile` `Etkin` (`contentPadding: EdgeInsets.zero`). Düğmeler: `Vazgeç`, `Kaydet` (kayıt sürerken içinde 20 piksel `CircularProgressIndicator`, ikisi de devre dışı). Başarıda pencere `true` ile kapanır ve ekran `Kategori kaydedildi.` gösterir; hatada pencere açık kalır ve hata metni pencerede kırmızı (`colorScheme.error`) `bodySmall` olarak gösterilir.

---

## 10. Liste Düzenleyici (`lib/screens/admin/list_item_editor.dart`)

`ListItemEditor` (`StatefulWidget`): `List<String> items`, `ListItemKind kind`, `int maxItems`, `ValueChanged<List<String>> onChanged`, isteğe bağlı `String? errorText` alır.

- `Wrap` (8 piksel aralık): her öğe için `InputChip(label: Text(item), onDeleted: ...)` (silme ipucu `Kaldır`). Silince `onChanged(yeni liste)`.
- 8 piksel, `Row`: `Expanded` içinde `TextField` (`hintText`: tür `keyword` → `Yeni anahtar kelime`, `domain` → `Yeni alan adı`, `tld` → `Yeni uzantı`; `textInputAction: TextInputAction.done`; `onSubmitted` ekler), 8 piksel, `IconButton.filledTonal(Icons.add, tooltip: 'Ekle')`.
- Ekleme `addListItem(items, text, kind, maxItems: maxItems)` ile yapılır; hata varsa `TextField`'ın `errorText`'inde gösterilir, yoksa alan temizlenir ve `onChanged` çağrılır.
- `errorText` parametresi doluysa (ör. `En az bir anahtar kelime ekle.`) satırın altında `colorScheme.error` renginde `bodySmall` gösterilir.
- Öğe yoksa `Wrap` yerine `Henüz öğe yok.` (`bodySmall`).

---

## 11. Denetim Kayıtları (`/admin/audit`)

- **Sınıf:** `AdminAuditScreen` · **AppBar:** `Denetim kayıtları` · **Veri:** `adminAuditLogsProvider`, `adminRoleNamesProvider`
- `Column`: 8 piksel, yatay kaydırılan `ChoiceChip` satırı (16 piksel yatay): `Tümü` (`null`), ardından `auditTableLabel` ile `user_roles`, `detection_rules`, `brands`, `brand_domains`, `categories`, `trusted_domain_suggestions` → `setTable`. 8 piksel, `Expanded` içinde liste.
- Boş: `EmptyView(message: 'Kayıt yok.', icon: Icons.history_edu_outlined)`.
- Her kayıt: `Card` içinde `ListTile`: `leading` işlem ikonu (`insert` → `Icons.add_circle_outline`, `update` → `Icons.edit_outlined`, `delete` → `Icons.delete_outline`), `title` `'{auditTableLabel(targetTable)} · {auditActionLabel(action)}'`, `subtitle` `'{actorName ?? 'Sistem'} · {formatDateTime(createdAt)}'`. Dokununca `AuditDetailSheet`.
- Liste 100 kayıtsa en altta `Son 100 kayıt gösteriliyor.` (`bodySmall`, ortalı).
- **`AuditDetailSheet`** (`lib/screens/admin/audit_detail_sheet.dart`): `showModalBottomSheet(isScrollControlled: true, showDragHandle: true)`; `SafeArea` içinde kaydırılabilir `Column` (16 piksel): başlık (`titleMedium`, liste başlığıyla aynı), `subtitle` metni (`bodySmall`), `targetId` doluysa `Kayıt: {targetId}` (`bodySmall`), 16 piksel; `auditChanges(entry, roleNames: ...)` boşsa `Değişen alan yok.`, değilse her değişiklik için alan etiketi (`labelLarge`, kalın) ve altında değer satırı (`bodyMedium`): güncellemede `{eski} → {yeni}`, eklemede `{yeni}`, silmede `{eski}`; değişiklikler arasında 12 piksel. `roleNames` yüklenmediyse boş harita kullanılır.

---

## 12. Route'lar ve Metinler

`lib/core/router/app_router.dart` dosyasına mevcut route'larla aynı biçimde eklenir:

| Route | Ekran |
|---|---|
| `/admin/users` | `AdminUsersScreen()` |
| `/admin/user/:id` | `AdminUserDetailScreen(id: state.pathParameters['id']!)` |
| `/admin/suggestions` | `AdminSuggestionsScreen()` |
| `/admin/rules` | `AdminRulesScreen()` |
| `/admin/rule/:id` | `AdminRuleEditScreen(id: state.pathParameters['id']!)` |
| `/admin/brands` | `AdminBrandsScreen()` |
| `/admin/brand/:id` | `AdminBrandEditScreen(id: state.pathParameters['id']!)` |
| `/admin/categories` | `AdminCategoriesScreen()` |
| `/admin/audit` | `AdminAuditScreen()` |

`resolveRedirect` değişmez: `/admin` ile başlayan yollar yalnızca `admin` rolüne açıktır.

Bu dosyadaki, `logic.md` ve `rule.md` dosyalarındaki tüm sabit metinler `AppStrings` sınıfına açıklayıcı İngilizce adlarla eklenir.
