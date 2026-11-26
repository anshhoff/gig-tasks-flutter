import 'app_user.dart';

/// Implementations throw [AppFailure] and nothing else.
abstract interface class AuthRepository {
  Stream<AppUser?> authStateChanges();
  Future<void> signIn({required String email, required String password});
  Future<void> signUp({required String email, required String password});
  Future<void> sendPasswordReset(String email);
  Future<void> signOut();
}
