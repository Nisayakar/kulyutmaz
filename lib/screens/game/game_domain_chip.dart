import 'package:flutter/material.dart';

import '../../core/theme/game_colors.dart';
import 'game_domain_text.dart';

/// Düşen adres kartı.
class GameDomainChip extends StatefulWidget {
  const GameDomainChip({
    super.key,
    required this.domain,
    this.trick,
    this.onTap,
  });

  static const textStyle = TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 13,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    color: GameColors.domainText,
  );

  /// Sol boşluk, rozet, ara ve sağ boşluk.
  static const _chromeWidth = 9 + 24 + 8 + 14.0;

  /// Verilirse bu kısım kırmızıyla gösterilir.
  final String domain;
  final String? trick;
  final VoidCallback? onTap;

  /// Kartın yatayda yerleştirilmesi için genişliği.
  static double widthOf(BuildContext context, String domain, String? trick) {
    final painter = TextPainter(
      text: TextSpan(text: domain, style: textStyle),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    final highlight = trick != null && domain.contains(trick)
        ? GameDomainText.trickPadding
        : 0.0;
    return (_chromeWidth + width + highlight).ceilToDouble() + 1;
  }

  @override
  State<GameDomainChip> createState() => _GameDomainChipState();
}

class _GameDomainChipState extends State<GameDomainChip> {
  static const _depth = 6.0;

  bool _pressed = false;

  void _setPressed(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;

    return Semantics(
      button: true,
      label: widget.domain,
      onTap: widget.onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: enabled ? (_) => _setPressed(true) : null,
        onTapUp: enabled ? (_) => _setPressed(false) : null,
        onTapCancel: enabled ? () => _setPressed(false) : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 80),
              transform: Matrix4.translationValues(0, _pressed ? 3 : 0, 0),
              padding: const EdgeInsets.fromLTRB(9, 9, 14, 9),
              decoration: BoxDecoration(
                color: GameColors.domainCard,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: GameColors.domainShadow,
                    offset: Offset(0, _pressed ? 2 : _depth),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: GameColors.badge,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.public,
                      size: 14,
                      color: GameColors.badgeIcon,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: GameDomainText(
                      domain: widget.domain,
                      trick: widget.trick,
                      style: GameDomainChip.textStyle,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
