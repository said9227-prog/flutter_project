import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// User preferences persisted with SharedPreferences.
class AppSettings {
  const AppSettings({
    this.languageCode = 'ar',
    this.themeMode = ThemeMode.dark,
    this.textScale = 1.0,
    this.welcomeSeen = false,
  });

  final String languageCode;
  final ThemeMode themeMode;
  final double textScale;
  final bool welcomeSeen;

  bool get isArabic => languageCode == 'ar';

  AppSettings copyWith({
    String? languageCode,
    ThemeMode? themeMode,
    double? textScale,
    bool? welcomeSeen,
  }) {
    return AppSettings(
      languageCode: languageCode ?? this.languageCode,
      themeMode: themeMode ?? this.themeMode,
      textScale: textScale ?? this.textScale,
      welcomeSeen: welcomeSeen ?? this.welcomeSeen,
    );
  }
}

class SettingsService {
  SettingsService(this._prefs);

  final SharedPreferences _prefs;

  static const String _kLanguage = 'language_code';
  static const String _kTheme = 'theme_mode';
  static const String _kScale = 'text_scale';
  static const String _kWelcome = 'welcome_seen';

  AppSettings load() {
    final lang = _prefs.getString(_kLanguage);
    final theme = _prefs.getString(_kTheme);
    final scale = _prefs.getDouble(_kScale) ?? 1.0;
    return AppSettings(
      languageCode: (lang == 'en' || lang == 'ar') ? lang! : 'ar',
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == theme,
        orElse: () => ThemeMode.dark,
      ),
      textScale: scale.clamp(0.85, 1.4).toDouble(),
      welcomeSeen: _prefs.getBool(_kWelcome) ?? false,
    );
  }

  Future<void> setLanguage(String code) => _prefs.setString(_kLanguage, code);
  Future<void> setThemeMode(ThemeMode mode) => _prefs.setString(_kTheme, mode.name);
  Future<void> setTextScale(double scale) => _prefs.setDouble(_kScale, scale);
  Future<void> setWelcomeSeen(bool seen) => _prefs.setBool(_kWelcome, seen);
}
