import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_manager/features/auth/presentation/app_gate.dart';

import '../../../fakes/fake_auth_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('first launch shows onboarding, then the auth screen', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const AppGate(),
      auth: FakeAuthRepository(),
      onboardingSeen: false,
    );
    expect(find.text('Get things done.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('onboarding-next')));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back!'), findsOneWidget);
  });

  testWidgets('signed-in user lands on the task list', (tester) async {
    await pumpApp(tester, const AppGate());
    expect(find.byKey(const ValueKey('add-task-fab')), findsOneWidget);
  });
}
