import '../task.dart';

enum StatusFilter { all, active, done }

class TaskFilter {
  const TaskFilter({
    this.priority,
    this.status = StatusFilter.all,
    this.query = '',
  });

  /// null means "any priority".
  final TaskPriority? priority;
  final StatusFilter status;
  final String query;

  bool get isActive =>
      priority != null || status != StatusFilter.all || query.trim().isNotEmpty;

  bool matches(Task task) {
    if (priority != null && task.priority != priority) return false;
    final statusOk = switch (status) {
      StatusFilter.all => true,
      StatusFilter.active => !task.isCompleted,
      StatusFilter.done => task.isCompleted,
    };
    if (!statusOk) return false;
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return task.title.toLowerCase().contains(q) ||
        task.description.toLowerCase().contains(q);
  }

  TaskFilter copyWith({
    TaskPriority? priority,
    StatusFilter? status,
    String? query,
  }) => TaskFilter(
    priority: priority ?? this.priority,
    status: status ?? this.status,
    query: query ?? this.query,
  );

  TaskFilter clearPriority() => TaskFilter(status: status, query: query);

  @override
  bool operator ==(Object other) =>
      other is TaskFilter &&
      other.priority == priority &&
      other.status == status &&
      other.query == query;

  @override
  int get hashCode => Object.hash(priority, status, query);
}

/// Earliest due date first; on the same day high priority first, then A to Z.
int compareTasks(Task a, Task b) {
  final byDate = a.dueDate.compareTo(b.dueDate);
  if (byDate != 0) return byDate;
  final byPriority = b.priority.index.compareTo(a.priority.index);
  if (byPriority != 0) return byPriority;
  return a.title.toLowerCase().compareTo(b.title.toLowerCase());
}

List<Task> applyTaskFilter(List<Task> tasks, TaskFilter filter) =>
    tasks.where(filter.matches).toList()..sort(compareTasks);
