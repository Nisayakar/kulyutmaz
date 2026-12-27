import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/motion.dart';
import '../../widgets/kul_mascot.dart';

/// Kül cevap hazırlarken görünen üç nokta.
class KulTypingBubble extends StatefulWidget {
  const KulTypingBubble({super.key});

  @override
  State<KulTypingBubble> createState() => _KulTypingBubbleState();
}

class _KulTypingBubbleState extends State<KulTypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!Motion.loopsEnabled(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Noktalar 150 ms arayla soluklaşıp belirginleşir.
  double _opacity(int index) {
    if (!_controller.isAnimating) return 1;
    final phase = (_controller.value - index / 6) % 1;
    return 0.3 + 0.7 * (1 - (2 * phase - 1).abs());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      label: AppStrings.kulTyping,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const KulMascot(mood: KulMood.scan, size: 40, showHalo: false),
          const SizedBox(width: 10),
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            decoration: BoxDecoration(
              color: theme.cardTheme.color,
              borderRadius: BorderRadius.circular(18),
            ),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  for (var i = 0; i < 3; i++)
                    Opacity(
                      opacity: _opacity(i),
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.onSurfaceVariant,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
