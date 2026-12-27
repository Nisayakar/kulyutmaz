/// Ana sayfadaki Kül'ün saklanan konumu.
class KulBuddyPosition {
  const KulBuddyPosition({required this.onLeft, required this.ratio});

  /// Bozuk kayıtta `FormatException` fırlatır.
  factory KulBuddyPosition.fromJson(Map<String, dynamic> json) {
    final side = json['side'];
    final ratio = json['ratio'];
    if ((side != 'left' && side != 'right') || ratio is! num) {
      throw const FormatException('Geçersiz Kül konumu');
    }
    return KulBuddyPosition(
      onLeft: side == 'left',
      ratio: ratio.toDouble().clamp(0, 1),
    );
  }

  final bool onLeft;

  /// İzin verilen dikey aralıktaki yer: 0 en üst, 1 en alt.
  final double ratio;

  Map<String, dynamic> toJson() => {
    'side': onLeft ? 'left' : 'right',
    'ratio': ratio,
  };
}
