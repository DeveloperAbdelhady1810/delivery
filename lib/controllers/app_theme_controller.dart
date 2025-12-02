import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import '../repositories/settings_repository.dart';

class AppThemeController extends ChangeNotifier {
  final SettingsRepository _repo;

  AppSettings _settings = AppSettings.initial();
  bool _initialized = false;

  AppThemeController(this._repo);

  AppSettings get settings => _settings;
  bool get initialized => _initialized;

  ThemeMode get themeMode => _settings.isDark ? ThemeMode.dark : ThemeMode.light;

  Future<void> load() async {
    _settings = await _repo.load();
    _initialized = true;
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings newSettings) async {
    _settings = newSettings;
    await _repo.save(newSettings);
    notifyListeners();
  }

  Future<void> setDark(bool value) async {
    await updateSettings(_settings.copyWith(isDark: value));
  }
}

