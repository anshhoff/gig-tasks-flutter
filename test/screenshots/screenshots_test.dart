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
import 'package:task_manager/core/theme/app_colors.dart';
import 'package:task_manager/core/theme/app_theme.dart';
import 'package:task_manager/core/time/clock.dart';
import 'package:task_manager/core/widgets/brand_mark.dart';
import 'package:task_manager/core/widgets/phone_frame.dart';
import 'package:task_manager/features/auth/presentation/auth_providers.dart';
import 'package:task_manager/features/auth/presentation/auth_screen.dart';
import 'package:task_manager/features/onboarding/presentation/onboarding_screen.dart';
import 'package:task_manager/features/tasks/domain/task.dart';
import 'package:task_manager/features/tasks/presentation/sample_tasks.dart';
import 'package:task_manager/features/tasks/presentation/task_list_screen.dart';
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

FakeTaskRepository withSamples() {
  var i = 0;
  return FakeTaskRepository()..seed('u1', sampleTasks(now, () => 's${i++}'));
}

FakeTaskRepository allClear() => FakeTaskRepository()
  ..seed('u1', [
    Task(
      id: 'a',
      title: 'Pick up parcel batch',
      dueDate: now,
      isCompleted: true,
    ),
    Task(
      id: 'b',
      title: 'Submit weekly invoice',
      dueDate: now,
      isCompleted: true,
    ),
    Task(
      id: 'c',
      title: 'Renew bike insurance',
      dueDate: DateTime(2026, 12, 2),
    ),
  ]);

final homeShots = <Shot>[
  Shot('home-samples', () => const TaskListScreen(), tasks: withSamples),
  Shot('home-empty', () => const TaskListScreen()),
  Shot('home-all-clear', () => const TaskListScreen(), tasks: allClear),
  Shot(
    'home-filter-high',
    () => const TaskListScreen(),
    tasks: withSamples,
    act: (tester) async {
      await tester.tap(find.byKey(const ValueKey('filter-priority-high')));
      await tester.pumpAndSettle();
    },
  ),
  Shot(
    'home-no-match',
    () => const TaskListScreen(),
    tasks: withSamples,
    act: (tester) async {
      await tester.enterText(find.byKey(const ValueKey('task-search')), 'zzz');
      await tester.pumpAndSettle();
    },
  ),
  Shot(
    'home-swipe-delete',
    () => const TaskListScreen(),
    tasks: withSamples,
    act: (tester) async {
      await tester.drag(
        find.byKey(const ValueKey('task-tile-s1')),
        const Offset(-300, 0),
      );
      await tester.pumpAndSettle();
    },
  ),
  Shot(
    'editor-create',
    () => const TaskListScreen(),
    tasks: withSamples,
    act: (tester) async {
      await tester.tap(find.byKey(const ValueKey('add-task-fab')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('form-title')),
        'Service the scooter',
      );
      await tester.tap(find.byKey(const ValueKey('form-priority-high')));
      await tester.pumpAndSettle();
    },
  ),
  Shot(
    'editor-edit',
    () => const TaskListScreen(),
    tasks: withSamples,
    act: (tester) async {
      await tester.tap(find.text('Collect cash float from hub'));
      await tester.pumpAndSettle();
    },
  ),
  Shot(
    'account-sheet',
    () => const TaskListScreen(),
    tasks: withSamples,
    act: (tester) async {
      await tester.tap(find.byKey(const ValueKey('menu-button')));
      await tester.pumpAndSettle();
    },
  ),
];

/// Suffix → (logical size, text scale). The tablet variant goes through
/// PhoneFrame like the real app, so the app shows as a centred column.
const sizes = {
  '': (Size(390, 844), 1.0),
  '-small': (Size(320, 568), 1.0),
  '-text130': (Size(390, 844), 1.3),
  '-tablet': (Size(768, 1024), 1.0),
};

void main() {
  setUpAll(_loadFonts);

  for (final shot in [...shots, ...homeShots]) {
    for (final dark in [false, true]) {
      for (final size in sizes.entries) {
        final name = '${shot.name}-${dark ? 'dark' : 'light'}${size.key}';
        testWidgets(name, skip: !_enabled, (tester) async {
          tester.view
            ..physicalSize = size.value.$1 * 2
            ..devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          tester.platformDispatcher.textScaleFactorTestValue = size.value.$2;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          // flutter_test draws shadows as solid outlines by default.
          debugDisableShadows = false;
          addTearDown(() => debugDisableShadows = true);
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
                builder: size.key == '-tablet'
                    ? (_, child) => PhoneFrame(child: child!)
                    : null,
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

  // App icon sources for flutter_launcher_icons (Task 9). Written next to the
  // screenshots, then copied to assets/icon/.
  for (final (name, markScale, background) in [
    ('icon', 0.62, true),
    ('icon-foreground', 0.42, false),
  ]) {
    testWidgets(name, skip: !_enabled, (tester) async {
      tester.view
        ..physicalSize = const Size(1024, 1024)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: RepaintBoundary(
            child: Container(
              color: background
                  ? AppPalette.light.ink
                  : const Color(0x00000000),
              alignment: Alignment.center,
              child: Theme(
                data: AppTheme.light,
                child: BrandMark(size: 1024 * markScale),
              ),
            ),
          ),
        ),
      );
      await expectLater(
        find.byType(RepaintBoundary).first,
        matchesGoldenFile('../../docs/screenshots/raw/$name.png'),
      );
    });
  }
}
