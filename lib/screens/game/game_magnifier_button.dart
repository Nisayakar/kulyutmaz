import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../core/constants/game_constants.dart';
import '../../core/theme/game_colors.dart';

class GameMagnifierButton extends StatelessWidget {
  const GameMagnifierButton({
    super.key,
    required this.count,
    required this.timeLeft,
    required this.onPressed,
  });

  final int count;

  /// Sıfırdan büyükse büyüteç açıktır.
  final Duration timeLeft;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isOn = timeLeft > Duration.zero;
    final canUse = count > 0 && !isOn;

    return Semantics(
      button: true,
      enabled: canUse,
      label: AppStrings.gameMagnifierLabel(count),
      onTap: canUse ? onPressed : null,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: canUse ? onPressed : null,
        child: Opacity(
          opacity: count > 0 || isOn ? 1 : 0.45,
          child: SizedBox(
            width: 64,
            height: 64,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: GameColors.magnifierBg,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: GameColors.domainShadow,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.manage_search_rounded,
                    size: 26,
                    color: GameColors.magnifierIcon,
                  ),
                ),
                if (isOn)
                  SizedBox(
                    width: 64,
                    height: 64,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: GameColors.accent,
                      value:
                          1 -
                          timeLeft.inMicroseconds /
                              GameConstants.magnifierDuration.inMicroseconds,
                    ),
                  ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    width: 20,
                    height: 20,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: GameColors.accent,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$count',
                      textScaler: TextScaler.noScaling,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: GameColors.domainText,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
