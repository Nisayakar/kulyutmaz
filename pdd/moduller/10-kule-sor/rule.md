# Modül 10 – Kül'e Sor: Kurallar (rule.md)

Genel kurallar `pdd/rule.md` dosyasındadır. Bu dosya yalnızca bu modüle özel kuralları içerir.

## 1. Sohbet

1. Sohbet ekranı açılınca önce cevap listesi yüklenir (`logic.md` Bölüm 5). Liste gelince Kül'ün **karşılama mesajı** eklenir:
   `{selam} {ad}! Ben Kül. Dolandırıcılık ve Külyutmaz hakkında sorularını yanıtlarım. Bugün sana nasıl yardımcı olabilirim?` (ifade `happy`).
2. `{ad}`, profildeki `full_name`'in ilk kelimesidir. Profil yoksa veya ad boşsa `{ad}` ve önündeki boşluk metinden çıkarılır (`Merhaba! Ben Kül…`).
3. `{selam}` günün saatine göre seçilir (telefonun yerel saati): 05:00–10:59 `Günaydın`, 11:00–16:59 `İyi günler`, 17:00–21:59 `İyi akşamlar`, 22:00–04:59 `İyi geceler`.
4. Kullanıcı en fazla **200 karakter** yazabilir. Boş veya yalnızca boşluk olan soru gönderilmez (gönder düğmesi devre dışıdır).
5. Soru gönderilince kullanıcının balonu eklenir, ardından Kül'ün "yazıyor" göstergesi (üç nokta) çıkar. **600 ms** sonra gösterge kaldırılıp cevap eklenir. Telefonun "Animasyonları kaldır" ayarı açıksa bekleme yapılmaz.
6. Kül cevap beklerken (yazıyor göstergesi varken) yeni soru gönderilemez.
7. Yazışmada en fazla **60** mesaj tutulur; aşılırsa en eski mesajlar silinir (karşılama mesajı dahil).
8. Yazışma ekrandan çıkınca silinir. Hiçbir soru veya cevap telefona ya da sunucuya kaydedilmez.

## 2. Eşleştirme Sonucu

Eşleştiricinin (`logic.md` Bölüm 3) verdiği en yüksek puana göre:

| En yüksek puan | Kül ne yapar |
|---|---|
| **≥ 0,60** | O cevabı verir. Cevapta `{ad}` ve `{selam}` yer tutucuları doldurulur. Kül'ün ifadesi cevabın `mood` değeri olur. Cevabın bir `action` değeri varsa ve kullanıcının rolünde karşılığı varsa balonun altında ilgili ekrana giden düğme çıkar (`logic.md` Bölüm 4) |
| **0,35 – 0,59** | `Tam emin olamadım {ad}. Bunlardan birini mi sormak istedin?` der (ifade `alert`) ve puanı 0,35 ve üzeri olan **en fazla 3** cevabın başlığını çip olarak gösterir |
| **< 0,35** | `Bunu henüz bilmiyorum. Bana dolandırıcılık ya da Külyutmaz hakkında sorabilirsin. Mesela şunlardan birine dokun:` der (ifade `calm`) ve sıralamadaki ilk 3 cevabı (`sort_order`) çip olarak gösterir |

Bir çipe dokunulunca kullanıcının balonu olarak çipin başlığı eklenir ve o cevap eşleştirme yapılmadan doğrudan verilir.

## 3. Öneri Çipleri

- Giriş alanının üstünde yatay kaydırılan bir öneri satırı bulunur.
- İlk açılışta: kullanıcının rolüne uygun, `category` değeri `sohbet` **olmayan** cevaplardan `sort_order`'a göre ilk 6'sının başlığı.
- Bir cevaptan sonra: aynı kategorideki, az önce verilen cevap dışındaki ilk 4 cevabın başlığı. Kategori `sohbet` ise ilk açılıştaki 6 çip gösterilir.

## 4. Ses

### 4.1 Sesli soru

1. Mikrofon düğmesine basılınca önce mikrofon izni kontrol edilir (`logic.md` Bölüm 7):
   - İzin verilmezse SnackBar: `Sesli soru için mikrofon izni gerekiyor.`
   - Kalıcı olarak reddedildiyse pencere: başlık `Mikrofon izni`, metin `Kül'e sesli soru sorabilmek için Ayarlar'dan mikrofon iznini aç.`, düğmeler `Vazgeç` ve `Ayarlara git`.
   - Telefonda ses tanıma servisi yoksa SnackBar: `Bu telefonda ses tanıma kullanılamıyor.`
2. Dinleme başlayınca Kül konuşuyorsa susturulur, giriş alanı boşaltılır ve ipucu `Dinliyorum…` olur. Mikrofon düğmesi `primary` renge döner ve çevresinde nabız atar.
3. Söylenenler anlık olarak giriş alanına yazılır.
4. Konuşma bitince (3 saniye sessizlik, en fazla 20 saniye dinleme veya düğmeye tekrar basılması) dinleme durur. Son metin boş değilse soru **kendiliğinden gönderilir**. Boşsa SnackBar: `Seni duyamadım, bir daha dener misin?`
5. Ses tanıma Türkçe (`tr_TR`) dilinde yapılır. Telefonda Türkçe yoksa telefonun varsayılan dili kullanılır.
6. Ekrandan çıkılınca dinleme durdurulur.

### 4.2 Sesli cevap

1. Sesli cevap ayarı açıksa (`kul_voice_enabled`, varsayılan **açık**) Kül'ün her balonu eklendiğinde metni okunur. Yeni bir balon gelince önceki okuma kesilir.
2. Okuma dili `tr-TR`, hız 0,5, ses perdesi 1,05'tir.
3. Telefonda Türkçe ses yoksa okuma yapılmaz ve bu ekranda **bir kez** SnackBar çıkar: `Telefonunda Türkçe ses paketi yok, Kül yazıyla cevap verecek.` Ayar değişmez.
4. Üst çubuktaki hoparlör düğmesi ayarı açıp kapatır (ikon `Icons.volume_up_outlined` / `Icons.volume_off_outlined`, ipucu `Sesli cevabı kapat` / `Sesli cevabı aç`). Kapatılınca o anki okuma da susar. Ayar telefonda saklanır.
5. Ekrandan çıkılınca okuma durdurulur.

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

| Anahtar | Metin |
|---|---|
| `kulTitle` | `Kül'e sor` |
| `kulHomeCardTitle` | `Kül'e sor` |
| `kulHomeCardSubtitle` | `Aklına takılanı yaz ya da sesli sor` |
| `kulInputHint` | `Kül'e bir şey sor…` |
| `kulListeningHint` | `Dinliyorum…` |
| `kulSendTooltip` | `Gönder` |
| `kulMicTooltip` | `Sesli sor` |
| `kulMicStopTooltip` | `Dinlemeyi bitir` |
| `kulVoiceOnTooltip` | `Sesli cevabı kapat` |
| `kulVoiceOffTooltip` | `Sesli cevabı aç` |
| `kulPrivacyNote` | Ek 2 Bölüm 8 ile değişti |
| `kulTyping` | `Kül yazıyor` (yazıyor göstergesinin anlam etiketi) |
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
