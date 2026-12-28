import 'package:flutter/material.dart';

import '../../core/theme/game_colors.dart';
import '../../core/theme/motion.dart';
import '../../widgets/kul_mascot.dart';

/// Dalda süzülen Kül ve konuşma balonu.
class GameKul extends StatefulWidget {
  const GameKul({
    super.key,
    required this.mood,
    this.speech,
    this.waving = false,
  });

  static const size = 120.0;
  static const bottom = 72.0;

  final KulMood mood;

  /// Null ise balon görünmez.
  final String? speech;
  final bool waving;

  @override
  State<GameKul> createState() => _GameKulState();
}

class _GameKulState extends State<GameKul> with SingleTickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!Motion.loopsEnabled(context)) {
      _float
        ..stop()
        ..value = 0;
    } else if (!_float.isAnimating) {
      _float.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final speech = widget.speech;

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _float,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, -5 * Curves.easeInOut.transform(_float.value)),
          child: child,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 150),
              child: speech == null
                  ? const SizedBox.shrink()
                  : Container(
                      key: ValueKey(speech),
                      margin: const EdgeInsets.symmetric(horizontal: 14),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: GameColors.domainCard,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          speech,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: GameColors.domainText,
                          ),
                        ),
                      ),
                    ),
            ),
            KulMascot(
              mood: widget.mood,
              size: GameKul.size,
              showHalo: false,
              waving: widget.waving,
            ),
          ],
        ),
      ),
    );
  }
}
