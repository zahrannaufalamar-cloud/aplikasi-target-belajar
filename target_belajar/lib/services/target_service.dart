import 'package:shared_preferences/shared_preferences.dart';
import '../models/target.dart';
import 'storage_keys.dart';

/// Seluruh akses penyimpanan target dilakukan melalui service ini.
class TargetService {
  Future<List<Target>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(StorageKeys.targets);
    if (raw == null || raw.isEmpty) return [];
    try {
      return Target.decodeList(raw);
    } catch (_) {
      return [];
    }
  }

  Future<void> _save(List<Target> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(StorageKeys.targets, Target.encodeList(items));
  }

  Future<void> add(String judul, DateTime tenggat) async {
    final items = await getAll();
    items.insert(
      0,
      Target(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        judul: judul.trim(),
        selesai: false,
        tenggat: tenggat,
      ),
    );
    await _save(items);
  }

  Future<void> toggle(String id, bool value) async {
    final items = await getAll();
    final index = items.indexWhere((e) => e.id == id);
    if (index < 0) return;
    items[index] = items[index].copyWith(selesai: value);
    await _save(items);
  }

  Future<void> delete(String id) async {
    final items = await getAll();
    items.removeWhere((e) => e.id == id);
    await _save(items);
  }
}
