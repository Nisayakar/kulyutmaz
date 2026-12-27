import 'package:flutter/material.dart';

import '../../models/app_role.dart';
import '../../models/kul_answer.dart';
import '../../models/kul_chat.dart';
import '../../services/kul_actions.dart';
import '../../widgets/kul_bubble.dart';
import '../../widgets/kul_mascot.dart';

/// Kül'ün mesajı: balon, varsa ekran düğmesi ve soru seçenekleri.
class KulMessageBubble extends StatelessWidget {
  const KulMessageBubble({
    super.key,
    required this.message,
    required this.role,
    required this.onAction,
    required this.onChoice,
    this.showMascot = true,
  });

  static const _mascotSize = 40.0;
  static const _gap = 10.0;

  final KulChatMessage message;
  final AppRole role;

  /// Düğmeye basılınca gidilecek yol.
  final ValueChanged<String> onAction;

  /// Kül yazarken null.
  final ValueChanged<KulAnswer>? onChoice;

  /// Art arda gelen Kül mesajlarında yalnızca sonuncusunda `true`.
  final bool showMascot;

  @override
  Widget build(BuildContext context) {
    final action = message.action;
    final path = action == null ? null : kulActionPath(action, role);
    final onChoice = this.onChoice;
    const indent = EdgeInsets.only(left: _mascotSize + _gap, top: 8);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth:
                MediaQuery.sizeOf(context).width * 0.78 + _mascotSize + _gap,
          ),
          child: KulBubble(
            mood: message.mood ?? KulMood.calm,
            mascotSize: _mascotSize,
            showMascot: showMascot,
            text: message.text,
          ),
        ),
        if (action != null && path != null)
          Padding(
            padding: indent,
            child: FilledButton.tonalIcon(
              icon: const Icon(Icons.arrow_forward),
              label: Text(kulActionLabel(action)),
              onPressed: () => onAction(path),
            ),
          ),
        if (message.choices.isNotEmpty)
          Padding(
            padding: indent,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final answer in message.choices)
                  OutlinedButton(
                    onPressed: onChoice == null ? null : () => onChoice(answer),
                    child: Text(answer.title),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
