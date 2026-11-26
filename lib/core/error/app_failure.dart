/// Every error that reaches the UI is one of these. The message is safe to show.
sealed class AppFailure implements Exception {
  const AppFailure(this.message);

  /// Safe to show to the user.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class AuthFailure extends AppFailure {
  const AuthFailure(super.message);
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure()
    : super("You're offline. Check your connection and try again.");
}

final class PermissionFailure extends AppFailure {
  const PermissionFailure() : super("You don't have access to do that.");
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure() : super('Something went wrong. Please try again.');
}
