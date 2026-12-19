# Modül 03 – Analiz: Yetkilendirme (authorization.md)

## 1. Ekran Erişimi

| Ekran | Giriş yapmamış | user | analyst | admin | family_viewer | Askıya alınmış |
|---|---|---|---|---|---|---|
| `/home/analyze` | ↪ `/login` | ✅ | ↪ `/analyst` | ↪ `/admin` | ↪ `/family` | ↪ `/suspended` |
| `/home/result/:id` | ↪ `/login` | ✅ | ↪ `/analyst` | ↪ `/admin` | ↪ `/family` | ↪ `/suspended` |
| `/home/history` | ↪ `/login` | ✅ | ↪ `/analyst` | ↪ `/admin` | ↪ `/family` | ↪ `/suspended` |

✅ = erişebilir · ↪ = belirtilen ekrana yönlendirilir

Bu kurallar Modül 01'deki `resolveRedirect` fonksiyonuyla zaten sağlanır: üç route da `user` rolünün ana sayfası `/home` altındadır. Yönlendirme kurallarında değişiklik yapılmaz.

Ana sayfadaki üç kart (`screen.md` Bölüm 1.2) yalnızca `UserHomeScreen`'de gösterilir. Diğer rollerin ana sayfaları değişmez.

## 2. Veri Erişimi

| Veri | Kim erişir | Nasıl korunur |
|---|---|---|
| Kural seti | Giriş yapmış herkes (okuma) | Modül 02, RLS politikaları |
| Analiz geçmişi | Yalnızca cihazın sahibi | Yalnızca cihazda saklanır, sunucuya gönderilmez. Çıkışta silinir |
| Otomatik koruma ayarı | Yalnızca cihazın sahibi | Yalnızca cihazda saklanır. Çıkışta kapatılır |

Bu modülde veritabanına yazılmaz; bu yüzden yeni bir RLS politikası gerekmez.

## 3. Cihaz İzinleri

| İzin | Ne zaman istenir | Reddedilirse |
|---|---|---|
| SMS alma (`RECEIVE_SMS`) | Kullanıcı otomatik korumayı açtığında | Koruma açılmaz. Elle analiz ve paylaş menüsü çalışmaya devam eder |
| Bildirim (`POST_NOTIFICATIONS`) | SMS izni verildikten hemen sonra | Koruma açılır; riskli SMS'ler bildirim göstermeden son analizlere eklenir |

## 4. Güvenlik ve Gizlilik Kuralları

- Mesaj metni sunucuya gönderilmez (`pdd/base.md` Bölüm 6, ilke 1). İhbar Modül 04'tedir.
- SMS gönderen numara okunmaz ve saklanmaz (`pdd/base.md` Bölüm 6, ilke 7).
- Yerel bildirim mesaj içeriğini göstermez, böylece kilit ekranında mesaj okunamaz.
- Telefonu başka biri kullanacaksa çıkış yapmak cihazdaki analiz geçmişini siler ve otomatik korumayı kapatır.
