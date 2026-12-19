class AppStrings {
  AppStrings._();

  static const appName = 'Külyutmaz';
  static const appSubtitle = 'SMS Dolandırıcılık Tespit ve Uyarı Sistemi';
  static const genericError = 'Bir sorun oluştu. Lütfen tekrar dene.';
  static const noInternet =
      'İnternet bağlantısı yok. Lütfen bağlantını kontrol et.';
  static const retry = 'Tekrar dene';

  static const howItWorksTitle = 'Tespit nasıl çalışır?';
  static const howItWorksSubtitle = 'Kuralları ve risk seviyelerini incele';
  static const howItWorksIntroTitle = 'Mesajların cihazında incelenir';
  static const howItWorksIntroBody =
      'Külyutmaz bir mesajı aşağıdaki kurallarla inceler. Her kural mesajda '
      'bir işaret arar ve puan ekler ya da düşürür. Toplam puan 0 ile 100 '
      'arasındadır. Mesajın, sen "İhbar Et" demedikçe hiçbir yere gönderilmez.';
  static const riskLevelsTitle = 'Risk seviyeleri';
  static const riskRangeLow = '0–39 puan';
  static const riskRangeMedium = '40–69 puan';
  static const riskRangeHigh = '70–100 puan';
  static const rulesTitle = 'Kurallar';
  static const noActiveRules = 'Henüz etkin bir kural yok.';
  static const ruleSetVersion = 'Kural seti sürümü';

  static const cancel = 'Vazgeç';

  static const emptyMessage = 'Mesaj metni boş olamaz.';
  static const messageTooLong = 'Mesaj en fazla 2000 karakter olabilir.';

  static const sourceManual = 'Elle girildi';
  static const sourceShare = 'Paylaşıldı';
  static const sourceSms = 'Gelen SMS';

  static const analyzeCardTitle = 'Mesaj analiz et';
  static const analyzeCardSubtitle =
      'Şüpheli bir mesajı yapıştır, risk puanını öğren';
  static const analyzeTitle = 'Mesaj analizi';
  static const analyzeIntro =
      "Şüpheli bulduğun SMS'i aşağıya yapıştır. "
      'Mesaj yalnızca cihazında incelenir.';
  static const messageLabel = 'Mesaj';
  static const messageHint = 'Mesajı buraya yapıştır';
  static const pasteFromClipboard = 'Panodan yapıştır';
  static const clipboardEmpty = 'Panoda metin yok.';
  static const analyzeButton = 'Analiz et';

  static const resultTitle = 'Analiz sonucu';
  static const resultNotFound =
      'Bu analiz bulunamadı. Geçmiş temizlenmiş olabilir.';
  static const verdictLow =
      'Bu mesajda belirgin bir dolandırıcılık işareti bulunmadı. '
      'Yine de tanımadığın linklere dikkat et.';
  static const verdictMedium =
      'Bu mesaj bazı şüpheli işaretler taşıyor. Linke tıklamadan ve bilgi '
      'vermeden önce kurumu resmi kanallarından doğrula.';
  static const verdictHigh =
      'Bu mesaj büyük olasılıkla dolandırıcılık. Linke tıklama, bilgi verme '
      've ödeme yapma.';
  static const whyTitle = 'Neden bu sonuç?';
  static const noRuleHits = 'Hiçbir kural tetiklenmedi.';
  static const evidenceLabel = 'Bulunan';
  static const linkHostsTitle = 'Mesajdaki alan adları';

  static const historyTitle = 'Son analizler';
  static const historyEmptySubtitle = 'Henüz analiz yok';
  static const historyCountSuffix = 'analiz';
  static const historyEmpty = 'Henüz analiz yapmadın.';
  static const clearHistory = 'Geçmişi temizle';
  static const clearHistoryBody =
      'Cihazındaki tüm analizler silinecek. Emin misin?';
  static const clear = 'Temizle';
  static const historyCleared = 'Geçmiş temizlendi.';

  static const smsProtectionTitle = 'Otomatik SMS koruması';
  static const smsProtectionOn = "Açık. Gelen SMS'ler cihazında analiz edilir.";
  static const smsProtectionOff = "Kapalı. Gelen SMS'ler analiz edilmez.";
  static const smsProtectionEnabled = 'Otomatik SMS koruması açıldı.';
  static const smsProtectionDisabled = 'Otomatik SMS koruması kapatıldı.';
  static const smsProtectionWithoutNotifications =
      'Koruma açıldı ama bildirim izni verilmedi. Riskli mesajlar yalnızca '
      'son analizlerde görünecek.';
  static const smsDenied =
      'SMS izni verilmedi. Otomatik koruma için bu izin gerekli.';
  static const smsPermissionTitle = 'SMS izni gerekli';
  static const smsPermissionBody =
      'SMS izni daha önce reddedildi. Otomatik korumayı açmak için uygulama '
      'ayarlarından SMS iznini ver.';
  static const openSettings = 'Ayarları aç';

  static const riskAlertBody =
      'Gelen bir SMS dolandırıcılık işaretleri taşıyor. Ayrıntılar için dokun.';
  static const riskChannelName = 'Riskli mesaj uyarıları';
  static const riskChannelDescription =
      "Dolandırıcılık işareti taşıyan SMS'ler için uyarılar";
}
