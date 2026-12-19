# Külyutmaz – Prompt Günlüğü

Her çalıştırmadan sonra bir satır eklenir. "Sonuç" sütunu: **Başarılı**, **Düzeltme gerekti** veya **Başarısız**. Düzeltme gerektiyse hangi dokümanın neden değiştirildiği "Not" sütununa yazılır.

| Tarih | Adım | Kullanılan dosyalar | Sonuç | Not |
|---|---|---|---|---|
| 14.12.2026 | 0 | base.md, rule.md, veritabani.md, kurulum.md | Düzeltme gerekti | Uygulama çalıştı. Varsayımlar kurulum.md'ye işlendi: INTERNET izni, publishableKey, otomatik yeniden denemenin kapatılması, pubspec açıklaması. |
| 14.12.2026 | 0 (düzeltme) | kurulum.md (güncel) | Başarılı | .gitignore: pubspec.lock repoya dahil edildi, .idea/ ve *.iml hariç tutuldu. Tüm kabul kriterleri sağlandı. |
| 18.12.2026 | 1 | base.md, rule.md, veritabani.md, moduller/01-kimlik-dogrulama/* | Düzeltme gerekti | Uygulama çalıştı. Şifre güncellenemediğinde oturum açık kalıyordu; logic.md 7.4'e oturum kapatma adımı eklendi, rule.md ve screen.md varsayımlarla güncellendi. |
| 18.12.2026 | 1 (düzeltme) | moduller/01-kimlik-dogrulama/* (güncel) | Başarılı | Şifre sıfırlama hata akışı ve EmailField enabled parametresi eklendi. Telefonda kayıt, giriş, şifre sıfırlama, rol yönlendirme ve askıya alma denendi. |
| 19.12.2026 | 2 | base.md, rule.md, veritabani.md, moduller/02-tespit-motoru/* | Düzeltme gerekti | Uygulama çalıştı, 89 test geçti. base.md'deki internetsiz açılış kriteri Modül 01 ile çelişiyordu, düzeltildi. Varsayımlar (yenileme hatası, +0 gösterimi, sürüm kontrolü) logic.md ve screen.md'ye işlendi. Kod değişmedi. Telefonda kurallar ekranı ve uçak modu denendi. |
| 19.12.2026 | T | base.md, rule.md, tasarim.md | Düzeltme gerekti | Uygulama çalıştı, 95 test geçti. Açılış ekranında uyarlanabilir ikon kullanımı ve temadaki tam genişlik buton kuralı düzeltildi. Logo boyutu ve alan kenarlığı varsayımları tasarim.md'ye işlendi. |
| 19.12.2026 | T (düzeltme) | tasarim.md (güncel) | Başarılı | Telefonda uygulama ikonu, açılış ekranı, açık ve koyu tema, çıkış penceresi denendi. |
| 19.12.2026 | 1 (e-posta doğrulama) | moduller/01-kimlik-dogrulama/* (güncel), veritabani.md | Düzeltme gerekti | Kayıtta e-posta doğrulaması eklendi, 97 test geçti. Kayıtlı e-postayla tekrar kayıtta Supabase hata döndürmediği için identities kontrolü logic.md'ye eklendi. Sayaç ve e-posta biçimi varsayımları işlendi. |
| 19.12.2026 | 1 (düzeltme) | moduller/01-kimlik-dogrulama/logic.md (güncel) | Başarılı | identities alanı hiç gelmezse kayıtlı sayılmıyor. Telefonda kayıt, kod doğrulama, yanlış kod, doğrulanmamış hesapla giriş, kodu tekrar gönderme ve kayıtlı e-postayla tekrar kayıt denendi. |
| 2026-12-19 | Modül 03 – Analiz | pdd/base.md, pdd/rule.md, pdd/veritabani.md, pdd/moduller/03-analiz/* | Düzeltme gerekti | compileSdk 37 ve Kotlin eklentisi (AGP 8 uyumu), bekleyen işlerin container.listen ile dinlenmesi, konum izninin kaldırılması ve provider ayrıntıları logic.md ve screen.md'ye işlendi |
| 2026-12-19 | Modül 03 – Release düzeltmesi | pdd/moduller/03-analiz/logic.md | Düzeltme gerekti | Kaynak küçültme release sürümünde bildirim ikonunu siliyordu; keep.xml eklendi (logic.md Bölüm 1.6) |