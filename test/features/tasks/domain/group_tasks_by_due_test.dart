import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/features/tasks/domain/task.dart';
import 'package:task_manager/features/tasks/domain/usecases/group_tasks_by_due.dart';

void main() {
  final now = DateTime(2026, 12, 1, 23, 30); // late evening on purpose

  test('section boundaries use calendar days, not 24-hour windows', () {
    expect(sectionFor(DateTime(2026, 11, 30), now), DueSection.earlier);
    expect(sectionFor(DateTime(2026, 12, 1), now), DueSection.today);
    expect(sectionFor(DateTime(2026, 12, 2), now), DueSection.tomorrow);
    expect(sectionFor(DateTime(2026, 12, 3), now), DueSection.thisWeek);
    expect(sectionFor(DateTime(2026, 12, 7), now), DueSection.thisWeek);
    expect(sectionFor(DateTime(2026, 12, 8), now), DueSection.later);
  });

  test('groups keep section order and task order, and skip empty sections', () {
    Task t(String id, DateTime due) => Task(id: id, title: id, dueDate: due);
    final grouped = groupTasksByDue([
      t('a', DateTime(2026, 12, 1)),
      t('b', DateTime(2026, 12, 1)),
      t('c', DateTime(2026, 12, 20)),
    ], now);
    expect(grouped.keys.toList(), [DueSection.today, DueSection.later]);
    expect(grouped[DueSection.today]!.map((e) => e.id), ['a', 'b']);
  });
}
