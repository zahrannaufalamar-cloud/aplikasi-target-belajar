import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'storage_keys.dart';

class SettingsService {
  static final ValueNotifier<ThemeMode> themeMode =
      ValueNotifier(ThemeMode.light);
  static final ValueNotifier<double> textScale = ValueNotifier(1.0);

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    themeMode.value = (prefs.getBool(StorageKeys.darkMode) ?? false)
        ? ThemeMode.dark
        : ThemeMode.light;
    textScale.value = _scaleFromName(
      prefs.getString(StorageKeys.textSize) ?? 'Sedang',
    );
  }

  static double _scaleFromName(String name) {
    switch (name) {
      case 'Kecil':
        return 0.90;
      case 'Besar':
        return 1.15;
      default:
        return 1.0;
    }
  }

  static Future<void> setDark(bool value) async {
    themeMode.value = value ? ThemeMode.dark : ThemeMode.light;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(StorageKeys.darkMode, value);
  }

  static Future<void> setTextSize(String value) async {
    textScale.value = _scaleFromName(value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(StorageKeys.textSize, value);
  }

  static Future<String> getTextSizeName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(StorageKeys.textSize) ?? 'Sedang';
  }

  static Future<void> setSessionMinutes(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(StorageKeys.sessionMinutes, value);
  }

  static Future<int> getSessionMinutes() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(StorageKeys.sessionMinutes) ?? 60;
  }
}
