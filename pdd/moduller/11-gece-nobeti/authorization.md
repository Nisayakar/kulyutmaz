# Modül 11 – Kül'ün Gece Nöbeti: Yetkilendirme (authorization.md)

## 1. Ekran Erişimi

| Ekran | `user` | `family_viewer` | `analyst` | `admin` |
|---|---|---|---|---|
| `/home/oyun` | ✅ | ↪ `/family` | ↪ `/analyst` | ↪ `/admin` |
| `/family/oyun` | ↪ `/home` | ✅ | ↪ `/analyst` | ↪ `/admin` |
| `/admin/oyun`, `/admin/oyun/:id` | ↪ `/home` | ↪ `/family` | ↪ `/analyst` | ✅ |

Giriş yapmamış kullanıcı `/login`'e, askıya alınmış hesap `/suspended`'a gider. Bu kurallar Modül 01'deki `resolveRedirect` ile zaten sağlanır; değişiklik yapılmaz.

## 2. Veritabanı Erişimi

| İşlem | Kim | Nasıl korunur |
|---|---|---|
| Sahte adresleri okuma | `user`, `family_viewer` (yalnızca etkin), admin (hepsi) | `game_fake_domains_select` politikası; analist 0 satır görür |
| Sahte adres ekleme, düzenleme, silme | Yalnızca admin | `game_fake_domains_admin_write` politikası (`has_role('admin')`) |
| Gerçek adresleri okuma | Giriş yapmış herkes | Mevcut `brand_domains_select` politikası (Adım 0); yeni yetki yoktur |
| Değişikliklerin izi | Admin işlemleri | `game_fake_domains_audit` tetikleyicisi denetim kaydına yazar |

## 3. Gizlilik

- Oyun hiçbir kişisel veri kullanmaz ve sunucuya hiçbir şey göndermez. Sunucudan yalnızca sahte adres listesi okunur.
- Puan, en yüksek puan ve hatalar yalnızca telefonda tutulur. Çıkış yapılınca en yüksek puan ve adres önbelleği silinir (telefonu başka biri kullanabilir).

## 4. Kötüye Kullanıma Karşı Önlemler

| Risk | Önlem |
|---|---|
| Kullanıcının oyuna adres eklemesi ya da açıklamaları değiştirmesi | Yazma politikası yalnızca admin; uygulamada yazma ekranı yalnızca `/admin` altında |
| Admin'in yanlışlıkla gerçek bir resmi adresi "sahte" olarak eklemesi | Form, kural setindeki resmi alan adlarını reddeder (`rule.md` Bölüm 7) |
| Hileli kısmın adreste olmaması (büyüteç boş gösterir) | Veritabanı `check` kısıtı ve form doğrulaması |
| Bozuk ya da çok uzun metinle ekranı taşırmak | Uzunluk kısıtları (adres 80, hileli kısım 40, açıklama 160 karakter) |
