# Modül 10 – Kül'e Sor: Kurallar (rule.md)

Genel kurallar `pdd/rule.md` dosyasındadır. Bu dosya yalnızca bu modüle özel kuralları içerir.

## 1. Sohbet

1. Sohbet ekranı açılınca önce cevap listesi yüklenir (`logic.md` Bölüm 5). Liste gelince Kül'ün **karşılama mesajı** eklenir:
   `{selam} {ad}! Ben Kül. Dolandırıcılık ve Külyutmaz hakkında sorularını yanıtlarım. Bugün sana nasıl yardımcı olabilirim?` (ifade `happy`).
2. `{ad}`, profildeki `full_name`'in ilk kelimesidir. Profil yoksa veya ad boşsa `{ad}` ve önündeki boşluk metinden çıkarılır (`Merhaba! Ben Kül…`).
3. `{selam}` günün saatine göre seçilir (telefonun yerel saati): 05:00–10:59 `Günaydın`, 11:00–16:59 `İyi günler`, 17:00–21:59 `İyi akşamlar`, 22:00–04:59 `İyi geceler`.
4. Kullanıcı en fazla **200 karakter** yazabilir. Boş veya yalnızca boşluk olan soru gönderilmez (gönder düğmesi devre dışıdır).
5. Soru gönderilince kullanıcının balonu eklenir, ardından Kül'ün "yazıyor" göstergesi (üç nokta) çıkar. Cevap en az **600 ms** sonra eklenir; yapay zekâ bekleniyorsa cevap gelene kadar gösterge kalır. Telefonun "Animasyonları kaldır" ayarı açıksa ve sesli modda bekleme yapılmaz.
6. Kül cevap beklerken (yazıyor göstergesi varken) yeni soru gönderilemez.
7. Yazışmada en fazla **60** mesaj tutulur; aşılırsa en eski mesajlar silinir (karşılama mesajı dahil).
8. Yazışma panel kapanınca silinir (sesli mod aynı yazışmayı kullanır; sesli moddan yazışmaya dönünce konuşulanlar görünür). Hiçbir soru veya cevap telefona ya da sunucuya kaydedilmez.
9. Yazışmada Kül'ün mesajları **sesli okunmaz**; sesli konuşma yalnızca sesli moddadır (Bölüm 4).

## 2. Cevap Seçimi

Eşleştiricinin (`logic.md` Bölüm 3) verdiği en yüksek puana ve akıllı cevaplar ayarına göre:

| Durum | Kül ne yapar |
|---|---|
| En yüksek puan **≥ 0,60** | Hazır cevabı verir. Cevapta `{ad}` ve `{selam}` yer tutucuları doldurulur. Kül'ün ifadesi cevabın `mood` değeri olur. Cevabın bir `action` değeri varsa ve kullanıcının rolünde karşılığı varsa balonun altında ilgili ekrana giden düğme çıkar (`logic.md` Bölüm 4). Yapay zekâya hiçbir şey gönderilmez |
| Puan < 0,60 **ve** akıllı cevaplar açık | Soru yapay zekâya sorulur (`logic.md` Bölüm 10). Cevap gelince onu verir; ifadeyi yapay zekâ seçer. Puanı 0,35–0,59 olan hazır cevaplar varsa (en fazla 3) cevabın altında seçenek olarak gösterilir |
| Yapay zekâ **günlük sınır doldu** derse | `Bugün epey konuştuk {ad}, biraz dinlenmem lazım. Yarın yine buradayım! Bu arada şunlara göz atabilirsin:` (ifade `sleepy`) ve aşağıdaki iki satırdaki gibi en fazla 3 seçenek. Kullanıcıya sayı veya "hak" kelimesi gösterilmez |
| Yapay zekâ başka bir nedenle cevap veremezse (internet yok, zaman aşımı, sunucu hatası, fonksiyon kurulmamış) veya akıllı cevaplar kapalıysa, puan **0,35 – 0,59** | `Tam emin olamadım {ad}. Bunlardan birini mi sormak istedin?` der (ifade `alert`) ve puanı 0,35 ve üzeri olan **en fazla 3** cevabın başlığını çip olarak gösterir. Kullanıcıya ayrıca hata gösterilmez |
| Aynı durumda puan **< 0,35** | `Bunu henüz bilmiyorum. Bana dolandırıcılık ya da Külyutmaz hakkında sorabilirsin. Mesela şunlardan birine dokun:` der (ifade `calm`) ve sıralamadaki ilk 3 cevabı (`sort_order`) çip olarak gösterir |

- Bir çipe dokunulunca kullanıcının balonu olarak çipin başlığı eklenir ve o cevap eşleştirme yapılmadan doğrudan verilir; yapay zekâya gitmez.
- Akıllı cevaplar ayarı (`kul_ai_enabled`) varsayılan olarak **açıktır**, yalnızca `user` ve `family_viewer`'ın **Ayarlar** ekranında görünür ve çıkışta silinmez (cihaz ayarıdır).
- Kişi başına günde en fazla **30** yapay zekâ sorusu sorulabilir (Türkiye saatine göre gün).

## 3. Öneri Çipleri

- Giriş alanının üstünde yatay kaydırılan bir öneri satırı bulunur.
- İlk açılışta: kullanıcının rolüne uygun, `category` değeri `sohbet` **olmayan** cevaplardan `sort_order`'a göre ilk 6'sının başlığı.
- Bir cevaptan sonra: aynı kategorideki, az önce verilen cevap dışındaki ilk 4 cevabın başlığı. Kategori `sohbet` ise ilk açılıştaki 6 çip gösterilir.

## 4. Sesli Mod

1. Yazışmadaki giriş alanı boşken sağdaki **Sesli konuş** düğmesi sesli modu açar. Sesli mod, yazışmanın üstüne açılan tam ekran bir sayfadır ve yazışmayla aynı sohbeti kullanır.
2. Açılınca mikrofon izni hazırlanır:
   - İzin verilmezse durum `Sesli konuşmak için mikrofon izni gerekiyor` ve `İzin ver` düğmesi; kalıcı olarak reddedildiyse `Ayarlara git` düğmesi.
   - Telefonda ses tanıma servisi yoksa durum `Bu telefonda ses tanıma yok, yazışmadan devam edebilirsin`.
3. İzin varsa Kül el sallar ve `Merhaba {ad}! Seni dinliyorum.` der (sesli; yazışmaya eklenmez). Okuma bitince dinleme başlar.
4. **Dinleme:** Türkçe (`tr_TR`; telefonda yoksa telefonun varsayılan dili). Konuşma 3 saniye sessizlikte veya en fazla 20 saniyede biter. Söylenenler anlık olarak ekranda görünür.
5. Konuşma bitince metin boş değilse soru Bölüm 2'ye göre cevaplanır (yapay zekâ sesli modda en fazla 2 kısa cümle yazar). Boşsa yeniden dinlenir; art arda **ikinci** boş dinlemede durum `Konuşmak için mikrofona dokun` olur.
6. Cevap yazışmaya eklenir ve okunur. Okuma bitince kendiliğinden yeniden dinlenir; kullanıcı telefona dokunmadan art arda soru sorabilir.
7. **Okuma:** dil `tr-TR`, hız 0,5; ses ve ton **Kül'ün sesi** panelinde seçilir (varsayılan: telefonun varsayılan Türkçe sesi, ton **0,95**; ton 0,7–1,3 arasıdır). Telefonda Türkçe ses yoksa cevap yalnızca ekranda görünür, hemen yeniden dinlenir ve bir kez SnackBar çıkar: `Telefonunda Türkçe ses paketi yok, cevaplarımı yazıyla göstereceğim.`
8. **Mikrofon düğmesi:** dinlerken duraklatır, duraklatılmışken dinlemeyi başlatır, Kül düşünürken veya konuşurken konuşmayı kesip dinlemeye geçer.
9. Sesli moddan çıkılınca (✕, **Yazışmaya dön**, geri tuşu) dinleme ve okuma durur. Uygulama arka plana geçince durum duraklatılır ve geri gelince kendiliğinden dinlemeye başlamaz. **Kül'ün sesi** paneli açıkken dinleme duraklar, panel kapanınca yeniden başlar.
10. Mikrofon yalnızca sesli mod açıkken kullanılır; uygulama arka planda dinlemez.

## 5. Admin: Cevap Ekleme ve Düzenleme

| Alan | Kural | Hata metni |
|---|---|---|
| Başlık | trim sonrası 3–60 karakter | `Başlık 3–60 karakter olmalı.` |
| Kategori | `sohbet`, `uygulama`, `dolandiricilik` | — (açılır listeden seçilir) |
| Örnek sorular | 1–20 öğe; her biri trim ve çoklu boşluk sadeleştirmesi sonrası 3–120 karakter; tekrar eden öğe eklenmez | `En az bir örnek soru ekle.`, `Öğe 3–120 karakter olmalı.` |
| Anahtar kelimeler | 0–20 öğe; Modül 07'deki `keyword` kuralı (Türkçe küçük harf, 2–40 karakter) | Modül 07'deki metinler |
| Cevap | trim sonrası 10–600 karakter | `Cevap 10–600 karakter olmalı.` |
| Kül'ün ifadesi | Altı ruh hâlinden biri | — |
| Düğme | Yok veya `logic.md` Bölüm 4 tablosundaki eylemlerden biri | — |
| Kimler görsün | `Kullanıcı` ve `Aile üyesi`'nden en az biri | `En az bir rol seç.` |
| Sıra | 0–999 tam sayı | `Sıra 0–999 arasında bir tam sayı olmalı.` |
| Etkin | açık/kapalı | — |

- Kayıt başarılıysa SnackBar `Cevap kaydedildi.` ve listeye dönülür.
- Silme onay penceresiyle yapılır: başlık `Cevabı sil`, metin `"{başlık}" cevabı silinecek. Bu işlem geri alınamaz.`, düğmeler `Vazgeç` ve `Sil`. Başarılıysa SnackBar `Cevap silindi.`
- Yazma hataları Modül 07'deki gibi gösterilir (`Kayıt bulunamadı.` dahil).
- **Soru dene:** admin bir cümle yazıp `Dene`'ye basınca eşleştirici **etkin** cevaplar üzerinde rol filtresi olmadan çalışır. Sonuç: eşleşme varsa `"{başlık}" · %{puan}` (puan × 100, tam sayıya yuvarlanır); öneri bölgesindeyse `Emin değil. En yakın: "{başlık}" · %{puan}`; yoksa `Eşleşme yok.`

## 6. Arayüz Metinleri

**Yazışma ve ana sayfa:**

| Anahtar | Metin |
|---|---|
| `kulTitle` | `Kül'e sor` |
| `kulBuddyLabel` | `Kül'e sor` (ana sayfadaki Kül'ün anlam etiketi) |
| `kulBuddyGreeting` | `{selam} {ad}! Bir şey sormak ister misin?` |
| `kulPanelClose` | `Kapat` |
| `kulStatusThinking` | `düşünüyor…` |
| `kulStatusTyping` | `yazıyor…` |
| `kulStatusOnline` | `çevrimiçi` |
| `kulInputHint` | `Kül'e bir şey sor…` |
| `kulSendTooltip` | `Gönder` |
| `kulVoiceModeTooltip` | `Sesli konuş` |
| `kulPrivacyNote` | `Kül bilmediği soruları, kişisel bilgilerin gizlenerek yapay zekâya sorar.` (akıllı cevaplar açıkken) |
| `kulPrivacyNoteOffline` | `Kül hazır cevaplarla konuşur. Yazdıkların telefonundan çıkmaz.` (kapalıyken) |
| `kulAiQuota` | `Bugün epey konuştuk {ad}, biraz dinlenmem lazım. Yarın yine buradayım! Bu arada şunlara göz atabilirsin:` |
| `kulTyping` | `Kül yazıyor` (yazıyor göstergesinin anlam etiketi) |
| `kulSpeakingLabel` | `Kül konuşuyor` |

**Sesli mod:**

| Anahtar | Metin |
|---|---|
| `kulVoiceGreeting` | `Merhaba {ad}! Seni dinliyorum.` |
| `kulVoiceStarting` | `Merhaba {ad}!` |
| `kulVoiceListening` | `Seni dinliyorum…` |
| `kulVoiceThinking` | `Düşünüyorum…` |
| `kulVoiceSpeaking` | `Konuşuyorum…` |
| `kulVoicePaused` | `Konuşmak için mikrofona dokun` |
| `kulVoiceNoPermission` | `Sesli konuşmak için mikrofon izni gerekiyor` |
| `kulVoiceAllow` | `İzin ver` |
| `kulVoiceUnavailable` | `Bu telefonda ses tanıma yok, yazışmadan devam edebilirsin` |
| `kulVoiceNoTts` | `Telefonunda Türkçe ses paketi yok, cevaplarımı yazıyla göstereceğim.` |
| `kulVoiceMicStop` | `Dinlemeyi durdur` |
| `kulVoiceMicStart` | `Dinlemeye başla` |
| `kulVoiceBackToChat` | `Yazışmaya dön` |
| `kulVoiceClose` | `Sesli modu kapat` |

**Kül'ün sesi paneli:**

| Anahtar | Metin |
|---|---|
| `kulVoiceTitle` | `Kül'ün sesi` |
| `kulVoiceSubtitle` | `Telefonundaki Türkçe sesleri dinle, Kül'e en çok yakışanı seç.` |
| `kulVoiceDefault` | `Telefonun varsayılan sesi` |
| `kulVoiceItem(n)` | `Ses {n}` |
| `kulVoiceNeedsNetwork` | `internet gerekir` |
| `kulVoicePreview` | `Dinle` |
| `kulVoiceSample` | `Merhaba, ben Kül. Dolandırıcılara karşı seninle nöbetteyim.` |
| `kulVoicePitch` | `Ses tonu` |
| `kulVoiceDeep` | `Kalın` |
| `kulVoiceHigh` | `İnce` |
| `kulVoiceReset` | `Varsayılana dön` |
| `kulVoiceNone` | `Telefonunda Türkçe ses bulunamadı. Ayarlar'dan Metin okuma çıkışı bölümüne girip Google'ın konuşma motoruna Türkçe ses paketini indir.` |

**Ayarlar ekranı:**

| Anahtar | Metin |
|---|---|
| `settingsKulSection` | `Kül` |
| `settingsKulAiTitle` | `Akıllı cevaplar` |
| `settingsKulAiSubtitle` | `Kül bilmediği soruları, kişisel bilgilerin gizlenerek yapay zekâya sorar.` |

**Admin:**

| Anahtar | Metin |
|---|---|
| `kulAdminTitle` | `Kül'ün cevapları` |
| `kulAdminCountSuffix` | `cevap` |
| `kulAdminNew` | `Yeni cevap` |
| `kulAdminEditTitle` | `Cevabı düzenle` |
| `kulAdminTryTitle` | `Soru dene` |
| `kulAdminTryHint` | `Kullanıcı nasıl sorardı?` |
| `kulAdminTryButton` | `Dene` |
| `kulAdminInactive` | `Kapalı` |
| `kulAnswerHelper` | `{ad} kullanıcının adına, {selam} günün saatine göre selama dönüşür.` |

Kategori etiketleri: `sohbet` → `Sohbet`, `uygulama` → `Uygulama`, `dolandiricilik` → `Dolandırıcılık`. İfade etiketleri: `calm` `Sakin`, `scan` `İnceliyor`, `alert` `Şüpheli`, `alarm` `Alarm`, `happy` `Mutlu`, `sleepy` `Uykulu`.
