import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme/motion.dart';

/// Çocuğu ilk çizimde aşağıdan yukarı kaydırarak belirginleştirir.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({super.key, required this.child, this.index = 0});

  final Widget child;

  /// Sıralı gelen öğelerin gecikmesini belirler.
  final int index;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );
  Timer? _timer;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final enabled = Motion.enabled(context);
    if (!enabled) {
      _timer?.cancel();
      _controller.value = 1;
    } else if (!_started) {
      final delay = Duration(milliseconds: math.min(widget.index, 5) * 70);
      if (delay == Duration.zero) {
        _controller.forward();
      } else {
        _timer = Timer(delay, () {
          if (mounted) _controller.forward();
        });
      }
    }
    _started = true;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!Motion.enabled(context)) return widget.child;

    return AnimatedBuilder(
      animation: _progress,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _progress.value,
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - _progress.value)),
          child: child,
        ),
      ),
    );
  }
}
