import 'package:flutter/material.dart';
import '../models/app_theme.dart';
import '../repositories/preferences_repository.dart';
import '../constants/app_constants.dart';

/// What the user has chosen in settings (includes Auto).
enum ThemePreference { auto, nur, layl }

extension ThemePreferenceName on ThemePreference {
  String get prefName {
    switch (this) {
      case ThemePreference.auto:
        return 'auto';
      case ThemePreference.nur:
        return 'nur';
      case ThemePreference.layl:
        return 'layl';
    }
  }
}

class ThemeProvider extends ChangeNotifier with WidgetsBindingObserver {
  ThemePreference _themePreference = ThemePreference.auto;
  bool _showsIllustrations = true;
  Brightness _systemBrightness =
      WidgetsBinding.instance.platformDispatcher.platformBrightness;

  final PreferencesRepository _prefsRepo = PreferencesRepository();

  ThemePreference get themePreference => _themePreference;

  /// Показывать ли иллюстрации-баннеры у шагов на главном экране.
  /// Отдельный переключатель в листе выбора темы, по умолчанию включён.
  bool get showsIllustrations => _showsIllustrations;

  /// The actual resolved theme used throughout the app.
  AppTheme get selectedTheme {
    switch (_themePreference) {
      case ThemePreference.auto:
        return _systemBrightness == Brightness.dark
            ? AppTheme.layl
            : AppTheme.nur;
      case ThemePreference.nur:
        return AppTheme.nur;
      case ThemePreference.layl:
        return AppTheme.layl;
    }
  }

  ThemeProvider() {
    WidgetsBinding.instance.addObserver(this);
    _loadTheme();
  }

  @override
  void didChangePlatformBrightness() {
    final newBrightness =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
    if (_systemBrightness != newBrightness) {
      _systemBrightness = newBrightness;
      if (_themePreference == ThemePreference.auto) {
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _loadTheme() async {
    final saved = await _prefsRepo.getString(PrefsKeys.selectedTheme) ?? 'auto';
    // Неизвестные значения (в т.ч. удалённая тема 'emerald') → auto.
    _themePreference = ThemePreference.values.firstWhere(
      (p) => p.prefName == saved,
      orElse: () => ThemePreference.auto,
    );
    _showsIllustrations =
        await _prefsRepo.getBool(PrefsKeys.showStepIllustrations) ?? true;
    notifyListeners();
  }

  Future<void> setTheme(ThemePreference preference) async {
    _themePreference = preference;
    await _prefsRepo.setString(PrefsKeys.selectedTheme, preference.prefName);
    notifyListeners();
  }

  Future<void> setShowsIllustrations(bool value) async {
    _showsIllustrations = value;
    notifyListeners();
    await _prefsRepo.setBool(PrefsKeys.showStepIllustrations, value);
  }
}
