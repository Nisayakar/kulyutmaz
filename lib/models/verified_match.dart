class VerifiedMatch {
  const VerifiedMatch({
    required this.id,
    required this.verifiedBy,
    required this.uniqueReporterCount,
  });

  factory VerifiedMatch.fromJson(Map<String, dynamic> json) => VerifiedMatch(
    id: json['id'] as String,
    verifiedBy: json['verified_by'] as String?,
    uniqueReporterCount: json['unique_reporter_count'] as int,
  );

  final String id;
  final String? verifiedBy;
  final int uniqueReporterCount;
}
