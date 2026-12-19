class RuleHit {
  const RuleHit({
    required this.ruleId,
    required this.code,
    required this.name,
    required this.description,
    required this.points,
    required this.evidence,
  });

  final int ruleId;
  final String code;
  final String name;
  final String description;
  final int points;
  final String evidence;
}
