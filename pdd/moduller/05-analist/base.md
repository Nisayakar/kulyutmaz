# Modül 05 – Analist (base.md)

## 1. Amaç

Topluluk tarafından doğrulanamayan **belirsiz kampanyaların** ve kullanıcıların **"yanlış alarm" itirazlarının** bir analist tarafından incelenmesini sağlamak. Analist bir kampanyayı **dolandırıcılık** ya da **güvenli** olarak işaretler; bir itirazı **kabul eder** ya da **reddeder**. İtirazı kabul ederken mesajdaki alan adını **güvenilir alan adı** olarak önerebilir; öneriyi Modül 07'de admin onaylar. Kararlar ilgili kullanıcılara uygulama içi bildirimle iletilir.

## 2. Kapsam

Bu modülde yapılacaklar:

1. Kullanıcı tarafı: analiz sonucundan **itiraz** gönderme (orta ve yüksek risk, ihbar edilmemiş mesajlar), itiraz ekranı ve İhbarlarım ekranına **İtirazlar** sekmesi.
2. Analist ana sayfasına üç kart: İnceleme kuyruğu, İtirazlar, Alan adı önerilerim.
3. İnceleme kuyruğu: `pending` durumundaki kampanyalar.
4. Kampanya inceleme ekranı: kampanya özeti, örnek ihbarlar, geçmiş kararlar, **Dolandırıcılık / Güvenli** kararı.
5. İtiraz kuyruğu ve itiraz inceleme ekranı: **Kabul et / Reddet** kararı, isteğe bağlı güvenilir alan adı önerisi.
6. Alan adı önerilerim ekranı.
7. Üç veritabanı fonksiyonu: `submit_appeal`, `review_campaign`, `resolve_appeal` (`005_analyst.sql`, `logic.md` Bölüm 1).
8. Cihazdaki analiz kaydına "itiraz edildi" bilgisinin eklenmesi.

## 3. Kapsam Dışı

- Güvenilir alan adı önerisinin onaylanması ve `brand_domains` tablosuna eklenmesi (Modül 07, admin)
- Doğrulanmış kampanyaların herkese açık listesi (Modül 06)
- Uygulama içi bildirimler ekranı (Modül 09). Bu modül bildirim kaydını yalnızca oluşturur.
- Admin rolünün analist ekranlarını kullanması. `admin` veritabanında analist yetkilerine sahiptir (`is_staff`), ama `/analyst` ekranları yalnızca `analyst` rolüne açıktır (Modül 01 yönlendirme kuralları). Admin ekranları Modül 07'dedir.
- Analiste ihbarcının veya itiraz edenin kimliğinin gösterilmesi. Analist yalnızca maskelenmiş metni, puanları ve sayıları görür.

## 4. Kullanılan Veriler

| Veri | Nerede | Kullanım |
|---|---|---|
| Analiz kaydı | Cihaz (Modül 03) | İtiraz edilecek metin; "itiraz edildi" bilgisi |
| `appeals` | Veritabanı | İtirazlar |
| `analyst_reviews` | Veritabanı | Analist kararlarının kaydı |
| `campaigns`, `reports`, `report_rule_hits` | Veritabanı | Kuyruk ve kampanya incelemesi |
| `trusted_domain_suggestions` | Veritabanı | Güvenilir alan adı önerileri |
| `notifications` | Veritabanı | Karar bildirimleri (yalnızca ekleme) |
| `brands`, `categories`, `detection_rules` | Veritabanı | Marka, kategori ve kural adları |

Yeni tablo veya kolon **eklenmez**. Tüm tablolar ve RLS politikaları Adım 0'da oluşturulmuştur.

## 5. Bu Modülde Oluşan Ekranlar

| Ekran | Route | Rol |
|---|---|---|
| İtiraz et | `/home/appeal/:id` (`id` = analiz kaydının `id` değeri) | user |
| İnceleme kuyruğu | `/analyst/queue` | analyst |
| Kampanya incelemesi | `/analyst/campaign/:id` | analyst |
| İtirazlar | `/analyst/appeals` | analyst |
| İtiraz incelemesi | `/analyst/appeal/:id` | analyst |
| Alan adı önerilerim | `/analyst/suggestions` | analyst |

Bu modülden sonra uygulamadaki ekran sayısı 22'dir. İhbarlarım ekranına eklenen **İtirazlar** sekmesi yeni bir ekran sayılmaz.

## 6. Önceki Adımlarda Değişecek Dosyalar

| Dosya | Değişiklik |
|---|---|
| `lib/core/errors/app_exception.dart` | `AlreadyAppealedException` alt sınıfı |
| `lib/core/utils/validators.dart` | `appealReason` ve `domain` doğrulayıcıları (`logic.md` Bölüm 7) |
| `lib/repositories/report_repository.dart` | `mapReportError` ortak `mapRpcError` fonksiyonunu kullanır (`logic.md` Bölüm 6.1) |
| `lib/models/analysis_record.dart` | İsteğe bağlı `DateTime? appealedAt` alanı |
| `lib/services/analysis_history_store.dart` | `markAppealed` metodu ve `markRecordAppealed` yardımcı fonksiyonu |
| `lib/services/report_draft.dart` | `canReport` ayrıca `appealedAt == null` ister |
| `lib/widgets/campaign_status_chip.dart` | Görünümü yeni ortak `StatusChip` widget'ına taşınır; görünüm değişmez |
| `lib/screens/analysis/analysis_result_screen.dart` | İtiraz düğmesi veya "İtiraz edildi" kartı (`screen.md` Bölüm 1) |
| `lib/screens/report/my_reports_screen.dart` | İhbarlar ve İtirazlar sekmeleri (`screen.md` Bölüm 3) |
| `lib/screens/home/user_home_screen.dart` | İhbarlarım kartının alt yazısı |
| `lib/screens/home/analyst_home_screen.dart` | Üç kart (`screen.md` Bölüm 4) |
| `lib/core/router/app_router.dart` | Altı yeni route |
| `lib/core/constants/app_strings.dart` | Bu modülün metinleri |

## 7. Elle Yapılacaklar

1. Modül uygulandıktan sonra `supabase/migrations/005_analyst.sql` dosyasının içeriği Supabase **SQL Editor**'de bir kez çalıştırılır.
2. Analist hesabı: `analist@kulyutmaz.test` uygulamadan kayıt olunarak oluşturulur, `pdd/veritabani.md` Bölüm 7'deki SQL ile e-postası doğrulanır ve rolü şu SQL ile `analyst` yapılır:

```sql
update public.user_roles
set role_id = (select id from public.roles where code = 'analyst')
where user_id = (select id from auth.users where email = 'analist@kulyutmaz.test');
```

## 8. Kabul Kriterleri

- `flutter analyze` hata ve uyarı vermez, `flutter test` tüm testleri geçer, `flutter build apk --debug` başarılı olur.
- **İtiraz:** `user` hesabıyla `logic.md` Bölüm 10.1'deki **Demo İtiraz** mesajı (45, Belirsiz) analiz edildiğinde sonuç ekranında "Yanlış alarm mı? İtiraz et" düğmesi görünür. İtiraz nedeni yazılıp gönderilince "İtirazın gönderildi. Bir analist inceleyecek." görünür, sonuç ekranında "İtiraz edildi" kartı çıkar ve "İhbar Et" düğmesi kaybolur. İhbarlarım → İtirazlar sekmesinde itiraz **İnceleniyor** durumundadır.
- İhbar edilmiş bir mesajın sonuç ekranında itiraz düğmesi görünmez; düşük riskli mesajda da görünmez.
- **Kampanya kararı:** `user` hesabıyla test setinin 4. mesajı ihbar edilir (kampanya **Bekliyor**). `analyst` hesabının ana sayfasında İnceleme kuyruğu kartı "1 kampanya bekliyor" gösterir. Kampanya açılıp **Dolandırıcılık** seçilince "Karar kaydedildi." görünür, kampanya kuyruktan çıkar; `user` hesabının İhbarlarım ekranında durum **Doğrulandı** olur ve ayrıntıda "bir analist tarafından … doğrulandı" yazar.
- **İtiraz kararı:** `analyst` hesabı İtirazlar ekranında Demo İtiraz'ı açar, **Kabul et** der, "Alan adını güvenilir olarak öner" kutusunu (`obs.inonu.edu.tr` ile dolu) işaretleyip gönderir. "İtiraz sonuçlandırıldı. Alan adı önerin admin onayına gönderildi." görünür. `user` hesabının İtirazlar sekmesinde durum **Kabul edildi** olur; analistin Alan adı önerilerim ekranında öneri **Bekliyor** durumundadır.
- `notifications` tablosunda kampanya kararı için ihbarcıya `report_result`, itiraz kararı için itiraz edene `appeal_result` kaydı vardır.
- Aynı itiraz ikinci kez sonuçlandırılamaz: iki analist aynı anda karar verirse ikincisi "Bu itiraz başka bir analist tarafından sonuçlandırılmış." görür.
- `user` hesabı analist fonksiyonlarını (`review_campaign`, `resolve_appeal`) çağıramaz; `analyst` hesabı `/home` ekranlarına, `user` hesabı `/analyst` ekranlarına giremez (`authorization.md`).
