enum TaskPriority {
  low('Low'),
  medium('Medium'),
  high('High');

  const TaskPriority(this.label);
  final String label;
}

class Task {
  const Task({
    required this.id,
    required this.title,
    required this.dueDate,
    this.description = '',
    this.priority = TaskPriority.medium,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String description;

  /// Local midnight of the due day (the app has no time-of-day).
  final DateTime dueDate;
  final TaskPriority priority;
  final bool isCompleted;

  static const maxTitleLength = 100;
  static const maxDescriptionLength = 1000;

  static String? validateTitle(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Give the task a title';
    if (v.length > maxTitleLength) return 'Keep the title under 100 characters';
    return null;
  }

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  Task copyWith({
    String? title,
    String? description,
    DateTime? dueDate,
    TaskPriority? priority,
    bool? isCompleted,
  }) => Task(
    id: id,
    title: title ?? this.title,
    description: description ?? this.description,
    dueDate: dueDate ?? this.dueDate,
    priority: priority ?? this.priority,
    isCompleted: isCompleted ?? this.isCompleted,
  );

  @override
  bool operator ==(Object other) =>
      other is Task &&
      other.id == id &&
      other.title == title &&
      other.description == description &&
      other.dueDate == dueDate &&
      other.priority == priority &&
      other.isCompleted == isCompleted;

  @override
  int get hashCode =>
      Object.hash(id, title, description, dueDate, priority, isCompleted);
}
