# Modül 10 – Kül'e Sor: Yetkilendirme (authorization.md)

## 1. Ekran Erişimi

| Ekran | Giriş yapmamış | `user` | `family_viewer` | `analyst` | `admin` | Askıya alınmış |
|---|---|---|---|---|---|---|
| `/home/kul` | ↪ `/login` | ✅ | ↪ `/family` | ↪ `/analyst` | ↪ `/admin` | ↪ `/suspended` |
| `/home/kul/sesli` | ↪ `/login` | ✅ | ↪ `/family` | ↪ `/analyst` | ↪ `/admin` | ↪ `/suspended` |
| `/family/kul` | ↪ `/login` | ↪ `/home` | ✅ | ↪ `/analyst` | ↪ `/admin` | ↪ `/suspended` |
| `/family/kul/sesli` | ↪ `/login` | ↪ `/home` | ✅ | ↪ `/analyst` | ↪ `/admin` | ↪ `/suspended` |
| `/admin/kul`, `/admin/kul/:id` | ↪ `/login` | ↪ `/home` | ↪ `/family` | ↪ `/analyst` | ✅ | ↪ `/suspended` |

Bu kurallar Modül 01'deki `resolveRedirect` ile zaten sağlanır (her rol yalnızca kendi ana yolunun altına girer); değişiklik yapılmaz.

## 2. Veritabanı Erişimi

| İşlem | Kim | Nasıl korunur |
|---|---|---|
| Cevapları okuma | `user` ve `family_viewer`: yalnızca **etkin** ve `roles` listesinde kendi rolü geçen cevaplar. `analyst`: hiçbiri. `admin`: hepsi | `kul_answers_select` politikası: `has_role('admin') or (is_active and current_role_code() = any(roles))` |
| Cevap ekleme, güncelleme, silme | Yalnızca `admin` | `kul_answers_admin_write` politikası: `has_role('admin')` (`using` ve `with check`) |
| Geçersiz veri yazma | Kimse | Tablo kısıtları: başlık, cevap ve dizi uzunlukları, kategori, ifade, eylem ve rol değerleri, sıra aralığı (`logic.md` Bölüm 1) |
| Günlük soru sayısı | Herkes yalnızca kendi satırını okur; kimse doğrudan yazamaz | `kul_ai_usage` RLS (yazma politikası yok); sayaç yalnızca `kul_ai_take_quota()` (`security definer`) ile artar ve yalnızca `user`, `family_viewer` çağırabilir |
| `kul-ask` fonksiyonunu çağırma | Giriş yapmış `user` ve `family_viewer` | **Verify JWT** açık; fonksiyon sayacı kullanıcının kendi oturumuyla çağırır, rol uygun değilse 403 |
| Değişikliklerin izlenmesi | — | `kul_answers_audit` tetikleyicisi her ekleme, güncelleme ve silmeyi `audit_logs` tablosuna yazar; admin Denetim kayıtları ekranında `Kül cevabı` olarak görür |

Uygulamadaki rol süzmesi (`kulActionPath`) yalnızca kolaylıktır; güvenlik RLS'ten gelir. İstemci `fetchActive()` sorgusunu değiştirse bile başka rolün veya pasif cevapları okuyamaz.

Yerel PostgreSQL üzerinde denenen sonuçlar (37 cevap, biri pasif yapıldı):

| Hesap | Gördüğü satır | Yazma denemesi |
|---|---|---|
| `user` | 34 | Güncelleme 0 satır etkiler; ekleme RLS hatası verir |
| `family_viewer` | 29 | Aynı |
| `analyst` | 0 | Aynı |
| `admin` | 37 | Başarılı; denetim kaydı oluşur. `roles` içinde `admin` geçen satır kısıt hatası verir |

## 3. Gizlilik

- Hazır cevapla karşılanan sorular hiçbir yere **gönderilmez**; eşleştirme telefonda yapılır. Cevap listesinin indirilmesi soruyu içermez.
- Hazır cevabı olmayan soru, akıllı cevaplar açıksa, kullanıcının adı ve kişisel bilgileri (IBAN, kart, TC kimlik no, telefon, hitaptan sonraki ad) gizlenerek son 6 mesajla birlikte `kul-ask` üzerinden Google Gemini'ye gider (`logic.md` Bölüm 10.4–10.5). Kullanıcı bunu gizlilik notunda görür ve **Ayarlar**'dan kapatabilir; kapalıyken yazdıkları telefondan çıkmaz.
- Sorular ve cevaplar hiçbir tabloda, günlükte veya telefonda saklanmaz; yazışma yalnızca bellekte tutulur ve panel kapanınca silinir. Sunucuda yalnızca kişi başına günlük soru sayısı tutulur.
- Gemini anahtarı yalnızca Supabase secret olarak durur; uygulamaya, `.env`'e ve repoya girmez.
- Ses tanıma ve konuşma Android'in kendi servisleriyle yapılır. Konuşmanın yazıya çevrilmesi telefonun ses tanıma servisine (çoğu telefonda Google) bağlıdır; bu servis kendi gizlilik kurallarına göre çalışır. Uygulama ses kaydı tutmaz ve sesi kendisi hiçbir yere göndermez.
- Mikrofon izni yalnızca sesli mod açıldığında istenir; uygulama arka planda dinlemez.
- Önbellekteki cevap listesi ve Kül'ün ana sayfadaki yeri çıkış yapılınca silinir; sonraki hesap önceki hesabın rolüne ait cevapları görmez.

## 4. Kötüye Kullanıma Karşı Önlemler

| Risk | Önlem |
|---|---|
| Kullanıcının Kül'e yanlış veya zararlı bir cevap eklemesi | Yazma yalnızca admin'e açıktır (RLS) |
| Admin'in hatalı bir cevabı yayına alması | Cevaplar sabit metindir ve kod çalıştırmaz; her değişiklik denetim kaydına yazılır, admin `Etkin` anahtarıyla cevabı anında kapatabilir |
| Cevap içindeki düğmeyle yetkisiz ekrana gitmek | Düğmenin yolu `kulActionPath` ile role göre seçilir; yol yine de açılsa `resolveRedirect` kendi ana sayfasına döndürür. `action` değeri tablo kısıtıyla on eylemle sınırlıdır, serbest bir yol yazılamaz |
| Çok uzun girdiyle uygulamayı yavaşlatmak | Soru en fazla 200 karakterdir; cevap sayısı küçüktür ve eşleştirme her soruda bir kez çalışır |
| Yapay zekâ kotasını tüketmek veya maliyet çıkarmak | Kişi başına günde 30 soru (`kul_ai_take_quota`), 12 saniye zaman aşımı, yalnızca iki rol |
| Yapay zekâyı konu dışına çekmek veya rol değiştirmeye kandırmak | Sistem talimatı sunucudadır ve değiştirilemez; Kül yalnızca dolandırıcılık ve Külyutmaz hakkında konuşur, rol değiştirme denemelerine uymaz, şifre ve kod istemez |
| Kül'ün tespit motorunun yerine geçmesi | Kül mesaj puanı vermez; "Bu mesaj dolandırıcı mı?" sorusu Mesaj analizi ekranına yönlendirir |
