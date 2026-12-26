import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/motion.dart';

/// Kül'ün ruh hâli.
enum KulMood { calm, scan, alert, alarm, happy, sleepy }

/// Külyutmaz'ın baykuş maskotu.
class KulMascot extends StatefulWidget {
  const KulMascot({
    super.key,
    required this.mood,
    this.size = 120,
    this.showHalo = true,
    this.semanticLabel,
  });

  final KulMood mood;
  final double size;
  final bool showHalo;
  final String? semanticLabel;

  @override
  State<KulMascot> createState() => _KulMascotState();
}

class _KulMascotState extends State<KulMascot> with TickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(vsync: this);
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4500),
  );
  bool _animate = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimations();
  }

  @override
  void didUpdateWidget(KulMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimations();
  }

  @override
  void dispose() {
    _motion.dispose();
    _blink.dispose();
    super.dispose();
  }

  void _syncAnimations() {
    _animate = Motion.loopsEnabled(context);
    if (!_animate) {
      _motion
        ..stop()
        ..value = 0;
      _blink
        ..stop()
        ..value = 0;
      return;
    }
    final duration = Duration(
      milliseconds: widget.mood == KulMood.alarm ? 500 : 3200,
    );
    if (!_motion.isAnimating || _motion.duration != duration) {
      _motion.duration = duration;
      _motion.repeat(reverse: true);
    }
    if (!_blink.isAnimating) _blink.repeat();
  }

  static String _defaultLabel(KulMood mood) => switch (mood) {
    KulMood.calm => 'Kül sakin',
    KulMood.scan => 'Kül mesajı inceliyor',
    KulMood.alert => 'Kül şüphelendi',
    KulMood.alarm => 'Kül alarm veriyor',
    KulMood.happy => 'Kül mutlu',
    KulMood.sleepy => 'Kül uyuyor',
  };

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: widget.semanticLabel ?? _defaultLabel(widget.mood),
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _KulPainter(
          mood: widget.mood,
          showHalo: widget.showHalo,
          brightness: Theme.of(context).brightness,
          animate: _animate,
          motion: _motion,
          blink: _blink,
        ),
      ),
    );
  }
}

/// Tüm koordinatlar 120×120'lik çizim alanındadır.
class _KulPainter extends CustomPainter {
  _KulPainter({
    required this.mood,
    required this.showHalo,
    required this.brightness,
    required this.animate,
    required this.motion,
    required this.blink,
  }) : super(repaint: Listenable.merge([motion, blink]));

  final KulMood mood;
  final bool showHalo;
  final Brightness brightness;
  final bool animate;
  final Animation<double> motion;
  final Animation<double> blink;

  double get _motionValue => Curves.easeInOut.transform(motion.value);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 120);
    if (animate) _applyMotion(canvas);

    if (showHalo) {
      canvas.drawCircle(
        const Offset(60, 62),
        54,
        _fill(KulPalette.halo(mood, brightness)),
      );
    }
    _paintBody(canvas);
    _paintEyes(canvas);
    _paintBrows(canvas);
    _paintBeakAndFeet(canvas);
    if (mood == KulMood.scan) _paintMagnifier(canvas);
    canvas.restore();
  }

  /// Alarmda (60, 110) çevresinde titrer, diğer hâllerde dikeyde süzülür.
  void _applyMotion(Canvas canvas) {
    if (mood == KulMood.alarm) {
      final degrees = -4 + 8 * _motionValue;
      canvas
        ..translate(60, 110)
        ..rotate(degrees * math.pi / 180)
        ..translate(-60, -110);
    } else {
      canvas.translate(0, -4 * _motionValue);
    }
  }

  static Paint _fill(Color color) => Paint()..color = color;

  static Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  static Path _polygon(List<Offset> points) => Path()..addPolygon(points, true);

  /// `from` noktasından `control` ile `to` noktasına giden eğri.
  static Path _curve(Offset from, Offset control, Offset to) => Path()
    ..moveTo(from.dx, from.dy)
    ..quadraticBezierTo(control.dx, control.dy, to.dx, to.dy);

  /// Koyu temada parçanın çevresine kenar çizgisi de çizilir.
  void _paintShape(Canvas canvas, Path path, Color color) {
    canvas.drawPath(path, _fill(color));
    if (brightness == Brightness.dark) {
      canvas.drawPath(path, _stroke(KulPalette.rimDark, 2.5));
    }
  }

  void _paintBody(Canvas canvas) {
    // Kulaklar
    for (final ear in const [
      [Offset(30, 30), Offset(36, 12), Offset(46, 26)],
      [Offset(90, 30), Offset(84, 12), Offset(74, 26)],
    ]) {
      _paintShape(canvas, _polygon(ear), KulPalette.wing);
    }

    // Gövde
    _paintShape(
      canvas,
      Path()
        ..moveTo(60, 20)
        ..cubicTo(34, 20, 22, 40, 22, 64)
        ..cubicTo(22, 92, 38, 108, 60, 108)
        ..cubicTo(82, 108, 98, 92, 98, 64)
        ..cubicTo(98, 40, 86, 20, 60, 20)
        ..close(),
      KulPalette.body,
    );

    // Göğüs
    canvas.drawPath(
      Path()
        ..moveTo(60, 58)
        ..cubicTo(44, 58, 36, 72, 36, 86)
        ..cubicTo(36, 100, 46, 106, 60, 106)
        ..cubicTo(74, 106, 84, 100, 84, 86)
        ..cubicTo(84, 72, 76, 58, 60, 58)
        ..close(),
      _fill(KulPalette.belly),
    );

    // Tüy çizgileri
    final feather = _stroke(KulPalette.feather, 2);
    for (final start in const [
      Offset(50, 80),
      Offset(62, 80),
      Offset(54, 92),
      Offset(58, 92),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(start.dx, start.dy)
          ..relativeLineTo(4, 4)
          ..relativeLineTo(4, -4),
        feather,
      );
    }

    // Kanatlar
    _paintShape(
      canvas,
      Path()
        ..moveTo(24, 66)
        ..cubicTo(14, 74, 16, 90, 28, 96)
        ..cubicTo(30, 86, 30, 76, 24, 66)
        ..close(),
      KulPalette.wing,
    );
    _paintShape(
      canvas,
      Path()
        ..moveTo(96, 66)
        ..cubicTo(106, 74, 104, 90, 92, 96)
        ..cubicTo(90, 86, 90, 76, 96, 66)
        ..close(),
      KulPalette.wing,
    );
  }

  void _paintEyes(Canvas canvas) {
    switch (mood) {
      case KulMood.calm || KulMood.scan || KulMood.alert || KulMood.alarm:
        _paintOpenEyes(canvas);
      case KulMood.happy:
        _paintHappyEyes(canvas);
      case KulMood.sleepy:
        _paintSleepyEyes(canvas);
    }
  }

  void _paintOpenEyes(Canvas canvas) {
    final radius = mood == KulMood.alarm ? 18.0 : 16.0;
    final dx = switch (mood) {
      KulMood.scan => 4.0,
      KulMood.alert => -3.0,
      _ => 0.0,
    };
    for (final x in const [43.0, 77.0]) {
      final eye = Offset(x, 50);
      final iris = Offset(x + dx, 51);
      canvas
        ..drawCircle(eye, radius, _fill(KulPalette.eyeWhite))
        ..drawCircle(iris, 9, _fill(KulPalette.iris))
        ..drawCircle(iris, 4.5, _fill(KulPalette.pupil))
        ..drawCircle(Offset(x + 3 + dx, 47), 2, _fill(KulPalette.eyeWhite));
      _paintEyelid(canvas, eye, radius);
    }
  }

  /// Kırpma döngüsünün son %8'inde göz kapağı inip kalkar.
  void _paintEyelid(Canvas canvas, Offset eye, double radius) {
    const blinkStart = 0.92;
    if (!animate || blink.value <= blinkStart) return;
    final progress = (blink.value - blinkStart) / (1 - blinkStart);
    final height = math.sin(progress * math.pi) * radius * 2;
    final bounds = Rect.fromCircle(center: eye, radius: radius);
    canvas
      ..save()
      ..clipPath(Path()..addOval(bounds))
      ..drawRect(
        Rect.fromLTWH(bounds.left, bounds.top, bounds.width, height),
        _fill(KulPalette.body),
      )
      ..restore();
  }

  void _paintHappyEyes(Canvas canvas) {
    final lid = _stroke(KulPalette.eyeWhite, 5);
    canvas
      ..drawPath(
        _curve(
          const Offset(33, 52),
          const Offset(43, 40),
          const Offset(53, 52),
        ),
        lid,
      )
      ..drawPath(
        _curve(
          const Offset(67, 52),
          const Offset(77, 40),
          const Offset(87, 52),
        ),
        lid,
      );
    final cheek = _fill(KulPalette.cheek.withValues(alpha: 0.7));
    canvas
      ..drawCircle(const Offset(34, 62), 5, cheek)
      ..drawCircle(const Offset(86, 62), 5, cheek);
  }

  void _paintSleepyEyes(Canvas canvas) {
    final lid = _stroke(KulPalette.belly, 4);
    canvas
      ..drawPath(
        _curve(
          const Offset(33, 52),
          const Offset(43, 58),
          const Offset(53, 52),
        ),
        lid,
      )
      ..drawPath(
        _curve(
          const Offset(67, 52),
          const Offset(77, 58),
          const Offset(87, 52),
        ),
        lid,
      );
    _paintSnore(canvas);
  }

  /// Süzülürken sağ üste kayıp solan "z" harfi.
  void _paintSnore(Canvas canvas) {
    final progress = animate ? _motionValue : 0.0;
    final color = brightness == Brightness.dark
        ? KulPalette.zDark
        : KulPalette.zLight;
    final painter = TextPainter(
      text: TextSpan(
        text: 'z',
        style: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: color.withValues(alpha: 1 - progress),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, Offset(92 + 8 * progress, 30 - 14 * progress));
    painter.dispose();
  }

  void _paintBrows(Canvas canvas) {
    final brow = _stroke(KulPalette.brow, 5);
    if (mood == KulMood.alert) {
      canvas
        ..drawLine(const Offset(30, 36), const Offset(54, 42), brow)
        ..drawLine(const Offset(90, 36), const Offset(66, 42), brow);
    } else if (mood == KulMood.alarm) {
      canvas
        ..drawPath(
          _curve(
            const Offset(30, 30),
            const Offset(42, 24),
            const Offset(54, 32),
          ),
          brow,
        )
        ..drawPath(
          _curve(
            const Offset(90, 30),
            const Offset(78, 24),
            const Offset(66, 32),
          ),
          brow,
        );
    }
  }

  void _paintBeakAndFeet(Canvas canvas) {
    canvas.drawPath(
      _polygon(const [
        Offset(60, 60),
        Offset(54, 68),
        Offset(60, 76),
        Offset(66, 68),
      ]),
      _fill(KulPalette.beak),
    );
    final foot = _stroke(KulPalette.beak, 3);
    canvas
      ..drawLine(const Offset(48, 107), const Offset(46, 113), foot)
      ..drawLine(const Offset(52, 107), const Offset(52, 113), foot)
      ..drawLine(const Offset(68, 107), const Offset(68, 113), foot)
      ..drawLine(const Offset(72, 107), const Offset(74, 113), foot);
  }

  void _paintMagnifier(Canvas canvas) {
    const lens = Offset(98, 84);
    canvas
      ..drawCircle(lens, 12, _fill(KulPalette.glass.withValues(alpha: 0.55)))
      ..drawCircle(lens, 12, _stroke(KulPalette.brow, 4))
      ..drawLine(
        const Offset(89, 93),
        const Offset(80, 104),
        _stroke(KulPalette.brow, 6),
      );
  }

  @override
  bool shouldRepaint(_KulPainter oldDelegate) =>
      mood != oldDelegate.mood ||
      showHalo != oldDelegate.showHalo ||
      brightness != oldDelegate.brightness ||
      animate != oldDelegate.animate;
}
