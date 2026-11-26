import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_manager/core/error/app_failure.dart';
import 'package:task_manager/features/auth/presentation/auth_screen.dart';

import '../../../fakes/fake_auth_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  const email = ValueKey('auth-email');
  const password = ValueKey('auth-password');
  const submit = ValueKey('auth-submit');

  testWidgets('starts in log-in mode and toggles to sign-up', (tester) async {
    await pumpApp(tester, const AuthScreen(), auth: FakeAuthRepository());
    expect(find.text('Welcome back!'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('auth-toggle-mode')));
    await tester.pumpAndSettle();
    expect(find.text("Let's get started!"), findsOneWidget);
    expect(find.byKey(const ValueKey('auth-forgot')), findsNothing);
  });

  testWidgets('validates before calling Firebase', (tester) async {
    final repo = FakeAuthRepository();
    await pumpApp(tester, const AuthScreen(), auth: repo);
    await tester.enterText(find.byKey(email), 'not-an-email');
    await tester.enterText(find.byKey(password), '123');
    await tester.tap(find.byKey(submit));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Password needs at least 6 characters'), findsOneWidget);
    expect(repo.calls, isEmpty);
  });

  testWidgets('shows the failure message for wrong credentials', (
    tester,
  ) async {
    final repo = FakeAuthRepository(
      failWith: const AuthFailure('Email or password is incorrect.'),
    );
    await pumpApp(tester, const AuthScreen(), auth: repo);
    await tester.enterText(find.byKey(email), 'a@b.co');
    await tester.enterText(find.byKey(password), 'secret1');
    await tester.tap(find.byKey(submit));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('auth-error')), findsOneWidget);
    expect(find.text('Email or password is incorrect.'), findsOneWidget);
  });

  testWidgets('sign-up mode calls signUp', (tester) async {
    final repo = FakeAuthRepository();
    await pumpApp(tester, const AuthScreen(), auth: repo);
    await tester.tap(find.byKey(const ValueKey('auth-toggle-mode')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(email), 'new@b.co');
    await tester.enterText(find.byKey(password), 'secret1');
    await tester.tap(find.byKey(submit));
    await tester.pumpAndSettle();
    expect(repo.calls, ['signUp:new@b.co']);
  });
}
