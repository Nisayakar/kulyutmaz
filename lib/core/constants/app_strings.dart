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

  static const reportButton = 'İhbar Et';
  static const reportButtonHint =
      'Mesaj, kişisel bilgilerin gizlenerek gönderilir. Göndermeden önce göreceksin.';
  static const reportedTitle = 'İhbar edildi';
  static const reportPreviewTitle = 'İhbar et';
  static const reportMessageTitle = 'Gönderilecek mesaj';
  static const maskedCountSuffix = 'kişisel bilgi gizlendi';
  static const nothingMasked = 'Mesajda gizlenecek kişisel bilgi bulunamadı.';
  static const whatIsSentTitle = 'Neler gönderilir?';
  static const sentInfo =
      'Gönderilir: maskelenmiş mesaj, risk puanı ve tetiklenen kurallar.';
  static const notSentInfo =
      'Gönderilmez: mesajı gönderen numara ve gizlenen kişisel bilgiler.';
  static const communityInfo =
      'Aynı mesajı başka kullanıcılar da ihbar ederse dolandırıcılık topluluk tarafından doğrulanır.';
  static const send = 'Gönder';
  static const lowRiskNotReportable = 'Düşük riskli mesajlar ihbar edilemez.';
  static const alreadyReported = 'Bu mesajı zaten ihbar ettin.';
  static const reportRateLimited =
      'Bugün çok fazla ihbar gönderdin. Yarın tekrar dene.';
  static const notAllowed = 'Bu işlem için yetkin yok.';
  static const reportSentNewlyVerified =
      'İhbarın gönderildi. Bu kampanya artık doğrulanmış bir dolandırıcılık.';
  static const reportSentVerified =
      'İhbarın gönderildi. Bu mesaj zaten doğrulanmış bir dolandırıcılık.';
  static const reportSentSafe =
      'İhbarın gönderildi. Bu mesaj daha önce incelenip güvenli bulunmuştu.';
  static const reportSentPending = 'İhbarın gönderildi. Teşekkürler!';
  static const myReportsTitle = 'İhbarlarım';
  static const myReportsSubtitle = 'Gönderdiğin ihbarlar ve durumları';
  static const myReportsEmpty =
      'Henüz ihbar göndermedin. Riskli bir mesajın sonuç ekranından ihbar edebilirsin.';
  static const reporterCountSuffix = 'kişi ihbar etti';
  static const sentMessageTitle = 'Gönderilen mesaj';
  static const triggeredRulesTitle = 'Tetiklenen kurallar';
  static const noRuleInfo = 'Kural bilgisi yok.';
  static const reportDateLabel = 'İhbar tarihi';
  static const campaignPending = 'Bekliyor';
  static const campaignVerified = 'Doğrulandı';
  static const campaignSafe = 'Güvenli';
  static const campaignPendingExplanation =
      'Bu kampanya henüz sonuçlanmadı. Yeterli sayıda farklı kullanıcı ihbar ettiğinde ya da bir analist incelediğinde sonuçlanacak.';
  static const campaignAnalystVerifiedExplanation =
      'Bu kampanya bir analist tarafından dolandırıcılık olarak doğrulandı.';
  static const campaignCommunityVerifiedExplanation =
      'Bu kampanya, farklı kullanıcıların ihbarlarıyla dolandırıcılık olarak doğrulandı.';
  static const campaignSafeExplanation =
      'Bu kampanya bir analist tarafından incelendi ve güvenli bulundu.';
  static const maskIban = 'IBAN';
  static const maskCard = 'Kart numarası';
  static const maskNationalId = 'TC kimlik no';
  static const maskPhone = 'Telefon';
  static const maskName = 'İsim';
}
