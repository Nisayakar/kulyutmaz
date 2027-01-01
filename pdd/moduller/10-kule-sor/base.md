# Modül 10 – Kül'e Sor (base.md)

## 1. Amaç

Kullanıcının ve aile üyesinin, dolandırıcılık ve uygulamanın kullanımı hakkındaki sorularını **Kül'e yazarak veya sesli sorarak** yanıtlatabilmesi. Kül gündelik selamlaşmaya da karşılık verir ("Merhaba", "Nasılsın?") ve kullanıcıya adıyla seslenir.

Kül önce **hazır cevaplarına** bakar. Cevaplar veritabanında durur; uygulama, kullanıcının cümlesini her cevabın örnek sorularıyla karşılaştırır ve anlamca en yakın olanı seçer (`logic.md` Bölüm 3). Kullanıcı aynı şeyi farklı kelimelerle sorsa da ("Ailemi nasıl eklerim?", "anneme davet nasıl gönderirim") aynı cevap gelir. Eşleştirme tamamen telefonda yapılır; hazır cevapla karşılanan soru hiçbir yere gönderilmez.

Hazır cevabı olmayan sorular, **akıllı cevaplar** açıksa, kişisel bilgiler gizlenerek bir Supabase Edge Function (`kul-ask`) üzerinden Google Gemini'ye sorulur (`logic.md` Bölüm 10). Yapay zekâ yalnızca bu sohbette kullanılır; mesaj analizinde kullanılmaz (`pdd/base.md` Bölüm 6, ilke 4). Yapay zekâya ulaşılamazsa Kül hazır cevaplarla devam eder.

Kül ekranda bir karakter olarak durur: ana sayfanın köşesinde süzülür, dokununca sohbet alttan açılan bir panelde açılır. Sesli konuşmak için ayrı, tam ekran bir **sesli mod** vardır; konuşmayı yazıya telefonun kendi ses tanıma servisi çevirir, cevabı telefonun Türkçe sesi okur (`authorization.md` Bölüm 3).

Admin, uygulamayı güncellemeden yeni soru ve cevap ekleyebilir, mevcut cevapları düzenleyebilir ve bir sorunun hangi cevapla eşleştiğini deneyebilir.

## 2. Kapsam

1. `010_kul.sql`: `kul_answers` tablosu (21. tablo), RLS politikaları, denetim kaydı tetikleyicisi ve başlangıç cevapları (`logic.md` Bölüm 1).
2. **Eşleştirici** (`KulMatcher`): Türkçe metni sadeleştirir, kelimeleri ek ve yazım hatalarına dayanıklı biçimde karşılaştırır, en yakın cevabı ve benzerlik puanını bulur (`logic.md` Bölüm 3).
3. **Ana sayfadaki Kül** (`KulBuddy`, kullanıcı ve aile üyesi): köşede süzülen, el sallayıp adıyla selam veren, sürüklenebilen Kül (`screen.md` Bölüm 2).
4. **Yazışma paneli** (`user` ve `family_viewer`): alttan açılan panel; Kül'ün karşılama mesajı, yazışma balonları, öneri çipleri, cevaptaki "ilgili ekrana git" düğmesi (`screen.md` Bölüm 1).
5. **Akıllı cevaplar:** hazır cevabı olmayan sorunun maskelenerek yapay zekâya sorulması; `011_kul_ai.sql` (`kul_ai_usage`, 22. tablo, günlük 30 soru sınırı) ve `kul-ask` Edge Function'ı (`logic.md` Bölüm 10). Ayarlar ekranında açılıp kapanır.
6. **Sesli mod** (`{basePath}/kul/sesli`): tam ekran, eller serbest konuşma; dinleme (`speech_to_text`) ve okuma (`flutter_tts`) döngüsü (`screen.md` Bölüm 7, `logic.md` Bölüm 11).
7. **Kül'ün sesi** paneli: telefondaki Türkçe seslerin dinlenip seçilmesi ve ses tonu (`screen.md` Bölüm 8).
8. Admin: **Kül'ün cevapları** listesi, **Soru dene** kutusu, cevap ekleme, düzenleme ve silme ekranı; admin ana sayfasına yedinci kutu.
9. Cevap listesinin telefonda saklanması ve ana sayfada önceden indirilmesi: internet yokken son indirilen cevaplarla çalışılır.

## 3. Kapsam Dışı

- Hazır cevabı olan sorunun yapay zekâya gönderilmesi.
- Sohbet geçmişinin saklanması. Yazışma yalnızca ekran açıkken tutulur; ekrandan çıkınca silinir.
- Kullanıcının sorularının veya cevapların sunucuya kaydedilmesi (yalnızca kişi başına günlük soru sayısı tutulur).
- Kül'ün mesaj analizi yapması. "Bu mesaj dolandırıcı mı?" gibi sorular kullanıcıyı Mesaj analizi ekranına yönlendirir; puanı her zaman Modül 02'deki tespit motoru verir.
- Analist ve admin rolleri için sohbet ekranı (admin yalnızca cevapları yönetir).
- Türkçe dışındaki diller.

## 4. Kullanılan Veriler

| Veri | Kullanım |
|---|---|
| `kul_answers` (yeni) | Kül'ün cevapları, örnek soruları, anahtar kelimeleri, ifadesi, ilgili ekran ve hangi rollerin göreceği |
| `profiles` | Kullanıcının adı (Kül ilk kelimeyle seslenir) |
| `kul_ai_usage` (yeni) | Kişi başına günlük akıllı cevap sayısı (soru ve cevap saklanmaz) |
| `SharedPreferences` (cihaz) | Son indirilen cevap listesi (`kul_answers_cache`), akıllı cevaplar ayarı (`kul_ai_enabled`), seçilen ses ve ton (`kul_voice_name`, `kul_voice_pitch`), ana sayfadaki Kül'ün yeri (`kul_buddy_position`) |
| Telefonun ses tanıma ve konuşma servisi | Sesli modda konuşmanın yazıya çevrilmesi ve cevabın okunması (Android'in kendi servisleri) |
| Google Gemini (`kul-ask` üzerinden) | Hazır cevabı olmayan, maskelenmiş soru ve son 6 mesaj |

## 5. Bu Modülde Oluşan Ekranlar

| Ekran | Route | Rol |
|---|---|---|
| Kül'e sor (yazışma paneli) | `/home/kul`, `/family/kul` | `user`, `family_viewer` |
| Sesli mod | `/home/kul/sesli`, `/family/kul/sesli` | `user`, `family_viewer` |
| Kül'ün cevapları | `/admin/kul` | `admin` |
| Cevap ekle / düzenle | `/admin/kul/:id` (`new` ile ekleme) | `admin` |

Uygulamadaki ekran sayısı 41'den **45**'e, tablo sayısı 20'den **22**'ye çıkar (`kul_answers`, `kul_ai_usage`). Kül'ün sesi paneli ekran sayılmaz.

## 6. Paketler

`pdd/base.md` Bölüm 3.2'ye iki paket eklenir:

| Paket | Sürüm | Kullanım amacı |
|---|---|---|
| `speech_to_text` | 7.4.0 | Kül'e sesli soru sorulması (telefonun ses tanıma servisi) |
| `flutter_tts` | 4.2.5 | Kül'ün cevabının sesli okunması (telefonun konuşma servisi) |

Paketler `flutter pub add speech_to_text:7.4.0 flutter_tts:4.2.5` ile eklenir. `speech_to_text`'in daha yeni 7.5.0 sürümü Dart 3.12 istediği için kullanılmaz; 7.4.0 Dart 3.11.5 ile çözümlenir ve Android'de `pauseFor` süresini destekleyen ilk sürümdür (`rule.md` Bölüm 4, madde 4'teki 3 saniyelik sessizlik kuralı buna dayanır). Bu sürümler çözümlenemezse Flutter **yükseltilmez**; çalıştırma durdurulur ve hata raporlanır.

## 7. Önceki Adımlarda Değişecek Dosyalar

| Dosya | Değişiklik |
|---|---|
| `pubspec.yaml` | İki paket (Bölüm 6) |
| `android/app/src/main/AndroidManifest.xml` | `RECORD_AUDIO` izni ve `<queries>` içine ses tanıma ile konuşma servisleri (`logic.md` Bölüm 7) |
| `lib/core/router/app_router.dart` | Altı yeni route (`screen.md` Bölüm 3) |
| `lib/widgets/role_home_scaffold.dart` | `overlay` parametresi (`screen.md` Bölüm 2.1) |
| `lib/widgets/kul_mascot.dart` | `speaking`, `waving`, `onWaveEnd` (`screen.md` Bölüm 9) |
| `lib/screens/home/user_home_screen.dart`, `lib/screens/home/family_home_screen.dart` | `overlay: KulBuddy(basePath: ...)` (`screen.md` Bölüm 2) |
| `lib/screens/account/settings_screen.dart` | **Kül** bölümü: Akıllı cevaplar anahtarı (`screen.md` Bölüm 10) |
| `lib/providers/auth_provider.dart` | Çıkışta `kul_answers_cache` ve `kul_buddy_position` silinir |
| `lib/screens/home/admin_home_screen.dart` | Yedinci kutu: **Kül'ün cevapları** (`screen.md` Bölüm 4) |
| `lib/services/permission_service.dart` | Mikrofon izni metotları (`logic.md` Bölüm 7) |
| `lib/services/app_settings_store.dart` | `kul_ai_enabled`, `kul_voice_name`, `kul_voice_pitch`, `kul_buddy_position` (`logic.md` Bölüm 6.3) |
| `lib/services/admin_input.dart` | `ListItemKind.phrase` (örnek soru) türü (`logic.md` Bölüm 8) |
| `lib/screens/admin/list_item_editor.dart` | `phrase` türünün ipucu metni (`screen.md` Bölüm 6) |
| `lib/services/audit_format.dart` | `kul_answers` tablosunun Türkçe adı `Kül cevabı` ve yeni kolonların Türkçe alan etiketleri (`title` Başlık, `category` Kategori, `mood` İfade, `action` Düğme, `roles` Kimler görsün, `sort_order` Sıra, `examples` Örnek sorular, `answer` Cevap). Denetim ekranına ayrı süzgeç çipi eklenmez; kayıtlar `Tümü` altında görünür |
| `lib/core/constants/app_strings.dart` | Bu modülün metinleri (`rule.md` Bölüm 6) |
| `pdd/base.md`, `pdd/veritabani.md`, `pdd/README.md` | Paketler, 21. ve 22. tablo, Modül 10 satırı (bu dokümanla birlikte hazır gelir) |

## 8. Elle Yapılacaklar

Menü adları zamanla ve telefona göre değişebilir; aşağıdakiler yaklaşık yollardır.

1. Supabase SQL Editor'da `supabase/migrations/010_kul.sql`, ardından `supabase/migrations/011_kul_ai.sql` çalıştırılır (dosyalar hazır gelir; içerikleri `logic.md` Bölüm 1 ve 10.1'de anlatılır).
2. **Gemini anahtarı:** `aistudio.google.com` → **Get API key** → **Create API key**. Anahtar kimseyle paylaşılmaz; sohbete, `.env`'e veya repoya yazılmaz.
3. **Fonksiyon:** Supabase → **Edge Functions** → **Deploy a new function** → **Via Editor**; ad `kul-ask`; `supabase/functions/kul-ask/index.ts` dosyasının tamamı yapıştırılır → **Deploy**. **Verify JWT** açık kalır. Dosya sonradan değişirse aynı ekranda **Code** bölümüne yeniden yapıştırılır.
4. **Secret:** **Edge Functions → Secrets** → `GEMINI_API_KEY` (2. adımdaki anahtar). Model değiştirilmek istenirse ayrıca `GEMINI_MODEL`.
5. Fonksiyon kurulmadan da uygulama çalışır: Kül yapay zekâya ulaşamayınca hazır cevaplarla devam eder.
6. Telefonda Türkçe konuşma sesi yoksa ya da başka ses istenirse: **Ayarlar → Metin okuma çıkışı → Google konuşma motoru → Ses verilerini yükle → Türkçe** bölümünden ses paketleri indirilir; uygulamadaki **Kül'ün sesi** panelinde sesler dinlenip biri seçilir.

## 9. Kabul Kriterleri

- `flutter analyze` hata ve uyarı vermez, `flutter test` tüm testleri geçer.
- Kullanıcı ve aile ana sayfasında sağ altta Kül süzülür; uygulama açılınca el sallayıp adıyla selam verir. Sola sürüklenip bırakılınca sola yapışır; uygulama kapatılıp açılınca solda durur.
- Kül'e dokununca yazışma alttan açılır; Kül panelin üst kenarında oturur, günün saatine göre selam vererek kullanıcıya adıyla seslenir. Mesajlar panelin üstünden başlar. Panel aşağı çekilince veya geri tuşuyla kapanır.
- "Merhaba" yazılınca Kül selam verir; "Nasılsın?" yazılınca "İyiyim, teşekkür ederim Elif! … Sen nasılsın?" der; "iyiyim" yazılınca buna sevindiğini söyler. "merhba" gibi tek harfi eksik yazılmış kelime de anlaşılır.
- "Ailemi nasıl eklerim?", "anneme davet nasıl gönderirim" ve "aileme kod yollamak istiyorum" sorularının üçü de aynı hazır cevabı getirir; cevaptaki **Ailemi aç** düğmesi Ailem ekranını açar.
- "Instagram hesabım çalındı, numaram 0532 123 45 67, ne yapmalıyım?" gibi hazır cevabı olmayan bir soruya Kül kısa, uygun bir cevap verir; giden metinde telefon numarası ve kullanıcının adı yoktur.
- "Annem dolandırıldı, 5000 lira gönderdi" gibi bir soruda Kül alarm ifadesine geçer; "Teşekkürler, sayende kurtuldum" gibi bir cümlede sevinir.
- "Yarın hava nasıl olacak" sorusuna Kül bunu bilmediğini ve dolandırıcılık hakkında sorulabileceğini söyler.
- İnternet kapalıyken hazır cevabı olmayan soruda "Bunu henüz bilmiyorum…" veya "Tam emin olamadım…" mesajı ve seçenekler gelir; uygulama hata vermez. Sohbet yalnızca ana sayfa bir kez internetle açıldıktan sonra bile internetsiz açılır ve hazır cevaplarla çalışır.
- **Ayarlar**'da **Akıllı cevaplar** kapatılınca yapay zekâya hiçbir şey gönderilmez ve gizlilik notu değişir. Günlük sınır dolunca Kül "Bugün epey konuştuk…" der; sayı veya "hak" görünmez.
- Yazışmada Kül sesli konuşmaz. Yazı alanı boşken sağdaki ses dalgası düğmesi sesli modu açar; yazı yazınca gönder düğmesine döner.
- Sesli modda koyu ekranın ortasında büyük Kül el sallayıp adıyla selam verir; dinlerken halkaları sesle büyür, düşünürken büyüteçle bakar, konuşurken gagası oynar. Cevap bitince kendiliğinden yeniden dinler. Sesli moddan çıkınca konuşulanlar yazışmada görünür. Mikrofon izni verilmezse izin ve **Ayarlara git** düğmeleri çıkar.
- **Kül'ün sesi** panelinde telefondaki Türkçe sesler listelenir ve dinlenebilir; seçilen ses ve ton uygulama kapanıp açılınca korunur.
- Aile üyesinde yazışma ve sesli modda yazılar büyüktür; aile üyesine yalnızca onun rolüne uygun cevaplar ve düğmeler gelir (ör. Mesaj analizi düğmesi çıkmaz).
- Admin **Kül'ün cevapları** ekranında yeni bir cevap ekler (ör. örnek soru "Kül en sevdiğin renk ne"); kullanıcı sohbeti yeniden açınca bu soru hazır cevapla eşleşir. **Soru dene** kutusu bir cümlenin hangi cevapla, yüzde kaç benzerlikle eşleştiğini gösterir.
- Kullanıcı ve aile üyesi `kul_answers` tablosuna yazamaz; pasif cevapları ve kendi rolüne ait olmayan cevapları okuyamaz (RLS). `kul_ai_usage` tablosuna doğrudan yazamaz.
