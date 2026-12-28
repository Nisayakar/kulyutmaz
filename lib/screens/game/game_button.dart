import 'package:flutter/material.dart';

import '../../core/theme/game_colors.dart';

/// Altında düz gölgesi olan, basılınca inen oyun düğmesi.
class GameButton extends StatefulWidget {
  const GameButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.secondary = false,
    this.autofocus = false,
    this.compact = false,
    this.icon,
    this.color,
    this.textColor,
    this.shadowColor,
  });

  final String label;
  final VoidCallback onPressed;
  final bool secondary;
  final bool autofocus;

  /// Ana sayfa kartındaki küçük hâli.
  final bool compact;
  final IconData? icon;

  /// Verilirse varsayılan oyun renklerinin yerini alır.
  final Color? color;
  final Color? textColor;
  final Color? shadowColor;

  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  static const _pressedDrop = 3.0;

  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final secondary = widget.secondary;
    final compact = widget.compact;
    final depth = compact ? 4.0 : 5.0;
    final radius = BorderRadius.circular(compact ? 12 : 14);
    final drop = _pressed ? _pressedDrop : 0.0;
    final textColor =
        widget.textColor ??
        (secondary ? GameColors.text : GameColors.domainText);
    final icon = widget.icon;

    return Padding(
      padding: EdgeInsets.only(bottom: depth),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        transform: Matrix4.translationValues(0, drop, 0),
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color:
                  widget.shadowColor ??
                  (secondary ? GameColors.domainShadow : GameColors.accentDark),
              offset: Offset(0, depth - drop),
            ),
          ],
        ),
        child: Material(
          color:
              widget.color ?? (secondary ? GameColors.chip : GameColors.accent),
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            autofocus: widget.autofocus,
            onTap: widget.onPressed,
            onHighlightChanged: (value) => setState(() => _pressed = value),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: compact ? 36 : 48),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: compact ? 16 : 26),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, size: 18, color: textColor),
                        const SizedBox(width: 4),
                      ],
                      Flexible(
                        child: Text(
                          widget.label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: compact ? 13 : 15,
                            fontWeight: FontWeight.w800,
                            color: textColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
