/// Kural puanını işaretiyle yazar; eksi için U+2212 kullanılır.
String formatPoints(int points) => points < 0 ? '−${points.abs()}' : '+$points';
