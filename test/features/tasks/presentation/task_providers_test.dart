import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/core/error/app_failure.dart';
import 'package:task_manager/core/time/clock.dart';
import 'package:task_manager/features/auth/domain/app_user.dart';
import 'package:task_manager/features/auth/presentation/auth_providers.dart';
import 'package:task_manager/features/tasks/domain/task.dart';
import 'package:task_manager/features/tasks/domain/usecases/filter_tasks.dart';
import 'package:task_manager/features/tasks/domain/usecases/group_tasks_by_due.dart';
import 'package:task_manager/features/tasks/presentation/task_actions.dart';
import 'package:task_manager/features/tasks/presentation/task_providers.dart';

import '../../../fakes/fake_auth_repository.dart';
import '../../../fakes/fake_task_repository.dart';

void main() {
  late FakeTaskRepository repo;
  late ProviderContainer container;

  Task t(String id, int day, {TaskPriority p = TaskPriority.medium}) =>
      Task(id: id, title: id, dueDate: DateTime(2026, 12, day), priority: p);

  setUp(() async {
    repo = FakeTaskRepository()
      ..seed('u1', [t('b', 5), t('a', 1, p: TaskPriority.high)])
      ..seed('other', [t('x', 1)]);
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(
            user: const AppUser(id: 'u1', email: 'a@b.c'),
          ),
        ),
        taskRepositoryProvider.overrideWithValue(repo),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 1, 9)),
      ],
    );
    addTearDown(container.dispose);
    container.listen(authStateProvider, (_, _) {});
    await container.read(authStateProvider.future);
    container.listen(groupedTasksProvider, (_, _) {});
    await container.read(tasksStreamProvider.future);
  });

  List<String> visibleIds() => container
      .read(visibleTasksProvider)
      .requireValue
      .map((e) => e.id)
      .toList();

  test('shows only the signed-in user\'s tasks, earliest due first', () {
    expect(visibleIds(), ['a', 'b']);
  });

  test('changing the filter changes the visible list', () {
    container.read(taskFilterProvider.notifier).setPriority(TaskPriority.high);
    expect(visibleIds(), ['a']);
    container.read(taskFilterProvider.notifier).clear();
    expect(visibleIds(), ['a', 'b']);
  });

  test('grouped view puts tasks under their date section', () {
    final grouped = container.read(groupedTasksProvider).requireValue;
    expect(grouped.keys.toList(), [DueSection.today, DueSection.thisWeek]);
  });

  test('setCompleted + status filter', () async {
    container.read(taskActionsProvider).setCompleted('a', completed: true);
    await Future<void>.delayed(Duration.zero);
    container.read(taskFilterProvider.notifier).setStatus(StatusFilter.done);
    expect(visibleIds(), ['a']);
  });

  test('delete then save with the same id restores the task (undo)', () async {
    final removed = repo.tasksOf('u1').firstWhere((e) => e.id == 'a');
    container.read(taskActionsProvider).delete('a');
    await Future<void>.delayed(Duration.zero);
    expect(visibleIds(), ['b']);
    container.read(taskActionsProvider).save(removed);
    await Future<void>.delayed(Duration.zero);
    expect(visibleIds(), ['a', 'b']);
  });

  test('a failed write is reported, not thrown', () async {
    repo.failWith = const PermissionFailure();
    container.read(taskActionsProvider).delete('a');
    await Future<void>.delayed(Duration.zero);
    expect(container.read(taskWriteErrorProvider), isA<PermissionFailure>());
  });

  test('summary and counts ignore the active filter', () {
    container.read(taskFilterProvider.notifier).setPriority(TaskPriority.high);
    expect(container.read(taskCountsProvider).all, 2);
    expect(container.read(todaySummaryProvider).headline, '1 left today');
  });
}
