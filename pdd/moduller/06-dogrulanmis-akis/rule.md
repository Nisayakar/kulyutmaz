# Modül 06 – Doğrulanmış Akış: Kurallar (rule.md)

Bu dosyadaki kurallar `pdd/rule.md` dosyasına ek olarak bu modülde geçerlidir.

## 1. Gizlilik

- Akışta **yalnızca** `status = 'verified'` olan kampanyalar gösterilir. `pending` ve `safe` kampanyalar hiçbir şekilde listelenmez ve ayrıntıları açılmaz.
- Örnek mesaj, kampanyanın **en son ihbarının maskelenmiş metnidir** (`reports.masked_text`). Metin ihbar sırasında cihazda maskelenmiştir (Modül 04); akış maskelenmemiş metne hiçbir zaman ulaşmaz.
- İhbar edenlerin veya analistin kimliği (`reporter_id`, `analyst_id`, ad, e-posta, şehir) fonksiyonlarda **seçilmez** ve uygulamaya gönderilmez. Kullanıcı yalnızca sayıları görür (`3 kişi ihbar etti`).
- Kampanyanın şablonu (`skeleton`) ve parmak izi (`fingerprint_hash`) uygulamaya **gönderilmez**; şablon yalnızca sunucuda arama için kullanılır. Eşleşme kartı için uygulama kendi hesapladığı parmak iziyle sorgu yapar, sunucudan parmak izi okumaz.
- Kullanıcılar başkalarının ihbarlarını `reports` tablosundan okuyamaz (Modül 04 RLS); örnek metin yalnızca `security definer` fonksiyonlar içinden ve yalnızca doğrulanmış kampanyalar için okunur.

## 2. Arama

- Arama kutusundaki metin Modül 02'deki `foldText` ile sadeleştirilir (küçük harf, Türkçe harfler sadeleşir, boşluklar teke iner).
- Sadeleşmiş metin **2 karakterden kısaysa** arama yapılmaz (filtre boş sayılır). **100 karakterden** uzunsa ilk 100 karakter kullanılır. Arama kutusuna en fazla 100 karakter yazılabilir.
- Kullanıcı yazmayı bıraktıktan **400 ms** sonra arama uygulanır; her harfte istek gönderilmez.
- Sunucuda metin şu alanlardan birinde geçiyorsa kampanya eşleşir: şablon (`skeleton`, zaten sadeleşmiş), ana alan adı (`primary_domain`), kurum adı ve kategori adı (sunucuda aynı şekilde sadeleştirilerek). Şablonda sayılar `<sayi>` olduğu için tutarlarla arama yapılamaz.

## 3. Filtre, Sıralama ve Sayfalama

- **Kategori:** `Tümü` ya da etkin kategorilerden biri (`categories.is_active = true`, ada göre sıralı). Tek seçim.
- **Zaman:** `Tüm zamanlar`, `Son 7 gün`, `Son 30 gün`. Kampanyanın **son görülme** zamanına (`last_seen_at`) göre uygulanır. Sunucu yalnızca 7 ve 30 değerlerini kabul eder.
- **Sıralama:** `En yeni` (varsayılan; son görülme zamanı yeniden eskiye) veya `En çok ihbar edilen` (farklı ihbarcı sayısı büyükten küçüğe, eşitlikte son görülme). Her iki sıralamada son anahtar kampanya `id` değeridir; böylece sayfalar arasında sıra kararlıdır.
- **Sayfalama:** her sayfa **20** kampanyadır. Liste sonuna yaklaşıldığında sonraki sayfa yüklenir. Gelen sayfa 20'den azsa başka sayfa yoktur. Sunucu bir istekte en fazla 50 kayıt döndürür.
- Sayfalar arasında yeni bir kampanya doğrulanırsa aynı kampanya iki sayfada gelebilir; uygulama aynı `id` değerine sahip kampanyayı **bir kez** gösterir.
- Filtre ya da sıralama değişince liste ilk sayfadan yeniden yüklenir. Filtreler ekrandan çıkınca sıfırlanır.

## 4. Güncellik

- Akış ekranı her açıldığında sunucudan okunur; aşağı çekerek yenilenir.
- Analist bir kampanyayı güvenli yaparsa kampanya bir sonraki yüklemede akıştan düşer. Açık olan ayrıntı yenilenirse `Bu kampanya artık doğrulanmış listede değil.` gösterilir.
- Ana sayfa kartındaki sayı, akış ekranından dönüldüğünde yenilenir.

## 5. Eşleşme Kartı

- Analiz sonucu ekranında, kaydın parmak izi (`buildReportDraft(record)` ile, Modül 04) doğrulanmış bir kampanyanın parmak iziyle aynıysa kart gösterilir.
- Kart risk seviyesinden bağımsızdır: tespit motoru düşük risk bulsa bile topluluk ya da analist doğruladıysa kart görünür. Kart risk puanını **değiştirmez**.
- Sorgu yüklenirken, hata verirse (ör. internet yok) ya da eşleşme yoksa kart gösterilmez ve hata mesajı çıkmaz. Analiz sonucu internetsiz de tam çalışır.

## 6. Hatalar

Veritabanı hataları Modül 05'teki `mapRpcError` ile çevrilir. Bu modülde yeni hata kodu yoktur:

| Kod | Gösterilen mesaj |
|---|---|
| `not_allowed` | `Bu işlem için yetkin yok.` |
| `invalid_input` | `AppStrings.genericError` (uygulama geçersiz parametre göndermez) |
| İnternet yok | `AppStrings.noInternet` |

## 7. Arayüz Metinleri

- Bu modüldeki tüm sabit arayüz metinleri `AppStrings` sınıfına eklenir.
- Güvenlik önerileri sabit metinlerdir ve tüm kampanyalarda aynıdır (`screen.md` Bölüm 3).
