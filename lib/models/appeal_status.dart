import '../core/constants/app_strings.dart';

enum AppealStatus {
  open('open', AppStrings.appealStatusOpen),
  accepted('accepted', AppStrings.appealStatusAccepted),
  rejected('rejected', AppStrings.appealStatusRejected);

  const AppealStatus(this.code, this.label);

  final String code;
  final String label;

  static AppealStatus fromCode(String? code) =>
      values.where((status) => status.code == code).firstOrNull ?? open;
}
