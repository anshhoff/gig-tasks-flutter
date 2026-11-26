import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Small device-local settings (the "local data storage" outside Firestore).
class AppPrefs {
  AppPrefs(this._prefs);
  final SharedPreferences _prefs;

  bool get onboardingSeen => _prefs.getBool('onboardingSeen') ?? false;
  Future<void> setOnboardingSeen() => _prefs.setBool('onboardingSeen', true);

  String get themeMode => _prefs.getString('themeMode') ?? 'system';
  Future<void> setThemeMode(String mode) => _prefs.setString('themeMode', mode);
}

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('overridden in main()'),
);

final appPrefsProvider = Provider<AppPrefs>(
  (ref) => AppPrefs(ref.watch(sharedPreferencesProvider)),
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() =>
      ThemeMode.values.byName(ref.read(appPrefsProvider).themeMode);

  void toggle() => setDark(state != ThemeMode.dark);

  /// Explicit choice, used by the switch: with [ThemeMode.system] on a dark
  /// phone, a blind toggle would pick dark again and look like it did nothing.
  void setDark(bool dark) {
    state = dark ? ThemeMode.dark : ThemeMode.light;
    ref.read(appPrefsProvider).setThemeMode(state.name);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
