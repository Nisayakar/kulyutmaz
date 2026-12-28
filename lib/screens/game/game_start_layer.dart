import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/game_colors.dart';
import 'game_button.dart';

/// Oyun başlamadan önceki katmanın içeriği.
class GameStartLayer extends StatelessWidget {
  const GameStartLayer({
    super.key,
    required this.bestScore,
    required this.onStart,
  });

  final int bestScore;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 14,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: GameColors.magnifierBg,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(
            Icons.nights_stay_rounded,
            size: 32,
            color: GameColors.magnifierIcon,
          ),
        ),
        const Text(
          AppStrings.gameTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: GameColors.text,
          ),
        ),
        const Text(
          AppStrings.gameIntro,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: GameColors.mutedText),
        ),
        if (bestScore > 0)
          Text(
            AppStrings.gameBest(bestScore),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: GameColors.score,
            ),
          ),
        GameButton(AppStrings.gameStart, onPressed: onStart),
      ],
    );
  }
}
