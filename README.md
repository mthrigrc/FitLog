# FitLog

Aplikasi pelacak kebugaran pribadi yang dibuat dengan Flutter (Dart). FitLog
mencatat aktivitas olahraga dan data tubuh, lalu menampilkan statistik dan
grafik. Semua data disimpan lokal di SQLite, jadi aplikasi bisa dipakai tanpa
internet.

## 1. Cara Menjalankan

Prasyarat: Flutter SDK terpasang (`flutter doctor` tanpa masalah pada
platform yang dipakai).

```powershell
flutter pub get
flutter run -d windows
```

Ganti `windows` dengan perangkat lain, misalnya perangkat Android atau emulator
(cek daftar dengan `flutter devices`). Untuk Windows dibutuhkan Visual Studio
dengan workload "Desktop development with C++". Aplikasi ini tidak mendukung web.

Pemeriksaan kualitas kode:

```powershell
dart format .
flutter analyze
flutter test
```

Lokasi database: `fitlog.db` (di Windows: `%APPDATA%\FitLog`).

## 2. Daftar Fitur

- **Dashboard**: sambutan dengan nama pengguna, tanggal hari ini, ringkasan
  hari ini / minggu ini / total (jumlah dan durasi), 5 aktivitas terbaru, dan
  tombol tambah aktivitas.
- **Manajemen aktivitas**: tambah, lihat detail, ubah, dan hapus (dengan
  konfirmasi). Jenis: Gym, Lari, Jalan, Renang, Bersepeda, dan Custom.
  Formulir menyesuaikan jenis (Gym tanpa jarak, jenis lain dengan jarak) dan
  semua input divalidasi.
- **Riwayat**: urut terbaru/terlama, filter jenis aktivitas, filter tanggal,
  serta ubah dan hapus langsung dari daftar.
- **Progres tubuh**: catat berat, tinggi, dan lemak tubuh (opsional); riwayat
  pengukuran; ubah dan hapus; grafik perkembangan berat badan.
- **Statistik**: total aktivitas, total durasi, jumlah minggu ini dan bulan
  ini, diagram distribusi jenis aktivitas, dan grafik berat badan.
- **Profil**: nama, tinggi badan, target kebugaran, dan informasi aplikasi.
- **Tampilan**: Material 3 dengan tema terang dan gelap. Pilihan Sistem / Terang / Gelap ada di tab Profil (bagian "Appearance") dan tersimpan di database.
  Ada juga tampilan kosong, memuat, dan galat yang jelas.

## 3. Struktur Folder

```
lib/
├── main.dart                 titik masuk; menyiapkan SQLite di desktop
├── app/
│   ├── app.dart              MaterialApp dan tema
│   ├── theme_mode.dart       pilihan terang/gelap (disimpan di database)
│   ├── main_screen.dart      5 tab dengan bottom navigation
│   └── theme.dart            tema terang dan gelap
├── core/
│   ├── constants/            jenis aktivitas, konstanta aplikasi
│   ├── database/             database_helper.dart (tabel, CRUD, migrasi)
│   └── utils/                formatters, validators, activity_stats
├── models/                   Activity, BodyMeasurement, UserProfile
├── services/                 logika aplikasi (activity, measurement, profile)
├── features/
│   ├── dashboard/            halaman Home
│   ├── activities/           pilih jenis, formulir tambah/ubah, detail
│   ├── history/              halaman Riwayat
│   ├── progress/             progres tubuh dan statistik
│   └── profile/              halaman Profil
└── widgets/                  widget yang dipakai ulang (kartu, navbar, dialog)
test/                         unit test, test database, dan widget test
```

Alur: layar (UI) → service (logika) → `DatabaseHelper` (SQLite) → model.
Layar tidak menulis SQL secara langsung.

## 4. ERD

Tiga tabel berdiri sendiri (tanpa foreign key) karena aplikasi dipakai satu
pengguna.

```mermaid
erDiagram
    activities {
        INTEGER id PK
        TEXT title
        TEXT type
        TEXT date
        INTEGER duration
        REAL distance
        INTEGER calories
        TEXT notes
        TEXT created_at
    }

    body_measurements {
        INTEGER id PK
        REAL weight
        REAL height
        REAL body_fat
        TEXT recorded_at
    }

    user_profile {
        INTEGER id PK
        TEXT name
        REAL height
        TEXT fitness_goal
        TEXT created_at
        TEXT theme_mode
    }
```

Catatan: `date` dan `recorded_at` disimpan sebagai teks `yyyy-MM-dd`,
`duration` dalam menit, `distance` dalam km, `weight` dalam kg, dan `height`
dalam cm. `user_profile` hanya berisi satu baris (`id = 1`).

## 5. Identitas

| | |
|---|---|
| Nama | `Hilmi Fauzi Adha Simamora` |
| NIM | `5053251013` |
| Nama | `Matahari Gracio Sinaga` |
| NIM | `5053251049` |
