import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/error/app_failure.dart';
import '../domain/task.dart';
import '../domain/task_repository.dart';
import 'task_mapper.dart';

class FirestoreTaskRepository implements TaskRepository {
  FirestoreTaskRepository(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _tasks(String uid) =>
      _db.collection('users').doc(uid).collection('tasks');

  @override
  String newTaskId(String uid) => _tasks(uid).doc().id;

  @override
  Stream<List<Task>> watchTasks(String uid) => _tasks(uid)
      .orderBy('dueDate')
      .snapshots()
      .map(
        (snap) => [
          for (final doc in snap.docs) TaskMapper.fromMap(doc.id, doc.data()),
        ],
      )
      .handleError((Object e) => throw _toFailure(e));

  @override
  Future<void> saveTask(String uid, Task task) => _guard(
    () => _tasks(uid).doc(task.id).set({
      ...TaskMapper.toMap(task),
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<void> deleteTask(String uid, String taskId) =>
      _guard(() => _tasks(uid).doc(taskId).delete());

  @override
  Future<void> setCompleted(
    String uid,
    String taskId, {
    required bool completed,
  }) => _guard(
    () => _tasks(uid).doc(taskId).update({
      'isCompleted': completed,
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );

  Future<void> _guard(Future<void> Function() write) async {
    try {
      await write();
    } catch (e) {
      throw _toFailure(e);
    }
  }

  AppFailure _toFailure(Object e) {
    if (e is AppFailure) return e;
    if (e is FirebaseException) {
      return switch (e.code) {
        'permission-denied' => const PermissionFailure(),
        'unavailable' => const NetworkFailure(),
        _ => const UnknownFailure(),
      };
    }
    return const UnknownFailure();
  }
}
