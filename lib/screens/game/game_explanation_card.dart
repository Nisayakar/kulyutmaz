import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/game_colors.dart';
import '../../core/theme/motion.dart';
import '../../models/game_state.dart';
import 'game_button.dart';
import 'game_domain_text.dart';

/// Hatadan sonra adresin neden sahte ya da gerçek olduğunu açıklar.
class GameExplanationCard extends StatelessWidget {
  const GameExplanationCard({
    super.key,
    required this.mistake,
    required this.isLast,
    required this.onContinue,
  });

  final GameMistake mistake;

  /// Can kalmadıysa sıradaki ekran sonuçtur.
  final bool isLast;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: Motion.enabled(context)
          ? const Duration(milliseconds: 200)
          : Duration.zero,
      builder: (context, value, child) =>
          Transform.translate(offset: Offset(0, 12 * value), child: child),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: GameColors.skyline,
          border: Border.all(color: GameColors.cardBorder),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: GameColors.dangerBadge,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    size: 20,
                    color: GameColors.bad,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    mistake.wasFake
                        ? AppStrings.gameEscapedTitle
                        : AppStrings.gameRealTitle,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: GameColors.text,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: GameColors.sky,
                borderRadius: BorderRadius.circular(12),
              ),
              child: GameDomainText(
                domain: mistake.domain,
                trick: mistake.wasFake ? mistake.trick : null,
                maxLines: null,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: GameColors.text,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              mistake.explanation,
              style: const TextStyle(
                fontSize: 13,
                height: 1.55,
                color: GameColors.mutedText,
              ),
            ),
            const SizedBox(height: 14),
            GameButton(
              isLast ? AppStrings.gameSeeResult : AppStrings.gameContinue,
              autofocus: true,
              onPressed: onContinue,
            ),
          ],
        ),
      ),
    );
  }
}
