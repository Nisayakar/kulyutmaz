class FeedCategory {
  const FeedCategory({required this.id, required this.name});

  factory FeedCategory.fromJson(Map<String, dynamic> json) =>
      FeedCategory(id: json['id'] as int, name: json['name'] as String);

  final int id;
  final String name;
}
