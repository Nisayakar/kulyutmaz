# Modül 10 – Kül'e Sor (base.md)

## 1. Amaç

Kullanıcının ve aile üyesinin, dolandırıcılık ve uygulamanın kullanımı hakkındaki sorularını **Kül'e yazarak veya sesli sorarak** yanıtlatabilmesi. Kül gündelik selamlaşmaya da karşılık verir ("Merhaba", "Nasılsın?") ve kullanıcıya adıyla seslenir.

> **Ek 2 ile değişti:** Kül önce hazır cevaplarına bakar; karşılığı olmayan sorular kişisel bilgiler gizlenerek yapay zekâya sorulur (`ek-2-yapay-zeka.md`). Aşağıdaki "yapay zekâ kullanmaz" ifadeleri hazır cevap akışı için geçerlidir.

Kül **yapay zekâ kullanmaz** (`pdd/base.md` Bölüm 6, ilke 4). Cevaplar veritabanında hazır durur; uygulama, kullanıcının cümlesini her cevabın örnek sorularıyla karşılaştırır ve anlamca en yakın olanı seçer (`logic.md` Bölüm 3). Kullanıcı aynı şeyi farklı kelimelerle sorsa da ("Ailemi nasıl eklerim?", "anneme davet nasıl gönderirim") aynı cevap gelir. Eşleştirme tamamen telefonda yapılır; kullanıcının soruları Külyutmaz'ın sunucusuna **gönderilmez**. Sesli soruda konuşmayı yazıya telefonun kendi ses tanıma servisi çevirir (`authorization.md` Bölüm 3).

Admin, uygulamayı güncellemeden yeni soru ve cevap ekleyebilir, mevcut cevapları düzenleyebilir ve bir sorunun hangi cevapla eşleştiğini deneyebilir.

## 2. Kapsam

1. `010_kul.sql`: `kul_answers` tablosu (21. tablo), RLS politikaları, denetim kaydı tetikleyicisi ve başlangıç cevapları (`logic.md` Bölüm 1).
2. **Eşleştirici** (`KulMatcher`): Türkçe metni sadeleştirir, kelimeleri ek ve yazım hatalarına dayanıklı biçimde karşılaştırır, en yakın cevabı ve benzerlik puanını bulur (`logic.md` Bölüm 3).
3. **Kül'e sor** sohbet ekranı (`user` ve `family_viewer`): Kül'ün karşılama mesajı, yazışma balonları, öneri çipleri, cevaptaki "ilgili ekrana git" düğmesi.
4. **Sesli soru:** mikrofon düğmesine basıp konuşma; konuşma anlık olarak yazıya dönüşür ve bitince soru gönderilir (`speech_to_text`).
5. **Sesli cevap:** Kül'ün cevabı telefonun Türkçe sesiyle okunur (`flutter_tts`); üst çubuktaki hoparlör düğmesiyle açılıp kapanır.
6. Ana sayfalarda (kullanıcı ve aile üyesi) **Kül'e sor** kartı.
7. Admin: **Kül'ün cevapları** listesi, **Soru dene** kutusu, cevap ekleme, düzenleme ve silme ekranı; admin ana sayfasına yedinci kutu.
8. Cevap listesinin telefonda saklanması: internet yokken son indirilen cevaplarla çalışılır.

## 3. Kapsam Dışı

- Yapay zekâ, dil modeli veya harici bir sohbet servisi.
- Sohbet geçmişinin saklanması. Yazışma yalnızca ekran açıkken tutulur; ekrandan çıkınca silinir.
- Kullanıcının sorularının sunucuya kaydedilmesi veya istatistiği.
- Kül'ün mesaj analizi yapması. "Bu mesaj dolandırıcı mı?" gibi sorular kullanıcıyı Mesaj analizi ekranına yönlendirir; puanı her zaman Modül 02'deki tespit motoru verir.
- Analist ve admin rolleri için sohbet ekranı (admin yalnızca cevapları yönetir).
- Türkçe dışındaki diller.

## 4. Kullanılan Veriler

| Veri | Kullanım |
|---|---|
| `kul_answers` (yeni) | Kül'ün cevapları, örnek soruları, anahtar kelimeleri, ifadesi, ilgili ekran ve hangi rollerin göreceği |
| `profiles` | Kullanıcının adı (Kül ilk kelimeyle seslenir) |
| `SharedPreferences` (cihaz) | Son indirilen cevap listesi (`kul_answers_cache`) ve sesli cevap ayarı (`kul_voice_enabled`) |
| Telefonun ses tanıma ve konuşma servisi | Konuşmanın yazıya çevrilmesi ve cevabın okunması (Android'in kendi servisleri) |

## 5. Bu Modülde Oluşan Ekranlar

| Ekran | Route | Rol |
|---|---|---|
| Kül'e sor | `/home/kul`, `/family/kul` | `user`, `family_viewer` |
| Kül'ün cevapları | `/admin/kul` | `admin` |
| Cevap ekle / düzenle | `/admin/kul/:id` (`new` ile ekleme) | `admin` |

Uygulamadaki ekran sayısı 41'den **44**'e, tablo sayısı 20'den **21**'e çıkar. (Ek 2 ile tablo sayısı 22, Ek 3'teki sesli mod ekranıyla ekran sayısı 45 olur.)

## 6. Paketler

`pdd/base.md` Bölüm 3.2'ye iki paket eklenir:

| Paket | Sürüm | Kullanım amacı |
|---|---|---|
| `speech_to_text` | 7.4.0 | Kül'e sesli soru sorulması (telefonun ses tanıma servisi) |
| `flutter_tts` | 4.2.5 | Kül'ün cevabının sesli okunması (telefonun konuşma servisi) |

Paketler `flutter pub add speech_to_text:7.4.0 flutter_tts:4.2.5` ile eklenir. `speech_to_text`'in daha yeni 7.5.0 sürümü Dart 3.12 istediği için kullanılmaz; 7.4.0 Dart 3.11.5 ile çözümlenir ve Android'de `pauseFor` süresini destekleyen ilk sürümdür (`rule.md` Bölüm 4.1'deki 3 saniyelik sessizlik kuralı buna dayanır). Bu sürümler çözümlenemezse Flutter **yükseltilmez**; çalıştırma durdurulur ve hata raporlanır.

## 7. Önceki Adımlarda Değişecek Dosyalar

| Dosya | Değişiklik |
|---|---|
| `pubspec.yaml` | İki paket (Bölüm 6) |
| `android/app/src/main/AndroidManifest.xml` | `RECORD_AUDIO` izni ve `<queries>` içine ses tanıma ile konuşma servisleri (`logic.md` Bölüm 7) |
| `lib/core/router/app_router.dart` | Dört yeni route (`screen.md` Bölüm 3) |
| `lib/screens/home/user_home_screen.dart`, `lib/screens/home/family_home_screen.dart` | **Kül'e sor** kartı (`screen.md` Bölüm 2) |
| `lib/screens/home/admin_home_screen.dart` | Yedinci kutu: **Kül'ün cevapları** (`screen.md` Bölüm 4) |
| `lib/services/permission_service.dart` | Mikrofon izni metotları (`logic.md` Bölüm 7) |
| `lib/services/app_settings_store.dart` | Sesli cevap ayarı (`logic.md` Bölüm 6) |
| `lib/services/admin_input.dart` | `ListItemKind.phrase` (örnek soru) türü (`logic.md` Bölüm 8) |
| `lib/screens/admin/list_item_editor.dart` | `phrase` türünün ipucu metni (`screen.md` Bölüm 6) |
| `lib/services/audit_format.dart` | `kul_answers` tablosunun Türkçe adı `Kül cevabı` ve yeni kolonların Türkçe alan etiketleri (`title` Başlık, `category` Kategori, `mood` İfade, `action` Düğme, `roles` Kimler görsün, `sort_order` Sıra, `examples` Örnek sorular, `answer` Cevap). Denetim ekranına ayrı süzgeç çipi eklenmez; kayıtlar `Tümü` altında görünür |
| `lib/core/constants/app_strings.dart` | Bu modülün metinleri (`rule.md` Bölüm 6) |
| `pdd/base.md`, `pdd/veritabani.md`, `pdd/README.md` | Paketler, 21. tablo, Modül 10 satırı (bu dokümanla birlikte hazır gelir) |

## 8. Elle Yapılacaklar

1. Supabase SQL Editor'da `supabase/migrations/010_kul.sql` çalıştırılır (dosya bu dokümanla birlikte hazır gelir; içeriği `logic.md` Bölüm 1'de anlatılır).
2. Telefonda Türkçe konuşma sesi yoksa: **Ayarlar → Ek ayarlar → Diller ve giriş → Metin okuma çıkışı** bölümünden Google'ın konuşma motorunda Türkçe ses paketi indirilir. (Menü adları telefona göre değişebilir.)

## 9. Kabul Kriterleri

- `flutter analyze` hata ve uyarı vermez, `flutter test` tüm testleri geçer.
- Kullanıcı ana sayfasındaki **Kül'e sor** kartı sohbeti açar; Kül, günün saatine göre selam vererek kullanıcıya adıyla seslenir ve nasıl yardımcı olabileceğini sorar.
- "Merhaba" yazılınca Kül selam verir; "Nasılsın?" yazılınca "İyiyim, teşekkür ederim Elif! … Sen nasılsın?" der; "iyiyim" yazılınca buna sevindiğini söyler.
- "Ailemi nasıl eklerim?", "anneme davet nasıl gönderirim" ve "aileme kod yollamak istiyorum" sorularının üçü de aynı cevabı getirir; cevaptaki **Ailemi aç** düğmesi Ailem ekranını açar.
- "merhba" gibi tek harfi eksik yazılmış bir kelime yine anlaşılır.
- İlgisiz bir soruda ("yarın hava nasıl olacak") Kül bilmediğini söyler ve üç öneri çipi gösterir; yakın ama emin olmadığı bir soruda "Bunu mu sormak istedin?" diye en yakın üç cevabı önerir.
- Mikrofona basıp konuşunca söylenenler anlık olarak giriş alanına yazılır; konuşma bitince soru gönderilir ve cevap gelir. Mikrofon izni verilmezse uygun mesaj çıkar, kalıcı olarak reddedildiyse ayarlara yönlendiren pencere açılır.
- Sesli cevap açıkken Kül'ün cevabı Türkçe okunur; hoparlör düğmesi kapatılınca okunmaz ve ayar uygulama kapanıp açılınca korunur.
- Aile üyesi hesabında sohbet büyük yazıyla açılır; aile üyesine yalnızca onun rolüne uygun cevaplar ve düğmeler gelir (ör. Mesaj analizi düğmesi çıkmaz).
- İnternet kapalıyken sohbet son indirilen cevaplarla çalışır; hiç indirilmemişse hata görünümü ve **Tekrar dene** çıkar.
- Admin **Kül'ün cevapları** ekranında yeni bir cevap ekler (ör. örnek soru "Kül en sevdiğin renk ne"); kullanıcı sohbet ekranını yeniden açınca bu soru cevaplanır. **Soru dene** kutusu bir cümlenin hangi cevapla, yüzde kaç benzerlikle eşleştiğini gösterir.
- Kullanıcı ve aile üyesi `kul_answers` tablosuna yazamaz; pasif cevapları ve kendi rolüne ait olmayan cevapları okuyamaz (RLS).
