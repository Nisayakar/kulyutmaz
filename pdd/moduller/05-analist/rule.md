# Modül 05 – Analist: Kurallar (rule.md)

Bu dosyadaki kurallar `pdd/rule.md` dosyasına ek olarak bu modülde geçerlidir.

## 1. Gizlilik

- İtiraz edilen mesaj, Modül 04'teki ihbarla **aynı şekilde** cihazda maskelenir (`buildReportDraft`). Maskelenmemiş metin sunucuya gitmez.
- Kullanıcı gönderilecek maskelenmiş metni itiraz ekranında görür.
- Analist ekranlarında ihbar edenin veya itiraz edenin adı, e-postası, şehri ya da kimliği **gösterilmez** ve sorgulanmaz. Analist yalnızca maskelenmiş metni, risk puanını, tetiklenen kuralları, sayıları ve itiraz nedenini görür.
- İtiraz nedeni kullanıcının kendi yazdığı metindir ve maskelenmez; itiraz ekranında bu nedenle `Kişisel bilgi (telefon, IBAN, TC kimlik) yazma.` uyarısı gösterilir.

## 2. İtiraz Kuralları

- Yalnızca aktif `user` rolü itiraz edebilir.
- Yalnızca risk puanı **40 ve üzeri** (orta ve yüksek risk) mesajlara itiraz edilir. Düşük riskli bir mesaj zaten güvenli kabul edildiği için itiraz anlamsızdır.
- Bir mesaj **ya ihbar edilir ya itiraz edilir**: ihbar edilmiş mesaja itiraz edilemez, itiraz edilmiş mesaj ihbar edilemez (`canReport`, `canAppeal`).
- İtiraz nedeni `trim` sonrası 5–500 karakterdir (`appeals.reason` kolonundaki kısıtla aynı).
- Bir kullanıcının aynı mesaj veya aynı kampanya için **açık** (`open`) iki itirazı olamaz (`already_appealed`).
- Bir kullanıcı son 24 saatte en fazla **10** itiraz gönderebilir.
- Mesajın şablonu daha önce ihbar edilmiş bir kampanyayla eşleşiyorsa itiraz o kampanyaya bağlanır (`appeals.campaign_id`); eşleşmiyorsa `null` kalır. Eşleşme sunucuda yapılır; kullanıcı kampanyayı göremese de bağlantı kurulur.
- İtiraz gönderilirken kampanya **oluşturulmaz**.

## 3. Analist Kararları

- Kararları yalnızca `is_staff()` (analist veya admin) verebilir; kontrol veritabanı fonksiyonlarındadır.
- **Kampanya kararı** (`review_campaign`):
  - `scam` → kampanya `verified`; `safe` → kampanya `safe`. Her iki durumda `verified_by = 'analyst'`, `verified_at = now()`.
  - Analist yalnızca `pending` değil, her durumdaki kampanyaya karar verebilir (ör. topluluğun doğruladığı bir kampanyayı güvenli yapabilir). Analist kararı topluluk kararından üstündür.
  - Her karar `analyst_reviews` tablosuna yazılır (geçmiş kararlar ekranda görünür).
  - Durum **değiştiyse** kampanyayı ihbar etmiş her kullanıcıya `report_result` bildirimi gider. Durum aynı kaldıysa bildirim gitmez.
- **İtiraz kararı** (`resolve_appeal`):
  - Yalnızca `open` itiraz sonuçlandırılır; değilse `already_resolved`.
  - Kabul → itiraz `accepted`; itiraz bir kampanyaya bağlıysa ve kampanya `safe` değilse kampanya da `review_campaign(..., 'safe', ...)` ile güvenli yapılır (ihbarcılara bildirim dahil).
  - Ret → itiraz `rejected`; kampanyanın durumu değişmez.
  - İtiraz edene `appeal_result` bildirimi gider.
  - Her karar `analyst_reviews` tablosuna (`appeal_id` ile) yazılır.
- Analist notu isteğe bağlıdır, `trim` sonrası en fazla 500 karakterdir. Boş not `null` kaydedilir. İtiraz kararındaki not kullanıcıya **gösterilir** (İtirazlar sekmesi, "Analist notu"); kampanya kararındaki not yalnızca analistlere görünür.

## 4. Güvenilir Alan Adı Önerisi

- Yalnızca itiraz **kabul edilirken** önerilebilir.
- Alan adı küçük harfe çevrilir ve `^([a-z0-9]([a-z0-9-]*[a-z0-9])?\.)+[a-z]{2,24}$` desenine uymalı, en fazla 253 karakter olmalıdır (`Validators.domain` ile aynı).
- Öneri kutusu, itirazın bağlı kampanyasının `primary_domain` değeriyle; o yoksa maskelenmiş metindeki ilk linkin alan adıyla doldurulur. Alan adı bulunamazsa kutu gösterilmez.
- Öneri `trusted_domain_suggestions` tablosuna `pending` olarak eklenir; marka, bağlı kampanyanın markasıdır (yoksa `null`).
- Öneri tespit motorunu **değiştirmez**. Alan adı ancak Modül 07'de admin onaylayınca `brand_domains` tablosuna eklenir.

## 5. Hatalar

Veritabanı fonksiyonlarının hata kodları, Modül 04'tekilerle birlikte tek bir fonksiyonda çevrilir (`mapRpcError`, `logic.md` Bölüm 6.1):

| Kod | Gösterilen mesaj | Hata sınıfı |
|---|---|---|
| `already_reported` | `Bu mesajı zaten ihbar ettin.` | `AlreadyReportedException` |
| `already_appealed` | `Bu mesaja zaten itiraz ettin.` | `AlreadyAppealedException` |
| `already_resolved` | `Bu itiraz başka bir analist tarafından sonuçlandırılmış.` | `AppException` |
| `rate_limited` | `Bugün çok fazla istek gönderdin. Yarın tekrar dene.` | `AppException` |
| `not_allowed` | `Bu işlem için yetkin yok.` | `AppException` |
| `not_found` | `Kayıt bulunamadı.` | `AppException` |
| `invalid_input`, `invalid_fingerprint`, diğer | `AppStrings.genericError` | `AppException` |
| İnternet yok | `AppStrings.noInternet` | `AppException` |

`rate_limited` mesajı ihbar ve itiraz için ortaktır. Modül 04'teki `AppStrings.reportRateLimited` sabiti bu yeni metne güncellenir; Modül 04'ün testi de yeni metni bekleyecek şekilde değiştirilir.

## 6. Arayüz Metinleri

- Bu modüldeki tüm sabit arayüz metinleri `AppStrings` sınıfına eklenir.
- Bildirimlerin başlık ve metinleri veritabanı fonksiyonlarında yazılır (`logic.md` Bölüm 1).
