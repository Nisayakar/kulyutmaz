# Modül 01 – Kimlik Doğrulama: Yetkilendirme (authorization.md)

## 1. Ekran Erişimi

| Ekran | Giriş yapmamış | user | analyst | admin | family_viewer | Askıya alınmış |
|---|---|---|---|---|---|---|
| `/` Açılış | ↪ `/login` | ↪ ana sayfa | ↪ ana sayfa | ↪ ana sayfa | ↪ ana sayfa | ↪ `/suspended` |
| `/login`, `/register`, `/forgot-password`, `/verify-email` | ✅ | ↪ ana sayfa | ↪ ana sayfa | ↪ ana sayfa | ↪ ana sayfa | ↪ `/suspended` |
| `/home` | ↪ `/login` | ✅ | ↪ `/analyst` | ↪ `/admin` | ↪ `/family` | ↪ `/suspended` |
| `/analyst` | ↪ `/login` | ↪ `/home` | ✅ | ↪ `/admin` | ↪ `/family` | ↪ `/suspended` |
| `/admin` | ↪ `/login` | ↪ `/home` | ↪ `/analyst` | ✅ | ↪ `/family` | ↪ `/suspended` |
| `/family` | ↪ `/login` | ↪ `/home` | ↪ `/analyst` | ↪ `/admin` | ✅ | ↪ `/suspended` |
| `/suspended` | ↪ `/login` | ↪ `/home` | ↪ `/analyst` | ↪ `/admin` | ↪ `/family` | ✅ |

✅ = erişebilir · ↪ = belirtilen ekrana yönlendirilir

Açılış ekranı yalnızca oturum ve rol bilgisi okunurken görünür. Şifre sıfırlama işlemi sürerken (`logic.md` Bölüm 6, kural 0) kullanıcı `/forgot-password` ekranında kalır.

Bu tablo `logic.md` Bölüm 6'daki `resolveRedirect` fonksiyonuyla uygulanır.

## 2. Veri Erişimi (veritabanı seviyesinde)

| İşlem | Kim | Nasıl korunur |
|---|---|---|
| Şehir listesini okuma | Herkes (giriş yapmamış dahil) | `cities_select` ve `cities_select_anon` politikaları |
| Kayıt olma | Giriş yapmamış kullanıcı | Supabase Auth. Rol ataması `handle_new_user` tetikleyicisiyle sunucuda yapılır; uygulama rol göndermez ve gönderemez |
| E-posta doğrulama | Kayıt olmuş, henüz doğrulamamış kullanıcı | Supabase Auth ("Confirm email" açık). E-postası doğrulanmamış kullanıcı giriş yapamaz ve oturum açamaz; doğrulama kodu yalnızca kullanıcının e-postasına gider |
| Kendi rolünü okuma | Giriş yapmış herkes | `user_roles_select` politikası: yalnızca `user_id = auth.uid()` olan satır |
| Kendi profilini okuma | Giriş yapmış herkes | `profiles_select` politikası |
| Rol değiştirme | Yalnızca admin | `user_roles_admin_update` politikası. Kullanıcı kendi rolünü değiştirmeye çalışırsa veritabanı reddeder |

## 3. Güvenlik Kuralları

- Kayıt sırasında `signUp` isteğinin `data` alanına **yalnızca** `full_name` ve `city_id` yazılır. `role` veya benzeri bir alan gönderilmez. Gönderilse bile `handle_new_user` tetikleyicisi bunu okumaz.
- Askıya alınmış kullanıcının rolü `current_role_code()` fonksiyonunda yok sayıldığı için, arayüzde yönlendirme atlatılsa bile veritabanı bu kullanıcıya hiçbir veri vermez.
- Şifreler hiçbir yerde saklanmaz veya log'a yazılmaz.
