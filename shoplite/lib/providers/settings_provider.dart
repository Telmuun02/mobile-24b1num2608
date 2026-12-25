import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider([this._prefs]) {
    final saved = _prefs?.getString(themeKey);
    _themeMode = ThemeMode.values.asNameMap()[saved] ?? ThemeMode.light;
  }

  static const themeKey = 'theme_mode';

  final SharedPreferences? _prefs;
  late ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;

  void setDarkMode(bool value) {
    final mode = value ? ThemeMode.dark : ThemeMode.light;
    if (mode == _themeMode) return;
    _themeMode = mode;
    notifyListeners();
    _prefs?.setString(themeKey, mode.name);
  }
}
