import 'dart:ui';

import 'package:another_telephony/telephony.dart';

import '../core/constants/risk_constants.dart';
import '../core/utils/message_text.dart';
import '../models/analysis_record.dart';
import '../models/analysis_source.dart';
import 'analysis_history_store.dart';
import 'analysis_runner.dart';
import 'detection_engine.dart';
import 'risk_notification_service.dart';
import 'rule_set_cache.dart';
import 'sms_settings_store.dart';

abstract interface class RiskAlertSink {
  Future<void> showRiskAlert(AnalysisRecord record);
}

/// Gelen bir SMS'i cihazda analiz eder. Hata fırlatmaz.
class SmsProcessor {
  const SmsProcessor(
    this._settings,
    this._ruleSetCache,
    this._runner,
    this._alertSink,
  );

  final SmsSettingsStore _settings;
  final RuleSetCache _ruleSetCache;
  final AnalysisRunner _runner;
  final RiskAlertSink _alertSink;

  Future<AnalysisRecord?> process(String? body) async {
    try {
      final text = prepareMessageText(body ?? '');
      if (text.isEmpty) return null;
      if (!await _settings.isEnabled()) return null;
      final ruleSet = await _ruleSetCache.load();
      if (ruleSet == null) return null;
      final record = await _runner.run(
        text: text,
        source: AnalysisSource.sms,
        ruleSet: ruleSet,
      );
      if (record.result.score >= notificationThreshold) {
        try {
          await _alertSink.showRiskAlert(record);
        } catch (_) {
          // Bildirim gösterilemese de analiz geçmişte kalır.
        }
      }
      return record;
    } catch (_) {
      // Mesaj içeriği log'a yazılmaz.
      return null;
    }
  }
}

SmsProcessor buildSmsProcessor(RiskAlertSink alertSink) => SmsProcessor(
  SmsSettingsStore(),
  RuleSetCache(),
  AnalysisRunner(AnalysisHistoryStore(), const DetectionEngine()),
  alertSink,
);

/// Uygulama kapalı veya arka plandayken gelen SMS'i işler.
@pragma('vm:entry-point')
Future<void> onBackgroundSms(SmsMessage message) async {
  try {
    DartPluginRegistrant.ensureInitialized();
    final notifications = RiskNotificationService();
    await notifications.initialize();
    await buildSmsProcessor(notifications).process(message.body);
  } catch (_) {
    // Arka planda hata gösterilecek bir yer yoktur.
  }
}
