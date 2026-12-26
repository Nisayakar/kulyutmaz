import 'package:flutter/material.dart';

/// Mesajı sohbet balonu biçiminde gösteren kart.
class MessageBubbleCard extends StatelessWidget {
  const MessageBubbleCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(6),
          topRight: Radius.circular(20),
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        side: theme.brightness == Brightness.dark
            ? BorderSide(color: theme.colorScheme.outlineVariant)
            : BorderSide.none,
      ),
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }
}
