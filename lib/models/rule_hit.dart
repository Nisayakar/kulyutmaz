class RuleHit {
  const RuleHit({
    required this.ruleId,
    required this.code,
    required this.name,
    required this.description,
    required this.points,
    required this.evidence,
  });

  factory RuleHit.fromJson(Map<String, dynamic> json) => RuleHit(
    ruleId: json['rule_id'] as int,
    code: json['code'] as String,
    name: json['name'] as String,
    description: json['description'] as String,
    points: json['points'] as int,
    evidence: json['evidence'] as String,
  );

  final int ruleId;
  final String code;
  final String name;
  final String description;
  final int points;
  final String evidence;

  Map<String, dynamic> toJson() => {
    'rule_id': ruleId,
    'code': code,
    'name': name,
    'description': description,
    'points': points,
    'evidence': evidence,
  };
}
