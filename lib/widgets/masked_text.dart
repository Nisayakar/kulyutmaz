import 'package:flutter/material.dart';

/// Maskelenmiş metni, maske işaretlerini vurgulayarak gösterir.
class MaskedText extends StatelessWidget {
  const MaskedText({super.key, required this.text});

  static final _tokenPattern = RegExp(r'\[(IBAN|KART|TCKN|TELEFON|İSİM)\]');

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokenStyle = TextStyle(
      fontWeight: FontWeight.bold,
      color: theme.colorScheme.onPrimaryContainer,
      backgroundColor: theme.colorScheme.primaryContainer,
    );

    final spans = <TextSpan>[];
    var position = 0;
    for (final match in _tokenPattern.allMatches(text)) {
      spans
        ..add(TextSpan(text: text.substring(position, match.start)))
        ..add(TextSpan(text: match[0], style: tokenStyle));
      position = match.end;
    }
    spans.add(TextSpan(text: text.substring(position)));

    return SelectableText.rich(
      TextSpan(style: theme.textTheme.bodyMedium, children: spans),
    );
  }
}
