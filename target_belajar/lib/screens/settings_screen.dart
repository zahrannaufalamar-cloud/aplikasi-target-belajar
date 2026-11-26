import 'package:flutter/material.dart';
import '../services/settings_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _textSize = 'Sedang';
  int _minutes = 60;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final size = await SettingsService.getTextSizeName();
    final minutes = await SettingsService.getSessionMinutes();
    if (!mounted) return;
    setState(() {
      _textSize = size;
      _minutes = minutes;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Tampilan', style: Theme.of(context).textTheme.titleLarge),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Tema gelap'),
                  subtitle: const Text('Simpan pilihan tema untuk pembukaan berikutnya.'),
                  value: dark,
                  onChanged: SettingsService.setDark,
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Ukuran teks'),
                  subtitle: const Text('Pilih ukuran teks aplikasi.'),
                  trailing: DropdownButton<String>(
                    value: _textSize,
                    items: const ['Kecil', 'Sedang', 'Besar']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (value) async {
                      if (value == null) return;
                      await SettingsService.setTextSize(value);
                      if (mounted) setState(() => _textSize = value);
                    },
                  ),
                ),
                const Divider(),
                Text('Session', style: Theme.of(context).textTheme.titleLarge),
                const Text(
                  'Batas waktu session otomatis. Atur 1 menit untuk menguji fitur kedaluwarsa.',
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: _minutes,
                  decoration: const InputDecoration(
                    labelText: 'Masa aktif session',
                    border: OutlineInputBorder(),
                  ),
                  items: const [1, 5, 15, 30, 60, 120]
                      .map((e) => DropdownMenuItem(
                            value: e,
                            child: Text('$e menit'),
                          ))
                      .toList(),
                  onChanged: (value) async {
                    if (value == null) return;
                    await SettingsService.setSessionMinutes(value);
                    if (mounted) setState(() => _minutes = value);
                  },
                ),
              ],
            ),
    );
  }
}
