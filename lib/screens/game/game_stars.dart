import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/game_colors.dart';
import '../../core/theme/motion.dart';

/// Yanıp sönen yıldızlar; konumları her açılışta aynıdır.
class GameStars extends StatefulWidget {
  const GameStars({super.key});

  @override
  State<GameStars> createState() => _GameStarsState();
}

class _GameStarsState extends State<GameStars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 60),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!Motion.loopsEnabled(context)) {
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

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.infinite,
      painter: _StarsPainter(_controller),
    ),
  );
}

class _Star {
  const _Star(this.x, this.y, this.radius, this.cycles, this.phase);

  final double x;
  final double y;
  final double radius;

  /// 60 saniyedeki yanıp sönme sayısı (2–5 saniyelik dönem).
  final int cycles;
  final double phase;
}

final List<_Star> _stars = () {
  final random = math.Random(7);
  return [
    for (var i = 0; i < 34; i++)
      _Star(
        random.nextDouble(),
        random.nextDouble() * 0.6,
        0.5 + random.nextDouble(),
        12 + random.nextInt(19),
        random.nextDouble(),
      ),
  ];
}();

class _StarsPainter extends CustomPainter {
  _StarsPainter(this.time) : super(repaint: time);

  final Animation<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    for (final star in _stars) {
      final alpha = time.isAnimating
          ? 0.675 +
                0.325 *
                    math.cos(
                      2 * math.pi * (time.value * star.cycles + star.phase),
                    )
          : 1.0;
      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height),
        star.radius,
        Paint()..color = GameColors.star.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(_StarsPainter oldDelegate) => false;
}
