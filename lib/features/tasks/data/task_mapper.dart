import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/task.dart';

abstract final class TaskMapper {
  static Map<String, Object?> toMap(Task task) => {
    'title': task.title,
    'description': task.description,
    'dueDate': Timestamp.fromDate(task.dueDate),
    'priority': task.priority.name,
    'isCompleted': task.isCompleted,
  };

  static Task fromMap(String id, Map<String, Object?> map) {
    final due = map['dueDate'];
    final priorityName = map['priority'];
    return Task(
      id: id,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      dueDate: due is Timestamp
          ? Task.dateOnly(due.toDate())
          : Task.dateOnly(DateTime.now()),
      priority: TaskPriority.values.firstWhere(
        (p) => p.name == priorityName,
        orElse: () => TaskPriority.medium,
      ),
      isCompleted: map['isCompleted'] as bool? ?? false,
    );
  }
}
