import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/core/error/app_failure.dart';
import 'package:task_manager/features/auth/presentation/auth_controller.dart';
import 'package:task_manager/features/auth/presentation/auth_providers.dart';

import '../../../fakes/fake_auth_repository.dart';

void main() {
  ProviderContainer containerWith(FakeAuthRepository repo) {
    final c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('signIn success returns true and trims the email', () async {
    final repo = FakeAuthRepository();
    final c = containerWith(repo);
    final ok = await c
        .read(authControllerProvider.notifier)
        .signIn(' a@b.c ', 'secret1');
    expect(ok, isTrue);
    expect(repo.calls, ['signIn:a@b.c']);
    expect(c.read(authControllerProvider).hasError, isFalse);
  });

  test('signIn failure returns false and exposes the failure', () async {
    final repo = FakeAuthRepository(
      failWith: const AuthFailure('Email or password is incorrect.'),
    );
    final c = containerWith(repo);
    final ok = await c
        .read(authControllerProvider.notifier)
        .signIn('a@b.c', 'nope');
    expect(ok, isFalse);
    expect(c.read(authControllerProvider).error, isA<AuthFailure>());
  });

  test('signUp calls the repository', () async {
    final repo = FakeAuthRepository();
    final c = containerWith(repo);
    await c.read(authControllerProvider.notifier).signUp('a@b.c', 'secret1');
    expect(repo.calls, ['signUp:a@b.c']);
  });
}
