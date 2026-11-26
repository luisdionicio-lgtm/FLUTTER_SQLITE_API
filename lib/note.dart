class NoteModel {
  final int? id;
  final int number;
  final String title;
  final String content;
  final bool isFavorite;
  final DateTime createdTime;

  NoteModel({
    this.id,
    this.number = 1,
    required this.title,
    required this.content,
    this.isFavorite = false,
    DateTime? createdTime,
  }) : createdTime = createdTime ?? DateTime.now();

  Map<String, Object?> toJson() => {
    '_id': id,
    'number': number,
    'title': title,
    'content': content,
    'is_favorite': isFavorite ? 1 : 0,
    'created_time': createdTime.toIso8601String(),
  };

  factory NoteModel.fromJson(Map<String, dynamic> json) => NoteModel(
    id: json['_id'] as int?,
    number: json['number'] as int,
    title: json['title'] as String,
    content: json['content'] as String,
    isFavorite: json['is_favorite'] == 1,
    createdTime: DateTime.parse(json['created_time'] as String),
  );

  NoteModel copy({int? id, String? title, String? content, bool? isFavorite}) =>
      NoteModel(
        id: id ?? this.id,
        number: number,
        title: title ?? this.title,
        content: content ?? this.content,
        isFavorite: isFavorite ?? this.isFavorite,
        createdTime: createdTime,
      );
}
