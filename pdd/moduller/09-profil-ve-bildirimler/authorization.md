# Modül 09 – Profil ve Bildirimler: Yetkilendirme (authorization.md)

## 1. Ekran Erişimi

| Ekran | Giriş yapmamış | Kendi ana yolunda | Başka rolün ana yolunda | Askıya alınmış |
|---|---|---|---|---|
| `{ana yol}/notifications`, `/profile`, `/profile/password`, `/settings` | ↪ `/login` | ✅ | ↪ kendi ana sayfası | ↪ `/suspended` |

Örneğin `user` hesabı `/home/settings`'e girer, `/admin/settings`'e girmek isterse `/home`'a yönlendirilir. Bu kurallar Modül 01'deki `resolveRedirect` ile zaten sağlanır; değişiklik yapılmaz.

## 2. Veritabanı Erişimi

| İşlem | Kim | Nasıl korunur |
|---|---|---|
| Bildirimleri okuma | Herkes, yalnızca kendi bildirimleri | `notifications_select` politikası: `user_id = auth.uid()` (Adım 0) |
| Okundu işaretleme | Herkes, yalnızca kendi bildirimleri | `notifications_update_own` politikası ve yalnızca `is_read` kolonuna güncelleme yetkisi (Adım 0) |
| Bildirim ekleme veya silme | Kimse (doğrudan) | Ekleme ve silme politikası yoktur; bildirimleri yalnızca önceki modüllerin `security definer` fonksiyonları ekler |
| Yeni bildirimleri gerçek zamanlı alma | Herkes, yalnızca kendi bildirimleri | Realtime aboneliğinde de `notifications_select` politikası uygulanır; istemcideki `user_id` filtresi yalnızca trafiği azaltır, güvenlik RLS'ten gelir |
| Profil okuma | Herkes, yalnızca kendi profili (admin herkesinkini) | `profiles` politikaları (Adım 0) |
| Profil güncelleme | Herkes, yalnızca kendi profili | `profiles_update_own` politikası ve yalnızca `full_name`, `city_id` kolonlarına güncelleme yetkisi (Adım 0); rol, durum ve e-posta bu yoldan değiştirilemez |
| Şifre değiştirme | Herkes, yalnızca kendi hesabı | Supabase Auth; mevcut şifre önce doğrulanır |

Bu modülde **yeni RLS politikası veya fonksiyon eklenmez**. `009_notifications.sql` yalnızca tabloyu Realtime yayınına ekler; erişim kurallarını değiştirmez.

## 3. Kötüye Kullanıma Karşı Önlemler

| Risk | Önlem |
|---|---|
| Başka birinin bildirimlerini Realtime ile dinlemek (istemcide `user_id` filtresini değiştirerek) | Realtime her kaydı abonenin oturumuyla RLS'ten geçirir; başkasının bildirimi iletilmez |
| Başkasının bildirimini okundu işaretlemek | `notifications_update_own` politikası yalnızca kendi satırlarına izin verir; başka satırda güncelleme 0 satır etkiler |
| Profil güncellemesiyle rol veya yetki yükseltmek | `profiles` tablosunda rol kolonu yoktur; rol `user_roles` tablosundadır ve yalnızca admin (Modül 07) veya davet kodu (Modül 08) değiştirir. Güncelleme yetkisi yalnızca `full_name` ve `city_id` kolonlarındadır |
| Açık bırakılmış bir telefonda şifrenin değiştirilmesi | Şifre değiştirmeden önce mevcut şifre istenir |
| Bildirim yağdırma | Bildirimleri yalnızca sunucu fonksiyonları ekler; her fonksiyonun kendi sınırları vardır (ör. Modül 08'deki günlük uyarı sınırı) |

## 4. Gizlilik

- Telefon bildiriminde yalnızca bildirimin başlığı ve metni görünür; SMS içeriği, e-posta veya başka kullanıcıların bilgileri yer almaz.
- Ayarlar yalnızca telefonda tutulur, sunucuya gönderilmez.
- Çıkış yapılınca Realtime aboneliği kapanır; bir sonraki hesap önceki hesabın bildirimlerini almaz.
