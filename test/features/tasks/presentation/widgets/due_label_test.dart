import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/features/tasks/domain/task.dart';
import 'package:task_manager/features/tasks/presentation/widgets/task_tile.dart';

void main() {
  final now = DateTime(2026, 12, 1, 22);
  Task due(int month, int day, {bool done = false}) => Task(
    id: 'x',
    title: 'x',
    dueDate: DateTime(2026, month, day),
    isCompleted: done,
  );

  test('today and tomorrow read as words', () {
    expect(dueLabel(due(12, 1), now), 'Due today');
    expect(dueLabel(due(12, 2), now), 'Due tomorrow');
  });

  test('unfinished past tasks say how late they are', () {
    expect(dueLabel(due(11, 30), now), '1 day late');
    expect(dueLabel(due(11, 28), now), '3 days late');
  });

  test('later dates, and finished past tasks, show the date', () {
    expect(dueLabel(due(12, 4), now), 'Fri 4 Dec');
    expect(dueLabel(due(11, 28, done: true), now), 'Sat 28 Nov');
  });
}
