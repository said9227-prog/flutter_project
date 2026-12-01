import 'package:flutter/material.dart';

/// Palette of the premium medical design system.
class AppColors {
  static const Color navy = Color(0xFF06101D);
  static const Color navy2 = Color(0xFF0B1B2E);
  static const Color panel = Color(0xFF12294A);
  static const Color blue = Color(0xFF1E88E5);
  static const Color cyan = Color(0xFF22D3EE);
  static const Color teal = Color(0xFF14B8A6);
  static const Color danger = Color(0xFFEF4444);
  static const Color amber = Color(0xFFF59E0B);
  static const Color ok = Color(0xFF22C55E);
  static const Color lightBg = Color(0xFFEAF2FA);
}

/// Material 3 themes (dark medical, light medical). System mode is selected
/// through `ThemeMode.system` in the app settings.
class AppTheme {
  static ThemeData dark() => _build(Brightness.dark);
  static ThemeData light() => _build(Brightness.light);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final base = ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      brightness: brightness,
    );
    final scheme = base.copyWith(
      primary: dark ? AppColors.cyan : const Color(0xFF0A62B8),
      onPrimary: dark ? AppColors.navy : Colors.white,
      secondary: dark ? AppColors.blue : const Color(0xFF0891B2),
      surface: dark ? AppColors.navy2 : const Color(0xFFF6FAFE),
      onSurface: dark ? const Color(0xFFE6F1FB) : const Color(0xFF0B1B2E),
      error: AppColors.danger,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: 'Tajawal',
      scaffoldBackgroundColor: dark ? AppColors.navy : AppColors.lightBg,
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: dark ? const Color(0xFF0A1A2D) : Colors.white,
        indicatorColor: scheme.primary.withValues(alpha: 0.18),
        height: 68,
      ),
    );
  }

  /// Gradient used by the background of every page.
  static List<Color> backgroundGradient(bool dark) => dark
      ? const [Color(0xFF06101D), Color(0xFF0A2038), Color(0xFF071526)]
      : const [Color(0xFFEAF2FA), Color(0xFFF4F9FE), Color(0xFFEAF2FA)];
}
