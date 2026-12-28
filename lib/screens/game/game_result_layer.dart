import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../core/constants/game_constants.dart';
import '../../core/theme/game_colors.dart';
import '../../models/game_state.dart';
import 'game_button.dart';
import 'game_domain_text.dart';

/// Oyun sonu katmanının içeriği.
class GameResultLayer extends StatelessWidget {
  const GameResultLayer({
    super.key,
    required this.state,
    required this.onReplay,
    required this.onExit,
  });

  final GameState state;
  final VoidCallback onReplay;
  final VoidCallback onExit;

  static const _muted = TextStyle(fontSize: 13, color: GameColors.mutedText);

  @override
  Widget build(BuildContext context) {
    final mistakes = state.mistakes.take(GameConstants.maxShownMistakes);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (state.isNewRecord) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: GameColors.score,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              AppStrings.gameNewRecord,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: GameColors.domainText,
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        const Text(
          AppStrings.gameOverTitle,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: GameColors.text,
          ),
        ),
        Text(
          '${state.score}',
          style: const TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.w800,
            color: GameColors.score,
          ),
        ),
        Text(AppStrings.gameBest(state.bestScore), style: _muted),
        const SizedBox(height: 12),
        Text(
          state.score >= GameConstants.proudScore
              ? AppStrings.gameProudComment
              : AppStrings.gameRetryComment,
          textAlign: TextAlign.center,
          style: _muted.copyWith(fontSize: 14),
        ),
        if (mistakes.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              AppStrings.gameMissedTitle,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: GameColors.text,
              ),
            ),
          ),
          for (final mistake in mistakes) _mistakeCard(mistake),
        ],
        const SizedBox(height: 20),
        GameButton(AppStrings.gameReplay, onPressed: onReplay),
        const SizedBox(height: 10),
        GameButton(AppStrings.gameExit, secondary: true, onPressed: onExit),
      ],
    );
  }

  Widget _mistakeCard(GameMistake mistake) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(top: 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: GameColors.skyline,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        GameDomainText(
          domain: mistake.domain,
          trick: mistake.wasFake ? mistake.trick : null,
          maxLines: null,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: GameColors.text,
          ),
        ),
        Text(mistake.explanation, style: _muted.copyWith(fontSize: 12)),
      ],
    ),
  );
}
