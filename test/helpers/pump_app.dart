import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_manager/core/prefs/app_prefs.dart';
import 'package:task_manager/core/theme/app_theme.dart';
import 'package:task_manager/core/time/clock.dart';
import 'package:task_manager/features/auth/domain/app_user.dart';
import 'package:task_manager/features/auth/presentation/auth_providers.dart';
import 'package:task_manager/features/tasks/presentation/task_providers.dart';

import '../fakes/fake_auth_repository.dart';
import '../fakes/fake_task_repository.dart';

const demoUser = AppUser(id: 'u1', email: 'demo@example.com');

Future<void> pumpApp(
  WidgetTester tester,
  Widget child, {
  FakeAuthRepository? auth,
  FakeTaskRepository? tasks,
  bool onboardingSeen = true,
  DateTime? now,
}) async {
  SharedPreferences.setMockInitialValues({'onboardingSeen': onboardingSeen});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authRepositoryProvider.overrideWithValue(
          auth ?? FakeAuthRepository(user: demoUser),
        ),
        taskRepositoryProvider.overrideWithValue(tasks ?? FakeTaskRepository()),
        clockProvider.overrideWithValue(() => now ?? DateTime(2026, 12, 1, 10)),
      ],
      child: MaterialApp(theme: AppTheme.light, home: child),
    ),
  );
  await tester.pumpAndSettle();
}
