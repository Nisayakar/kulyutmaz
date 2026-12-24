# Modül 07 – Admin Paneli: Yetkilendirme (authorization.md)

## 1. Ekran Erişimi

| Ekran | Giriş yapmamış | user | analyst | admin | family_viewer | Askıya alınmış |
|---|---|---|---|---|---|---|
| `/admin/...` (bu modülün dokuz ekranı) | ↪ `/login` | ↪ `/home` | ↪ `/analyst` | ✅ | ↪ `/family` | ↪ `/suspended` |

✅ = erişebilir · ↪ = belirtilen ekrana yönlendirilir

Bu kurallar Modül 01'deki `resolveRedirect` ile zaten sağlanır. Yönlendirme kurallarında değişiklik yapılmaz.

## 2. Veritabanı Erişimi

| İşlem | user | family_viewer | analyst | admin | Nasıl korunur |
|---|---|---|---|---|---|
| Kullanıcı listesi ve ayrıntısı (e-posta dahil) | ❌ | ❌ | ❌ | ✅ | `admin_list_users`, `admin_get_user`: ilk adım `has_role('admin')`, aksi halde `not_allowed` |
| Rol değiştirme | ❌ | ❌ | ❌ | ✅ (kendisi ve aile hesabı hariç) | `admin_set_user_role` + `user_roles_admin_update` politikası + `user_roles_guard_self_change` tetikleyicisi |
| Askıya alma / etkinleştirme | ❌ | ❌ | ❌ | ✅ (kendisi hariç) | `admin_set_user_active` + aynı tetikleyici |
| Öneri onay / ret | ❌ | ❌ | ❌ | ✅ | `admin_review_suggestion`; analist yalnızca öneri ekleyebilir (Modül 05) |
| Kural, marka, resmi alan adı, kategori yazma | ❌ | ❌ | ❌ | ✅ | `*_admin_write` politikaları (Adım 0) |
| Denetim kayıtlarını okuma | ❌ | ❌ | ❌ | ✅ | `audit_logs_select` politikası |
| Denetim kaydı yazma veya silme | ❌ | ❌ | ❌ | ❌ | Kayıtları yalnızca tetikleyiciler yazar; tabloya yazma politikası yoktur |
| Kural, marka, alan adı, kategori okuma | ✅ | ✅ | ✅ | ✅ | `*_select` politikaları (cihaz kural setini indirir) |

Bu modülde **yeni RLS politikası eklenmez**. Fonksiyonların `anon` rolünden çalıştırma yetkisi alınmıştır (`revoke`). Askıya alınmış admin hesabı `has_role` kontrolünden geçemez.

## 3. Kötüye Kullanıma Karşı Önlemler

| Risk | Önlem |
|---|---|
| Adminin kendini yanlışlıkla askıya alması veya rolünü düşürmesi (sistemde admin kalmaması) | `cannot_change_self` hem fonksiyonda hem tetikleyicide; uygulama kendi hesabında denetimleri göstermez |
| Doğrudan REST çağrısıyla kendi rolünü değiştirme | `user_roles_guard_self_change` tetikleyicisi tablo güncellemesinde de çalışır |
| Aile bağlantısı olan hesabın rolünün bozulması | `family_role_locked`; `admin_set_user_role` `family_viewer` atayamaz ve bu roldeki hesabı değiştiremez |
| Admin dışı birinin e-posta listesini toplaması | E-posta yalnızca admin fonksiyonlarında döner; `auth.users` uygulamaya açık değildir |
| Bir alan adının iki markaya resmi olarak bağlanması | `brand_domains.domain` benzersiz; onayda `domain_taken` |
| İzsiz değişiklik | Rol, kural, marka, alan adı, kategori ve öneri değişiklikleri işlemi yapanla birlikte `audit_logs`'a yazılır |
| Çok büyük liste isteği | `p_limit` en fazla 100; geçersiz parametre `invalid_input` |

## 4. Gizlilik

- Admin kullanıcıların adını, e-postasını, şehrini, rolünü ve ihbar/itiraz **sayılarını** görür; ihbar ve itiraz metinlerini bu ekranlarda görmez.
- Denetim kayıtlarında `user_roles` değişiklikleri kullanıcının `id` değeriyle gösterilir; e-posta denetim kaydına yazılmaz.
