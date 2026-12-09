import 'package:flutter/material.dart';

/// In-memory user preferences shown on the Settings screen, plus the
/// modules visited this session (Home progress card).
class SettingsController extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;
  bool _pushNotifications = true;
  bool _emailNotifications = false;
  bool _biometricLogin = false;
  String _language = 'English';
  final Set<String> _visitedModules = {};

  ThemeMode get themeMode => _themeMode;
  bool get pushNotifications => _pushNotifications;
  bool get emailNotifications => _emailNotifications;
  bool get biometricLogin => _biometricLogin;
  String get language => _language;
  Set<String> get visitedModules => Set.unmodifiable(_visitedModules);

  static const languages = ['English', 'Español', 'Português', 'Français'];

  set themeMode(ThemeMode value) => _update(() => _themeMode = value);
  set pushNotifications(bool value) =>
      _update(() => _pushNotifications = value);
  set emailNotifications(bool value) =>
      _update(() => _emailNotifications = value);
  set biometricLogin(bool value) => _update(() => _biometricLogin = value);
  set language(String value) => _update(() => _language = value);

  void markVisited(String moduleId) {
    if (_visitedModules.add(moduleId)) notifyListeners();
  }

  void reset() => _update(() {
    _themeMode = ThemeMode.light;
    _pushNotifications = true;
    _emailNotifications = false;
    _biometricLogin = false;
    _language = 'English';
    _visitedModules.clear();
  });

  void _update(VoidCallback change) {
    change();
    notifyListeners();
  }
}
