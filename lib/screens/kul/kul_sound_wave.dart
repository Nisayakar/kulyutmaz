import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/motion.dart';

/// Kül konuşurken altında inip kalkan beş çubuk.
class KulSoundWave extends StatefulWidget {
  const KulSoundWave({super.key});

  @override
  State<KulSoundWave> createState() => _KulSoundWaveState();
}

class _KulSoundWaveState extends State<KulSoundWave>
    with TickerProviderStateMixin {
  static const _minHeight = 6.0;
  static const _maxHeight = 24.0;

  late final List<AnimationController> _bars = () {
    final random = math.Random();
    return List.generate(
      5,
      (_) => AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 120 + random.nextInt(141)),
      ),
    );
  }();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate = Motion.loopsEnabled(context);
    for (final bar in _bars) {
      if (!animate) {
        bar
          ..stop()
          ..value = 0.5;
      } else if (!bar.isAnimating) {
        bar.repeat(reverse: true);
      }
    }
  }

  @override
  void dispose() {
    for (final bar in _bars) {
      bar.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final bar in _bars)
          AnimatedBuilder(
            animation: bar,
            builder: (context, _) => Container(
              width: 6,
              height: _minHeight + (_maxHeight - _minHeight) * bar.value,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
      ],
    );
  }
}
