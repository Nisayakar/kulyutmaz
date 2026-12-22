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
  static const rateLimited =
      'Bugün çok fazla istek gönderdin. Yarın tekrar dene.';
  static const notAllowed = 'Bu işlem için yetkin yok.';
  static const reportSentNewlyVerified =
      'İhbarın gönderildi. Bu kampanya artık doğrulanmış bir dolandırıcılık.';
  static const reportSentVerified =
      'İhbarın gönderildi. Bu mesaj zaten doğrulanmış bir dolandırıcılık.';
  static const reportSentSafe =
      'İhbarın gönderildi. Bu mesaj daha önce incelenip güvenli bulunmuştu.';
  static const reportSentPending = 'İhbarın gönderildi. Teşekkürler!';
  static const myReportsTitle = 'İhbarlarım';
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

  static const alreadyAppealed = 'Bu mesaja zaten itiraz ettin.';
  static const alreadyResolved =
      'Bu itiraz başka bir analist tarafından sonuçlandırılmış.';
  static const notFound = 'Kayıt bulunamadı.';

  static const appealButton = 'Yanlış alarm mı? İtiraz et';
  static const appealedTitle = 'İtiraz edildi';
  static const appealTitle = 'İtiraz et';
  static const appealIntro =
      'Bu mesajın dolandırıcılık olmadığını düşünüyorsan bir analist inceleyecek. '
      'Mesaj, kişisel bilgilerin gizlenerek gönderilir.';
  static const appealMessageTitle = 'Gönderilecek mesaj';
  static const appealReasonLabel = 'İtiraz nedeni';
  static const appealReasonHint =
      'Örn. Bu mesaj gerçekten okulumdan geldi, linki tanıyorum.';
  static const appealReasonHelper =
      'Kişisel bilgi (telefon, IBAN, TC kimlik) yazma.';
  static const appealSubmit = 'İtirazı gönder';
  static const appealSent = 'İtirazın gönderildi. Bir analist inceleyecek.';
  static const appealOnReportedMessage =
      'İhbar ettiğin bir mesaja itiraz edemezsin.';
  static const appealLowRisk =
      'Düşük riskli mesajlar zaten güvenli kabul edilir.';
  static const appealReasonEmpty = 'İtiraz nedeni boş olamaz.';
  static const appealReasonTooShort = 'İtiraz nedeni en az 5 karakter olmalı.';
  static const appealReasonTooLong =
      'İtiraz nedeni en fazla 500 karakter olabilir.';
  static const domainEmpty = 'Alan adı boş olamaz.';
  static const domainInvalid = 'Geçerli bir alan adı gir (ör. ornek.com.tr).';

  static const myReportsTab = 'İhbarlar';
  static const myAppealsTab = 'İtirazlar';
  static const myAppealsEmpty = 'Henüz itiraz göndermedin.';
  static const myReportsSubtitleWithAppeals =
      'İhbarların, itirazların ve durumları';
  static const appealStatusOpen = 'İnceleniyor';
  static const appealStatusAccepted = 'Kabul edildi';
  static const appealStatusRejected = 'Reddedildi';
  static const appealOpenExplanation =
      'İtirazın bir analist tarafından inceleniyor.';
  static const appealAcceptedExplanation =
      'İtirazın kabul edildi: mesaj güvenli bulundu.';
  static const appealRejectedExplanation =
      'İtirazın reddedildi: mesaj dolandırıcılık işaretleri taşıyor. '
      'Linke tıklama ve bilgi verme.';
  static const appealReasonTitle = 'İtiraz nedeni';
  static const analystNoteTitle = 'Analist notu';
  static const appealDateLabel = 'İtiraz tarihi';
  static const appealResolvedLabel = 'Sonuçlanma';

  static const suggestionPending = 'Bekliyor';
  static const suggestionApproved = 'Onaylandı';
  static const suggestionRejected = 'Reddedildi';

  static const analystPanelTitle = 'Analist Paneli';
  static const queueTitle = 'İnceleme kuyruğu';
  static const reportWord = 'ihbar';
  static const queueEmpty = 'Bekleyen kampanya yok.';
  static const queueNoSample = 'Örnek metin yok';
  static const queueNoLink = 'Link yok';
  static const queueCountSuffix = 'kampanya bekliyor';
  static const queueCountNone = 'Bekleyen kampanya yok';
  static const reporterCountShort = 'kişi ihbar etti';
  static const appealQueueTitle = 'İtirazlar';
  static const appealQueueEmpty = 'Açık itiraz yok.';
  static const appealQueueCountSuffix = 'açık itiraz';
  static const appealQueueCountNone = 'Açık itiraz yok';
  static const appealReasonPrefix = 'Neden';
  static const suggestionsTitle = 'Alan adı önerilerim';
  static const suggestionsSubtitle = 'Önerdiğin güvenilir alan adları';
  static const suggestionsEmpty =
      'Henüz alan adı önermedin. Bir itirazı kabul ederken önerebilirsin.';
  static const noBrand = 'Marka yok';

  static const campaignReviewTitle = 'Kampanya incelemesi';
  static const campaignNotFound = 'Kampanya bulunamadı.';
  static const averageRisk = 'Ortalama risk';
  static const domainLabel = 'Alan adı';
  static const brandLabel = 'Marka';
  static const categoryLabel = 'Kategori';
  static const firstSeenLabel = 'İlk görülme';
  static const lastSeenLabel = 'Son görülme';
  static const decisionLabel = 'Karar';
  static const decisionCommunity = 'Topluluk';
  static const decisionAnalyst = 'Analist';
  static const sampleReportsTitle = 'Örnek ihbarlar';
  static const pastDecisionsTitle = 'Geçmiş kararlar';
  static const decisionScam = 'Dolandırıcılık';
  static const decisionSafe = 'Güvenli';
  static const scamDialogTitle = 'Dolandırıcılık olarak işaretle';
  static const scamDialogMessage =
      'Kampanya doğrulanmış dolandırıcılık olur ve ihbar edenlere bildirim gider.';
  static const safeDialogTitle = 'Güvenli olarak işaretle';
  static const safeDialogMessage =
      'Kampanya güvenli olur, topluluk ihbarlarıyla tekrar doğrulanmaz ve '
      'ihbar edenlere bildirim gider.';
  static const confirm = 'Onayla';
  static const decisionSaved = 'Karar kaydedildi.';

  static const appealReviewTitle = 'İtiraz incelemesi';
  static const appealNotFound = 'İtiraz bulunamadı.';
  static const messageTitle = 'Mesaj';
  static const linkedCampaignTitle = 'Bağlı kampanya';
  static const noDomain = 'Alan adı yok';
  static const noLinkedCampaign = 'Bu mesaj daha önce ihbar edilmemiş.';
  static const accept = 'Kabul et';
  static const reject = 'Reddet';
  static const acceptDialogTitle = 'İtirazı kabul et';
  static const acceptDialogMessage =
      'Mesaj güvenli kabul edilir. Bağlı bir kampanya varsa o da güvenli '
      'olarak işaretlenir.';
  static const rejectDialogTitle = 'İtirazı reddet';
  static const rejectDialogMessage =
      'Mesajın dolandırıcılık işaretleri taşıdığı onaylanır. Kampanyanın '
      'durumu değişmez.';
  static const appealResolved = 'İtiraz sonuçlandırıldı.';
  static const appealResolvedWithSuggestion =
      'İtiraz sonuçlandırıldı. Alan adı önerin admin onayına gönderildi.';

  static const noteLabel = 'Not (isteğe bağlı)';
  static const suggestDomainLabel = 'Alan adını güvenilir olarak öner';

  static const feedTitle = 'Doğrulanmış dolandırıcılıklar';
  static const feedHomeSubtitleDefault =
      'Topluluğun doğruladığı mesajları incele';
  static const feedRecentSubtitlePrefix = 'Son 7 günde';
  static const feedRecentSubtitleSuffix = 'yeni kampanya';
  static const feedSortTooltip = 'Sırala';
  static const feedSearchHint = 'Kurum, alan adı veya kelime ara';
  static const feedClearTooltip = 'Temizle';
  static const feedAllCategories = 'Tümü';
  static const feedAllTime = 'Tüm zamanlar';
  static const feedLast7Days = 'Son 7 gün';
  static const feedLast30Days = 'Son 30 gün';
  static const feedEmptyFiltered =
      'Aramana uygun doğrulanmış dolandırıcılık bulunamadı.';
  static const feedEmpty = 'Henüz doğrulanmış dolandırıcılık yok.';
  static const feedUnknownBrand = 'Bilinmeyen kurum';
  static const feedNoSample = 'Örnek mesaj yok.';
  static const feedNoLink = 'Link yok';
  static const feedReportersSuffix = 'kişi ihbar etti';
  static const feedLastSeenPrefix = 'Son görülme';
  static const feedByAnalyst = 'Analist';
  static const feedByCommunity = 'Topluluk';
  static const feedVerifiedByAnalystText =
      'Bir analist tarafından dolandırıcılık olarak doğrulandı.';
  static const feedVerifiedByCommunitySuffix =
      'farklı kullanıcının ihbarıyla doğrulandı.';
  static const feedMatchAnalystSubtitle =
      'Bir analist doğruladı · Ayrıntıları gör';
  static const feedMatchCommunitySuffix = 'kişi ihbar etti · Ayrıntıları gör';

  static const feedDetailTitle = 'Kampanya ayrıntısı';
  static const feedDetailGone = 'Bu kampanya artık doğrulanmış listede değil.';
  static const feedVerifiedChip = 'Doğrulanmış dolandırıcılık';
  static const feedReportCountOpen = 'ihbar';
  static const feedFirstSeen = 'İlk görülme';
  static const feedLastSeen = 'Son görülme';
  static const feedVerifiedAt = 'Doğrulanma';
  static const feedSampleTitle = 'Örnek mesaj';
  static const feedMaskedNote = 'Kişisel bilgiler gizlenmiştir.';
  static const feedFakeDomainTitle = 'Sahte alan adı';
  static const feedFakeDomainSubtitle = 'Bu adrese girme ve bilgi verme.';
  static const feedOfficialDomainsTitle = 'Kurumun resmi adresi';
  static const feedWhyTitle = 'Neden dolandırıcılık?';
  static const feedAdviceTitle = 'Ne yapmalısın?';
  static const feedAdvice = [
    'Linke tıklama, mesajdaki numarayı arama.',
    'Kart bilgisi, şifre veya doğrulama kodu paylaşma.',
    'Borç, ceza veya kargo iddiasını kurumun resmi uygulamasından ya da '
        'sitesinden kontrol et.',
    'Bu mesajı aldıysan sil; yakınların da almış olabilir, onları uyar.',
  ];

  static const feedMatchTitle = 'Bu mesaj doğrulanmış bir dolandırıcılık';
}
