import '../task.dart';

class TaskCounts {
  const TaskCounts({
    required this.all,
    required this.active,
    required this.done,
    required this.byPriority,
  });

  final int all;
  final int active;
  final int done;
  final Map<TaskPriority, int> byPriority;
}

TaskCounts countTasks(List<Task> tasks) => TaskCounts(
  all: tasks.length,
  active: tasks.where((t) => !t.isCompleted).length,
  done: tasks.where((t) => t.isCompleted).length,
  byPriority: {
    for (final p in TaskPriority.values)
      p: tasks.where((t) => t.priority == p).length,
  },
);

class TodaySummary {
  const TodaySummary({
    required this.total,
    required this.overdue,
    required this.leftToday,
    required this.doneToday,
  });

  /// Every task the user has.
  final int total;

  /// Not completed and due before today.
  final int overdue;
  final int leftToday;
  final int doneToday;

  int get dueToday => leftToday + doneToday;
  double get progress => dueToday == 0 ? 0 : doneToday / dueToday;
  bool get hasOverdue => overdue > 0;

  String get headline {
    if (overdue > 0) return '$overdue overdue';
    if (leftToday > 0) return '$leftToday left today';
    if (total == 0) return 'Nothing planned';
    return 'All clear';
  }
}

TodaySummary summarizeToday(List<Task> tasks, DateTime now) {
  final today = Task.dateOnly(now);
  var overdue = 0;
  var left = 0;
  var done = 0;
  for (final task in tasks) {
    final due = Task.dateOnly(task.dueDate);
    if (due.isBefore(today)) {
      if (!task.isCompleted) overdue++;
    } else if (due == today) {
      if (task.isCompleted) {
        done++;
      } else {
        left++;
      }
    }
  }
  return TodaySummary(
    total: tasks.length,
    overdue: overdue,
    leftToday: left,
    doneToday: done,
  );
}
