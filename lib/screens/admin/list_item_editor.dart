import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../services/admin_input.dart';

/// Metin listesi parametrelerini çip olarak gösterir ve düzenler.
class ListItemEditor extends StatefulWidget {
  const ListItemEditor({
    super.key,
    required this.items,
    required this.kind,
    required this.maxItems,
    required this.onChanged,
    this.errorText,
  });

  final List<String> items;
  final ListItemKind kind;
  final int maxItems;
  final ValueChanged<List<String>> onChanged;
  final String? errorText;

  @override
  State<ListItemEditor> createState() => _ListItemEditorState();
}

class _ListItemEditorState extends State<ListItemEditor> {
  final _controller = TextEditingController();
  String? _inputError;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final (:items, :error) = addListItem(
      widget.items,
      _controller.text,
      widget.kind,
      maxItems: widget.maxItems,
    );
    setState(() => _inputError = error);
    if (items == null) return;
    _controller.clear();
    widget.onChanged(items);
  }

  void _remove(String item) => widget.onChanged([
    for (final other in widget.items)
      if (other != item) other,
  ]);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final errorText = widget.errorText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.items.isEmpty)
          Text(AppStrings.adminNoItems, style: theme.textTheme.bodySmall)
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in widget.items)
                InputChip(
                  label: Text(item),
                  deleteButtonTooltipMessage: AppStrings.adminRemoveItem,
                  onDeleted: () => _remove(item),
                ),
            ],
          ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                autocorrect: false,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _add(),
                decoration: InputDecoration(
                  hintText: switch (widget.kind) {
                    ListItemKind.keyword => AppStrings.adminNewKeywordHint,
                    ListItemKind.domain => AppStrings.adminNewDomainHint,
                    ListItemKind.tld => AppStrings.adminNewTldHint,
                    ListItemKind.phrase => AppStrings.adminNewPhraseHint,
                  },
                  errorText: _inputError,
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              icon: const Icon(Icons.add),
              tooltip: AppStrings.adminAdd,
              onPressed: _add,
            ),
          ],
        ),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Text(
            errorText,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }
}
