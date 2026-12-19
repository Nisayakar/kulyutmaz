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
}
