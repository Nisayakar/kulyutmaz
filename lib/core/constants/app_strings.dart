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
  static const smsProtectionOnLabel = 'SMS KORUMASI AÇIK';
  static const smsProtectionOffLabel = 'SMS KORUMASI KAPALI';
  static const smsProtectionOnHeadline = 'Gelen mesajlara ben bakıyorum.';
  static const smsProtectionOffHeadline =
      "Koruma kapalı. Gelen SMS'ler taranmıyor.";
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

  static const adminPanelTitle = 'Admin Paneli';
  static const adminUsersTitle = 'Kullanıcılar';
  static const adminSuggestionsTitle = 'Alan adı önerileri';
  static const adminRulesTitle = 'Tespit kuralları';
  static const adminBrandsCardTitle = 'Markalar ve resmi alan adları';
  static const adminBrandsTitle = 'Markalar';
  static const adminCategoriesTitle = 'Kategoriler';
  static const adminAuditTitle = 'Denetim kayıtları';
  static const adminAuditSubtitle = 'Admin işlemlerinin geçmişi';
  static const adminUserCountSuffix = 'kullanıcı';
  static const adminPendingSuggestionSuffix = 'öneri bekliyor';
  static const adminNoPendingSuggestion = 'Bekleyen öneri yok';
  static const adminBrandCountSuffix = 'marka';
  static const adminCategoryCountSuffix = 'kategori';

  static const adminUserSearchHint = 'Ad veya e-posta ara';
  static const adminClearSearch = 'Temizle';
  static const adminAllFilter = 'Tümü';
  static const adminUsersEmptyFiltered = 'Aramana uygun kullanıcı bulunamadı.';
  static const adminUsersEmpty = 'Henüz kullanıcı yok.';
  static const adminNoCity = 'Şehir yok';
  static const adminUserSuspendedChip = 'Askıda';
  static const adminUnknownRole = 'Bilinmiyor';
  static const adminUserLimitNote =
      'İlk 50 kullanıcı gösteriliyor. Aramayı daraltabilirsin.';

  static const adminUserDetailTitle = 'Kullanıcı ayrıntısı';
  static const adminUserNotFound = 'Kullanıcı bulunamadı.';
  static const adminCityLabel = 'Şehir';
  static const adminRegisteredLabel = 'Kayıt';
  static const adminRoleAssignedLabel = 'Rol atanma';
  static const adminReportCountSuffix = 'ihbar';
  static const adminAppealCountSuffix = 'itiraz';
  static const adminRoleSection = 'Rol';
  static const adminSelfNote =
      'Kendi hesabının rolünü ve durumunu buradan değiştiremezsin.';
  static const adminFamilyRoleLocked =
      'Aile üyesi hesabının rolü aile bağlantısıyla belirlenir.';
  static const adminChangeRoleTitle = 'Rolü değiştir';
  static const adminChangeRoleConfirm = 'Değiştir';
  static String adminChangeRoleMessage(String name, String role) =>
      '$name adlı kullanıcının rolü "$role" olacak. '
      'Kullanıcıya bildirim gönderilir.';
  static const adminRoleUpdated = 'Rol güncellendi.';
  static const adminStatusSection = 'Hesap durumu';
  static const adminAccountActive = 'Hesap etkin';
  static const adminAccountActiveHint = 'Kullanıcı uygulamayı kullanabilir.';
  static const adminAccountSuspendedHint =
      'Hesap askıda. Kullanıcı hiçbir ekrana erişemez.';
  static const adminSuspendTitle = 'Hesabı askıya al';
  static const adminSuspendMessage =
      'Kullanıcı uygulamaya giremez ve askıya alındı ekranını görür.';
  static const adminSuspendConfirm = 'Askıya al';
  static const adminActivateTitle = 'Hesabı etkinleştir';
  static const adminActivateMessage =
      'Kullanıcı uygulamayı yeniden kullanabilir.';
  static const adminActivateConfirm = 'Etkinleştir';
  static const adminStatusUpdated = 'Hesap durumu güncellendi.';

  static const adminPendingTab = 'Bekleyen';
  static const adminResolvedTab = 'Sonuçlanan';
  static const adminPendingEmpty = 'Bekleyen öneri yok.';
  static const adminResolvedEmpty = 'Sonuçlanan öneri yok.';
  static const adminSuggesterLabel = 'Öneren';
  static const adminUnknownSuggester = 'Bilinmiyor';
  static const adminDecisionDateLabel = 'Karar';
  static const adminApprove = 'Onayla';
  static const adminReject = 'Reddet';
  static const adminApproveTitle = 'Öneriyi onayla';
  static String adminApproveMessage(String domain) =>
      '$domain seçilen markanın resmi alan adı olarak eklenir ve kural seti '
      'güncellenir.';
  static const adminApproveHint =
      'Marka listede yoksa önce Markalar ekranından ekle.';
  static const adminSuggestionApproved =
      'Öneri onaylandı. Kullanıcılar yeni kuralları uygulamayı açınca alır.';
  static const adminRejectTitle = 'Öneriyi reddet';
  static String adminRejectMessage(String domain) =>
      '$domain resmi alan adı olarak eklenmeyecek. Öneren analiste bildirim '
      'gönderilir.';
  static const adminSuggestionRejected = 'Öneri reddedildi.';

  static const adminRulesInfo =
      'Kural değişiklikleri kural seti sürümünü artırır. Kullanıcılar yeni '
      'kuralları uygulamayı açınca alır.';
  static const adminDisabledChip = 'Kapalı';
  static const adminRuleEditTitle = 'Kural düzenle';
  static const adminRuleNotFound = 'Kural bulunamadı.';
  static const adminRuleCodeLabel = 'Kod';
  static const adminRuleNameLabel = 'Kural adı';
  static const adminDescriptionLabel = 'Açıklama';
  static const adminWeightLabel = 'Puan';
  static const adminWeightHelper = '−100 ile 100 arası';
  static const adminEnabledLabel = 'Etkin';
  static const adminRuleEnabledHint = 'Kapalı kurallar tespitte kullanılmaz.';
  static const adminSave = 'Kaydet';
  static const adminSaved =
      'Kaydedildi. Kullanıcılar yeni kuralları uygulamayı açınca alır.';

  static const adminAddBrand = 'Marka ekle';
  static const adminEditBrand = 'Marka düzenle';
  static const adminBrandsEmpty = 'Henüz marka yok.';
  static const adminNoCategory = 'Kategori yok';
  static const adminOfficialDomainCountSuffix = 'resmi alan adı';
  static const adminKeywordsPrefix = 'Anahtar kelimeler';
  static const adminBrandNotFound = 'Marka bulunamadı.';
  static const adminBrandNameLabel = 'Marka adı';
  static const adminCategoryLabel = 'Kategori';
  static const adminCategoryRequired = 'Bir kategori seç.';
  static const adminKeywordsSection = 'Anahtar kelimeler';
  static const adminKeywordsHint =
      'Mesajda ve linkte bu markayı tanımak için kullanılır.';
  static const adminKeywordRequired = 'En az bir anahtar kelime ekle.';
  static const adminBrandEnabledHint = 'Kapalı markalar tespitte kullanılmaz.';
  static const adminBrandAdded = 'Marka eklendi.';
  static const adminOfficialDomainsSection = 'Resmi alan adları';
  static const adminNoOfficialDomain = 'Henüz resmi alan adı yok.';
  static const adminDelete = 'Sil';
  static const adminDeleteDomainTitle = 'Alan adını sil';
  static String adminDeleteDomainMessage(String domain) =>
      '$domain artık resmi alan adı sayılmayacak.';
  static const adminDomainDeleted = 'Alan adı silindi.';
  static const adminAddDomainLabel = 'Alan adı ekle';
  static const adminAddDomainHint = 'ornek.gov.tr';
  static const adminAdd = 'Ekle';
  static const adminDomainAdded = 'Alan adı eklendi.';

  static const adminAddCategory = 'Kategori ekle';
  static const adminEditCategory = 'Kategori düzenle';
  static const adminCategoriesNote =
      'Kategoriler silinmez; kullanılmayan kategoriyi kapatabilirsin.';
  static const adminCategoryNameLabel = 'Kategori adı';
  static const adminCategoryDescriptionLabel = 'Açıklama (isteğe bağlı)';
  static const adminCategorySaved = 'Kategori kaydedildi.';

  static const adminRemoveItem = 'Kaldır';
  static const adminNewKeywordHint = 'Yeni anahtar kelime';
  static const adminNewDomainHint = 'Yeni alan adı';
  static const adminNewTldHint = 'Yeni uzantı';
  static const adminNoItems = 'Henüz öğe yok.';
  static const adminKeywordsParameter = 'Anahtar kelimeler';
  static const adminDomainsParameter = 'Alan adları';
  static const adminTldsParameter = 'Uzantılar';
  static String adminItemLength(int min, int max) =>
      'Öğe $min–$max karakter olmalı.';
  static const adminItemHasSpace = 'Boşluk kullanılamaz.';
  static const adminItemInvalidDomain = 'Geçerli bir alan adı gir.';
  static const adminItemInvalidTld = 'Geçerli bir uzantı gir.';
  static const adminItemDuplicate = 'Bu öğe zaten listede.';
  static String adminItemLimit(int max) => 'En fazla $max öğe eklenebilir.';

  static const adminBrandNameInvalid = 'Marka adı 2–60 karakter olmalı.';
  static const adminCategoryNameInvalid = 'Kategori adı 2–40 karakter olmalı.';
  static const adminCategoryDescriptionInvalid =
      'Açıklama en fazla 200 karakter olabilir.';
  static const adminRuleNameInvalid = 'Kural adı 2–60 karakter olmalı.';
  static const adminRuleDescriptionInvalid = 'Açıklama 10–300 karakter olmalı.';
  static const adminRuleWeightInvalid =
      'Puan −100 ile 100 arasında bir tam sayı olmalı.';

  static const auditEmpty = 'Kayıt yok.';
  static const auditSystemActor = 'Sistem';
  static const auditLimitNote = 'Son 100 kayıt gösteriliyor.';
  static const auditTargetLabel = 'Kayıt';
  static const auditNoChange = 'Değişen alan yok.';
  static const auditTableUserRoles = 'Kullanıcı rolleri';
  static const auditTableRules = 'Kurallar';
  static const auditTableBrands = 'Markalar';
  static const auditTableBrandDomains = 'Resmi alan adları';
  static const auditTableCategories = 'Kategoriler';
  static const auditTableSuggestions = 'Alan adı önerileri';
  static const auditInserted = 'eklendi';
  static const auditUpdated = 'güncellendi';
  static const auditDeleted = 'silindi';
  static const auditFieldName = 'Ad';
  static const auditFieldDescription = 'Açıklama';
  static const auditFieldWeight = 'Puan';
  static const auditFieldActive = 'Etkin';
  static const auditFieldParameters = 'Parametreler';
  static const auditFieldKeywords = 'Anahtar kelimeler';
  static const auditFieldCategory = 'Kategori';
  static const auditFieldBrand = 'Marka';
  static const auditFieldDomain = 'Alan adı';
  static const auditFieldRole = 'Rol';
  static const auditFieldStatus = 'Durum';
  static const auditFieldCode = 'Kod';
  static const auditYes = 'Evet';
  static const auditNo = 'Hayır';

  static const cannotChangeSelf =
      'Kendi hesabının rolünü veya durumunu değiştiremezsin.';
  static const brandRequired = 'Onaylamak için bir marka seç.';
  static const domainTaken = 'Bu alan adı başka bir markaya kayıtlı.';
  static const duplicateRecord = 'Bu ad veya alan adı zaten kayıtlı.';
  static const recordInUse =
      'Bu kayıt başka kayıtlarda kullanıldığı için değiştirilemez.';

  static const familyTitle = 'Ailem';
  static const familyHomeTitle = 'Aile Ekranı';
  static const familyHomeEmptySubtitle =
      'Yakınlarını ekle ya da sana gelen davet kodunu gir';
  static const familyMemberCountSuffix = 'aile üyesi';
  static const familyAlertsCardTitle = 'Yakınlarından gelen uyarılar';
  static const familyNoNewAlert = 'Yeni uyarı yok';
  static const familyUnreadAlertSuffix = 'okunmamış uyarı';
  static const familyLinksCardTitle = 'Bağlı olduğun yakınların';
  static const familyNoLinkSubtitle =
      'Henüz kimseye bağlı değilsin. Davet kodu gir.';

  static const familyInfo =
      "Davet kodu oluştur ve yakınına gönder. Yakının Külyutmaz'a kayıt olup "
      'kodu girince aile üyen olur. Doğrulanmış bir dolandırıcılığın '
      'ayrıntısından ona uyarı gönderebilirsin.';
  static String familyMembersSection(int count) => 'Aile üyelerin ($count/5)';
  static const familyMemberAdded = 'Eklenme';
  static const familyRemoveTooltip = 'Çıkar';
  static const familyRemoveTitle = 'Aile üyesini çıkar';
  static String familyRemoveMessage(String name) =>
      '$name artık senin uyarılarını almayacak. Daha önce gönderdiğin '
      'uyarılar onda kalır.';
  static const familyRemoveConfirm = 'Çıkar';
  static const familyMemberRemoved = 'Aile üyesi çıkarıldı.';
  static const familyNoMember = 'Henüz aile üyen yok.';
  static const familyMemberLimit = 'En fazla 5 aile üyesi ekleyebilirsin.';

  static const familyInvitesSection = 'Davet kodların';
  static const familyNoInvite = 'Geçerli davet kodun yok.';
  static const familyInviteExpired = 'Süresi doldu';
  static const familyInviteValidUntil = 'Son geçerlilik';
  static const familyShareTooltip = 'Paylaş';
  static const familyCopyTooltip = 'Kopyala';
  static const familyDeleteTooltip = 'Sil';
  static String familyInviteShare(String code, String expiresAt) =>
      'Külyutmaz davet kodun:\n'
      '*$code*\n'
      '\n'
      'Uygulamaya kayıt ol, ana sayfadaki Ailem kartından "Davet kodun mu var?" '
      'bölümüne bu kodu gir. Kod $expiresAt tarihine kadar geçerli.';
  static String familyCodeCopied(String code) => 'Kod kopyalandı: $code';
  static const familyDeleteInviteTitle = 'Davet kodunu sil';
  static String familyDeleteInviteMessage(String code) =>
      '$code kodu artık kullanılamayacak.';
  static const familyDeleteInviteConfirm = 'Sil';
  static const familyInviteDeleted = 'Davet kodu silindi.';
  static const familyCreateInvite = 'Davet kodu oluştur';
  static String familyInviteCreated(String code) =>
      'Davet kodu oluşturuldu: $code';

  static const familySentTitle = 'Gönderdiğim uyarılar';
  static const familySentSubtitle =
      'Yakınlarına gönderdiğin uyarılar ve okunma durumu';
  static const familySentEmpty =
      'Henüz uyarı göndermedin. Doğrulanmış bir dolandırıcılığın ayrıntısından '
      'gönderebilirsin.';
  static const familyUnknownPerson = 'Bilinmeyen kişi';
  static const familyUnknownBrand = 'Bilinmeyen kurum';
  static const familyAlertReadChip = 'Okundu';
  static const familyAlertUnreadChip = 'Okunmadı';

  static const familyJoinCardTitle = 'Davet kodun mu var?';
  static const familyJoinCardSubtitle =
      'Bir yakının seni aile üyesi olarak eklemek istiyorsa kodunu buraya gir.';
  static const familyJoinTitle = 'Davet kodu gir';
  static const familyJoinUserIntro =
      'Yakının sana bir Külyutmaz davet kodu gönderdiyse buraya gir. Hesabın '
      'aile üyesi hesabına dönüşür: yakınının gönderdiği uyarıları ve '
      'doğrulanmış dolandırıcılıkları görürsün.';
  static const familyJoinViewerIntro =
      'Başka bir yakınının davet kodunu girerek ondan da uyarı alabilirsin.';
  static const familyCodeLabel = 'Davet kodu';
  static const familyCodeHint = 'ABCD2345';
  static const familyJoinButton = 'Bağlan';
  static const familyJoinConfirmTitle = 'Aile üyesi hesabına geç';
  static const familyJoinConfirmMessage =
      'Hesabın aile üyesi hesabına dönüşecek. Mesaj analizi, ihbar ve otomatik '
      'SMS koruması kapanır; son analizlerin bu telefondan silinir. Bu işlem '
      'uygulamadan geri alınamaz.';
  static const familyJoinConfirm = 'Devam et';
  static const familyDefaultOwner = 'Yakının';
  static String familyJoined(String name) => '$name ile bağlantı kuruldu.';

  static const familyReceivedTitle = 'Gelen uyarılar';
  static const familyReceivedEmpty =
      'Henüz uyarı yok. Yakınların bir dolandırıcılık gördüğünde seni buradan '
      'uyarır.';
  static const familyDefaultSender = 'Bir yakının';
  static String familyAlertHeadline(String name) => '$name seni uyardı';
  static const familyCampaignGone =
      'Bu kampanya artık doğrulanmış listede değil.';

  static const familyAlertButton = 'Ailemi uyar';
  static const familyAlertSheetIntro =
      'Seçtiğin yakınlarına bu dolandırıcılık hakkında uyarı gider.';
  static const familySheetNoMember =
      'Henüz aile üyen yok. Önce Ailem ekranından bir yakınını ekle.';
  static const familyOpenFamily = 'Ailem ekranına git';
  static const familyNoteLabel = 'Not (isteğe bağlı)';
  static const familyNoteHint = 'Bu mesaj sana da gelirse linke tıklama.';
  static const familySendButton = 'Uyarı gönder';
  static String familyAlertSent(int count) => 'Uyarı $count kişiye gönderildi.';
  static String familyAlertSkipped(int count) =>
      '$count kişi bu kampanya için zaten uyarılmıştı.';
  static const familyAlertAlreadySent =
      'Seçtiğin yakınların bu kampanya için zaten uyarılmış.';

  static const inviteCodeEmpty = 'Davet kodunu gir.';
  static const inviteCodeInvalid = 'Davet kodu 8 harf ve rakamdan oluşur.';
  static const familyNoteTooLong = 'Not en fazla 300 karakter olabilir.';

  static const invalidInviteCode = 'Davet kodu geçersiz.';
  static const inviteUsed = 'Bu davet kodu daha önce kullanılmış.';
  static const inviteExpired =
      'Bu davet kodunun süresi dolmuş. Yakınından yeni bir kod iste.';
  static const ownInvite = 'Kendi davet kodunu kullanamazsın.';
  static const alreadyLinked = 'Bu kişiyle zaten bağlısın.';
  static const familyFull = 'Bir ailede en fazla 5 aile üyesi olabilir.';
  static const inviteLimit =
      'Aynı anda en fazla 3 geçerli davet kodun olabilir. Kullanmadığın bir '
      'kodu sil.';
  static const hasFamilyMembers =
      'Aile üyelerin olduğu için aile üyesi hesabına geçemezsin. Önce onları '
      'Ailem ekranından çıkar.';
  static const notLinked = 'Seçtiğin kişilerden biri artık aile üyen değil.';

  static const notificationsTitle = 'Bildirimler';
  static const notificationsEmpty = 'Henüz bildirimin yok.';
  static const markAllRead = 'Tümünü okundu yap';
  static const allNotificationsRead =
      'Tüm bildirimler okundu olarak işaretlendi.';
  static const accountChannelName = 'Hesap bildirimleri';
  static const accountChannelDescription =
      'İhbar, itiraz, aile uyarısı ve rol değişikliği bildirimleri';

  static const profileTitle = 'Profil';
  static const profileEditSection = 'Bilgilerini düzenle';
  static const fullNameLabel = 'Ad soyad';
  static const cityLabel = 'Şehir';
  static const save = 'Kaydet';
  static const profileSaved = 'Profil kaydedildi.';

  static const changePasswordTitle = 'Şifre değiştir';
  static const changePasswordIntro = 'Güvenliğin için önce mevcut şifreni gir.';
  static const currentPasswordLabel = 'Mevcut şifre';
  static const newPasswordLabel = 'Yeni şifre';
  static const newPasswordConfirmLabel = 'Yeni şifre (tekrar)';
  static const changePasswordButton = 'Şifreyi değiştir';
  static const passwordChanged = 'Şifren değiştirildi.';
  static const currentPasswordWrong = 'Mevcut şifren hatalı.';
  static const samePassword = 'Yeni şifren mevcut şifrenle aynı olamaz.';

  static const settingsTitle = 'Ayarlar';
  static const settingsSubtitle = 'Tema, bildirimler ve koruma';
  static const appearanceSection = 'Görünüm';
  static const themeLabel = 'Tema';
  static const themeSystem = 'Sistem';
  static const themeLight = 'Açık';
  static const themeDark = 'Koyu';
  static const phoneNotificationsTitle = 'Telefon bildirimleri';
  static const phoneNotificationsSubtitle =
      'İhbar sonucu, itiraz, aile uyarısı ve rol değişikliği bildirimlerini, '
      'uygulama kapalıyken de telefonun bildirim çubuğunda göster.';
  static const notificationPermissionDenied =
      'Bildirim izni verilmedi. Telefonun ayarlarından Külyutmaz\'a bildirim '
      'izni verebilirsin.';
  static const smsThresholdTitle = 'SMS uyarı eşiği';
  static const smsThresholdSubtitle =
      'Otomatik korumanın telefon bildirimi göstereceği en düşük risk puanı. '
      'Analiz her durumda yapılır.';
  static const thresholdMediumAndHigh = 'Orta ve yüksek risk (40+)';
  static const thresholdRecommended = 'Önerilen (60+)';
  static const thresholdHighOnly = 'Yalnızca yüksek risk (70+)';
  static const protectionSection = 'Korumayı güçlendir';
  static const protectionIntro =
      "Telefonun pil tasarrufu Külyutmaz'ı arka planda kapatabilir. Bu da SMS "
      'uyarılarını ve bildirimleri geciktirebilir.';
  static const batteryTitle = 'Pil kısıtlamasını kaldır';
  static const batteryRemoved = 'Kaldırıldı';
  static const batterySubtitle =
      "Külyutmaz'ın arka planda çalışmasına izin ver";
  static const autoStartTitle = 'Otomatik başlatmayı aç';
  static const autoStartSubtitle =
      'Xiaomi, Redmi, Oppo ve Vivo gibi telefonlarda açılan sayfada '
      '"Otomatik başlatma"yı aç.';
  static const appVersionLabel = 'Külyutmaz 1.0.0';

  static const navHome = 'Ana sayfa';
  static const navHistory = 'Geçmiş';
  static const navFeed = 'Akış';

  static String homeGreeting(String firstName) => 'Merhaba $firstName';
  static const homeGreetingNoName = 'Merhaba!';
  static const offlineHomeNotice =
      'Bağlantı yok ya da çok yavaş. Bazı bilgiler bağlantı düzelince '
      'yüklenecek.';
  static const recentChecksTitle = 'Son kontroller';
  static const seeAll = 'Tümü';
  static const recentChecksEmpty =
      'Henüz bir mesaja bakmadık. Şüphelendiğin ilk mesajı göster.';

  static const loginWelcome = 'Tekrar hoş geldin';
  static const loginWelcomeBody = 'Kül nöbette. Kaldığın yerden devam et.';
  static const registerWelcome = 'Aramıza hoş geldin';
  static const registerWelcomeBody = 'Birkaç bilgiyle hesabını oluştur.';

  static const analyzeBubble = 'Mesajı buraya yapıştır, ben bir koklayayım.';
  static const analyzeChecksTitle = 'Kül neye bakar?';
  static const analyzeChecks = [
    'Kısa linkler',
    'Aciliyet dili',
    'Kurum taklidi',
    'Para ya da kod isteği',
    'Bilinen kampanyalar',
  ];

  static const reportBubble =
      'İhbarın analistlere gider. Onaylanırsa akışa düşer ve herkesi korur.';

  static const analyzeClear = 'Temizle';

  static const notificationsToday = 'Bugün';
  static const notificationsYesterday = 'Dün';
  static const notificationsThisWeek = 'Bu hafta';
  static const notificationsOlder = 'Daha eski';
  static const notificationsEnd = 'Daha eskisi yok.';

  static const familyCodeHeading = 'DAVET KODUN';
  static const familyAlertsOpen = 'Uyarıları gör';
  static const familyAlertsCalm =
      'Şu an yeni uyarı yok. Bir şey olursa sana hemen haber veririm.';

  static const kulName = 'Kül';
  static const kulTitle = "Kül'e sor";
  static const kulInputHint = "Kül'e bir şey sor…";
  static const kulSendTooltip = 'Gönder';
  static const kulPrivacyNote =
      'Kül bilmediği soruları, kişisel bilgilerin gizlenerek yapay zekâya '
      'sorar.';
  static const kulPrivacyNoteOffline =
      'Kül hazır cevaplarla konuşur. Yazdıkların telefonundan çıkmaz.';
  static const kulStatusThinking = 'düşünüyor…';
  static const kulAiQuota =
      'Bugün epey konuştuk {ad}, biraz dinlenmem lazım. Yarın yine buradayım! '
      'Bu arada şunlara göz atabilirsin:';
  static const kulVoiceModeTooltip = 'Sesli konuş';
  static const kulVoiceGreeting = 'Merhaba {ad}! Seni dinliyorum.';
  static const kulVoiceStarting = 'Merhaba {ad}!';
  static const kulVoiceListening = 'Seni dinliyorum…';
  static const kulVoiceThinking = 'Düşünüyorum…';
  static const kulVoiceSpeaking = 'Konuşuyorum…';
  static const kulVoicePaused = 'Konuşmak için mikrofona dokun';
  static const kulVoiceNoPermission =
      'Sesli konuşmak için mikrofon izni gerekiyor';
  static const kulVoiceAllow = 'İzin ver';
  static const kulVoiceUnavailable =
      'Bu telefonda ses tanıma yok, yazışmadan devam edebilirsin';
  static const kulVoiceNoTts =
      'Telefonunda Türkçe ses paketi yok, cevaplarımı yazıyla göstereceğim.';
  static const kulVoiceMicStop = 'Dinlemeyi durdur';
  static const kulVoiceMicStart = 'Dinlemeye başla';
  static const kulVoiceBackToChat = 'Yazışmaya dön';
  static const kulVoiceClose = 'Sesli modu kapat';
  static const settingsKulSection = 'Kül';
  static const settingsKulAiTitle = 'Akıllı cevaplar';
  static const settingsKulAiSubtitle = kulPrivacyNote;
  static const kulTyping = 'Kül yazıyor';
  static const kulBuddyGreeting = '{selam} {ad}! Bir şey sormak ister misin?';
  static const kulBuddyLabel = "Kül'e sor";
  static const kulPanelClose = 'Kapat';
  static const kulStatusTyping = 'yazıyor…';
  static const kulStatusOnline = 'çevrimiçi';
  static const kulVoiceTitle = "Kül'ün sesi";
  static const kulVoiceSubtitle =
      "Telefonundaki Türkçe sesleri dinle, Kül'e en çok yakışanı seç.";
  static const kulVoiceDefault = 'Telefonun varsayılan sesi';
  static String kulVoiceItem(int number) => 'Ses $number';
  static const kulVoiceNeedsNetwork = 'internet gerekir';
  static const kulVoicePreview = 'Dinle';
  static const kulVoiceSample =
      'Merhaba, ben Kül. Dolandırıcılara karşı seninle nöbetteyim.';
  static const kulVoicePitch = 'Ses tonu';
  static const kulVoiceDeep = 'Kalın';
  static const kulVoiceHigh = 'İnce';
  static const kulVoiceReset = 'Varsayılana dön';
  static const kulVoiceNone =
      "Telefonunda Türkçe ses bulunamadı. Ayarlar'dan Metin okuma çıkışı "
      "bölümüne girip Google'ın konuşma motoruna Türkçe ses paketini indir.";
  static const kulSpeakingLabel = 'Kül konuşuyor';
  static const kulWelcome =
      '{selam} {ad}! Ben Kül. Dolandırıcılık ve Külyutmaz hakkında sorularını '
      'yanıtlarım. Bugün sana nasıl yardımcı olabilirim?';
  static const kulUnsure =
      'Tam emin olamadım {ad}. Bunlardan birini mi sormak istedin?';
  static const kulUnknown =
      'Bunu henüz bilmiyorum. Bana dolandırıcılık ya da Külyutmaz hakkında '
      'sorabilirsin. Mesela şunlardan birine dokun:';
  static const kulGoToSettings = 'Ayarlara git';

  static const kulActionAnalyze = 'Mesajı analiz et';
  static const kulActionHistory = 'Geçmişi aç';
  static const kulActionReports = 'İhbarlarımı aç';
  static const kulActionFeed = 'Listeyi aç';
  static const kulActionFamily = 'Ailemi aç';
  static const kulActionJoinFamily = 'Kodu gir';
  static const kulActionFamilyAlerts = 'Uyarıları aç';
  static const kulActionSettings = 'Ayarları aç';
  static const kulActionProfile = 'Profili aç';
  static const kulActionHowItWorks = 'Nasıl çalıştığını gör';

  static const kulAdminTitle = "Kül'ün cevapları";
  static const kulAdminCountSuffix = 'cevap';
  static const kulAdminNew = 'Yeni cevap';
  static const kulAdminEditTitle = 'Cevabı düzenle';
  static const kulAdminTryTitle = 'Soru dene';
  static const kulAdminTryHint = 'Kullanıcı nasıl sorardı?';
  static const kulAdminTryButton = 'Dene';
  static const kulAdminInactive = 'Kapalı';
  static const kulAdminEmpty = 'Henüz cevap yok.';
  static const kulAdminNotFound = 'Cevap bulunamadı.';
  static const kulAdminSaved = 'Cevap kaydedildi.';
  static const kulAdminDeleted = 'Cevap silindi.';
  static const kulAdminDeleteTitle = 'Cevabı sil';
  static String kulAdminDeleteMessage(String title) =>
      '"$title" cevabı silinecek. Bu işlem geri alınamaz.';
  static String kulAdminRowSummary(int examples, int sortOrder) =>
      '$examples örnek · sıra $sortOrder';
  static const kulRoleUser = 'Kullanıcı';
  static const kulRoleFamily = 'Aile';
  static const kulRoleFamilyMember = 'Aile üyesi';
  static const kulTitleLabel = 'Başlık';
  static const kulTitleHelper = 'Öneri çipinde görünür';
  static const kulCategoryFieldLabel = 'Kategori';
  static const kulExamplesSection = 'Örnek sorular';
  static const kulExampleRequired = 'En az bir örnek soru ekle.';
  static const kulKeywordsSection = 'Anahtar kelimeler';
  static const kulAnswerLabel = 'Cevap';
  static const kulAnswerHelper =
      '{ad} kullanıcının adına, {selam} günün saatine göre selama dönüşür.';
  static const kulMoodSection = "Kül'ün ifadesi";
  static const kulPreviewName = 'Elif';
  static const kulActionFieldLabel = 'Düğme';
  static const kulNoAction = 'Yok';
  static const kulRolesSection = 'Kimler görsün';
  static const kulRoleRequired = 'En az bir rol seç.';
  static const kulSortOrderLabel = 'Sıra';
  static const kulSortOrderHelper =
      'Küçük sayı önce gelir. Sohbet cevapları 900 civarındadır.';
  static const kulTitleInvalid = 'Başlık 3–60 karakter olmalı.';
  static const kulAnswerInvalid = 'Cevap 10–600 karakter olmalı.';
  static const kulSortOrderInvalid = 'Sıra 0–999 arasında bir tam sayı olmalı.';
  static const adminNewPhraseHint = 'Yeni örnek soru';

  static const kulCategoryChat = 'Sohbet';
  static const kulCategoryApp = 'Uygulama';
  static const kulCategoryFraud = 'Dolandırıcılık';
  static const kulMoodCalm = 'Sakin';
  static const kulMoodScan = 'İnceliyor';
  static const kulMoodAlert = 'Şüpheli';
  static const kulMoodAlarm = 'Alarm';
  static const kulMoodHappy = 'Mutlu';
  static const kulMoodSleepy = 'Uykulu';
  static String kulTryMatch(String title, int percent) =>
      '"$title" · %$percent';
  static String kulTryUnsure(String title, int percent) =>
      'Emin değil. En yakın: "$title" · %$percent';
  static const kulTryNoMatch = 'Eşleşme yok.';

  static const auditTableKulAnswers = 'Kül cevabı';
  static const auditFieldTitle = 'Başlık';
  static const auditFieldMood = 'İfade';
  static const auditFieldAction = 'Düğme';
  static const auditFieldRoles = 'Kimler görsün';
  static const auditFieldSortOrder = 'Sıra';
  static const auditFieldExamples = 'Örnek sorular';
  static const auditFieldAnswer = 'Cevap';

  static const gameTitle = "Kül'ün gece nöbeti";
  static const gamePlay = 'Oyna';
  static String gameCardLabel(int best) =>
      "Kül'ün gece nöbeti. Sahte adresleri yakala. Oyna."
      '${best > 0 ? ' En iyi puan $best.' : ''}';
  static const gameIntro =
      'Gece boyunca telefona adresler düşüyor. Sahtelere dokun, gerçekleri '
      'geçir. Zorlanırsan büyüteci kullan.';
  static const gameStart = 'Nöbete başla';
  static const gameContinue = 'Nöbete devam';
  static const gameSeeResult = 'Sonucu gör';
  static const gameUnplayable =
      'Kül nöbete hazırlanıyor. Biraz sonra tekrar dene.';
  static const gameBack = 'Geri';
  static const gameGreeting = 'Sahte adresleri yakala!';
  static const gameCaught = 'Yakaladım! Bu sahteydi.';
  static const gameMagnifierSpeech = 'Büyüteç! İpuçlarına bak.';
  static String gameNewNightSpeech(int night) =>
      'Gece $night! Bir büyüteç kazandın.';
  static String gameNight(int night) => 'Gece $night';
  static String gameLives(int lives) => '$lives can';
  static String gameScore(int score) => '$score puan';
  static String gameMagnifierLabel(int count) =>
      'Büyüteç, $count tane. Zamanı yavaşlatır ve ipuçlarını gösterir.';
  static String gameBest(int score) => 'En iyi: $score';
  static const gameRealTitle = 'Bu adres gerçekti';
  static const gameEscapedTitle = 'Bir sahte adres kaçtı';
  static String gameRealExplanation(String brand) =>
      'Bu adres $brand adına kayıtlı resmi adres. Gerçek adreslere dokunma, '
      'geçmelerine izin ver.';
  static const gameRealExplanationUnknown =
      'Bu, bir kurumun resmi adresi. Gerçek adreslere dokunma, geçmelerine '
      'izin ver.';
  static const gamePauseTitle = 'Nöbete ara mı?';
  static const gamePauseMessage = 'İstersen kaldığın yerden devam edebilirsin.';
  static const gameResume = 'Devam et';
  static const gameExit = 'Ana sayfaya dön';
  static const gameNewRecord = 'Yeni rekor!';
  static const gameOverTitle = 'Nöbet bitti';
  static const gameProudComment =
      'Kül seninle gurur duyuyor. Sahte adresleri çok iyi ayırt ettin!';
  static const gameRetryComment =
      'Sahte adresler sinsidir. Bir nöbet daha tutalım mı?';
  static const gameMissedTitle = 'Kaçırdıkların';
  static const gameReplay = 'Tekrar oyna';

  static const gameAdminTitle = 'Gece nöbeti adresleri';
  static const gameAdminCountSuffix = 'sahte adres';
  static const gameAdminNew = 'Yeni adres';
  static const gameAdminEmpty = 'Henüz sahte adres yok.';
  static const gameAdminInfo =
      'Gerçek adresler Markalar ekranındaki resmi alan adlarından gelir. '
      'Burada yalnızca oyunda düşecek sahte adresler ve açıklamaları var.';
  static const gameAdminNoBrand = 'Marka yok';
  static const gameAdminInactive = 'Kapalı';
  static const gameAdminAddTitle = 'Yeni sahte adres';
  static const gameAdminEditTitle = 'Sahte adresi düzenle';
  static const gameAdminNotFound = 'Adres bulunamadı.';
  static const gameDomainLabel = 'Adres';
  static const gameTrickLabel = 'Hileli kısım';
  static const gameTrickHelper = 'Büyüteç bu kısmı kırmızıyla gösterir.';
  static const gameReasonLabel = 'Açıklama';
  static const gameReasonHelper = 'Kül, adres kaçınca bunu söyler.';
  static const gameBrandLabel = 'Taklit edilen marka';
  static const gameNoBrandOption = 'Yok';
  static const gamePreviewTitle = 'Oyunda böyle görünür';
  static const gameAdminSaved = 'Adres kaydedildi.';
  static const gameAdminDeleted = 'Adres silindi.';
  static const gameAdminDeleteTitle = 'Adresi sil';
  static String gameAdminDeleteMessage(String domain) =>
      '$domain oyundan silinsin mi?';
  static const gameDomainInvalid = 'Geçerli bir adres yaz (ör. ptt-kargo.com).';
  static const gameDomainOfficial =
      'Bu, resmi bir adres; sahte adres olarak eklenemez.';
  static const gameTrickInvalid = 'Hileli kısım adresin içinde geçmeli.';
  static const gameReasonInvalid = 'Açıklama 10–160 karakter olmalı.';
  static const gameDomainExists = 'Bu adres zaten listede.';

  static const auditTableGameFakes = 'Oyun adresi';
  static const auditFieldGameDomain = 'Adres';
  static const auditFieldTrick = 'Hileli kısım';
  static const auditFieldReason = 'Açıklama';
}
