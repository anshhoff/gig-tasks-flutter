import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/features/tasks/domain/task.dart';

void main() {
  test('validateTitle rejects empty and over-long titles', () {
    expect(Task.validateTitle('   '), isNotNull);
    expect(Task.validateTitle('a' * 101), isNotNull);
    expect(Task.validateTitle('Submit weekly invoice'), isNull);
  });

  test(
    'copyWith changes only the given fields and keeps equality by value',
    () {
      final a = Task(id: '1', title: 'x', dueDate: DateTime(2026, 12, 1));
      expect(a.copyWith(isCompleted: true).isCompleted, isTrue);
      expect(a.copyWith(), a);
    },
  );

  test('dateOnly drops the time of day', () {
    expect(Task.dateOnly(DateTime(2026, 12, 1, 18, 45)), DateTime(2026, 12, 1));
  });
}
