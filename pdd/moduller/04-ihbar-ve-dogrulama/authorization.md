# Modül 04 – İhbar ve Doğrulama: Yetkilendirme (authorization.md)

## 1. Ekran Erişimi

| Ekran | Giriş yapmamış | user | analyst | admin | family_viewer | Askıya alınmış |
|---|---|---|---|---|---|---|
| `/home/report/:id` | ↪ `/login` | ✅ | ↪ `/analyst` | ↪ `/admin` | ↪ `/family` | ↪ `/suspended` |
| `/home/reports` | ↪ `/login` | ✅ | ↪ `/analyst` | ↪ `/admin` | ↪ `/family` | ↪ `/suspended` |

✅ = erişebilir · ↪ = belirtilen ekrana yönlendirilir

Bu kurallar Modül 01'deki `resolveRedirect` fonksiyonuyla zaten sağlanır: iki route da `user` rolünün ana sayfası `/home` altındadır. Yönlendirme kurallarında değişiklik yapılmaz.

"İhbar Et" düğmesi yalnızca analiz sonucu ekranında, `canReport` doğruysa görünür. "İhbarlarım" kartı yalnızca `UserHomeScreen`'dedir.

## 2. Veritabanı Erişimi

| İşlem | user | family_viewer | analyst | admin | Nasıl korunur |
|---|---|---|---|---|---|
| İhbar gönderme (`submit_report`) | ✅ | ❌ | ❌ | ❌ | Fonksiyonun ilk adımı `has_role('user')` kontrolüdür; değilse `not_allowed`. `anon` rolünden çalıştırma yetkisi alınmıştır (`revoke`) |
| `reports` tablosuna doğrudan ekleme | ❌ | ❌ | ❌ | ❌ | `reports` tablosunda ekleme politikası yoktur (RLS). Ekleme yalnızca `security definer` fonksiyonla yapılır |
| Kendi ihbarlarını okuma (`reports`, `report_rule_hits`) | ✅ (kendi) | ❌ | tümü | tümü | `reports_select`, `report_rule_hits_select` politikaları (`pdd/veritabani.md`) |
| Kampanya okuma (`campaigns`) | doğrulanmış + kendi ihbar ettiği | doğrulanmış | tümü | tümü | `campaigns_select` politikası |
| Kampanya güncelleme | ❌ | ❌ | ✅ (Modül 05) | ✅ | `campaigns_staff_update` politikası. Kullanıcı sayaçları ve durumu değiştiremez; bunları yalnızca `submit_report` günceller |
| Bildirim ekleme (`notifications`) | ❌ | ❌ | ❌ | ❌ | Ekleme politikası yoktur; yalnızca `submit_report` ekler |

Bu modülde **yeni RLS politikası eklenmez**; gereken politikalar Adım 0'da `001_schema.sql` ile kurulmuştur. Bu modül yalnızca `submit_report` fonksiyonunu ekler.

## 3. Kötüye Kullanıma Karşı Önlemler

| Risk | Önlem |
|---|---|
| Aynı kişinin bir kampanyayı tekrar tekrar ihbar edip doğrulatması | `unique (reporter_id, campaign_id)`; doğrulama **farklı** kullanıcı sayısına bakar |
| Çok sayıda ihbarla sistemi doldurma | Kullanıcı başına son 24 saatte en fazla 20 ihbar |
| Sahte özetle başka bir kampanyaya ihbar ekleme | Sunucu özeti şablondan yeniden hesaplar (`invalid_fingerprint`) |
| Düşük riskli mesajları ihbar etme | Sunucu 40'ın altındaki puanı ve puana uymayan seviyeyi reddeder (`invalid_input`) |
| Var olmayan kural veya marka gönderme | Bilinmeyen kural `id`'leri yok sayılır; marka aktif değilse `null` kabul edilir, kategori markadan alınır |
| Analistin "güvenli" kararını topluluk oyuyla geri alma | Yalnızca `pending` durumundaki kampanya topluluk tarafından doğrulanabilir |

## 4. Gizlilik

- Sunucuya yalnızca maskelenmiş metin gider; maskeleme cihazda yapılır ve kullanıcı gönderilecek metni önceden görür (`rule.md` Bölüm 1).
- Telefon numaraları hiçbir ekranda listelenmez: ihbarlardaki numaralar `[TELEFON]` olarak maskelenmiştir ve SMS gönderen numara hiç gönderilmez (`pdd/base.md` Bölüm 6, ilke 7).
- Bir kullanıcı başka kullanıcıların ihbarlarını göremez; kampanyada yalnızca toplam ihbarcı sayısını görür.
