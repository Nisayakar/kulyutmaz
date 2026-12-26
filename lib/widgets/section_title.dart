import 'package:flutter/material.dart';

import '../core/utils/turkish_case.dart';

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.topSpace = 24});

  final String text;
  final double topSpace;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(top: topSpace, bottom: 8),
      child: Text(
        toTurkishUpperCase(text),
        // Ekran okuyucu büyük harfleri hecelemesin.
        semanticsLabel: text,
        style: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: 0.7,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
