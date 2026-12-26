import 'package:flutter/material.dart';

import '../core/theme/motion.dart';

/// Canlı bir durumu gösteren, çevresinde halka yayılan nokta.
class PulseDot extends StatefulWidget {
  const PulseDot({
    super.key,
    required this.color,
    this.size = 10,
    this.pulsing = true,
  });

  final Color color;
  final double size;

  /// Yanlışsa yalnızca dolu daire çizilir.
  final bool pulsing;

  @override
  State<PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(PulseDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  bool get _loops => widget.pulsing && Motion.loopsEnabled(context);

  void _syncAnimation() {
    if (!_loops) {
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
  Widget build(BuildContext context) {
    final loops = _loops;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color: widget.color,
          shape: BoxShape.circle,
          boxShadow: loops
              ? [
                  BoxShadow(
                    color: widget.color.withValues(
                      alpha: 0.45 * (1 - _controller.value),
                    ),
                    spreadRadius: 8 * _controller.value,
                  ),
                ]
              : null,
        ),
      ),
    );
  }
}
