# Külyutmaz – Proje Tabanı (base.md)

> Bu dosya projenin temelidir. Tüm modül dosyaları (`pdd/moduller/`) bu dosyayı, `pdd/rule.md` ve `pdd/veritabani.md` dosyalarını referans alır. Bu dosyayla çelişen hiçbir kod veya doküman kabul edilmez. Bu dosyada açıkça belirtilmeyen bir teknoloji, paket veya özellik projeye eklenmez.

---

## 1. Proje Kimliği

| Alan | Değer |
|---|---|
| Uygulama adı | Külyutmaz |
| Alt başlık | SMS Dolandırıcılık Tespit ve Uyarı Sistemi |
| Flutter proje adı | `kulyutmaz` |
| Android paket adı (applicationId) | `com.kulyutmaz.app` |
| Hedef platform | Yalnızca Android (iOS, web ve masaüstü hedeflenmez) |
| Minimum Android sürümü | Android 7.0 (minSdk 24) |
| Arayüz dili | Türkçe |
| Backend | Supabase (PostgreSQL veritabanı, Auth, Row Level Security) |

---

## 2. Problem ve Çözüm

**Problem:** Kullanıcılara kurumları (e-Devlet, PTT, kargo firmaları, bankalar) taklit eden sahte SMS'ler gönderilmektedir. Bu mesajlar aciliyet baskısı kurarak kullanıcıyı sahte bir siteye yönlendirir ve kişisel veya finansal bilgilerini çalar.

**Çözüm:** Külyutmaz, gelen SMS'leri cihaz üzerinde kural tabanlı bir tespit motoruyla analiz eder ve riskli mesajlarda kullanıcıyı sebepleriyle birlikte uyarır. Kullanıcılar şüpheli mesajları maskelenmiş olarak sisteme ihbar edebilir. Aynı dolandırıcılık kampanyası yeterli sayıda farklı kullanıcı tarafından ihbar edildiğinde sistem onu otomatik olarak doğrular. Belirsiz durumlar ve itirazlar analistler tarafından incelenir. Kullanıcılar doğrulanmış dolandırıcılıklar hakkında aile üyelerini uyarabilir.

---

## 3. Teknolojiler ve Sürümler

### 3.1 Ortam

| Teknoloji | Sürüm |
|---|---|
| Flutter | 3.41.9 (stable kanal) |
| Dart | 3.11.5 |
| Supabase | Bulut (supabase.com), ücretsiz plan |
| Veritabanı | PostgreSQL (Supabase içinde) |

### 3.2 Paketler

Projede yalnızca aşağıdaki paketler kullanılır. `pubspec.yaml` dosyasına bu paketler **tam olarak bu sürümlerle** (önünde `^` olmadan) yazılır.

| Paket | Sürüm | Kullanım amacı |
|---|---|---|
| `supabase_flutter` | 2.18.5 | Supabase bağlantısı, kimlik doğrulama, veritabanı işlemleri |
| `flutter_riverpod` | 3.3.2 | Durum (state) yönetimi |
| `go_router` | 17.5.0 | Sayfa yönlendirme ve rol bazlı sayfa koruması |
| `flutter_dotenv` | 6.0.2 | Supabase adresi ve anahtarının `.env` dosyasından okunması |
| `another_telephony` | 0.4.1 | Gelen SMS'lerin dinlenmesi |
| `flutter_local_notifications` | 22.3.3 | Cihaz üzerinde risk bildirimi gösterilmesi |
| `permission_handler` | 13.0.2 | SMS ve bildirim izinlerinin istenmesi |
| `receive_sharing_intent` | 1.9.0 | Android paylaş menüsünden metin alınması |
| `shared_preferences` | 2.5.6 | Ayarların ve son analizlerin cihazda saklanması |
| `crypto` | 3.0.8 | Şablon özetinin (SHA-256) hesaplanması |
| `intl` | 0.20.3 | Tarih ve saatlerin Türkçe biçimlendirilmesi |
| `share_plus` | 13.3.1 | Aile davet metninin WhatsApp gibi uygulamalarla paylaşılması (Modül 08) |
| `speech_to_text` | 7.4.0 | Kül'e sesli soru sorulması, telefonun ses tanıma servisiyle (Modül 10) |
| `flutter_tts` | 4.2.5 | Kül'ün cevabının telefonun konuşma servisiyle sesli okunması (Modül 10) |
| `firebase_core` | 5.1.0 | Firebase'in başlatılması (Modül 09 `logic.md` Bölüm 12) |
| `firebase_messaging` | 17.0.1 | Uygulama kapalıyken hesap bildirimlerinin alınması (Modül 09 `logic.md` Bölüm 12) |

Flutter'ın yeni projeye varsayılan olarak eklediği paketler olduğu gibi bırakılır: `cupertino_icons` (1.0.8), geliştirme bağımlılığı olarak `flutter_test` ve `flutter_lints` (6.0.0). Bunların dışında paket eklenmez.

Sürümler, Flutter 3.41.9 / Dart 3.11.5 ortamında `flutter pub add` ile çözümlenip doğrulanmıştır. `share_plus` 13.3.1, Android tarafında en az Android Gradle Plugin 8.12.1, Kotlin 2.2.0 ve Gradle 8.13 ister; proje bunlardan eskiyse yalnızca bu en düşük sürümlere yükseltilir (Modül 08).

---

## 4. Kullanıcı Rolleri

Rollerin ayrıntılı yetkileri her modülün `authorization.md` dosyasında ve `pdd/veritabani.md` dosyasındaki RLS politikalarında tanımlanır.

| Rol | Kod | Sorumluluk |
|---|---|---|
| Admin | `admin` | Sistemin genel yönetimi: kullanıcılar ve roller, tespit kuralları, taklit edilen markalar ve resmi alan adları, kategoriler |
| Analist | `analyst` | Belirsiz ihbarları ve itirazları inceleyip karar verir, güvenilir alan adı önerir |
| Kullanıcı | `user` | Mesaj analizi yapar, mesaj ihbar eder, itiraz eder, aile üyesi ekler ve aileye uyarı gönderir |
| Aile Üyesi | `family_viewer` | Yalnızca kendisine gönderilen uyarıları ve doğrulanmış dolandırıcılık akışını görüntüler |

- Normal kayıt olan her kullanıcı `user` rolünü alır.
- Kayıt olduktan sonra bir yakınının davet kodunu giren kullanıcı `family_viewer` rolüne geçer (Modül 08).
- `analyst` ve `admin` rolleri yalnızca admin tarafından atanır.

---

## 5. Modüller

Uygulama aşağıdaki modüllerden oluşur ve modüller **numara sırasıyla** geliştirilir. Her modülün klasöründe `base.md`, `rule.md`, `logic.md`, `screen.md` ve `authorization.md` dosyaları bulunur.

| No | Klasör | Kapsam |
|---|---|---|
| 01 | `01-kimlik-dogrulama` | Kayıt, giriş, çıkış, şifre sıfırlama, oturum yönetimi, rol bazlı yönlendirme |
| 02 | `02-tespit-motoru` | Kural tabanlı mesaj analizi, risk puanı, açıklamalar |
| 03 | `03-analiz` | Manuel analiz, paylaş menüsü, otomatik SMS izleme, yerel risk bildirimi, son analizler |
| 04 | `04-ihbar-ve-dogrulama` | Kişisel veri maskeleme, mesaj ihbarı, şablon eşleştirme, otomatik topluluk doğrulaması |
| 05 | `05-analist` | İnceleme kuyruğu, analist kararı, itiraz, güvenilir alan adı önerisi |
| 06 | `06-dogrulanmis-akis` | Doğrulanmış dolandırıcılıkların listesi, arama, filtreleme, detay |
| 07 | `07-admin` | Kural, marka, alan adı, kategori, kullanıcı ve rol yönetimi, denetim kaydı |
| 08 | `08-aile` | Davet kodu, aile üyesi kaydı, aileye uyarı gönderme ve görüntüleme |
| 09 | `09-profil-ve-bildirimler` | Uygulama içi bildirimler, profil, ayarlar (tema seçimi: sistem / açık / koyu, bildirim eşiği, "Korumayı güçlendir": pil kısıtlamasından muafiyet ve Xiaomi gibi telefonlarda otomatik başlatma yönlendirmesi) |
| 10 | `10-kule-sor` | Kül'e sor: hazır cevaplarla ve gerektiğinde yapay zekâyla yazılı ve sesli sohbet, cihaz üzerinde soru eşleştirme, adminin cevapları yönetmesi, ana sayfada duran Kül ve sesli mod |
| 11 | `11-gece-nobeti` | Kül'ün Gece Nöbeti: sahte web adreslerini yakalama oyunu, ana sayfa kartı, adminin sahte adresleri yönetmesi |

---

## 6. Temel İlkeler

Bu ilkeler tüm modüller için bağlayıcıdır.

1. **Gizlilik:** SMS içeriği yalnızca kullanıcı "İhbar Et" butonuna bastığında sunucuya gönderilir. Otomatik analiz tamamen cihaz üzerinde yapılır. Kül'e sorulan ve hazır cevabı olmayan sorular kişisel bilgiler gizlenerek yapay zekâya sorulur ve saklanmaz; kullanıcı bunu kapatabilir (Modül 10 `logic.md` Bölüm 10).
2. **Kişisel veri maskeleme:** Sunucuya gönderilen mesajda IBAN, TC kimlik numarası, Türkiye telefon numaraları, kart numaraları ve hitap kalıplarından ("Sayın", "Sn.", "Değerli") hemen sonra gelen kelime maskelenir. Ayrıntılar `04-ihbar-ve-dogrulama` modülündedir.
3. **Açıklanabilir risk:** Uygulama kesin hüküm vermez. 0–100 arası risk puanı ve tetiklenen her kuralın Türkçe açıklamasını gösterir.
4. **Deterministik tespit:** Tespit motoru kural tabanlıdır, yapay zeka veya makine öğrenmesi kullanmaz. Aynı mesaj ve aynı kural seti her zaman aynı sonucu üretir. Kül'e sor (Modül 10) önce aynı ilkeyle hazır cevaplar arasından kelime benzerliğiyle seçim yapar. Yalnızca hazır cevabı olmayan sohbet sorularında, kişisel bilgiler gizlenerek bir yapay zekâ modeline (Google Gemini) danışır (Modül 10 `logic.md` Bölüm 10); mesajların risk puanını her zaman yalnızca tespit motoru verir.
5. **İnsan onayına bağımlı olmayan sistem:** İhbarların çoğu otomatik puanlama ve topluluk doğrulamasıyla çözülür. Analist yalnızca belirsiz durumları ve itirazları inceler.
6. **Backend'de yetkilendirme:** Rol bazlı erişim yalnızca arayüzde buton gizleyerek değil, Supabase Row Level Security (RLS) politikalarıyla veritabanı seviyesinde de uygulanır.
7. **Telefon numaraları listelenmez:** Yanlış suçlama riskine karşı telefon numaraları hiçbir ekranda herkese açık olarak gösterilmez.

---

## 7. Kapsam Dışı

Aşağıdakiler bu projede **yapılmaz**:

- iOS, web ve masaüstü desteği
- Yapay zeka veya makine öğrenmesi tabanlı tespit (mesajların risk puanı yalnızca kural tabanlı motordan gelir)
- Kullanıcılar arasında uygulama içi mesajlaşma veya sohbet
- Ücretli API'ler ve Google Gemini (ücretsiz katman, yalnızca Kül'e sor, Modül 10 Ek 2) ile Firebase Cloud Messaging (ücretsiz, yalnızca hesap bildirimlerinin iletilmesi, Modül 09 `logic.md` Bölüm 12) dışındaki harici API'ler (alan adı yaşı sorgulama vb.)
- Telefon araması dolandırıcılığı tespiti
- Google Play Store'a yükleme (teslim, imzalı release APK ile yapılır)

---

## 8. Terimler Sözlüğü

Arayüzde Türkçe terimler kullanılır. Kodda ve veritabanında parantez içindeki İngilizce karşılıklar kullanılır.

| Terim | Anlamı |
|---|---|
| Analiz | Bir mesajın tespit motorundan geçirilip risk puanı ve tetiklenen kuralların hesaplanması |
| Risk puanı (risk score) | 0–100 arası, tetiklenen kuralların puanlarından hesaplanan değer |
| Kural | Tespit motorunun mesajda aradığı tek bir işaret (ör. link kısaltıcı kullanımı) |
| Taklit alan adı | Resmi bir kurumun alan adına benzeyen ama ona ait olmayan alan adı |
| İhbar (report) | Kullanıcının şüpheli bir mesajı maskelenmiş olarak sisteme göndermesi. Arayüzde "İhbar Et" butonu, kodda ve veritabanında `report` / `reports` adıyla geçer |
| Şablon / fingerprint | Mesajdaki değişken kısımlar atılarak elde edilen iskelet; aynı kampanyanın farklı varyasyonlarını eşleştirir |
| Kampanya (campaign) | Aynı şablona bağlanan ihbarlar grubu |
| Topluluk doğrulaması | Bir kampanyanın yeterli sayıda farklı kullanıcı tarafından ihbar edilmesiyle otomatik olarak "doğrulanmış" statüsü kazanması |
| İtiraz (appeal) | Kullanıcının bir analiz sonucunun yanlış olduğunu bildirmesi |
| Maskeleme | Kişisel verilerin sunucuya gönderilmeden önce gizlenmesi |
| Bildirim (notification) | Uygulama içi bildirimler ekranında listelenen kayıt (ör. "İtirazın sonuçlandı"). Kodda ve veritabanında `notification` / `notifications` adıyla geçer. "İhbar" ile karıştırılmamalıdır |
| Kül'e sor | Kül'e yazılı veya sesli soru sorulan sohbet paneli. Önce `kul_answers` tablosundaki hazır cevaplar telefonda eşleştirilir; karşılığı yoksa soru, kişisel bilgiler gizlenerek `kul-ask` Edge Function üzerinden yapay zekâya sorulur (Modül 10) |
| Gece Nöbeti | Kül'ün oyunu: düşen web adreslerinden sahte olanlar yakalanır, gerçekler geçirilir; gerçek adresler `brand_domains`, sahteler `game_fake_domains` tablosundan gelir (Modül 11) |
| Yerel bildirim (local notification) | Riskli bir SMS geldiğinde telefonun bildirim çubuğunda gösterilen uyarı. Sunucuya bağlı değildir |

---

## 9. Geliştirme Sırası

Proje, `pdd/README.md` dosyasında belirtilen adımlar sırasıyla uygulanarak geliştirilir. Her adımda yalnızca o adımın dosyalarında tanımlanan işler yapılır, sonraki modüllere ait özellikler önceden eklenmez.
