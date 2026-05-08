# PRD — Aplikasi Absensi Mobile (Geofencing)

**Versi:** 1.1 <br> 
**Database:** SQLite <br>
**Fitur:** Geofencing, Foto Wajah, Export CSV, Map Picker <br>
**Tech Stack:** Flutter (BLoC)

---

## 1. Tujuan Produk

Aplikasi mobile untuk mencatat kehadiran berbasis lokasi (geofencing) dan verifikasi foto wajah. Dirancang untuk demonstrasi sistem absensi lokal tanpa perlu autentikasi server (local-first). Data tersimpan di perangkat dan dapat diekspor untuk keperluan administratif.

---

## 2. Fitur Utama & Status Implementasi

| Fitur | Deskripsi | Status |
|---|---|---|
| **Geofencing** | Validasi jarak pengguna terhadap koordinat target menggunakan `geolocator`. | ✅ Done |
| **Foto Wajah** | Pengambilan foto wajib via kamera depan saat proses absensi. | ✅ Done |
| **Peta Interaktif** | Tampilan OpenStreetMap dengan marker target, radius lingkaran, dan lokasi user. | ✅ Done |
| **Map Picker** | Konfigurasi lokasi target absensi dengan menekan lama (long press) pada peta di halaman pengaturan. | ✅ Done |
| **Riwayat Lokal** | Daftar absensi tersimpan di SQLite, diurutkan dari yang terbaru. | ✅ Done |
| **Export CSV** | Konversi data SQLite ke file CSV dan dibagikan via sistem sharing perangkat. | ✅ Done |
| **Persistensi Nama** | Nama pengguna disimpan secara permanen di database sehingga tidak perlu input ulang setiap sesi. | ✅ Done |

---

## 3. Arsitektur Teknis

### State Management (BLoC)

- **AttendanceBloc**: Mengelola pemuatan riwayat absensi dan penambahan data absen baru.
- **SettingsBloc**: Mengelola konfigurasi aplikasi (koordinat target, radius, nama pengguna).

### Skema Database (SQLite)

#### Tabel `attendances`

- `id`: INTEGER PRIMARY KEY
- `name`: TEXT
- `timestamp`: TEXT (ISO 8601)
- `latitude`: REAL
- `longitude`: REAL
- `photo_path`: TEXT
- `distance_m`: REAL

#### Tabel `settings` (Key-Value)

- `lat_target`: Latitude pusat geofence.
- `lng_target`: Longitude pusat geofence.
- `radius_m`: Radius maksimal dalam meter.
- `user_name`: Nama default pengguna.

---

## 4. Alur Pengguna (User Flow)

### Proses Absensi

1. Buka aplikasi → Input/Verifikasi nama (pre-filled jika sudah pernah isi).
2. Lihat indikator jarak di peta (Home Page).
3. Tap **"Absen Sekarang"** (aktif jika dalam radius).
4. Kamera terbuka → Ambil foto wajah.
5. Konfirmasi data → Simpan.
6. Riwayat diperbarui secara otomatis di tab Riwayat.

### Konfigurasi Admin

1. Buka Halaman Pengaturan (Settings).
2. Long press pada peta untuk memindahkan titik target absensi.
3. Atur radius (meter).
4. Simpan pengaturan → Semua validasi absensi akan menggunakan titik baru ini.

---

## 5. Aturan Bisnis (Business Rules)

- **Validasi Jarak**: Absensi hanya diizinkan jika `jarak <= radius`.
- **Satu Absen Per Hari**: Validasi nama + tanggal di database untuk mencegah duplikasi di hari yang sama.
- **Integritas Data**: Foto disimpan di direktori internal aplikasi; path disimpan di database.
- **Fail-safe**: Jika izin lokasi/kamera ditolak, aplikasi akan meminta izin ulang atau menonaktifkan fitur terkait.

---

## 6. Pengujian (Quality Assurance)

- **Unit Test**: Validasi model `Attendance` dan `AppSettings` (serialization/deserialization).
- **BLoC Test**: Simulasi event-state untuk memastikan logika bisnis (loading data, saving data) berjalan benar menggunakan `mocktail` dan `bloc_test`.
- **Widget Test**: Smoke test dasar untuk pemuatan aplikasi.

---

## 7. Dependensi Utama

- `flutter_map` & `latlong2`: Visualisasi peta dan manipulasi koordinat.
- `geolocator`: Mendapatkan posisi GPS dan menghitung jarak.
- `sqflite` & `path`: Database lokal.
- `camera` & `image_picker`: Antarmuka kamera.
- `csv` & `share_plus`: Utilitas ekspor data.
- `flutter_bloc`: Manajemen state reaktif.
