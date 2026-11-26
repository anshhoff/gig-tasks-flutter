import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// The type scale from the design direction. Both families are variable
/// fonts, so each style sets `fontWeight` and the matching `wght` axis.
abstract final class AppText {
  static const displayFamily = 'Bricolage';
  static const bodyFamily = 'Inter';

  static TextStyle _style({
    required String family,
    required double size,
    required double height,
    required double weight,
    required Color color,
    double letterSpacing = 0,
    bool tabular = false,
  }) => TextStyle(
    fontFamily: family,
    fontSize: size,
    height: height / size,
    fontWeight: FontWeight.values[(weight ~/ 100) - 1],
    fontVariations: [FontVariation('wght', weight)],
    fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
    letterSpacing: letterSpacing,
    color: color,
  );

  static TextStyle headline(BuildContext context) => _style(
    family: displayFamily,
    size: 34,
    height: 38,
    weight: 700,
    color: context.palette.ink,
    letterSpacing: -0.5,
    tabular: true,
  );

  /// The onboarding line: the only text larger than the headline.
  static TextStyle hero(BuildContext context) => _style(
    family: displayFamily,
    size: 40,
    height: 44,
    weight: 700,
    color: context.palette.ink,
    letterSpacing: -0.5,
  );

  static TextStyle title(BuildContext context) => _style(
    family: displayFamily,
    size: 22,
    height: 28,
    weight: 600,
    color: context.palette.ink,
  );

  static TextStyle section(BuildContext context) => _style(
    family: bodyFamily,
    size: 13,
    height: 16,
    weight: 600,
    color: context.palette.muted,
    letterSpacing: 0.6,
  );

  static TextStyle body(BuildContext context) => _style(
    family: bodyFamily,
    size: 16,
    height: 22,
    weight: 400,
    color: context.palette.ink,
  );

  static TextStyle bodyStrong(BuildContext context) => _style(
    family: bodyFamily,
    size: 16,
    height: 22,
    weight: 600,
    color: context.palette.ink,
  );

  /// Field labels that sit above inputs (never floating).
  static TextStyle label(BuildContext context) => _style(
    family: bodyFamily,
    size: 14,
    height: 18,
    weight: 600,
    color: context.palette.ink,
  );

  static TextStyle meta(BuildContext context) => _style(
    family: bodyFamily,
    size: 13,
    height: 18,
    weight: 500,
    color: context.palette.muted,
    tabular: true,
  );

  /// Button labels. Colour comes from the button's foreground.
  static TextStyle button() => const TextStyle(
    fontFamily: bodyFamily,
    fontSize: 16,
    height: 20 / 16,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
  );
}

abstract final class AppTheme {
  static ThemeData get light => _build(AppPalette.light, Brightness.light);
  static ThemeData get dark => _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette p, Brightness brightness) {
    // Built by hand: a lime seed colour gives muddy generated greens.
    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.accent,
      onPrimary: p.onAccent,
      secondary: p.ink,
      onSecondary: p.background,
      surface: p.surface,
      onSurface: p.ink,
      onSurfaceVariant: p.muted,
      surfaceContainerHighest: p.background,
      error: p.high,
      onError: p.surface,
      outline: p.hairline,
      outlineVariant: p.hairline,
    );

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );

    final bodyText = TextStyle(
      fontFamily: AppText.bodyFamily,
      color: p.ink,
      fontSize: 16,
      fontVariations: const [FontVariation('wght', 400)],
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.background,
      canvasColor: p.background,
      fontFamily: AppText.bodyFamily,
      extensions: [p],
      splashFactory: InkSparkle.splashFactory,
      dividerTheme: DividerThemeData(color: p.hairline, thickness: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.accent,
          foregroundColor: p.onAccent,
          disabledBackgroundColor: p.accent.withValues(alpha: 0.5),
          disabledForegroundColor: p.onAccent.withValues(alpha: 0.6),
          minimumSize: const Size.fromHeight(54),
          shape: const StadiumBorder(),
          textStyle: AppText.button(),
          elevation: 0,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.ink,
          minimumSize: const Size(48, 48),
          textStyle: AppText.button(),
          shape: const StadiumBorder(),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.ink,
          backgroundColor: p.surface,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          side: BorderSide(color: p.hairline),
          shape: const StadiumBorder(),
          textStyle: AppText.button(),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: p.ink,
          minimumSize: const Size(48, 48),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: p.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        hintStyle: bodyText.copyWith(color: p.muted),
        errorStyle: TextStyle(
          fontFamily: AppText.bodyFamily,
          color: p.highText,
          fontSize: 13,
          fontVariations: const [FontVariation('wght', 500)],
        ),
        prefixIconColor: p.muted,
        suffixIconColor: p.muted,
        floatingLabelBehavior: FloatingLabelBehavior.never,
        border: border(p.hairline),
        enabledBorder: border(p.hairline),
        focusedBorder: border(p.ink, 1.5),
        errorBorder: border(p.high),
        focusedErrorBorder: border(p.high, 1.5),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.ink,
        selectionColor: p.accent.withValues(alpha: 0.6),
        selectionHandleColor: p.ink,
      ),
      chipTheme: ChipThemeData(
        shape: StadiumBorder(side: BorderSide(color: p.hairline)),
        backgroundColor: p.surface,
        labelStyle: bodyText,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.onAccent : p.muted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.accent : p.background,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.accent : p.hairline,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        modalBackgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: p.hairline,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: brightness == Brightness.light
            ? AppPalette.light.ink
            : AppPalette.dark.surface,
        contentTextStyle: bodyText.copyWith(color: AppPalette.dark.ink),
        actionTextColor: p.accent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        todayForegroundColor: WidgetStatePropertyAll(p.ink),
        todayBorder: BorderSide(color: p.ink),
        dayForegroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.onAccent : p.ink,
        ),
        dayBackgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.accent : null,
        ),
        confirmButtonStyle: TextButton.styleFrom(foregroundColor: p.ink),
        cancelButtonStyle: TextButton.styleFrom(foregroundColor: p.ink),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.ink),
    );
  }
}
