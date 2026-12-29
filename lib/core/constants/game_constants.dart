/// Gece Nöbeti oyununun sayıları (Modül 11 `rule.md`).
abstract final class GameConstants {
  static const startLives = 3;
  static const catchPoints = 10;
  static const fakeProbability = 0.55;
  static const maxItems = 3;
  static const spawnsPerNight = 8;

  static const startMagnifiers = 1;
  static const maxMagnifiers = 3;
  static const magnifierDuration = Duration(seconds: 5);
  static const magnifierSlowFactor = 0.35;

  /// Mantıksal piksel / saniye.
  static const startSpeed = 60.0;
  static const speedStep = 1.5;
  static const maxSpeed = 120.0;

  static const startInterval = Duration(milliseconds: 1600);
  static const intervalStep = Duration(milliseconds: 40);
  static const minInterval = Duration(milliseconds: 900);
  static const firstSpawnDelay = Duration(milliseconds: 300);

  /// Takılmada adresler sıçramasın diye tek karede sayılan en uzun süre.
  static const maxFrame = Duration(milliseconds: 100);

  /// Yeni adres alanın en üstünde doğar ve bu sürede belirir.
  static const spawnY = 0.0;
  static const spawnFade = Duration(milliseconds: 250);

  /// Üst çubuğun alt kenarı ile düşen adreslerin alanı arasındaki boşluk.
  static const hudGap = 8.0;

  /// Alanın altından bu kadar yukarıda adres yere ulaşmış sayılır.
  static const groundOffset = 200.0;

  static const recentDomainCount = 5;
  static const pickAttempts = 10;
  static const minRealDomains = 3;
  static const minFakeDomains = 3;

  static const happyDuration = Duration(milliseconds: 700);
  static const nightBannerDuration = Duration(milliseconds: 700);

  /// Oyun başındaki konuşma balonunun görünme süresi.
  static const greetingDuration = Duration(seconds: 3);

  static const proudScore = 80;
  static const maxShownMistakes = 3;

  /// Ana sayfa kartında süzülen adresler; internet yokken de aynıdır.
  static const cardDomains = [
    'ptt-kargo-takip.com',
    'turkiye.gov.tr',
    'yurticikarqo.com',
    'isbank.com.tr',
  ];
}
