class TagModel {
  final String id;
  final String name;
  final int color;
  final DateTime createdAt;

  TagModel({
    required this.id,
    required this.name,
    required this.color,
    required this.createdAt,
  });

  TagModel copyWith({
    String? id,
    String? name,
    int? color,
    DateTime? createdAt,
  }) {
    return TagModel(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
