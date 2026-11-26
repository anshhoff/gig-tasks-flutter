import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../auth/presentation/auth_providers.dart';
import '../data/firestore_task_repository.dart';
import '../domain/task.dart';
import '../domain/task_repository.dart';
import '../domain/usecases/filter_tasks.dart';
import '../domain/usecases/group_tasks_by_due.dart';
import '../domain/usecases/task_summary.dart';

// Composition root for the tasks feature (the one Firebase import here).
final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => FirestoreTaskRepository(FirebaseFirestore.instance),
);

/// Live tasks of whoever is signed in. Rebuilds when the user changes, which
/// also cancels the previous user's Firestore listener before sign-out.
final tasksStreamProvider = StreamProvider<List<Task>>((ref) {
  final user = ref.watch(authStateProvider).asData?.value;
  if (user == null) return Stream.value(const <Task>[]);
  return ref.watch(taskRepositoryProvider).watchTasks(user.id);
});

class TaskFilterNotifier extends Notifier<TaskFilter> {
  @override
  TaskFilter build() => const TaskFilter();

  void setPriority(TaskPriority? priority) => state = priority == null
      ? state.clearPriority()
      : state.copyWith(priority: priority);
  void setStatus(StatusFilter status) => state = state.copyWith(status: status);
  void setQuery(String query) => state = state.copyWith(query: query);
  void clear() => state = const TaskFilter();
}

final taskFilterProvider = NotifierProvider<TaskFilterNotifier, TaskFilter>(
  TaskFilterNotifier.new,
);

final visibleTasksProvider = Provider<AsyncValue<List<Task>>>((ref) {
  final filter = ref.watch(taskFilterProvider);
  return ref
      .watch(tasksStreamProvider)
      .whenData((tasks) => applyTaskFilter(tasks, filter));
});

final groupedTasksProvider = Provider<AsyncValue<Map<DueSection, List<Task>>>>((
  ref,
) {
  final now = ref.watch(clockProvider)();
  return ref
      .watch(visibleTasksProvider)
      .whenData((tasks) => groupTasksByDue(tasks, now));
});

/// Counts for the filter chips. Computed from ALL tasks, not the filtered list.
final taskCountsProvider = Provider<TaskCounts>(
  (ref) => countTasks(ref.watch(tasksStreamProvider).asData?.value ?? const []),
);

/// Drives the home headline and progress bar.
final todaySummaryProvider = Provider<TodaySummary>((ref) {
  final now = ref.watch(clockProvider)();
  return summarizeToday(
    ref.watch(tasksStreamProvider).asData?.value ?? const [],
    now,
  );
});
