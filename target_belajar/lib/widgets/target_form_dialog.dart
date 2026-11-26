import 'package:flutter/material.dart';

class TargetFormDialog extends StatefulWidget {
  const TargetFormDialog({super.key});

  @override
  State<TargetFormDialog> createState() => _TargetFormDialogState();
}

class _TargetFormDialogState extends State<TargetFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _judulController = TextEditingController();
  DateTime _tenggat = DateTime.now().add(const Duration(days: 7));

  @override
  void dispose() {
    _judulController.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tenggat,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null && mounted) setState(() => _tenggat = picked);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, (
      judul: _judulController.text.trim(),
      tenggat: _tenggat,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final date = '${_tenggat.day.toString().padLeft(2, '0')}/'
        '${_tenggat.month.toString().padLeft(2, '0')}/${_tenggat.year}';
    return AlertDialog(
      title: const Text('Target Belajar Baru'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _judulController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Judul target',
                hintText: 'Contoh: Memahami materi Flutter',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value == null || value.trim().isEmpty
                      ? 'Judul target wajib diisi'
                      : null,
            ),
            const SizedBox(height: 14),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_month),
              title: const Text('Tenggat belajar'),
              subtitle: Text(date),
              trailing: TextButton(
                onPressed: _chooseDate,
                child: const Text('Pilih'),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Simpan')),
      ],
    );
  }
}
