import 'dart:async';

import 'package:task_manager/core/error/app_failure.dart';
import 'package:task_manager/features/tasks/domain/task.dart';
import 'package:task_manager/features/tasks/domain/task_repository.dart';

class FakeTaskRepository implements TaskRepository {
  final _store = <String, Map<String, Task>>{};
  final _changes = StreamController<String>.broadcast();
  var _nextId = 0;

  /// When set, every write throws this.
  AppFailure? failWith;

  void seed(String uid, List<Task> tasks) {
    _store[uid] = {for (final t in tasks) t.id: t};
    _changes.add(uid);
  }

  List<Task> tasksOf(String uid) => _sorted(uid);

  List<Task> _sorted(String uid) =>
      (_store[uid]?.values.toList() ?? [])
        ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

  @override
  String newTaskId(String uid) => 'fake-${_nextId++}';

  /// Subscribes to changes at once (not in an `async*` generator): Riverpod
  /// pauses stream subscriptions briefly, and a paused generator would miss
  /// broadcast events.
  @override
  Stream<List<Task>> watchTasks(String uid) {
    late final StreamController<List<Task>> out;
    StreamSubscription<String>? sub;
    out = StreamController<List<Task>>(
      onListen: () {
        out.add(_sorted(uid));
        sub = _changes.stream
            .where((c) => c == uid)
            .listen((_) => out.add(_sorted(uid)));
      },
      onCancel: () => sub?.cancel(),
    );
    return out.stream;
  }

  @override
  Future<void> saveTask(String uid, Task task) async {
    if (failWith != null) throw failWith!;
    (_store[uid] ??= {})[task.id] = task;
    _changes.add(uid);
  }

  @override
  Future<void> deleteTask(String uid, String taskId) async {
    if (failWith != null) throw failWith!;
    _store[uid]?.remove(taskId);
    _changes.add(uid);
  }

  @override
  Future<void> setCompleted(
    String uid,
    String taskId, {
    required bool completed,
  }) async {
    if (failWith != null) throw failWith!;
    final t = _store[uid]![taskId]!;
    _store[uid]![taskId] = t.copyWith(isCompleted: completed);
    _changes.add(uid);
  }
}
