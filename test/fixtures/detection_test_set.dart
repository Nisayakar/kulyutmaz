import 'package:kulyutmaz/core/constants/rule_codes.dart';
import 'package:kulyutmaz/models/risk_level.dart';

typedef DetectionCase = ({
  String message,
  int score,
  RiskLevel level,
  List<String> codes,
});

const _lookalike = RuleCodes.lookalikeDomain;
const _mismatch = RuleCodes.brandLinkMismatch;
const _payment = RuleCodes.paymentOrInfoRequest;
const _shortener = RuleCodes.urlShortener;
const _tld = RuleCodes.suspiciousTld;
const _prize = RuleCodes.prizeBait;
const _urgency = RuleCodes.urgency;
const _threat = RuleCodes.threat;
const _insecure = RuleCodes.insecureLink;
const _official = RuleCodes.officialDomain;

/// `logic.md` Bölüm 10.3'teki test seti, aynı sırayla.
const List<DetectionCase> detectionTestSet = [
  (
    message:
        'PTT: Kargonuz adres bilgisi eksik olduğu için teslim edilemedi. 24 saat içinde adresinizi güncelleyin: http://ptt-kargo-takip.xyz/tr',
    score: 90,
    level: RiskLevel.high,
    codes: [_lookalike, _payment, _tld, _urgency, _insecure],
  ),
  (
    message:
        'Sayın müşterimiz, Ziraat Bankası hesabınız güvenlik nedeniyle askıya alınmıştır. Hesabınızı doğrulamak için: https://ziraat-guvenlik-dogrulama.com',
    score: 65,
    level: RiskLevel.medium,
    codes: [_lookalike, _payment, _threat],
  ),
  (
    message:
        'e-Devlet: Adınıza 2.450 TL vergi iadesi tanımlanmıştır. İade için bilgilerinizi girin: https://turkiye-gov-iade.online',
    score: 70,
    level: RiskLevel.high,
    codes: [_lookalike, _payment, _tld],
  ),
  (
    message:
        'HGS geçiş ücretinizden 85,50 TL borcunuz bulunmaktadır. Ödenmezse 10 kat ceza uygulanacaktır. Ödeme: hgs-odeme.top/odeme',
    score: 80,
    level: RiskLevel.high,
    codes: [_lookalike, _payment, _tld, _threat],
  ),
  (
    message:
        'Tebrikler! Trendyol çekilişinden 5000 TL hediye çeki kazandınız. Hemen tıklayın: bit.ly/3xKz9q',
    score: 65,
    level: RiskLevel.medium,
    codes: [_mismatch, _shortener, _prize, _urgency],
  ),
  (
    message:
        'Turkcell: Hattınıza 20 GB hediye internet tanımlandı. Kullanmak için son gün bugün! Onaylamak için: http://turkcell-hediye.click',
    score: 90,
    level: RiskLevel.high,
    codes: [_lookalike, _tld, _prize, _urgency, _insecure],
  ),
  (
    message:
        "Garanti BBVA: Kartınızla 4.999 TL'lik şüpheli işlem tespit edildi. İşlem size ait değilse hemen kart bilgilerinizi doğrulayın: https://garanti-guvenlik.info",
    score: 80,
    level: RiskLevel.high,
    codes: [_lookalike, _payment, _tld, _urgency],
  ),
  (
    message:
        'Aras Kargo: Gönderiniz gümrükte bekliyor. 32,90 TL gümrük ücretini ödemezseniz paketiniz iade edilecek: aras-kargo-gumruk.xyz',
    score: 70,
    level: RiskLevel.high,
    codes: [_lookalike, _payment, _tld],
  ),
  (
    message:
        'Son uyarı: Hakkınızda icra takibi başlatılmıştır. 48 saat içinde ödeme yapmazsanız haciz işlemi uygulanacaktır. http://185.22.14.9/odeme',
    score: 45,
    level: RiskLevel.medium,
    codes: [_payment, _urgency, _threat, _insecure],
  ),
  (
    message:
        'Vodafone faturanızın son ödeme tarihi geçmiştir. Hattınız 24 saat içinde kapatılacaktır. Ödeme için: https://vodafone-fatura-odeme.site',
    score: 90,
    level: RiskLevel.high,
    codes: [_lookalike, _payment, _tld, _urgency, _threat],
  ),
  (
    message:
        'İş Bankası: Hesabınız bloke edilmiştir. Kaldırmak için hemen tıklayın: https://tinyurl.com/is-blokaj',
    score: 60,
    level: RiskLevel.medium,
    codes: [_mismatch, _shortener, _urgency, _threat],
  ),
  (
    message:
        "Değerli müşterimiz, Turkcell Superonline'dan 3 ay ücretsiz internet kazandınız! Hemen başvurun: https://superonline-kampanya.xyz",
    score: 65,
    level: RiskLevel.medium,
    codes: [_mismatch, _tld, _prize, _urgency],
  ),
  (
    message:
        'Kazandınız! 10.000 TL nakit ödül için hemen bu linke tıkla: http://odul-kazan.xyz/al',
    score: 50,
    level: RiskLevel.medium,
    codes: [_tld, _prize, _urgency, _insecure],
  ),
  (
    message:
        'Hepsiburada siparişiniz iptal edilmiştir. İade için kart bilgilerinizi girin: hepsiburada-iade.shop',
    score: 80,
    level: RiskLevel.high,
    codes: [_lookalike, _payment, _tld, _threat],
  ),
  (
    message:
        'Yurtiçi Kargo: Teslimat başarısız. Yeniden teslimat için 4,99 TL ödeme gerekiyor: https://yurtici-teslimat.cfd/odeme',
    score: 70,
    level: RiskLevel.high,
    codes: [_lookalike, _payment, _tld],
  ),
  (
    message:
        'PTT gönderi takibi: https://gonderitakip.ptt.gov.tr Ücret iadesi için: http://ptt-iade.top',
    score: 65,
    level: RiskLevel.medium,
    codes: [_lookalike, _tld, _insecure],
  ),
  (
    message:
        'SON UYARI! İCRA TAKİBİ BAŞLATILACAKTIR. ÖDEME İÇİN HEMEN: HTTP://ICRA-ODEME.XYZ',
    score: 60,
    level: RiskLevel.medium,
    codes: [_payment, _tld, _urgency, _threat, _insecure],
  ),
  (
    message:
        'MNG Kargo: 1234567 numaralı gönderiniz yola çıktı. Takip: https://www.mngkargo.com.tr/gonderitakip',
    score: 0,
    level: RiskLevel.low,
    codes: [_official],
  ),
  (
    message:
        'PTT: Gönderiniz 2 iş günü içinde teslim edilecektir. Takip için https://gonderitakip.ptt.gov.tr adresini kullanabilirsiniz.',
    score: 0,
    level: RiskLevel.low,
    codes: [_official],
  ),
  (
    message:
        'Trendyol: Siparişiniz kargoya verildi. Detaylar: https://www.trendyol.com/hesabim/siparislerim',
    score: 0,
    level: RiskLevel.low,
    codes: [_official],
  ),
  (
    message:
        'Türk Telekom faturanız hazır. Fatura tutarı: 349,90 TL. Detay: https://www.turktelekom.com.tr',
    score: 0,
    level: RiskLevel.low,
    codes: [_official],
  ),
  (
    message:
        'e-Devlet şifreniz değiştirildi. Bu işlemi siz yapmadıysanız https://www.turkiye.gov.tr adresinden kontrol edin.',
    score: 0,
    level: RiskLevel.low,
    codes: [_payment, _official],
  ),
  (
    message:
        'Doğrulama kodunuz: 482913. Bu kodu kimseyle paylaşmayın. Garanti BBVA',
    score: 15,
    level: RiskLevel.low,
    codes: [_payment],
  ),
  (
    message:
        "Merhaba, akşam 7'de kafede buluşuyoruz, gecikme olursa haber ver.",
    score: 0,
    level: RiskLevel.low,
    codes: [],
  ),
  (
    message: 'Destek için info@ptt.gov.tr adresine yazabilirsiniz.',
    score: 0,
    level: RiskLevel.low,
    codes: [],
  ),
  (
    message:
        "Sn. Ahmet Yılmaz, randevunuz yarın saat 10:30'dadır. İptal için 0212 000 00 00 numarasını arayın.",
    score: 0,
    level: RiskLevel.low,
    codes: [],
  ),
  (
    message: 'Sn.Ayşe hanım, Hepsiburada siparişiniz yolda.',
    score: 0,
    level: RiskLevel.low,
    codes: [],
  ),
];
