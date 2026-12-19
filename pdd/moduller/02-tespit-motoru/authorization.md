# Modül 02 – Tespit Motoru: Yetkilendirme (authorization.md)

## 1. Ekran Erişimi

| Ekran | Giriş yapmamış | user | analyst | admin | family_viewer | Askıya alınmış |
|---|---|---|---|---|---|---|
| `/how-it-works` | ↪ `/login` | ✅ | ✅ | ✅ | ✅ | ↪ `/suspended` |

✅ = erişebilir · ↪ = belirtilen ekrana yönlendirilir

Bu tablo `logic.md` Bölüm 9'daki `commonPaths` listesi ve Modül 01'deki `resolveRedirect` fonksiyonuyla uygulanır.

## 2. Veri Erişimi (veritabanı seviyesinde)

| İşlem | Kim | Nasıl korunur |
|---|---|---|
| Kuralları, markaları, resmi alan adlarını ve kural seti sürümünü okuma | Giriş yapmış herkes | `detection_rules_select`, `brands_select`, `brand_domains_select`, `rule_set_versions_select` politikaları (`to authenticated`). Giriş yapmamış kullanıcı bu tabloları okuyamaz |
| Kural, marka veya resmi alan adı ekleme, değiştirme, silme | Yalnızca admin | `*_admin_write` politikaları. Bu modülde uygulamadan yazma yapılmaz; düzenleme ekranları Modül 07'dedir |
| Kural seti sürümünü artırma | Sistem | `bump_rule_set_version` tetikleyicisi. Uygulama `rule_set_versions` tablosuna yazmaz |

## 3. Güvenlik ve Gizlilik Kuralları

- Analiz tamamen cihaz üzerinde yapılır. Bu modülde mesaj metni sunucuya gönderilmez, cihazda saklanmaz ve log'a yazılmaz (`pdd/base.md` Bölüm 6, ilke 1).
- Cihazda yalnızca herkese açık kural seti saklanır (`rule.md` Bölüm 5).
- Kural seti yalnızca okunur. Uygulama, kural puanlarını veya anahtar kelimeleri cihazda değiştiremez; değişiklik yalnızca admin tarafından veritabanında yapılır ve yeni sürümle cihazlara iner.
