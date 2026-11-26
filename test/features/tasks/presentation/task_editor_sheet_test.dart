import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_manager/features/tasks/domain/task.dart';
import 'package:task_manager/features/tasks/presentation/task_editor_sheet.dart';

import '../../../fakes/fake_task_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  Future<void> pumpEditor(
    WidgetTester tester,
    FakeTaskRepository repo, {
    Task? task,
  }) => pumpApp(
    tester,
    Scaffold(body: TaskEditorSheet(task: task)),
    tasks: repo,
  );

  testWidgets('create: empty title is rejected, nothing is saved', (
    tester,
  ) async {
    final repo = FakeTaskRepository();
    await pumpEditor(tester, repo);
    await tester.tap(find.byKey(const ValueKey('form-save')));
    await tester.pumpAndSettle();
    expect(find.text('Give the task a title'), findsOneWidget);
    expect(repo.tasksOf('u1'), isEmpty);
  });

  testWidgets(
    'create: title only, due date defaults to today, priority to medium',
    (tester) async {
      final repo = FakeTaskRepository();
      await pumpEditor(tester, repo);
      await tester.enterText(
        find.byKey(const ValueKey('form-title')),
        '  Renew insurance ',
      );
      await tester.tap(find.byKey(const ValueKey('form-save')));
      await tester.pumpAndSettle();
      final saved = repo.tasksOf('u1').single;
      expect(saved.title, 'Renew insurance');
      expect(saved.dueDate, DateTime(2026, 12, 1));
      expect(saved.priority, TaskPriority.medium);
      expect(saved.isCompleted, isFalse);
    },
  );

  testWidgets(
    'create: Tomorrow chip, High priority and description are saved',
    (tester) async {
      final repo = FakeTaskRepository();
      await pumpEditor(tester, repo);
      await tester.enterText(
        find.byKey(const ValueKey('form-title')),
        'Service the scooter',
      );
      await tester.enterText(
        find.byKey(const ValueKey('form-description')),
        'Oil + brakes',
      );
      await tester.tap(find.byKey(const ValueKey('form-due-tomorrow')));
      await tester.tap(find.byKey(const ValueKey('form-priority-high')));
      await tester.tap(find.byKey(const ValueKey('form-save')));
      await tester.pumpAndSettle();
      final saved = repo.tasksOf('u1').single;
      expect(saved.dueDate, DateTime(2026, 12, 2));
      expect(saved.priority, TaskPriority.high);
      expect(saved.description, 'Oil + brakes');
    },
  );

  testWidgets('edit: fields are pre-filled and saving keeps the id', (
    tester,
  ) async {
    final existing = Task(
      id: 'rent',
      title: 'Pay bike rent',
      description: 'UPI',
      dueDate: DateTime(2026, 12, 5),
      priority: TaskPriority.low,
    );
    final repo = FakeTaskRepository()..seed('u1', [existing]);
    await pumpEditor(tester, repo, task: existing);
    expect(find.text('Pay bike rent'), findsOneWidget);
    expect(find.text('Edit task'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('form-title')),
      'Pay scooter rent',
    );
    await tester.tap(find.byKey(const ValueKey('form-completed')));
    await tester.tap(find.byKey(const ValueKey('form-save')));
    await tester.pumpAndSettle();
    final saved = repo.tasksOf('u1').single;
    expect(saved.id, 'rent');
    expect(saved.title, 'Pay scooter rent');
    expect(saved.isCompleted, isTrue);
    expect(saved.dueDate, DateTime(2026, 12, 5));
  });

  testWidgets('edit: delete removes the task', (tester) async {
    final existing = Task(
      id: 'rent',
      title: 'Pay bike rent',
      dueDate: DateTime(2026, 12, 5),
    );
    final repo = FakeTaskRepository()..seed('u1', [existing]);
    await pumpEditor(tester, repo, task: existing);
    await tester.tap(find.byKey(const ValueKey('form-delete')));
    await tester.pumpAndSettle();
    expect(repo.tasksOf('u1'), isEmpty);
  });
}
