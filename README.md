# Absensi Geofencing

<p align="center">
  <img src="art/1.png" width="30%" />
  <img src="art/2.png" width="30%" />
  <img src="art/3.png" width="30%" />
</p>

Tujuan aplikasi ini adalah untuk demonstrasi absensi geofencing menggunakan Flutter. Aplikasi ini memungkinkan pengguna untuk melakukan absensi hanya ketika berada di dalam radius yang telah ditentukan dari lokasi kantor/target.

## Fitur Utama

- **Peta Interaktif**: Menampilkan lokasi pengguna secara real-time menggunakan OpenStreetMap.
- **Geofencing**: Validasi lokasi absensi berdasarkan radius (meter) dari koordinat target.
- **Verifikasi Foto**: Mengambil foto wajah saat melakukan absensi untuk validasi tambahan.
- **Manajemen Pengaturan**: Konfigurasi lokasi target dan radius langsung dari aplikasi melalui Map Picker.
- **Riwayat Lokal**: Menyimpan data absensi di database lokal (SQLite).
- **Ekspor Data**: Mengekspor riwayat absensi ke format CSV dan membagikannya.
- **Desain Modern**: Antarmuka pengguna yang bersih dengan tema Material 3.

## Teknologi

- **Framework**: Flutter
- **State Management**: BLoC (flutter_bloc)
- **Database**: SQLite (sqflite)
- **Maps**: Flutter Map (OpenStreetMap)
- **Location**: Geolocator
- **Camera**: Camera plugin & Image Picker
- **Storage**: Path Provider

## Struktur Proyek

- `lib/models`: Definisi data (Attendance, AppSettings).
- `lib/data`: Akses database (DatabaseHelper).
- `lib/logic`: Bisnis logika menggunakan BLoC.
- `lib/presentation`: Antarmuka UI (Pages, Widgets).
- `lib/core`: Konfigurasi tema dan utilitas.

## Cara Menjalankan

1. Pastikan Flutter SDK terinstal.
2. Jalankan `flutter pub get`.
3. Jalankan aplikasi dengan `flutter run`.

## Pengujian

Aplikasi ini dilengkapi dengan unit test dan bloc test. Jalankan dengan:
```bash
flutter test
```
