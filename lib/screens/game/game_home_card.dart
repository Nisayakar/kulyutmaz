import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/constants/game_constants.dart';
import '../../core/theme/game_colors.dart';
import '../../core/theme/motion.dart';
import '../../providers/game_provider.dart';
import '../../widgets/kul_mascot.dart';
import 'game_button.dart';

/// Ana sayfadaki canlı Gece Nöbeti kartı (Modül 11 Ek 1, Tasarım T2.4).
class GameHomeCard extends ConsumerStatefulWidget {
  const GameHomeCard({super.key, required this.basePath});

  /// `/home` veya `/family`.
  final String basePath;

  @override
  ConsumerState<GameHomeCard> createState() => _GameHomeCardState();
}

class _GameHomeCardState extends ConsumerState<GameHomeCard>
    with SingleTickerProviderStateMixin {
  static const _height = 120.0;
  static const _radius = 22.0;

  /// Bütün döngülerin (2,5 – 3 – 4 saniye) tam katı; adres sırası da bozulmaz.
  static const _loopSeconds = 240;
  static const _miniSeconds = 4.0;
  static const _owlSeconds = 3.0;

  static const _miniStripHeight = 22.0;

  /// Mini adres belirirken bu kadar aşağı kayar.
  static const _miniDrop = 8.0;

  /// Döngünün başında belirme, sonunda kaybolma payı.
  static const _miniFade = 0.15;

  static const _owlSize = 88.0;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: _loopSeconds),
  );
  bool _animate = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animate = Motion.loopsEnabled(context);
    if (!_animate) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double get _seconds => _controller.value * _loopSeconds;

  void _open() => context.push('${widget.basePath}/oyun');

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(gameBestScoreProvider);
    final best = value.isLoading || value.hasError ? 0 : value.value ?? 0;
    final colors = Theme.of(context).brightness == Brightness.dark
        ? GameCardColors.dark
        : GameCardColors.light;

    return Semantics(
      button: true,
      label: AppStrings.gameCardLabel(best),
      onTap: _open,
      excludeSemantics: true,
      child: Material(
        color: colors.ground,
        borderRadius: BorderRadius.circular(_radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _open,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: double.infinity,
              minHeight: _height,
            ),
            // Boyutu sağ sütun belirler; büyük yazıda kart uzar.
            child: Stack(
              alignment: Alignment.topLeft,
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _CardStarsPainter(
                      time: _controller,
                      loopSeconds: _loopSeconds,
                      animate: _animate,
                      color: colors.star,
                      size: colors.starSize,
                    ),
                  ),
                ),
                Positioned(top: 14, right: 14, child: _moon(colors)),
                _texts(colors, best),
                Positioned(left: 6, bottom: -4, child: _owl()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _moon(GameCardColors colors) => Container(
    width: 30,
    height: 30,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: colors.moonHalo, shape: BoxShape.circle),
    child: Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(color: colors.moon, shape: BoxShape.circle),
    ),
  );

  /// Belirip kaybolan tek adres; her döngüde sıradakine geçer.
  Widget _miniDomain(GameCardColors colors) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) {
      final cycles = _seconds / _miniSeconds;
      final progress = cycles % 1;
      const domains = GameConstants.cardDomains;
      final domain = domains[cycles.floor() % domains.length];
      final entry = _animate ? math.min(1.0, progress / _miniFade) : 1.0;
      final opacity = _animate
          ? math.min(entry, (1 - progress) / _miniFade)
          : 1.0;

      return Transform.translate(
        offset: Offset(0, -_miniDrop * (1 - entry)),
        child: Opacity(
          opacity: opacity,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: GameColors.domainCard,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: colors.domainShadow,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            // Süs öğesidir; şeride sığması için yazı büyütülmez.
            child: Text(
              domain,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textScaler: TextScaler.noScaling,
              style: const TextStyle(
                fontSize: 11,
                height: 1.2,
                fontWeight: FontWeight.w800,
                color: GameColors.domainText,
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _texts(GameCardColors colors, int best) => Padding(
    padding: const EdgeInsets.fromLTRB(100, 14, 14, 12),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: _miniStripHeight,
          child: Align(
            alignment: Alignment.centerLeft,
            child: IgnorePointer(child: _miniDomain(colors)),
          ),
        ),
        const SizedBox(height: 6),
        // Tek satırda kalır; sığmazsa küçülür.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            AppStrings.gameTitle,
            maxLines: 1,
            style: TextStyle(
              fontSize: 16,
              height: 1.1,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: colors.title,
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Dar ekranda büyük yazıyla etiket alt satıra iner.
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            GameButton(
              AppStrings.gamePlay,
              compact: true,
              icon: Icons.play_arrow_rounded,
              color: colors.button,
              textColor: colors.buttonText,
              shadowColor: colors.buttonShadow,
              onPressed: _open,
            ),
            if (best > 0) _bestScore(colors, best),
          ],
        ),
      ],
    ),
  );

  Widget _bestScore(GameCardColors colors, int best) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: colors.bestBg,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: 14, color: colors.bestText),
        const SizedBox(width: 4),
        Text(
          '$best',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: colors.bestText,
          ),
        ),
      ],
    ),
  );

  Widget _owl() => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) => Transform.translate(
      offset: Offset(
        0,
        -2 * (1 - math.cos(2 * math.pi * _seconds / _owlSeconds)),
      ),
      child: child,
    ),
    child: const KulMascot(mood: KulMood.scan, size: _owlSize, showHalo: false),
  );
}

/// Kartın yanıp sönen dört yıldızı.
class _CardStarsPainter extends CustomPainter {
  _CardStarsPainter({
    required this.time,
    required this.loopSeconds,
    required this.animate,
    required this.color,
    required this.size,
  }) : super(repaint: time);

  /// Yatay ve dikey konum (oran), başlangıç kayması (saniye).
  static const _stars = [
    (0.45, 0.18, 0.0),
    (0.70, 0.55, 0.7),
    (0.58, 0.80, 1.2),
    (0.86, 0.62, 0.0),
  ];
  static const _blinkSeconds = 2.5;

  final Animation<double> time;
  final int loopSeconds;
  final bool animate;
  final Color color;

  /// Yıldızın çapı.
  final double size;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    for (final (x, y, delay) in _stars) {
      // 1 ↔ 0,3 arasında.
      final alpha = animate
          ? 0.65 +
                0.35 *
                    math.cos(
                      2 *
                          math.pi *
                          (time.value * loopSeconds - delay) /
                          _blinkSeconds,
                    )
          : 0.8;
      canvas.drawCircle(
        Offset(x * canvasSize.width, y * canvasSize.height),
        size / 2,
        Paint()..color = color.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(_CardStarsPainter oldDelegate) =>
      animate != oldDelegate.animate ||
      color != oldDelegate.color ||
      size != oldDelegate.size;
}
