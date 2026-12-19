import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/error_message.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../models/analysis_source.dart';
import '../../providers/analysis_provider.dart';
import '../../providers/rule_set_provider.dart';

/// Metni analiz eder, geçmişe kaydeder ve sonuç ekranını açar.
Future<void> runAnalysisAndOpenResult(
  BuildContext context,
  WidgetRef ref, {
  required String text,
  required AnalysisSource source,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    // Önceki indirme başarısız olduysa yeniden denenir.
    if (ref.read(ruleSetProvider).hasError) ref.invalidate(ruleSetProvider);
    final runner = ref.read(analysisRunnerProvider);
    final ruleSet = await ref.read(ruleSetProvider.future);
    final record = await runner.run(
      text: text,
      source: source,
      ruleSet: ruleSet,
    );
    container.invalidate(analysisHistoryProvider);
    if (context.mounted) {
      unawaited(context.push('/home/result/${record.id}'));
    }
  } catch (error) {
    showAppSnackBar(messenger, errorMessage(error));
  }
}
