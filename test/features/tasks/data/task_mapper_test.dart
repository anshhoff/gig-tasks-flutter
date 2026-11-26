import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/features/tasks/data/task_mapper.dart';
import 'package:task_manager/features/tasks/domain/task.dart';

void main() {
  final task = Task(
    id: 'abc',
    title: 'Submit weekly invoice',
    description: 'Before 6 pm',
    dueDate: DateTime(2026, 12, 4),
    priority: TaskPriority.high,
    isCompleted: true,
  );

  test('toMap writes exactly the fields the security rules allow', () {
    final map = TaskMapper.toMap(task);
    expect(map.keys.toSet(), {
      'title',
      'description',
      'dueDate',
      'priority',
      'isCompleted',
    });
    expect(map['priority'], 'high');
    expect(map['dueDate'], isA<Timestamp>());
  });

  test('fromMap(toMap(task)) returns an equal task', () {
    expect(TaskMapper.fromMap('abc', TaskMapper.toMap(task)), task);
  });

  test('unknown priority and missing fields fall back to safe defaults', () {
    final t = TaskMapper.fromMap('x', {
      'title': 'Old doc',
      'dueDate': Timestamp.fromDate(DateTime(2026, 12, 1)),
      'priority': 'urgent',
    });
    expect(t.priority, TaskPriority.medium);
    expect(t.description, '');
    expect(t.isCompleted, isFalse);
  });
}
