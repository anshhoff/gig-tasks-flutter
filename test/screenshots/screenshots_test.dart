// Renders each screen to a PNG for design review, with the real fonts.
//
//   flutter test --update-goldens --dart-define=SCREENSHOTS=true test/screenshots
//
// Output: docs/screenshots/raw/<name>.png (git-ignored). Skipped in the
// normal test run: font rendering differs between machines, so these are
// pictures to look at, not pixel tests.
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_manager/core/error/app_failure.dart';
import 'package:task_manager/core/prefs/app_prefs.dart';
import 'package:task_manager/core/theme/app_theme.dart';
import 'package:task_manager/core/time/clock.dart';
import 'package:task_manager/features/auth/presentation/auth_providers.dart';
import 'package:task_manager/features/auth/presentation/auth_screen.dart';
import 'package:task_manager/features/onboarding/presentation/onboarding_screen.dart';
import 'package:task_manager/features/tasks/presentation/task_providers.dart';

import '../fakes/fake_auth_repository.dart';
import '../fakes/fake_task_repository.dart';
import '../helpers/pump_app.dart';

const _enabled = bool.fromEnvironment('SCREENSHOTS');
final now = DateTime(2026, 12, 1, 10);

Future<void> _loadFonts() async {
  final manifest = jsonDecode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<Object?>;
  for (final entry in manifest.cast<Map<String, Object?>>()) {
    final loader = FontLoader(entry['family']! as String);
    for (final font
        in (entry['fonts']! as List<Object?>).cast<Map<String, Object?>>()) {
      loader.addFont(rootBundle.load(font['asset']! as String));
    }
    await loader.load();
  }
}

class Shot {
  const Shot(this.name, this.build, {this.auth, this.tasks, this.act});

  final String name;
  final Widget Function() build;
  final FakeAuthRepository Function()? auth;
  final FakeTaskRepository Function()? tasks;

  /// Interactions after the first frame (taps, typing).
  final Future<void> Function(WidgetTester tester)? act;
}

final shots = <Shot>[
  Shot('onboarding', () => OnboardingScreen(onDone: () {})),
  Shot('auth-login', () => const AuthScreen(), auth: FakeAuthRepository.new),
  Shot(
    'auth-signup-error',
    () => const AuthScreen(),
    auth: () => FakeAuthRepository(
      failWith: const AuthFailure(
        'An account already exists for this email. Try logging in.',
      ),
    ),
    act: (tester) async {
      await tester.tap(find.byKey(const ValueKey('auth-toggle-mode')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('auth-email')),
        'rider@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('auth-password')),
        'secret12',
      );
      await tester.tap(find.byKey(const ValueKey('auth-submit')));
      await tester.pumpAndSettle();
    },
  ),
];

const sizes = {'': Size(390, 844), '-small': Size(320, 568)};

void main() {
  setUpAll(_loadFonts);

  for (final shot in shots) {
    for (final dark in [false, true]) {
      for (final size in sizes.entries) {
        final name = '${shot.name}-${dark ? 'dark' : 'light'}${size.key}';
        testWidgets(name, skip: !_enabled, (tester) async {
          tester.view
            ..physicalSize = size.value * 2
            ..devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          SharedPreferences.setMockInitialValues({'onboardingSeen': true});
          final prefs = await SharedPreferences.getInstance();
          await tester.pumpWidget(
            ProviderScope(
              retry: (_, _) => null,
              overrides: [
                sharedPreferencesProvider.overrideWithValue(prefs),
                authRepositoryProvider.overrideWithValue(
                  shot.auth?.call() ?? FakeAuthRepository(user: demoUser),
                ),
                taskRepositoryProvider.overrideWithValue(
                  shot.tasks?.call() ?? FakeTaskRepository(),
                ),
                clockProvider.overrideWithValue(() => now),
              ],
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: dark ? ThemeMode.dark : ThemeMode.light,
                home: shot.build(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await shot.act?.call(tester);
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('../../docs/screenshots/raw/$name.png'),
          );
        });
      }
    }
  }
}
