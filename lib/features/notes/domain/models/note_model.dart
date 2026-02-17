class NoteModel {
  final String id;
  final String title;
  final String content;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final List<String> tags;
  final String? folderId;
  final List<String> images;
  final String? voicePath;
  final bool isLocked;

  NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    this.updatedAt,
    this.tags = const [],
    this.folderId,
    this.images = const [],
    this.voicePath,
    this.isLocked = false,
  });

  NoteModel copyWith({
    String? id,
    String? title,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? tags,
    String? folderId,
    List<String>? images,
    String? voicePath,
    bool? isLocked,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tags: tags ?? this.tags,
      folderId: folderId ?? this.folderId,
      images: images ?? this.images,
      voicePath: voicePath ?? this.voicePath,
      isLocked: isLocked ?? this.isLocked,
    );
  }
}
