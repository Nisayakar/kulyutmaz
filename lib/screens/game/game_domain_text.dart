import 'package:flutter/material.dart';

import '../../core/theme/game_colors.dart';

/// Alan adını, hileli kısmının ilk geçtiği yeri vurgulayarak gösterir.
class GameDomainText extends StatelessWidget {
  const GameDomainText({
    super.key,
    required this.domain,
    required this.style,
    this.trick,
    this.trickBackground = GameColors.trickBg,
    this.trickForeground = GameColors.trickText,
    this.maxLines = 1,
  });

  /// Vurgulu kısmın iki yanındaki boşlukların toplamı.
  static const trickPadding = 4.0;

  final String domain;
  final TextStyle style;

  /// Null veya adreste yoksa vurgu yapılmaz.
  final String? trick;
  final Color trickBackground;
  final Color trickForeground;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final part = trick ?? '';
    final start = part.isEmpty ? -1 : domain.indexOf(part);
    final overflow = maxLines == null ? null : TextOverflow.ellipsis;

    if (start < 0) {
      return Text(domain, style: style, maxLines: maxLines, overflow: overflow);
    }

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: domain.substring(0, start)),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 200),
              builder: (context, value, child) => Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: trickPadding / 2,
                ),
                decoration: BoxDecoration(
                  color: trickBackground.withValues(alpha: value),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: child,
              ),
              child: Text(
                part,
                // Satır içi widget yazı ölçeğini zaten uygular.
                textScaler: TextScaler.noScaling,
                style: style.copyWith(color: trickForeground),
              ),
            ),
          ),
          TextSpan(text: domain.substring(start + part.length)),
        ],
      ),
      style: style,
      maxLines: maxLines,
      overflow: overflow,
      semanticsLabel: domain,
    );
  }
}
