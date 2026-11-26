import 'package:material_ui/material_ui.dart';

/// The app's colour tokens. Widgets read them with `context.palette`;
/// no widget file holds a hex value.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.hairline,
    required this.accent,
    required this.onAccent,
    required this.high,
    required this.highText,
    required this.medium,
    required this.mediumText,
    required this.low,
    required this.lowText,
  });

  final Color background, surface, ink, muted, hairline, accent, onAccent;
  final Color high, highText, medium, mediumText, low, lowText;

  static const light = AppPalette(
    background: Color(0xFFF6F4EF),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF14151A),
    muted: Color(0xFF5F626A),
    hairline: Color(0xFFE7E3DA),
    accent: Color(0xFFC8F031),
    onAccent: Color(0xFF14151A),
    high: Color(0xFFE5482D),
    highText: Color(0xFFB93A22),
    medium: Color(0xFFF5A524),
    mediumText: Color(0xFF8A5A00),
    low: Color(0xFF64748B),
    lowText: Color(0xFF475569),
  );

  static const dark = AppPalette(
    background: Color(0xFF0F1012),
    surface: Color(0xFF1A1B1F),
    ink: Color(0xFFF2F1EC),
    muted: Color(0xFFA3A5AC),
    hairline: Color(0xFF2A2B31),
    accent: Color(0xFFC8F031),
    onAccent: Color(0xFF14151A),
    high: Color(0xFFFF6B4F),
    highText: Color(0xFFFF8B73),
    medium: Color(0xFFF5B544),
    mediumText: Color(0xFFF7C56B),
    low: Color(0xFF8A99AD),
    lowText: Color(0xFFA9B5C5),
  );

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) =>
      t < 0.5 ? this : (other as AppPalette? ?? this);
}

extension PaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
