# Modül 02 – Tespit Motoru: Ekranlar (screen.md)

Bu modülün ekranı `lib/screens/detection/` klasöründedir. Genel arayüz kuralları `pdd/rule.md` Bölüm 6'dadır.

## 0. Ortak Widget (`lib/widgets/risk_level_chip.dart`)

`RiskLevelChip`, risk seviyesini renkli bir etiketle gösterir. Bu modülde "Tespit nasıl çalışır?" ekranında, Modül 03'te analiz sonucunda kullanılır.

- Parametre: `RiskLevel level` (zorunlu).
- Görünüm: `Container`, kenar yuvarlaklığı 16, iç boşluk yatayda 12 ve dikeyde 6 piksel. Arka plan seviye renginin `withValues(alpha: 0.12)` hali, yazı `level.label` (`labelLarge`, kalın, seviye renginde).
- Seviye renkleri: `low` → `AppColors.riskLow`, `medium` → `AppColors.riskMedium`, `high` → `AppColors.riskHigh`.

---

## 1. Tespit Nasıl Çalışır? Ekranı

- **Route:** `/how-it-works` · **Sınıf:** `HowItWorksScreen` · **Dosya:** `lib/screens/detection/how_it_works_screen.dart`
- **AppBar:** başlık `Tespit nasıl çalışır?`, solda geri butonu (ekran `context.push` ile açıldığı için otomatik gelir).
- **Veri:** `ruleSetProvider`.
- **Durumlar:**
  - Yükleniyor: `LoadingView`
  - Hata: `ErrorView`, mesaj `errorMessage(error)`, `onRetry` ile `ruleSetProvider` yenilenir (`ref.invalidate`)
  - Etkin kural yok: `EmptyView(message: 'Henüz etkin bir kural yok.', icon: Icons.rule)`
  - Veri: aşağıdaki içerik
- **İçerik:** `RefreshIndicator` içinde `ListView` (16 piksel kenar boşluğu). Aşağı çekince `ref.refresh(ruleSetProvider.future)` çağrılır. Bu çağrının hatası yakalanır, uygulama çökmez; hata varsa ekran hata durumunu gösterir.
  1. **Giriş kartı** (`Card`, 16 piksel iç boşluk):
     - Üstte `Icons.shield_outlined` (`AppColors.primary`) ve yanında `Mesajların cihazında incelenir` (`titleMedium`).
     - Altında (`bodyMedium`): `Külyutmaz bir mesajı aşağıdaki kurallarla inceler. Her kural mesajda bir işaret arar ve puan ekler ya da düşürür. Toplam puan 0 ile 100 arasındadır. Mesajın, sen "İhbar Et" demedikçe hiçbir yere gönderilmez.`
  2. 24 piksel boşluk, başlık `Risk seviyeleri` (`titleMedium`), 8 piksel boşluk.
  3. Üç satır (her biri `Row`: solda `RiskLevelChip`, 12 piksel boşluk, sağında aralık metni `bodyMedium`), satırlar arası 8 piksel:
     - `RiskLevelChip(level: RiskLevel.low)` · `0–39 puan`
     - `RiskLevelChip(level: RiskLevel.medium)` · `40–69 puan`
     - `RiskLevelChip(level: RiskLevel.high)` · `70–100 puan`
  4. 24 piksel boşluk, başlık `Kurallar` (`titleMedium`), 8 piksel boşluk.
  5. Etkin kuralların her biri için bir `Card` içinde `ListTile`. Sıra: puana göre büyükten küçüğe, eşitlikte `id`'ye göre küçükten büyüğe.
     - `title`: kural adı (`name`)
     - `subtitle`: kural açıklaması (`description`)
     - `trailing`: puan metni (`titleMedium`, kalın). 0 ve pozitif puanlar `+40` (0 için `+0`) biçiminde ve `AppColors.riskHigh` renginde, negatif puanlar `−30` biçiminde ve `AppColors.riskLow` renginde (`rule.md` Bölüm 6).
  6. 16 piksel boşluk, ortalanmış `Kural seti sürümü: {version}` (`bodySmall`).

---

## 2. Ana Sayfalardaki Kart (`RoleHomeScaffold`)

Modül 01 `screen.md` Bölüm 5'teki `RoleHomeScaffold` yapısına, veri durumunda karşılama kartının **altına** eklenir:

- 16 piksel boşluk.
- Bir `Card` içinde `ListTile`:
  - `leading`: `Icons.fact_check_outlined`
  - `title`: `Tespit nasıl çalışır?`
  - `subtitle`: `Kuralları ve risk seviyelerini incele`
  - `trailing`: `Icons.chevron_right`
  - `onTap`: `context.push('/how-it-works')`

Kart dört rolün ana sayfasında da görünür. Yükleniyor ve hata durumlarında kart gösterilmez.

---

## 3. Route

`lib/core/router/app_router.dart` dosyasına `GoRoute(path: '/how-it-works', builder: ... HowItWorksScreen())` eklenir. Erişim kuralları `authorization.md` dosyasındadır.

---

## 4. Metinler

Bu ekrandaki sabit metinler `AppStrings` sınıfına eklenir:

| Sabit | Metin |
|---|---|
| `howItWorksTitle` | `Tespit nasıl çalışır?` |
| `howItWorksSubtitle` | `Kuralları ve risk seviyelerini incele` |
| `howItWorksIntroTitle` | `Mesajların cihazında incelenir` |
| `howItWorksIntroBody` | Bölüm 1, madde 1'deki giriş metni |
| `riskLevelsTitle` | `Risk seviyeleri` |
| `riskRangeLow` | `0–39 puan` |
| `riskRangeMedium` | `40–69 puan` |
| `riskRangeHigh` | `70–100 puan` |
| `rulesTitle` | `Kurallar` |
| `noActiveRules` | `Henüz etkin bir kural yok.` |
| `ruleSetVersion` | `Kural seti sürümü` (ekranda `'${AppStrings.ruleSetVersion}: $version'` biçiminde) |
