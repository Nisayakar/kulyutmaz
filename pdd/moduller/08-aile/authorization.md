# Modül 08 – Aile: Yetkilendirme (authorization.md)

## 1. Ekran Erişimi

| Ekran | Giriş yapmamış | user | analyst | admin | family_viewer | Askıya alınmış |
|---|---|---|---|---|---|---|
| `/home/family`, `/home/family/sent`, `/home/join-family` | ↪ `/login` | ✅ | ↪ `/analyst` | ↪ `/admin` | ↪ `/family` | ↪ `/suspended` |
| `/family/alerts`, `/family/join` | ↪ `/login` | ↪ `/home` | ↪ `/analyst` | ↪ `/admin` | ✅ | ↪ `/suspended` |

✅ = erişebilir · ↪ = belirtilen ekrana yönlendirilir

Bu kurallar Modül 01'deki `resolveRedirect` ile zaten sağlanır. Yönlendirme kurallarında değişiklik yapılmaz.

## 2. Veritabanı Erişimi

| İşlem | user | family_viewer | analyst | admin | Nasıl korunur |
|---|---|---|---|---|---|
| Davet kodu oluşturma | ✅ | ❌ | ❌ | ❌ | `create_family_invite`: `has_role('user')`, 3 geçerli kod ve 5 üye sınırı |
| Kendi davet kodlarını görme ve silme | ✅ (kullanılmamış) | ❌ | ❌ | ❌ | `family_invites_select`, `family_invites_delete` politikaları (Adım 0) |
| Davet kodunu kullanma | ✅ (rolü `family_viewer` olur) | ✅ (yeni bağlantı) | ❌ | ❌ | `accept_family_invite`: rol kontrolü, kod satırı kilidi, süre, tek kullanım, kendi kodu ve üye sınırı kontrolleri |
| Bağlı kişileri görme | ✅ (aile üyeleri) | ✅ (onu ekleyenler) | ❌ | ❌ | `list_my_family` (yalnızca ad döner) |
| Bağlantıyı kaldırma | ✅ (sahibi olduğu) | ❌ | ❌ | ❌ | `family_links_delete` politikası: `owner_id = auth.uid()` |
| Bağlantı ekleme (kod olmadan) | ❌ | ❌ | ❌ | ❌ | `family_links` tablosunda ekleme politikası yoktur; yalnızca `accept_family_invite` ekler |
| Uyarı gönderme | ✅ (bağlı üyeye, doğrulanmış kampanya için) | ❌ | ❌ | ❌ | `send_family_alert`; doğrudan eklemede `family_alerts_insert` politikası aynı koşulları ister |
| Gönderilen uyarıları görme | ✅ (kendi gönderdikleri) | ❌ | ❌ | ❌ | `list_sent_family_alerts` |
| Gelen uyarıları görme ve okundu işaretleme | ❌ | ✅ (kendisine gelenler) | ❌ | ❌ | `list_received_family_alerts`, `mark_family_alert_read`; `family_alerts_update_recipient` politikası ve yalnızca `is_read` kolonuna güncelleme yetkisi |
| Kendi rolünü başka bir role çevirme | ❌ | ❌ | ❌ | ❌ | `user_roles` tablosunu yalnızca admin günceller; tek istisna `accept_family_invite`'ın `user` → `family_viewer` geçişidir |

Bu modülde **yeni RLS politikası eklenmez**. Fonksiyonların `anon` rolünden çalıştırma yetkisi alınmıştır. Askıya alınmış hesap `current_role_code()` ve `has_role` kontrollerinden geçemez.

## 3. Kötüye Kullanıma Karşı Önlemler

| Risk | Önlem |
|---|---|
| Bir kullanıcının başka birini habersiz aile üyesi yapması | Bağlantı yalnızca aile üyesinin **kendi** girdiği kodla kurulur; rol geçişi öncesinde uygulama onay ister |
| Davet kodunun tahmin edilmesi | Kod 8 karakterdir (32 karakterlik alfabe), 7 gün geçerlidir ve tek kullanımlıktır |
| Aynı kodun iki kişi tarafından aynı anda kullanılması | Kod satırı `for update` ile kilitlenir; ikinci istek `invite_used` alır |
| Aile üyesi hesabıyla yetki yükseltme | `accept_family_invite` yalnızca `family_viewer` rolüne geçirir; `analyst` ve `admin` hesapları kod kullanamaz |
| Aile üyesi olan bir kişinin kendi ailesini kaybetmesi | Aile üyeleri olan `user` hesabı geçiş yapamaz (`has_family_members`) |
| Uyarı yağdırma (spam) | Aynı kişiye aynı kampanya için tek uyarı; bir gönderimde en fazla 5 kişi; 24 saatte en fazla 20 uyarı (`rate_limited`) |
| Sahte veya doğrulanmamış içerikle uyarı | Uyarı yalnızca `verified` durumundaki kampanya için gönderilir; içerik kampanyanın kendisidir, kullanıcı yalnızca not ekler |
| Bağlantısı kaldırılmış kişiye uyarı | Her gönderimde bağlantı yeniden kontrol edilir (`not_linked`) |
| Kişisel bilgilerin sızması | Karşı tarafın yalnızca adı döner; e-posta, şehir, analiz ve ihbar bilgileri aile fonksiyonlarında yoktur |

## 4. Gizlilik

- Aile üyesi, kullanıcının analizlerini, ihbarlarını veya itirazlarını görmez; yalnızca kendisine gönderilen uyarıları ve herkese açık doğrulanmış akışı görür.
- Uyarıda kampanyanın kendisi gösterilir; uyarı kullanıcının aldığı asıl SMS'i içermez.
- `user` hesabı aile üyesine geçerken cihazdaki analiz geçmişi silinir ve otomatik SMS koruması kapanır.
- Rol geçişi denetim kaydına (`audit_logs`) aile üyesinin kendisi işlem yapan olarak yazılır.
