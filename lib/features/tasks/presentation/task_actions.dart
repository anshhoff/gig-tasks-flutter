import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_failure.dart';
import '../../auth/presentation/auth_providers.dart';
import '../domain/task.dart';
import 'task_providers.dart';

class TaskWriteErrorNotifier extends Notifier<AppFailure?> {
  @override
  AppFailure? build() => null;
  void report(AppFailure failure) => state = failure;
  void clear() => state = null;
}

final taskWriteErrorProvider =
    NotifierProvider<TaskWriteErrorNotifier, AppFailure?>(
      TaskWriteErrorNotifier.new,
    );

/// Writes are fired, not awaited: Firestore applies them to the local cache at
/// once and the list stream updates, even offline. The Future only completes
/// when the server confirms, so a failure arrives later and is reported here.
class TaskActions {
  TaskActions(this._ref);
  final Ref _ref;

  String? get _uid => _ref.read(authStateProvider).asData?.value?.id;

  String newId() => _ref.read(taskRepositoryProvider).newTaskId(_uid ?? '');

  void save(Task task) =>
      _fire((uid) => _ref.read(taskRepositoryProvider).saveTask(uid, task));

  void delete(String taskId) =>
      _fire((uid) => _ref.read(taskRepositoryProvider).deleteTask(uid, taskId));

  void setCompleted(String taskId, {required bool completed}) => _fire(
    (uid) => _ref
        .read(taskRepositoryProvider)
        .setCompleted(uid, taskId, completed: completed),
  );

  void _fire(Future<void> Function(String uid) write) {
    final uid = _uid;
    if (uid == null) return;
    unawaited(
      write(uid).catchError((Object e) {
        _ref
            .read(taskWriteErrorProvider.notifier)
            .report(e is AppFailure ? e : const UnknownFailure());
      }),
    );
  }
}

final taskActionsProvider = Provider<TaskActions>((ref) {
  // Keeps the auth stream subscribed while the actions exist, so the user id
  // is known even on a screen that does not watch auth itself. A listen, not
  // a watch: rebuilding would invalidate the Ref held by a pending Undo.
  ref.listen(authStateProvider, (_, _) {});
  return TaskActions(ref);
});
