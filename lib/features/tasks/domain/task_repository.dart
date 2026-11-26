import 'task.dart';

/// Implementations throw [AppFailure] and nothing else.
abstract interface class TaskRepository {
  /// A new unique id, created locally (no network call).
  String newTaskId(String uid);

  /// Live list of the user's tasks, in due-date order.
  Stream<List<Task>> watchTasks(String uid);

  /// Creates the task, or replaces it if the id already exists.
  Future<void> saveTask(String uid, Task task);
  Future<void> deleteTask(String uid, String taskId);
  Future<void> setCompleted(
    String uid,
    String taskId, {
    required bool completed,
  });
}
