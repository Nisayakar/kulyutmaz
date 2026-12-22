# Modül 06 – Doğrulanmış Akış: Yetkilendirme (authorization.md)

## 1. Ekran Erişimi

| Ekran | Giriş yapmamış | user | analyst | admin | family_viewer | Askıya alınmış |
|---|---|---|---|---|---|---|
| `/home/feed`, `/home/feed/:id` | ↪ `/login` | ✅ | ↪ `/analyst` | ↪ `/admin` | ↪ `/family` | ↪ `/suspended` |
| `/family/feed`, `/family/feed/:id` | ↪ `/login` | ↪ `/home` | ↪ `/analyst` | ↪ `/admin` | ✅ | ↪ `/suspended` |

✅ = erişebilir · ↪ = belirtilen ekrana yönlendirilir

Bu kurallar Modül 01'deki `resolveRedirect` ile zaten sağlanır. Yönlendirme kurallarında değişiklik yapılmaz.

## 2. Veritabanı Erişimi

| İşlem | user | family_viewer | analyst | admin | Nasıl korunur |
|---|---|---|---|---|---|
| Akış listesi (`list_verified_campaigns`) | ✅ | ✅ | ✅ | ✅ | Fonksiyonun ilk adımı `current_role_code()`; oturum yoksa veya hesap askıdaysa `not_allowed` |
| Kampanya ayrıntısı (`get_verified_campaign`) | ✅ | ✅ | ✅ | ✅ | Aynı kontrol; yalnızca `verified` kampanya döner, diğerlerinde `null` |
| Örnek metin (`reports.masked_text`) | yalnızca fonksiyon içinden | yalnızca fonksiyon içinden | tümü | tümü | `reports_select` politikası değişmez; kullanıcı tabloyu doğrudan okuyamaz |
| Doğrulanmış kampanya sayısı ve eşleşme (`campaigns`) | doğrulanmış + kendi ihbar ettiği | doğrulanmış | tümü | tümü | `campaigns_select` politikası; sorgular ayrıca `status = 'verified'` filtreler |
| Kategori listesi (`categories`) | ✅ | ✅ | ✅ | ✅ | `categories_select` politikası |
| Kampanya değiştirme | ❌ | ❌ | Modül 05 | Modül 05 | Bu modül hiçbir tabloya yazmaz |

Bu modülde **yeni RLS politikası eklenmez**. İki fonksiyonun `anon` rolünden çalıştırma yetkisi alınmıştır (`revoke`).

## 3. Kötüye Kullanıma Karşı Önlemler

| Risk | Önlem |
|---|---|
| Bekleyen veya güvenli bulunmuş kampanyaların akış üzerinden görülmesi | Fonksiyonlar yalnızca `status = 'verified'` kampanyaları döndürür |
| Fonksiyon üzerinden ihbarcı kimliğinin öğrenilmesi | Fonksiyonlar `reporter_id` ve kişi alanlarını seçmez; yalnızca sayılar döner |
| Çok büyük sayfa isteğiyle sunucuyu yorma | `p_limit` en fazla 50; geçersiz parametre `invalid_input` |
| Arama metniyle SQL enjeksiyonu | Arama `strpos` ile parametre olarak yapılır; metin sorguya eklenmez |
| Şablon ve parmak izinin toplanması | `skeleton` ve `fingerprint_hash` uygulamaya gönderilmez; eşleşme için uygulama kendi hesapladığı özeti gönderir ve yalnızca kampanya `id` ve sayıları alır |

## 4. Gizlilik

- Akışta görünen her metin cihazda maskelenmiş ihbar metnidir (Modül 04). Kullanıcı, kampanyayı kimlerin ihbar ettiğini ve kararı hangi analistin verdiğini görmez.
- Aile üyesi (`family_viewer`) kullanıcıyla aynı akışı görür; kullanıcının kendi ihbarları veya analizleri aile üyesine bu modülde gösterilmez.
