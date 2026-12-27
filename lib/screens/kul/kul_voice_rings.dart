import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/motion.dart';

/// Kül'ün arkasındaki üç halka: dinlerken sesle büyür, düşünürken döner.
class KulVoiceRings extends StatefulWidget {
  const KulVoiceRings({
    super.key,
    required this.mascotSize,
    required this.level,
    required this.thinking,
  });

  final double mascotSize;

  /// 0–1 arası ses düzeyi.
  final double level;
  final bool thinking;

  @override
  State<KulVoiceRings> createState() => _KulVoiceRingsState();
}

class _KulVoiceRingsState extends State<KulVoiceRings>
    with SingleTickerProviderStateMixin {
  /// Halkaların çapı: Kül'ün çapının `taban + pay × düzey` katı.
  static const _rings = [
    (base: 1.15, gain: 0.25, alpha: 0.35),
    (base: 1.35, gain: 0.35, alpha: 0.22),
    (base: 1.55, gain: 0.45, alpha: 0.12),
  ];

  /// Hareketler kapalıyken halkaların sabit düzeyi.
  static const _stillLevel = 0.5;

  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(KulVoiceRings oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (widget.thinking && Motion.loopsEnabled(context)) {
      if (!_turn.isAnimating) _turn.repeat();
    } else {
      _turn
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final animate = Motion.loopsEnabled(context);
    final level = animate && !widget.thinking ? widget.level : _stillLevel;

    return TweenAnimationBuilder<double>(
      tween: Tween(end: level),
      duration: animate ? const Duration(milliseconds: 120) : Duration.zero,
      builder: (context, smooth, _) => AnimatedBuilder(
        animation: _turn,
        builder: (context, _) => Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            for (final (index, ring) in _rings.indexed.toList().reversed)
              _ring(context, index, ring, smooth),
          ],
        ),
      ),
    );
  }

  Widget _ring(
    BuildContext context,
    int index,
    ({double base, double gain, double alpha}) ring,
    double level,
  ) {
    final color = Theme.of(context).colorScheme.primary;
    final size = widget.mascotSize * (ring.base + ring.gain * level);
    // Düşünürken halkalar soluklaşır.
    final fade = widget.thinking
        ? 1 - 0.5 * math.sin(_turn.value * math.pi)
        : 1.0;
    final tint = color.withValues(alpha: ring.alpha * fade);

    return Transform.rotate(
      // Komşu halkalar ters yöne döner.
      angle: _turn.value * 2 * math.pi * (index.isEven ? 1 : -1),
      child: Container(
        key: ValueKey('kul-ring-$index'),
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.thinking ? null : tint,
          // Dönüş görülebilsin diye renk bir uçtan söner.
          gradient: widget.thinking
              ? SweepGradient(colors: [tint, color.withValues(alpha: 0)])
              : null,
        ),
      ),
    );
  }
}
