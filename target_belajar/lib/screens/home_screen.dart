import 'dart:async';
import 'package:flutter/material.dart';
import '../models/target.dart';
import '../services/session_service.dart';
import '../services/target_service.dart';
import 'login_screen.dart';
import 'settings_screen.dart';
import '../widgets/target_form_dialog.dart';

class HomeScreen extends StatefulWidget {
  final String displayName;
  const HomeScreen({super.key, required this.displayName});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final _targetService = TargetService();
  final _session = SessionService();
  List<Target> _targets = [];
  bool _loading = true;
  int _remainingSeconds = 0;
  Timer? _timer;
  bool _remembered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _checkExpiry());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkExpiry();
  }

  Future<void> _load() async {
    final items = await _targetService.getAll();
    final loginAt = await _session.loginTime();
    final name = await _session.currentName();
    final remembered = name.isNotEmpty && loginAt != null;
    var remaining = 0;
    if (remembered) {
      final total = prefsMinutes * 60;
      final elapsed = DateTime.now().difference(loginAt).inSeconds;
      remaining = (total - elapsed).clamp(0, total);
    }
    if (!mounted) return;
    setState(() {
      _targets = items;
      _remembered = remembered;
      _remainingSeconds = remaining;
      _loading = false;
    });
  }

  Future<void> _checkExpiry() async {
    if (!_remembered) return;
    final valid = await _session.hasValidSession();
    if (valid) {
      final minutes = await _session.sessionMinutes();
      final loginAt = await _session.loginTime();
      if (loginAt == null) return;
      final left = (minutes * 60 -
              DateTime.now().difference(loginAt).inSeconds)
          .clamp(0, minutes * 60);
      if (mounted) setState(() => _remainingSeconds = left);
      return;
    }
    if (!mounted) return;
    _timer?.cancel();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sesi berakhir. Silakan masuk kembali.')),
    );
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  Future<void> _addTarget() async {
    final result = await showDialog<({String judul, DateTime tenggat})>(
      context: context,
      builder: (_) => const TargetFormDialog(),
    );
    if (result == null) return;
    await _targetService.add(result.judul, result.tenggat);
    await _load();
  }

  Future<void> _toggle(Target target, bool value) async {
    await _targetService.toggle(target.id, value);
    await _load();
  }

  Future<void> _delete(Target target) async {
    await _targetService.delete(target.id);
    await _load();
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text(
          'Sesi login akan dihapus. Semua target dan pengaturan tetap tersimpan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await _session.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  String _date(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/'
      '${value.month.toString().padLeft(2, '0')}/${value.year}';

  String get _timeLeft {
    final m = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final done = _targets.where((e) => e.selesai).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('TargetBelajar'),
        actions: [
          IconButton(
            tooltip: 'Pengaturan',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
              await _checkExpiry();
            },
          ),
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addTarget,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Target'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Halo, ${widget.displayName}',
                              style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 8),
                          Text('Progress belajar: $done dari ${_targets.length} target selesai'),
                          const SizedBox(height: 10),
                          LinearProgressIndicator(
                            value: _targets.isEmpty ? 0 : done / _targets.length,
                            minHeight: 8,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          if (_remembered) ...[
                            const SizedBox(height: 10),
                            Text('Sisa sesi: $_timeLeft'),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('Daftar Target', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  if (_targets.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 48),
                      child: Column(
                        children: [
                          Icon(Icons.menu_book_outlined, size: 58),
                          SizedBox(height: 12),
                          Text('Belum ada target belajar.'),
                          Text('Tekan tombol Tambah Target untuk memulai.'),
                        ],
                      ),
                    )
                  else
                    ..._targets.map(
                      (target) => Card(
                        child: CheckboxListTile(
                          value: target.selesai,
                          onChanged: (v) => _toggle(target, v ?? false),
                          title: Text(
                            target.judul,
                            style: TextStyle(
                              decoration: target.selesai
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          subtitle: Text('Tenggat: ${_date(target.tenggat)}'),
                          controlAffinity: ListTileControlAffinity.leading,
                          secondary: IconButton(
                            tooltip: 'Hapus target',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _delete(target),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
