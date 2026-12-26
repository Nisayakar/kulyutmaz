import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/analysis_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/message_text.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../core/utils/validators.dart';
import '../../models/analysis_source.dart';
import '../../widgets/kul_bubble.dart';
import '../../widgets/kul_mascot.dart';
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
  final _textFocusNode = FocusNode();
  bool _isAnalyzing = false;

  @override
  void dispose() {
    _textController.dispose();
    _textFocusNode.dispose();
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

  void _clear() {
    _textController.clear();
    _textFocusNode.requestFocus();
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
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const KulBubble(
                  mood: KulMood.scan,
                  mascotSize: 100,
                  text: AppStrings.analyzeBubble,
                ),
                const SizedBox(height: 12),
                Text(
                  AppStrings.analyzeIntro,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                _messageField(theme),
                const SizedBox(height: 4),
                _textActions(),
                const SizedBox(height: 16),
                _checksBox(theme),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        // Klavye açıkken düğme klavyenin üstünde kalır.
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: LoadingButton(
              label: AppStrings.analyzeButton,
              isLoading: _isAnalyzing,
              onPressed: _submit,
            ),
          ),
        ),
      ),
    );
  }

  Widget _textActions() {
    final style = OutlinedButton.styleFrom(minimumSize: const Size(64, 44));

    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          style: style,
          onPressed: _isAnalyzing ? null : _paste,
          icon: const Icon(Icons.content_paste),
          label: const Text(AppStrings.pasteFromClipboard),
        ),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _textController,
          builder: (context, value, _) => OutlinedButton.icon(
            style: style,
            onPressed: _isAnalyzing || value.text.isEmpty ? null : _clear,
            icon: const Icon(Icons.backspace_outlined),
            label: const Text(AppStrings.analyzeClear),
          ),
        ),
      ],
    );
  }

  Widget _messageField(ThemeData theme) {
    return TextFormField(
      controller: _textController,
      focusNode: _textFocusNode,
      enabled: !_isAnalyzing,
      minLines: 6,
      maxLines: 12,
      maxLength: maxMessageLength,
      keyboardType: TextInputType.multiline,
      decoration: InputDecoration(
        labelText: AppStrings.messageLabel,
        hintText: AppStrings.messageHint,
        alignLabelWithHint: true,
        focusedBorder: _HaloInputBorder(color: theme.colorScheme.primary),
      ),
      validator: Validators.messageText,
    );
  }

  Widget _checksBox(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.analyzeChecksTitle,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final check in AppStrings.analyzeChecks)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: theme.cardTheme.color,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    check,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Odaktaki alanın çevresine yumuşak bir halka çizen kenarlık.
class _HaloInputBorder extends OutlineInputBorder {
  _HaloInputBorder({required Color color})
    : super(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: color, width: 2),
      );

  static const _haloWidth = 5.0;

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) {
    canvas.drawRRect(
      borderRadius.toRRect(rect).inflate(_haloWidth / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _haloWidth
        ..color = borderSide.color.withValues(alpha: 0.12),
    );
    super.paint(
      canvas,
      rect,
      gapStart: gapStart,
      gapExtent: gapExtent,
      gapPercentage: gapPercentage,
      textDirection: textDirection,
    );
  }
}
