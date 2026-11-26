import '../../../core/error/app_failure.dart';

/// Turns a FirebaseAuthException.code into a message a person can act on.
AppFailure mapAuthError(String code) => switch (code) {
  'invalid-credential' ||
  'wrong-password' ||
  'user-not-found' => const AuthFailure('Email or password is incorrect.'),
  'email-already-in-use' => const AuthFailure(
    'An account already exists for this email. Try logging in.',
  ),
  'weak-password' => const AuthFailure(
    'Use a password with at least 6 characters.',
  ),
  'invalid-email' => const AuthFailure('That email address is not valid.'),
  'user-disabled' => const AuthFailure('This account has been disabled.'),
  'too-many-requests' => const AuthFailure(
    'Too many attempts. Wait a minute and try again.',
  ),
  'network-request-failed' => const NetworkFailure(),
  _ => const UnknownFailure(),
};
