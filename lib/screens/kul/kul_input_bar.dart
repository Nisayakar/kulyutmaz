import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../providers/kul_chat_controller.dart';

/// Soru alanı; alan boşken sesli mod, doluyken gönder düğmesi.
class KulInputBar extends StatelessWidget {
  const KulInputBar({
    super.key,
    required this.controller,
    required this.isTyping,
    required this.onVoice,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool isTyping;
  final VoidCallback onVoice;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide.none,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  maxLength: kulMaxQuestionLength,
                  minLines: 1,
                  maxLines: 4,
                  keyboardType: TextInputType.text,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.send,
                  // Verilmezse gönderince klavye kapanır.
                  onEditingComplete: () {},
                  onSubmitted: (_) => onSend(),
                  decoration: InputDecoration(
                    hintText: AppStrings.kulInputHint,
                    counterText: '',
                    filled: true,
                    fillColor: colorScheme.surfaceContainerHigh,
                    border: border,
                    enabledBorder: border,
                    focusedBorder: border,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) => AnimatedSwitcher(
                  duration: const Duration(milliseconds: 150),
                  transitionBuilder: (child, animation) => ScaleTransition(
                    scale: animation,
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: value.text.trim().isEmpty
                      ? _button(
                          icon: Icons.graphic_eq_rounded,
                          tooltip: AppStrings.kulVoiceModeTooltip,
                          onPressed: onVoice,
                        )
                      : _button(
                          icon: Icons.arrow_upward,
                          tooltip: AppStrings.kulSendTooltip,
                          onPressed: isTyping ? null : onSend,
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _button({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
  }) => IconButton.filled(
    key: ValueKey(icon),
    icon: Icon(icon),
    tooltip: tooltip,
    style: IconButton.styleFrom(fixedSize: const Size(48, 48)),
    onPressed: onPressed,
  );
}
