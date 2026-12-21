# Modül 05 – Analist: Yetkilendirme (authorization.md)

## 1. Ekran Erişimi

| Ekran | Giriş yapmamış | user | analyst | admin | family_viewer | Askıya alınmış |
|---|---|---|---|---|---|---|
| `/home/appeal/:id` | ↪ `/login` | ✅ | ↪ `/analyst` | ↪ `/admin` | ↪ `/family` | ↪ `/suspended` |
| `/analyst/queue`, `/analyst/campaign/:id` | ↪ `/login` | ↪ `/home` | ✅ | ↪ `/admin` | ↪ `/family` | ↪ `/suspended` |
| `/analyst/appeals`, `/analyst/appeal/:id` | ↪ `/login` | ↪ `/home` | ✅ | ↪ `/admin` | ↪ `/family` | ↪ `/suspended` |
| `/analyst/suggestions` | ↪ `/login` | ↪ `/home` | ✅ | ↪ `/admin` | ↪ `/family` | ↪ `/suspended` |

✅ = erişebilir · ↪ = belirtilen ekrana yönlendirilir

Bu kurallar Modül 01'deki `resolveRedirect` ile zaten sağlanır: her rol yalnızca kendi ana sayfası ve onun alt yollarına girebilir. Yönlendirme kurallarında değişiklik yapılmaz.

## 2. Veritabanı Erişimi

| İşlem | user | family_viewer | analyst | admin | Nasıl korunur |
|---|---|---|---|---|---|
| İtiraz gönderme (`submit_appeal`) | ✅ | ❌ | ❌ | ❌ | Fonksiyonun ilk adımı `has_role('user')`; değilse `not_allowed` |
| Kendi itirazlarını okuma (`appeals`) | ✅ (kendi) | ❌ | tümü | tümü | `appeals_select` politikası |
| Kampanya kararı (`review_campaign`) | ❌ | ❌ | ✅ | ✅ | Fonksiyonda `is_staff()` kontrolü |
| İtiraz kararı (`resolve_appeal`) | ❌ | ❌ | ✅ | ✅ | Fonksiyonda `is_staff()` kontrolü |
| Kuyruk, kampanya, ihbar okuma | ❌ (yalnızca kendi ihbarı) | ❌ | tümü | tümü | `campaigns_select`, `reports_select`, `report_rule_hits_select` |
| `analyst_reviews` okuma | ❌ | ❌ | ✅ | ✅ | `analyst_reviews_select` (`is_staff`) |
| Alan adı önerisi okuma | ❌ | ❌ | ✅ | ✅ | `suggestions_select` (`is_staff`). Analist ekranı yalnızca kendi önerilerini listeler (`suggested_by` filtresi) |
| Alan adı önerisini onaylama | ❌ | ❌ | ❌ | ✅ (Modül 07) | `suggestions_admin_update` |
| Bildirim ekleme | ❌ | ❌ | ❌ | ❌ | Ekleme politikası yok; yalnızca fonksiyonlar ekler |

Bu modülde **yeni RLS politikası eklenmez**. Fonksiyonların `anon` rolünden çalıştırma yetkisi alınmıştır (`revoke`).

## 3. Kötüye Kullanıma Karşı Önlemler

| Risk | Önlem |
|---|---|
| Bir kullanıcının çok sayıda itirazla analistleri meşgul etmesi | Son 24 saatte en fazla 10 itiraz; aynı mesaj/kampanya için tek açık itiraz |
| Sahte özetle başka bir kampanyaya itiraz bağlama | Sunucu özeti şablondan yeniden hesaplar (`invalid_fingerprint`) |
| İki analistin aynı itirazı aynı anda sonuçlandırması | `select ... for update` ve `status <> 'open'` kontrolü (`already_resolved`) |
| Analistin doğrudan güvenilir alan adı eklemesi | Öneri yalnızca `pending` olarak kaydedilir; tespit motorunu ancak admin onayı değiştirir |
| Kullanıcının kampanya durumunu değiştirmesi | `campaigns_staff_update` yalnızca personele açık; kullanıcı fonksiyonları durumu değiştirmez |

## 4. Gizlilik

- Analist ekranlarının sorguları kişi kimliği içeren kolonları (`reporter_id`, `user_id`, `analyst_id`, `resolved_by`) **seçmez**.
- Kullanıcı, kampanya kararındaki analist notunu görmez; itiraz kararındaki notu görür (kendi itirazı hakkında olduğu için).
- Kullanıcı, kararı hangi analistin verdiğini görmez.
