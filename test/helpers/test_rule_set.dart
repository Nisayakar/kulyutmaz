import 'package:kulyutmaz/models/brand.dart';
import 'package:kulyutmaz/models/brand_domain.dart';
import 'package:kulyutmaz/models/detection_rule.dart';
import 'package:kulyutmaz/models/rule_set.dart';

/// `003_detection_rules.sql` ve başlangıç verisiyle birebir aynı kural seti.
RuleSet buildTestRuleSet() => RuleSet(
  version: 2,
  rules: _rules(),
  brands: _brands(),
  domains: _domains(),
  fetchedAt: DateTime.utc(2026, 12, 14, 12),
);

List<DetectionRule> _rules() {
  var id = 0;
  DetectionRule rule(
    String code,
    String name,
    String description,
    int weight, [
    Map<String, dynamic> parameters = const {},
  ]) => DetectionRule(
    id: ++id,
    code: code,
    name: name,
    description: description,
    weight: weight,
    parameters: parameters,
    isActive: true,
  );

  return [
    rule(
      'lookalike_domain',
      'Taklit alan adı',
      'Link, tanınmış bir kurumun adını taşıyor ama kurumun resmi alan adına ait değil.',
      40,
    ),
    rule(
      'brand_link_mismatch',
      'Kurum adı ve link uyuşmuyor',
      'Mesajda bir kurumun adı geçiyor ama link o kurumun resmi alan adına gitmiyor.',
      25,
    ),
    rule(
      'payment_or_info_request',
      'Ödeme veya bilgi isteği',
      'Mesaj senden ödeme yapmanı ya da kart, şifre veya kişisel bilgilerini girmeni istiyor.',
      15,
      {
        'keywords': [
          'ödeme',
          'öde',
          'ücreti',
          'kart bilgi',
          'kart numara',
          'kredi kart',
          'cvv',
          'şifre',
          'doğrula',
          'güncelle',
          'bilgilerini',
          'iban',
          'havale',
        ],
      },
    ),
    rule(
      'url_shortener',
      'Link kısaltıcı',
      'Link, gerçek adresi gizleyen bir kısaltma servisiyle oluşturulmuş.',
      15,
      {
        'domains': [
          'bit.ly',
          'tinyurl.com',
          't.ly',
          'cutt.ly',
          'is.gd',
          'shorturl.at',
          'rebrand.ly',
          'goo.gl',
          'ow.ly',
          's.id',
          'rb.gy',
          'tiny.cc',
          't.co',
          'buff.ly',
        ],
      },
    ),
    rule(
      'suspicious_tld',
      'Şüpheli uzantı',
      'Link, dolandırıcılıkta sık kullanılan bir alan adı uzantısına sahip.',
      15,
      {
        'tlds': [
          'xyz',
          'top',
          'click',
          'info',
          'online',
          'site',
          'live',
          'icu',
          'shop',
          'cfd',
          'sbs',
          'lol',
          'buzz',
          'cyou',
          'rest',
          'monster',
          'support',
          'win',
          'bid',
          'loan',
          'work',
          'vip',
          'club',
        ],
      },
    ),
    rule(
      'prize_bait',
      'Ödül vaadi',
      'Mesaj sana ödül, hediye veya çekiliş kazandığını söylüyor.',
      15,
      {
        'keywords': [
          'kazan',
          'hediye',
          'çekiliş',
          'ödül',
          'bedava',
          'ücretsiz',
          'tebrikler',
        ],
      },
    ),
    rule(
      'urgency',
      'Aciliyet baskısı',
      'Mesaj, düşünmeden hareket etmen için süre baskısı kuruyor.',
      10,
      {
        'keywords': [
          'acil',
          'hemen',
          'derhal',
          'son gün',
          'son uyarı',
          'son fırsat',
          '24 saat',
          '48 saat',
          'bugün içinde',
          'en geç',
          'sona er',
          'süresi dol',
        ],
      },
    ),
    rule(
      'threat',
      'Tehdit veya ceza',
      'Mesaj ceza, icra veya hesap kapatma gibi tehditler içeriyor.',
      10,
      {
        'keywords': [
          'ceza',
          'icra',
          'haciz',
          'askıya',
          'bloke',
          'kapatıl',
          'iptal edil',
          'yasal işlem',
          'engellen',
          'dava',
          'gecikme faizi',
        ],
      },
    ),
    rule(
      'insecure_link',
      'Güvensiz bağlantı',
      'Link şifrelenmemiş (http) bir bağlantı ya da doğrudan bir IP adresi kullanıyor.',
      10,
    ),
    rule(
      'official_domain',
      'Resmi alan adı',
      'Mesajdaki tüm linkler kayıtlı resmi kurum alan adlarına ait.',
      -30,
    ),
  ];
}

List<Brand> _brands() {
  var id = 0;
  Brand brand(String name, int categoryId, List<String> keywords) => Brand(
    id: ++id,
    name: name,
    categoryId: categoryId,
    keywords: keywords,
    isActive: true,
  );

  // Kategori id'leri: 1 Kargo, 2 Banka, 3 e-Devlet ve Kamu, 4 Ceza ve Borç,
  // 5 Operatör ve Fatura, 6 Alışveriş ve Kampanya.
  return [
    brand('e-Devlet', 3, ['e-devlet', 'edevlet', 'turkiye.gov']),
    brand('PTT', 1, ['ptt']),
    brand('Yurtiçi Kargo', 1, ['yurtici', 'yurtiçi']),
    brand('Aras Kargo', 1, ['aras kargo', 'araskargo']),
    brand('MNG Kargo', 1, ['mng kargo', 'mngkargo']),
    brand('Karayolları (HGS/OGS)', 4, [
      'hgs',
      'ogs',
      'geçiş ücreti',
      'gecis ucreti',
    ]),
    brand('Ziraat Bankası', 2, ['ziraat']),
    brand('İş Bankası', 2, ['iş bankası', 'is bankasi', 'isbank']),
    brand('Garanti BBVA', 2, ['garanti']),
    brand('Turkcell', 5, ['turkcell']),
    brand('Vodafone', 5, ['vodafone']),
    brand('Türk Telekom', 5, ['türk telekom', 'turk telekom', 'turktelekom']),
    brand('Trendyol', 6, ['trendyol']),
    brand('Hepsiburada', 6, ['hepsiburada']),
  ];
}

List<BrandDomain> _domains() {
  const domains = [
    'turkiye.gov.tr',
    'ptt.gov.tr',
    'yurticikargo.com',
    'araskargo.com.tr',
    'mngkargo.com.tr',
    'kgm.gov.tr',
    'ziraatbank.com.tr',
    'isbank.com.tr',
    'garantibbva.com.tr',
    'turkcell.com.tr',
    'vodafone.com.tr',
    'turktelekom.com.tr',
    'trendyol.com',
    'hepsiburada.com',
  ];
  return [
    for (final (index, domain) in domains.indexed)
      BrandDomain(brandId: index + 1, domain: domain),
  ];
}
