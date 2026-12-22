import '../core/constants/app_strings.dart';

enum SuggestionStatus {
  pending('pending', AppStrings.suggestionPending),
  approved('approved', AppStrings.suggestionApproved),
  rejected('rejected', AppStrings.suggestionRejected);

  const SuggestionStatus(this.code, this.label);

  final String code;
  final String label;

  static SuggestionStatus fromCode(String? code) =>
      values.where((status) => status.code == code).firstOrNull ?? pending;
}
