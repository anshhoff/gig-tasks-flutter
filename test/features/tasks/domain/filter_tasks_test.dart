import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/features/tasks/domain/task.dart';
import 'package:task_manager/features/tasks/domain/usecases/filter_tasks.dart';

Task t(
  String id,
  int day, {
  TaskPriority p = TaskPriority.medium,
  bool done = false,
  String description = '',
}) => Task(
  id: id,
  title: id,
  description: description,
  dueDate: DateTime(2026, 12, day),
  priority: p,
  isCompleted: done,
);

void main() {
  test('sorts by due date, earliest first', () {
    final out = applyTaskFilter([
      t('c', 9),
      t('a', 1),
      t('b', 5),
    ], const TaskFilter());
    expect(out.map((e) => e.id), ['a', 'b', 'c']);
  });

  test('same due date: higher priority first, then title A to Z', () {
    final out = applyTaskFilter([
      t('b', 1),
      t('a', 1),
      t('z', 1, p: TaskPriority.high),
    ], const TaskFilter());
    expect(out.map((e) => e.id), ['z', 'a', 'b']);
  });

  test('priority filter keeps only that priority', () {
    final out = applyTaskFilter([
      t('a', 1, p: TaskPriority.high),
      t('b', 2),
      t('c', 3, p: TaskPriority.low),
    ], const TaskFilter(priority: TaskPriority.high));
    expect(out.map((e) => e.id), ['a']);
  });

  test('status filter: active hides completed, done shows only completed', () {
    final tasks = [t('a', 1, done: true), t('b', 2)];
    expect(
      applyTaskFilter(
        tasks,
        const TaskFilter(status: StatusFilter.active),
      ).single.id,
      'b',
    );
    expect(
      applyTaskFilter(
        tasks,
        const TaskFilter(status: StatusFilter.done),
      ).single.id,
      'a',
    );
  });

  test('priority and status combine', () {
    final tasks = [
      t('a', 1, p: TaskPriority.high, done: true),
      t('b', 2, p: TaskPriority.high),
      t('c', 3),
    ];
    final out = applyTaskFilter(
      tasks,
      const TaskFilter(
        priority: TaskPriority.high,
        status: StatusFilter.active,
      ),
    );
    expect(out.single.id, 'b');
  });

  test('query matches title or description, ignoring case', () {
    final tasks = [
      t('Invoice', 1),
      t('b', 2, description: 'send INVOICE copy'),
      t('c', 3),
    ];
    final out = applyTaskFilter(tasks, const TaskFilter(query: 'invoice'));
    expect(out.map((e) => e.id), ['Invoice', 'b']);
  });

  test('does not mutate the input list', () {
    final input = [t('b', 5), t('a', 1)];
    applyTaskFilter(input, const TaskFilter());
    expect(input.map((e) => e.id), ['b', 'a']);
  });

  test('isActive is false for the default filter and true otherwise', () {
    expect(const TaskFilter().isActive, isFalse);
    expect(const TaskFilter(status: StatusFilter.done).isActive, isTrue);
    expect(const TaskFilter(priority: TaskPriority.low).isActive, isTrue);
  });
}
