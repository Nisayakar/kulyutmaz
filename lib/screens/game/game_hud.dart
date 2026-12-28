import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../core/constants/game_constants.dart';
import '../../core/theme/game_colors.dart';

/// Üst çubuk: geri düğmesi, canlar, gece ve puan.
class GameHud extends StatelessWidget {
  const GameHud({
    super.key,
    required this.lives,
    required this.night,
    required this.score,
    required this.onBack,
  });

  final int lives;
  final int night;
  final int score;
  final VoidCallback onBack;

  static const _textStyle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: GameColors.text,
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Alt kenar boşluksuzdur; adres alanı buradan ölçülür.
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: AppStrings.gameBack,
            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.arrow_back_rounded, color: GameColors.text),
            onPressed: onBack,
          ),
          const SizedBox(width: 6),
          _chip(
            Semantics(
              label: AppStrings.gameLives(lives),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < GameConstants.startLives; i++)
                    Icon(
                      Icons.favorite_rounded,
                      size: 16,
                      color: GameColors.bad.withValues(
                        alpha: i < lives ? 1 : 0.25,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const Spacer(),
          _chip(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.nightlight_round,
                  size: 14,
                  color: GameColors.magnifierIcon,
                ),
                const SizedBox(width: 4),
                Text(
                  AppStrings.gameNight(night),
                  style: _textStyle.copyWith(color: GameColors.magnifierIcon),
                ),
              ],
            ),
          ),
          const Spacer(),
          _chip(
            Semantics(
              label: AppStrings.gameScore(score),
              excludeSemantics: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    size: 16,
                    color: GameColors.score,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$score',
                    key: const Key('gameScore'),
                    style: _textStyle.copyWith(color: GameColors.score),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Büyük yazı ölçeğinde taşmaz, küçülerek sığar.
  Widget _chip(Widget child) => Flexible(
    flex: 3,
    fit: FlexFit.loose,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: GameColors.chip,
        borderRadius: BorderRadius.circular(999),
      ),
      child: FittedBox(fit: BoxFit.scaleDown, child: child),
    ),
  );
}
