import 'dart:async';

import 'package:task_manager/core/error/app_failure.dart';
import 'package:task_manager/features/auth/domain/app_user.dart';
import 'package:task_manager/features/auth/domain/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this._user, this.failWith});

  AppUser? _user;
  AppFailure? failWith;
  final calls = <String>[];
  final _changes = StreamController<AppUser?>.broadcast();

  /// Same eager-subscription pattern as FakeTaskRepository.watchTasks.
  @override
  Stream<AppUser?> authStateChanges() {
    late final StreamController<AppUser?> out;
    StreamSubscription<AppUser?>? sub;
    out = StreamController<AppUser?>(
      onListen: () {
        out.add(_user);
        sub = _changes.stream.listen(out.add);
      },
      onCancel: () => sub?.cancel(),
    );
    return out.stream;
  }

  void _set(AppUser? user) {
    _user = user;
    _changes.add(user);
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    calls.add('signIn:$email');
    if (failWith != null) throw failWith!;
    _set(AppUser(id: 'u1', email: email));
  }

  @override
  Future<void> signUp({required String email, required String password}) async {
    calls.add('signUp:$email');
    if (failWith != null) throw failWith!;
    _set(AppUser(id: 'u1', email: email));
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    calls.add('reset:$email');
    if (failWith != null) throw failWith!;
  }

  @override
  Future<void> signOut() async {
    calls.add('signOut');
    _set(null);
  }
}
