import 'package:flutter/material.dart';

import '../../core/theme/game_colors.dart';

/// Ay, şehir silüeti, zemin ve Kül'ün dalı.
class NightScenePainter extends CustomPainter {
  const NightScenePainter();

  static const groundHeight = 110.0;

  /// Dalın alt kenardan yüksekliği; Kül'ün ayakları buraya basar.
  static const branchHeight = 80.0;

  /// (sol, genişlik, yükseklik): ekran genişliğine ve zemin üstüne oranla.
  static const _blocks = [
    (0.00, 0.14, 70.0),
    (0.14, 0.11, 110.0),
    (0.25, 0.16, 56.0),
    (0.41, 0.12, 92.0),
    (0.53, 0.17, 64.0),
    (0.70, 0.13, 120.0),
    (0.83, 0.17, 78.0),
  ];

  /// Üçgen çatılı blok.
  static const _roofed = 3;

  /// (blok, yatay oran, tepeden uzaklık, saydamlık)
  static const _windows = [
    (0, 0.45, 18.0, 0.6),
    (1, 0.30, 24.0, 0.7),
    (3, 0.55, 30.0, 0.5),
    (5, 0.35, 44.0, 0.6),
    (6, 0.60, 20.0, 0.5),
  ];

  static Paint _fill(Color color) => Paint()..color = color;

  @override
  void paint(Canvas canvas, Size size) {
    _paintMoon(canvas, size);
    _paintSkyline(canvas, size);

    final groundTop = size.height - groundHeight;
    canvas.drawRect(
      Rect.fromLTWH(0, groundTop, size.width, groundHeight),
      _fill(GameColors.ground),
    );

    final branchY = size.height - branchHeight;
    canvas.drawPath(
      Path()
        ..moveTo(0, branchY + 8)
        ..quadraticBezierTo(
          size.width / 2,
          branchY - 8,
          size.width,
          branchY + 8,
        ),
      Paint()
        ..color = GameColors.branch
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );
  }

  void _paintMoon(Canvas canvas, Size size) {
    final radius = size.width * 0.10;
    final center = Offset(size.width - radius * 2, radius * 2.4 + 40);
    canvas
      ..drawCircle(center, radius * 1.4, _fill(GameColors.ground))
      ..drawCircle(center, radius, _fill(GameColors.moon))
      ..drawCircle(
        center + Offset(-radius * 0.35, -radius * 0.2),
        radius * 0.22,
        _fill(GameColors.crater),
      )
      ..drawCircle(
        center + Offset(radius * 0.3, radius * 0.35),
        radius * 0.16,
        _fill(GameColors.crater),
      );
  }

  void _paintSkyline(Canvas canvas, Size size) {
    final base = size.height - groundHeight;
    final block = _fill(GameColors.skyline);
    final rects = [
      for (final (left, width, height) in _blocks)
        Rect.fromLTWH(
          left * size.width,
          base - height,
          width * size.width,
          height,
        ),
    ];
    for (final rect in rects) {
      canvas.drawRect(rect, block);
    }
    final roofed = rects[_roofed];
    canvas.drawPath(
      Path()..addPolygon([
        roofed.topLeft,
        Offset(roofed.center.dx, roofed.top - 24),
        roofed.topRight,
      ], true),
      block,
    );
    for (final (index, ratio, top, alpha) in _windows) {
      final rect = rects[index];
      canvas.drawRect(
        Rect.fromLTWH(rect.left + rect.width * ratio, rect.top + top, 6, 8),
        _fill(GameColors.window.withValues(alpha: alpha)),
      );
    }
  }

  @override
  bool shouldRepaint(NightScenePainter oldDelegate) => false;
}
