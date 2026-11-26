import '../domain/task.dart';

/// A realistic week for a delivery rider, so a reviewer can look around
/// without typing. Covers every section, priority and state.
List<Task> sampleTasks(DateTime now, String Function() newId) {
  final today = Task.dateOnly(now);
  DateTime day(int offset) =>
      DateTime(today.year, today.month, today.day + offset);

  Task t(
    String title,
    int offset,
    TaskPriority priority, {
    String description = '',
    bool done = false,
  }) => Task(
    id: newId(),
    title: title,
    description: description,
    dueDate: day(offset),
    priority: priority,
    isCompleted: done,
  );

  return [
    t(
      'Collect cash float from hub',
      -1,
      TaskPriority.high,
      description: 'Ask for the signed slip',
    ),
    t('Pick up parcel batch from hub', 0, TaskPriority.high),
    t(
      'Submit weekly invoice',
      0,
      TaskPriority.medium,
      description: 'Attach the trip log for Mon to Sun',
    ),
    t('Renew bike insurance', 1, TaskPriority.high),
    t('Upload delivery proofs', 1, TaskPriority.low, done: true),
    t('Call client about weekend shift', 3, TaskPriority.medium),
    t('File quarterly GST return', 12, TaskPriority.low),
  ];
}
