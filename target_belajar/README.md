# TargetBelajar

Aplikasi Flutter untuk mencatat target belajar mingguan dengan penyimpanan lokal menggunakan `shared_preferences`.

## Fitur
- Login menggunakan nama tampilan dan pilihan **Ingat Saya**.
- Tambah target belajar beserta tanggal tenggat.
- Tandai target selesai/belum selesai.
- Hapus target.
- Ringkasan target selesai dan total target.
- Pengaturan ukuran teks dan tema terang/gelap.
- Logout hanya menghapus session; target dan pengaturan tetap tersimpan.
- Masa aktif session dapat diatur (termasuk 1 menit untuk pengujian).

## Menjalankan
1. Pastikan Flutter SDK dan Dart 3 sudah terpasang.
2. Buka terminal pada folder proyek.
3. Jalankan:
   ```bash
   flutter pub get
   flutter run
   ```

## Struktur
```text
lib/
├── main.dart
├── models/
│   └── target.dart
├── services/
│   ├── storage_keys.dart
│   ├── target_service.dart
│   ├── session_service.dart
│   └── settings_service.dart
├── screens/
│   ├── splash_screen.dart
│   ├── login_screen.dart
│   ├── home_screen.dart
│   └── settings_screen.dart
└── widgets/
    └── target_form_dialog.dart
```

## Catatan
Session dan data disimpan di perangkat. Fitur kedaluwarsa ini untuk pembelajaran, bukan pengamanan autentikasi produksi; jam perangkat dapat diubah pengguna.
