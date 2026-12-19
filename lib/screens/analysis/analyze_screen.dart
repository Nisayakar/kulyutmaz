import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/analysis_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/message_text.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../core/utils/validators.dart';
import '../../models/analysis_source.dart';
import '../../widgets/loading_button.dart';
import 'analysis_actions.dart';

class AnalyzeScreen extends ConsumerStatefulWidget {
  const AnalyzeScreen({super.key});

  @override
  ConsumerState<AnalyzeScreen> createState() => _AnalyzeScreenState();
}

class _AnalyzeScreenState extends ConsumerState<AnalyzeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _textController = TextEditingController();
  bool _isAnalyzing = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final messenger = ScaffoldMessenger.of(context);
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final text = prepareMessageText(data?.text ?? '');
    if (text.isEmpty) {
      showAppSnackBar(messenger, AppStrings.clipboardEmpty);
      return;
    }
    _textController.text = text;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isAnalyzing = true);
    await runAnalysisAndOpenResult(
      context,
      ref,
      text: _textController.text,
      source: AnalysisSource.manual,
    );
    if (mounted) setState(() => _isAnalyzing = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.analyzeTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppStrings.analyzeIntro,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _textController,
                  enabled: !_isAnalyzing,
                  minLines: 6,
                  maxLines: 12,
                  maxLength: maxMessageLength,
                  keyboardType: TextInputType.multiline,
                  decoration: const InputDecoration(
                    labelText: AppStrings.messageLabel,
                    hintText: AppStrings.messageHint,
                    alignLabelWithHint: true,
                  ),
                  validator: Validators.messageText,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _isAnalyzing ? null : _paste,
                    icon: const Icon(Icons.content_paste),
                    label: const Text(AppStrings.pasteFromClipboard),
                  ),
                ),
                const SizedBox(height: 16),
                LoadingButton(
                  label: AppStrings.analyzeButton,
                  isLoading: _isAnalyzing,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
