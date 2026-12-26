import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme/motion.dart';
import '../core/theme/risk_colors.dart';
import '../models/risk_level.dart';

/// Risk puanını, puana kadar dolan bir halkanın ortasında gösterir.
class RiskScoreRing extends StatelessWidget {
  const RiskScoreRing({
    super.key,
    required this.score,
    required this.level,
    this.size = 180,
  });

  final int score;
  final RiskLevel level;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = riskLevelColor(context, level);
    final trackColor = riskLevelContainerColor(context, level);
    final strokeWidth = size * 0.14;

    return Semantics(
      label: 'Risk puanı $score / 100',
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: score.toDouble()),
          duration: Motion.enabled(context)
              ? const Duration(milliseconds: 1300)
              : Duration.zero,
          curve: Curves.easeOutCubic,
          builder: (context, value, _) => CustomPaint(
            painter: _RingPainter(
              progress: value / 100,
              color: color,
              trackColor: trackColor,
              strokeWidth: strokeWidth,
            ),
            child: SizedBox.square(
              dimension: size,
              child: Padding(
                padding: EdgeInsets.all(strokeWidth),
                // Büyük yazı ölçeğinde halkadan taşmaz.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${value.round()}',
                        style: TextStyle(
                          fontSize: size * 0.28,
                          fontWeight: FontWeight.w800,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        '/100',
                        style: TextStyle(
                          fontSize: size * 0.08,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0, math.pi * 2, false, paint..color = trackColor);
    // Sıfırda yuvarlak uç nokta olarak görünmesin.
    if (progress <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      paint..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      color != oldDelegate.color ||
      trackColor != oldDelegate.trackColor ||
      strokeWidth != oldDelegate.strokeWidth;
}
