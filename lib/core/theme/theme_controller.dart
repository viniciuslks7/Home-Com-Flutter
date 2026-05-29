import 'package:flutter/material.dart';

/// Controla o modo de tema (claro/escuro/sistema) em memória.
class ThemeController extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.system;

  ThemeMode get mode => _mode;

  bool isDark(BuildContext context) {
    if (_mode == ThemeMode.system) {
      return MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    }
    return _mode == ThemeMode.dark;
  }

  void setMode(ThemeMode mode) {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
  }

  void toggle(BuildContext context) {
    setMode(isDark(context) ? ThemeMode.light : ThemeMode.dark);
  }
}
