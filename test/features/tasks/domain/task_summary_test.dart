import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/features/tasks/domain/task.dart';
import 'package:task_manager/features/tasks/domain/usecases/task_summary.dart';

void main() {
  final now = DateTime(2026, 12, 1, 14);
  Task t(
    String id,
    int month,
    int day, {
    bool done = false,
    TaskPriority p = TaskPriority.medium,
  }) => Task(
    id: id,
    title: id,
    dueDate: DateTime(2026, month, day),
    isCompleted: done,
    priority: p,
  );

  test('summarizeToday counts overdue, left today and done today', () {
    final s = summarizeToday([
      t('late', 11, 29),
      t('late-done', 11, 29, done: true),
      t('a', 12, 1),
      t('b', 12, 1, done: true),
      t('future', 12, 9),
    ], now);
    expect(s.overdue, 1);
    expect(s.leftToday, 1);
    expect(s.doneToday, 1);
    expect(s.dueToday, 2);
    expect(s.progress, 0.5);
    expect(s.total, 5);
  });

  test('headline: overdue wins, then left today, then all clear, then nothing planned', () {
    expect(
      summarizeToday([t('late', 11, 29), t('a', 12, 1)], now).headline,
      '1 overdue',
    );
    expect(
      summarizeToday([t('a', 12, 1), t('b', 12, 1)], now).headline,
      '2 left today',
    );
    expect(
      summarizeToday([t('b', 12, 1, done: true)], now).headline,
      'All clear',
    );
    expect(summarizeToday([], now).headline, 'Nothing planned');
  });

  test('countTasks counts by status and by priority', () {
    final c = countTasks([
      t('a', 12, 1, p: TaskPriority.high),
      t('b', 12, 1, done: true, p: TaskPriority.high),
      t('c', 12, 2, p: TaskPriority.low),
    ]);
    expect(c.all, 3);
    expect(c.active, 2);
    expect(c.done, 1);
    expect(c.byPriority[TaskPriority.high], 2);
    expect(c.byPriority[TaskPriority.medium], 0);
    expect(c.byPriority[TaskPriority.low], 1);
  });
}
