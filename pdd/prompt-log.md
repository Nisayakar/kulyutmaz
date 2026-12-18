# Külyutmaz – Prompt Günlüğü

Her çalıştırmadan sonra bir satır eklenir. "Sonuç" sütunu: **Başarılı**, **Düzeltme gerekti** veya **Başarısız**. Düzeltme gerektiyse hangi dokümanın neden değiştirildiği "Not" sütununa yazılır.

| Tarih | Adım | Kullanılan dosyalar | Sonuç | Not |
|---|---|---|---|---|
| 14.12.2026 | 0 | base.md, rule.md, veritabani.md, kurulum.md | Düzeltme gerekti | Uygulama çalıştı. Varsayımlar kurulum.md'ye işlendi: INTERNET izni, publishableKey, otomatik yeniden denemenin kapatılması, pubspec açıklaması. |
| 14.12.2026 | 0 (düzeltme) | kurulum.md (güncel) | Başarılı | .gitignore: pubspec.lock repoya dahil edildi, .idea/ ve *.iml hariç tutuldu. Tüm kabul kriterleri sağlandı. |
| 18.12.2026 | 1 | base.md, rule.md, veritabani.md, moduller/01-kimlik-dogrulama/* | Düzeltme gerekti | Uygulama çalıştı. Şifre güncellenemediğinde oturum açık kalıyordu; logic.md 7.4'e oturum kapatma adımı eklendi, rule.md ve screen.md varsayımlarla güncellendi. |
| 18.12.2026 | 1 (düzeltme) | moduller/01-kimlik-dogrulama/* (güncel) | Başarılı | Şifre sıfırlama hata akışı ve EmailField enabled parametresi eklendi. Telefonda kayıt, giriş, şifre sıfırlama, rol yönlendirme ve askıya alma denendi. |