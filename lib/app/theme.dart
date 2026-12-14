import 'package:material_ui/material_ui.dart';

/// Central place for FitLog's look and feel.
/// Screens read colors/styles from Theme.of(context); they never hard-code them.
///
/// ColorScheme = the palette (named color roles like primary / surface).
/// ThemeData   = the full style sheet (palette + text + card/input/button styles).
class AppTheme {
  AppTheme._();

  // Brand colors from the design brief.
  static const Color primaryGreen = Color(0xFF16A34A);
  static const Color ink = Color(0xFF111827); // dark background / text
  static const Color paper = Color(0xFFF3F4F6); // light background

  // One corner radius shared by cards, inputs and buttons.
  static const double radius = 14;

  static ThemeData get light {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: primaryGreen,
          brightness: Brightness.light,
        ).copyWith(
          primary: primaryGreen,
          onPrimary: Colors.white,
          surface: Colors.white,
          onSurface: ink,
        );
    return _build(scheme, scaffold: paper);
  }

  static ThemeData get dark {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: primaryGreen,
          brightness: Brightness.dark,
        ).copyWith(
          primary: const Color(
            0xFF22C55E,
          ), // brighter green so it reads on dark
          onPrimary: const Color(0xFF052E16),
          surface: const Color(0xFF1F2937),
          onSurface: paper,
        );
    return _build(scheme, scaffold: ink);
  }

  static ThemeData _build(ColorScheme scheme, {required Color scaffold}) {
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: color, width: width),
        );

    // Start from Material 3's type scale, then tune the styles we use most.
    // copyWith on the existing style keeps its font and color.
    final t = base.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    final text = t.copyWith(
      headlineMedium: t.headlineMedium?.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w700,
      ),
      headlineSmall: t.headlineSmall?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: t.titleLarge?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: t.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      bodyMedium: t.bodyMedium?.copyWith(height: 1.4),
      labelLarge: t.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    );

    return base.copyWith(
      textTheme: text,
      scaffoldBackgroundColor: scaffold,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffold,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      // Flat cards with a thin outline instead of heavy shadows.
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surface,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: border(scheme.outline),
        enabledBorder: border(scheme.outlineVariant),
        focusedBorder: border(scheme.primary, 2),
        errorBorder: border(scheme.error),
        focusedErrorBorder: border(scheme.error, 2),
      ),
      // Min width is small on purpose: an infinite min width crashes buttons
      // placed in a Row. Use SizedBox(width: double.infinity) for full width.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: shape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: shape,
          side: BorderSide(color: scheme.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(shape: shape),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primary.withValues(alpha: 0.18),
        surfaceTintColor: Colors.transparent,
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: shape,
      ),
      dialogTheme: DialogThemeData(shape: shape),
    );
  }
}
