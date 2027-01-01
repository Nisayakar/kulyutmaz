# Külyutmaz – Yayın: İmzalı Release APK (yayin.md)

> Teslim, imzalı bir release APK ile yapılır (`pdd/base.md` Bölüm 7). Bu dosya imza anahtarının oluşturulmasını, Android derleme ayarını ve APK'nın denenmesini tanımlar. Google Play'e yükleme yapılmaz.

## 0. Güvenlik

- İmza anahtarı (`.jks`) ve şifreleri **repoya girmez**. Anahtar dosyası repo klasörünün dışında durur.
- Şifreler yalnızca `android/key.properties` dosyasındadır; bu dosya `.gitignore`'dadır.
- Anahtar kaybolursa aynı uygulamanın güncellemesi imzalanamaz. Bu yüzden `.jks` dosyasının bir yedeği alınır (ör. bir USB bellek).

## 1. Anahtarın oluşturulması (geliştirici yapar)

PowerShell'de, repo klasörünün dışında:

```powershell
keytool -genkey -v -keystore "$HOME\kulyutmaz-upload.jks" -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

`keytool` bulunamazsa Android Studio'nun JDK'sı kullanılır: `& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" ...` (aynı parametrelerle). Sorulan şifre iki yerde aynı verilir; ad ve kurum bilgileri serbesttir.

## 2. `android/key.properties` (geliştirici yapar, repoya girmez)

```
storePassword=<anahtar şifresi>
keyPassword=<anahtar şifresi>
keyAlias=upload
storeFile=C:/Users/PC/kulyutmaz-upload.jks
```

`storeFile` yolunda ters bölü yerine düz bölü (`/`) kullanılır.

## 3. Derleme ayarı (Claude Code yapar)

### 3.1 `.gitignore`

Kök `.gitignore` dosyasında (ve varsa `android/.gitignore`'da) şu satırlar yoksa eklenir: `key.properties`, `*.jks`, `*.keystore`.

### 3.2 `android/app/build.gradle.kts`

Dosyanın başına (mevcut `plugins { ... }` bloğundan sonra) şu bölüm eklenir:

```kotlin
import java.io.FileInputStream
import java.util.Properties

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}
```

(`import` satırları Kotlin kuralı gereği dosyanın en üstüne, `plugins` bloğundan önce yazılır.)

`android { ... }` bloğunun içine, `buildTypes`'tan önce:

```kotlin
signingConfigs {
    create("release") {
        if (keystorePropertiesFile.exists()) {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = file(keystoreProperties["storeFile"] as String)
            storePassword = keystoreProperties["storePassword"] as String
        }
    }
}
```

`buildTypes { release { ... } }` içindeki `signingConfig` satırı şu olur (diğer ayarlar, ör. kaynak küçültme, aynen kalır):

```kotlin
signingConfig = if (keystorePropertiesFile.exists()) {
    signingConfigs.getByName("release")
} else {
    signingConfigs.getByName("debug")
}
```

`key.properties` yoksa (ör. projeyi başkası klonladıysa) release derlemesi hata vermez, debug anahtarıyla imzalanır.

Kodda, paketlerde, `pubspec.yaml`'da ve sürüm numarasında başka değişiklik yapılmaz.

## 4. Derleme ve deneme (geliştirici yapar)

```powershell
flutter clean
flutter build apk --release
```

Çıktı: `build/app/outputs/flutter-apk/app-release.apk`.

Telefonda:

1. Telefondaki debug sürümü **kaldırılır** (imzaları farklı olduğu için üzerine kurulamaz). Telefondaki yerel veriler (son analizler, ayarlar) silinir; hesap ve sunucudaki veriler durur.
2. APK telefona kopyalanıp kurulur (ya da `flutter install --release`).
3. Denenecekler:
   - Giriş ve internetsiz açılış
   - Otomatik SMS koruması: başka telefondan sahte SMS gönderilir, bildirim gelmeli (release'te kaynak küçültme açık olduğu için önemli; Modül 03 `logic.md`)
   - Uygulama kapalıyken hesap bildirimi (FCM)
   - Kül'e sor (hazır cevap ve yapay zekâ)
   - Gece Nöbeti

### 4.1 Kurulumda karşılaşılanlar (1 Ocak 2027, Xiaomi / HyperOS)

- **Play Protect engeli:** APK WhatsApp ya da dosya yöneticisinden açılınca Play Protect "Uygulama, cihazınızı korumak için engellendi" der. Neden: uygulama SMS okuma izni istiyor ve Play Store dışından geliyor. Sahte SMS uygulamaları da tam bu yolla yayıldığı için Google bu kurulumları engeller. Uygulamadan aşılamaz, aşılmaya çalışılmaz. Çözüm: USB ile `flutter install --release` ya da Play Store → Play Protect → ayarlar → "Uygulamaları Play Protect ile tara" geçici olarak kapatılır, kurulumdan sonra yeniden açılır.
- **Kısıtlanan ayarlar:** Dosyadan kurulan uygulamada SMS izni kilitli olabilir. Ayarlar → Uygulamalar → Külyutmaz → "Kısıtlanan ayarlara izin ver" açılır.
- **Arka planda SMS alımı için:** "Kullanılmıyorsa uygulama etkinliğini duraklat" kapalı; Pil → "Kısıtlama yok"; Diğer izinler → "Servis kısa mesajları", "Kilit ekranında görüntüle", "Arka planda çalışırken yeni pencereler açın" izinli; Güvenlik → Otomatik başlatma açık. Uygulama yeniden kurulunca bu ayarlar sıfırlanır.
- Bu ayarlardan sonra gelen SMS uyarısı ekran kapalıyken ve şarj kablosu takılı değilken de geldi.

## 5. Teslim

APK dosyası repoya eklenmez. GitHub'da **Releases → Draft a new release** ile `v1.0.0` etiketiyle yüklenir ya da hocanın istediği yolla teslim edilir.
