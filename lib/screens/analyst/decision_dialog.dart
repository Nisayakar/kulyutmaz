import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/validators.dart';

class DecisionInput {
  const DecisionInput({this.note, this.suggestDomain});

  /// `trim` edilmiş not; boşsa `null`.
  final String? note;

  /// Öneri kutusu işaretli değilse `null`; işaretliyse küçük harfli alan adı.
  final String? suggestDomain;
}

Future<DecisionInput?> showDecisionDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String? suggestedDomain,
}) {
  return showDialog<DecisionInput>(
    context: context,
    builder: (_) => _DecisionDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      suggestedDomain: suggestedDomain,
    ),
  );
}

class _DecisionDialog extends StatefulWidget {
  const _DecisionDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.suggestedDomain,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String? suggestedDomain;

  @override
  State<_DecisionDialog> createState() => _DecisionDialogState();
}

class _DecisionDialogState extends State<_DecisionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();
  late final _domainController = TextEditingController(
    text: widget.suggestedDomain,
  );
  bool _suggest = false;

  @override
  void dispose() {
    _noteController.dispose();
    _domainController.dispose();
    super.dispose();
  }

  void _confirm() {
    if (!_formKey.currentState!.validate()) return;
    final note = _noteController.text.trim();
    Navigator.of(context).pop(
      DecisionInput(
        note: note.isEmpty ? null : note,
        suggestDomain: _suggest
            ? _domainController.text.trim().toLowerCase()
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.message,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _noteController,
                maxLength: 500,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: AppStrings.noteLabel,
                ),
              ),
              if (widget.suggestedDomain != null) ...[
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text(AppStrings.suggestDomainLabel),
                  value: _suggest,
                  onChanged: (value) => setState(() => _suggest = value!),
                ),
                if (_suggest)
                  TextFormField(
                    controller: _domainController,
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    decoration: const InputDecoration(
                      labelText: AppStrings.domainLabel,
                    ),
                    validator: Validators.domain,
                  ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AppStrings.cancel),
        ),
        FilledButton(onPressed: _confirm, child: Text(widget.confirmLabel)),
      ],
    );
  }
}
