import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/core/error/app_failure.dart';
import 'package:task_manager/features/auth/data/auth_error_mapper.dart';

void main() {
  test('wrong email or password gives one clear message', () {
    for (final code in [
      'invalid-credential',
      'wrong-password',
      'user-not-found',
    ]) {
      expect(mapAuthError(code).message, 'Email or password is incorrect.');
    }
  });

  test('known sign-up errors are specific', () {
    expect(
      mapAuthError('email-already-in-use').message,
      'An account already exists for this email. Try logging in.',
    );
    expect(
      mapAuthError('weak-password').message,
      'Use a password with at least 6 characters.',
    );
    expect(
      mapAuthError('invalid-email').message,
      'That email address is not valid.',
    );
  });

  test('network and rate-limit errors map to their own failures', () {
    expect(mapAuthError('network-request-failed'), isA<NetworkFailure>());
    expect(
      mapAuthError('too-many-requests').message,
      'Too many attempts. Wait a minute and try again.',
    );
  });

  test('unknown codes never leak raw Firebase text', () {
    expect(mapAuthError('some-new-code'), isA<UnknownFailure>());
  });
}
