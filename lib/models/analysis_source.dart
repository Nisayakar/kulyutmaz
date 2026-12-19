import '../core/constants/app_strings.dart';

enum AnalysisSource {
  manual('manual', AppStrings.sourceManual),
  share('share', AppStrings.sourceShare),
  sms('sms', AppStrings.sourceSms);

  const AnalysisSource(this.code, this.label);

  final String code;
  final String label;

  static AnalysisSource fromCode(String code) =>
      values.where((source) => source.code == code).firstOrNull ?? manual;
}
