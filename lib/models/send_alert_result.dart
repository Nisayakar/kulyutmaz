class SendAlertResult {
  const SendAlertResult({required this.sent, required this.skipped});

  factory SendAlertResult.fromJson(Map<String, dynamic> json) =>
      SendAlertResult(
        sent: json['sent'] as int? ?? 0,
        skipped: json['skipped'] as int? ?? 0,
      );

  final int sent;
  final int skipped;
}
