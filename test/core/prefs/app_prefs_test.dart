import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_manager/core/prefs/app_prefs.dart';

void main() {
  test('onboardingSeen is false first, true after setOnboardingSeen', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = AppPrefs(await SharedPreferences.getInstance());
    expect(prefs.onboardingSeen, isFalse);
    await prefs.setOnboardingSeen();
    expect(prefs.onboardingSeen, isTrue);
  });

  test('themeMode round-trips', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = AppPrefs(await SharedPreferences.getInstance());
    expect(prefs.themeMode, 'system');
    await prefs.setThemeMode('dark');
    expect(prefs.themeMode, 'dark');
  });

  test('setDark stores an explicit mode, toggle flips it', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(c.dispose);
    expect(c.read(themeModeProvider), ThemeMode.system);
    c.read(themeModeProvider.notifier).setDark(true);
    expect(c.read(themeModeProvider), ThemeMode.dark);
    expect(prefs.getString('themeMode'), 'dark');
    c.read(themeModeProvider.notifier).toggle();
    expect(c.read(themeModeProvider), ThemeMode.light);
  });
}
