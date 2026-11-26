import 'package:shared_preferences/shared_preferences.dart';
import 'storage_keys.dart';

/// Mengelola session lokal. Ini bukan sistem autentikasi server.
class SessionService {
  Future<void> login(String displayName, {required bool rememberMe}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(StorageKeys.rememberMe, rememberMe);
    if (rememberMe) {
      await prefs.setBool(StorageKeys.loggedIn, true);
      await prefs.setString(StorageKeys.displayName, displayName.trim());
      await prefs.setString(
        StorageKeys.loginAt,
        DateTime.now().toIso8601String(),
      );
    } else {
      await prefs.remove(StorageKeys.loggedIn);
      await prefs.remove(StorageKeys.displayName);
      await prefs.remove(StorageKeys.loginAt);
    }
  }

  Future<bool> hasValidSession() async {
    final prefs = await SharedPreferences.getInstance();
    final remembered = prefs.getBool(StorageKeys.rememberMe) ?? false;
    final loggedIn = prefs.getBool(StorageKeys.loggedIn) ?? false;
    if (!remembered || !loggedIn) return false;

    final raw = prefs.getString(StorageKeys.loginAt);
    final loginAt = raw == null ? null : DateTime.tryParse(raw);
    if (loginAt == null) {
      await logout();
      return false;
    }

    final minutes = prefs.getInt(StorageKeys.sessionMinutes) ?? 60;
    final expired = DateTime.now().difference(loginAt) >=
        Duration(minutes: minutes);
    if (expired) {
      await logout();
      return false;
    }
    return true;
  }

  Future<String> currentName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(StorageKeys.displayName) ?? '';
  }

  Future<DateTime?> loginTime() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(StorageKeys.loginAt);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<int> sessionMinutes() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(StorageKeys.sessionMinutes) ?? 60;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(StorageKeys.rememberMe);
    await prefs.remove(StorageKeys.loggedIn);
    await prefs.remove(StorageKeys.displayName);
    await prefs.remove(StorageKeys.loginAt);
  }
}
