# Intelligence Creation

Intelligence Creation adalah sebuah aplikasi berbasis Flutter yang menyediakan antarmuka (User Interface) komprehensif untuk memfasilitasi pembuatan, manajemen, dan pengujian model kecerdasan buatan (AI) serta machine learning. Aplikasi ini dilengkapi dengan berbagai modul studio seperti Structured Studio, Unstructured Studio, dan Vision Studio, yang mendukung pengguna dari tahap formulasi masalah (Problem Framing) hingga evaluasi dan penyempurnaan sistem (System Testing & Refine System).

## Fitur Utama

- **Dashboard & Manajemen Proyek**: Pantau aktivitas dan kelola berbagai proyek AI dalam satu tempat yang terpusat.
- **Problem Framing**: Fasilitas untuk merumuskan masalah dan menentukan metrik keberhasilan sebelum memulai pemodelan.
- **Manajemen Data**: Mendukung unggah file (File Upload), manajemen penyimpanan lokal (Local Storage), dan integrasi data via API.
- **Multi-Modality Studio**:
  - *Structured Studio*: Untuk data tabular atau terstruktur.
  - *Unstructured Studio*: Untuk data teks atau tidak terstruktur.
  - *Vision Studio*: Untuk pemrosesan gambar dan data visual.
- **System Testing & Refinement**: Modul untuk melakukan pengujian model secara menyeluruh dan melakukan penyempurnaan (refine) berdasarkan hasil evaluasi.
- **Manajemen Pengguna API**: Pengaturan dan pengelolaan akses bagi pengguna API.

## Persyaratan Sistem

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (versi ^3.11.0)
- Dart SDK
- Android Studio / VS Code (dengan ekstensi Flutter & Dart)

## Cara Menjalankan Proyek

Ikuti langkah-langkah di bawah ini untuk menjalankan aplikasi di lingkungan lokal Anda:

1. **Kloning Repositori**
   ```bash
   git clone <URL_REPOSITORI_ANDA>
   cd flutter_application_2
   ```

2. **Instalasi Dependensi**
   Jalankan perintah berikut untuk mengunduh semua package yang dibutuhkan:
   ```bash
   flutter pub get
   ```

3. **Jalankan Aplikasi**
   Pastikan Anda telah menyambungkan perangkat fisik atau menjalankan emulator, lalu eksekusi:
   ```bash
   flutter run
   ```

## Struktur Direktori

Gambaran singkat struktur utama dari proyek ini:

- `lib/` : Berisi source code utama aplikasi (Dart).
  - `helpers/` : Fungsi utilitas dan konfigurasi API.
  - `models/` : Model data atau objek yang digunakan di aplikasi.
  - `viewmodels/` : Logika state management (menggunakan Provider).
  - `views/` : Halaman-halaman UI (Dashboard, Auth, Studio, dll.).
  - `widgets/` : Komponen UI yang dapat digunakan kembali (reusable).
  - `main.dart` : Titik awal (entry point) eksekusi aplikasi.

## Teknologi yang Digunakan

- **Framework**: [Flutter](https://flutter.dev/)
- **State Management**: [Provider](https://pub.dev/packages/provider)
- **Database Lokal**: [Sqflite](https://pub.dev/packages/sqflite)
- **Networking**: [http](https://pub.dev/packages/http)
- **UI/UX & Desain**: Google Fonts, Fl_chart, Dotted_border, Cupertino Icons
- **Utilitas**: Shared Preferences, Image Picker, File Picker, Path Provider, Printing & PDF

## Kontribusi

Kontribusi selalu diterima! Jika Anda ingin menambahkan fitur baru atau memperbaiki bug, silakan buat *Pull Request* atau buka *Issue* di repositori ini.

