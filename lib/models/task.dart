class Task {
  static const categories = [
    'Estudio',
    'Trabajo',
    'Personal',
    'Salud',
    'Otros',
  ];
  static const priorities = ['Alta', 'Media', 'Baja'];
  final int? id;
  final String title;
  final String description;
  final DateTime? dueDate;
  final String category;
  final String priority;
  final bool completed;
  final int? apiId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Task({
    this.id,
    required this.title,
    this.description = '',
    this.dueDate,
    this.category = 'Personal',
    this.priority = 'Media',
    this.completed = false,
    this.apiId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory Task.fromMap(Map<String, Object?> map) => Task(
    id: map['id'] as int?,
    title: map['title'] as String,
    description: map['description'] as String? ?? '',
    dueDate: DateTime.tryParse(map['due_date'] as String? ?? ''),
    category: map['category'] as String,
    priority: map['priority'] as String,
    completed: map['completed'] == 1,
    apiId: map['api_id'] as int?,
    createdAt: DateTime.parse(map['created_at'] as String),
    updatedAt: DateTime.parse(map['updated_at'] as String),
  );

  factory Task.fromApi(Map<String, dynamic> json) {
    if (json['id'] is! int ||
        json['title'] is! String ||
        (json['title'] as String).trim().isEmpty ||
        json['completed'] is! bool) {
      throw const FormatException('Formato de tarea no válido');
    }
    return Task(
      title: (json['title'] as String).trim(),
      completed: json['completed'] as bool,
      apiId: json['id'] as int,
      category: 'Otros',
      description:
          'Importada de JSONPlaceholder. Puedes editarla sin conexión.',
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'title': title.trim(),
    'description': description,
    'due_date': dueDate?.toIso8601String(),
    'category': category,
    'priority': priority,
    'completed': completed ? 1 : 0,
    'api_id': apiId,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  Task copyWith({
    int? id,
    String? title,
    String? description,
    DateTime? dueDate,
    bool clearDueDate = false,
    String? category,
    String? priority,
    bool? completed,
  }) => Task(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    dueDate: clearDueDate ? null : dueDate ?? this.dueDate,
    category: category ?? this.category,
    priority: priority ?? this.priority,
    completed: completed ?? this.completed,
    apiId: apiId,
    createdAt: createdAt,
    updatedAt: DateTime.now(),
  );
}
