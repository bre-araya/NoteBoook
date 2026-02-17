class FolderModel {
  final String id;
  final String name;
  final int color;
  final DateTime createdAt;

  FolderModel({
    required this.id,
    required this.name,
    required this.color,
    required this.createdAt,
  });

  FolderModel copyWith({
    String? id,
    String? name,
    int? color,
    DateTime? createdAt,
  }) {
    return FolderModel(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
