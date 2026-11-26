import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_manager/features/tasks/domain/task.dart';
import 'package:task_manager/features/tasks/presentation/task_list_screen.dart';

import '../../../fakes/fake_auth_repository.dart';
import '../../../fakes/fake_task_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  FakeTaskRepository seeded() => FakeTaskRepository()
    ..seed('u1', [
      Task(
        id: 'rent',
        title: 'Pay bike rent',
        dueDate: DateTime(2026, 12, 1),
        priority: TaskPriority.high,
      ),
      Task(
        id: 'invoice',
        title: 'Submit weekly invoice',
        dueDate: DateTime(2026, 12, 2),
      ),
      Task(
        id: 'tax',
        title: 'File GST return',
        dueDate: DateTime(2026, 12, 20),
        priority: TaskPriority.low,
        isCompleted: true,
      ),
    ]);

  testWidgets('lists tasks under date sections in due-date order', (
    tester,
  ) async {
    await pumpApp(tester, const TaskListScreen(), tasks: seeded());
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Tomorrow'), findsOneWidget);
    expect(find.text('Later'), findsOneWidget);
    final rentY = tester.getTopLeft(find.text('Pay bike rent')).dy;
    final invoiceY = tester.getTopLeft(find.text('Submit weekly invoice')).dy;
    final taxY = tester.getTopLeft(find.text('File GST return')).dy;
    expect(rentY < invoiceY && invoiceY < taxY, isTrue);
  });

  testWidgets('priority chip filters the list', (tester) async {
    await pumpApp(tester, const TaskListScreen(), tasks: seeded());
    await tester.tap(find.byKey(const ValueKey('filter-priority-high')));
    await tester.pumpAndSettle();
    expect(find.text('Pay bike rent'), findsOneWidget);
    expect(find.text('Submit weekly invoice'), findsNothing);
  });

  testWidgets('status filter Done shows only completed tasks', (tester) async {
    await pumpApp(tester, const TaskListScreen(), tasks: seeded());
    await tester.tap(find.byKey(const ValueKey('filter-status-done')));
    await tester.pumpAndSettle();
    expect(find.text('File GST return'), findsOneWidget);
    expect(find.text('Pay bike rent'), findsNothing);
  });

  testWidgets('tapping the circle marks a task complete', (tester) async {
    final repo = seeded();
    await pumpApp(tester, const TaskListScreen(), tasks: repo);
    await tester.tap(find.byKey(const ValueKey('task-check-rent')));
    await tester.pumpAndSettle();
    expect(
      repo.tasksOf('u1').firstWhere((t) => t.id == 'rent').isCompleted,
      isTrue,
    );
  });

  testWidgets('search narrows by title', (tester) async {
    await pumpApp(tester, const TaskListScreen(), tasks: seeded());
    await tester.enterText(
      find.byKey(const ValueKey('task-search')),
      'invoice',
    );
    await tester.pumpAndSettle();
    expect(find.text('Submit weekly invoice'), findsOneWidget);
    expect(find.text('Pay bike rent'), findsNothing);
  });

  testWidgets('delete shows Undo, and Undo restores the task', (tester) async {
    final repo = seeded();
    await pumpApp(tester, const TaskListScreen(), tasks: repo);
    await tester.drag(
      find.byKey(const ValueKey('task-tile-rent')),
      const Offset(-300, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('task-delete-rent')));
    await tester.pumpAndSettle();
    expect(find.text('Pay bike rent'), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Pay bike rent'), findsOneWidget);
  });

  testWidgets('no tasks: empty state offers sample tasks', (tester) async {
    final repo = FakeTaskRepository();
    await pumpApp(tester, const TaskListScreen(), tasks: repo);
    expect(find.byKey(const ValueKey('empty-state')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('add-samples')));
    await tester.pumpAndSettle();
    expect(repo.tasksOf('u1'), isNotEmpty);
  });

  testWidgets(
    'filters that match nothing show "No tasks match" with a clear button',
    (tester) async {
      await pumpApp(tester, const TaskListScreen(), tasks: seeded());
      await tester.enterText(find.byKey(const ValueKey('task-search')), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No tasks match your filters'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('filter-clear')));
      await tester.pumpAndSettle();
      expect(find.text('Pay bike rent'), findsOneWidget);
    },
  );

  testWidgets('sign out from the menu calls the repository', (tester) async {
    final auth = FakeAuthRepository(user: demoUser);
    await pumpApp(tester, const TaskListScreen(), auth: auth, tasks: seeded());
    await tester.tap(find.byKey(const ValueKey('menu-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('menu-sign-out')));
    await tester.pumpAndSettle();
    expect(auth.calls, contains('signOut'));
  });
}
