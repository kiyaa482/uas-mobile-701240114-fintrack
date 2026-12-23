# FinTrack

Aplikasi pencatat keuangan pribadi berbasis Flutter. FinTrack membantu pengguna mencatat pemasukan dan pengeluaran, melihat saldo, serta meninjau ringkasan keuangan bulanan.

## Masalah yang Diselesaikan

Banyak mahasiswa dan pekerja pemula kesulitan mengetahui ke mana uang mereka habis karena tidak mencatat transaksi. FinTrack menyediakan pencatatan yang praktis di ponsel, dengan saldo dan ringkasan bulanan yang dihitung otomatis.

## Identitas Pengembang

| | |
|---|---|
| Nama | Azkiya'u Safitri |
| NIM | 701240114 |
| Kelas | 5D |
| Program Studi | Sistem Informasi |
| Universitas | UIN Sulthan Thaha Saifuddin Jambi |
| Mata Kuliah | Pemrograman Mobile |
| Dosen | Ahmad Nasukha, S.Hum., M.S.I. |

## Fitur

- Halaman sambutan dan Dashboard dengan Total Saldo, Total Pemasukan, dan Total Pengeluaran.
- Ringkasan keuangan bulan berjalan.
- Tambah transaksi (pemasukan atau pengeluaran) dengan form tervalidasi: nama wajib diisi, nominal harus lebih dari 0.
- Kategori yang menyesuaikan jenis transaksi, serta pemilih tanggal.
- Lihat daftar transaksi: lima transaksi terbaru di Dashboard dan daftar lengkap di tab Riwayat.
- Halaman Detail Transaksi.
- Ubah transaksi (dari menu titik tiga atau halaman Detail).
- Hapus transaksi dengan dialog konfirmasi.
- Pencarian transaksi berdasarkan nama atau kategori.
- Data tersimpan permanen di SQLite.
- Penanganan keadaan memuat (loading), data kosong (empty), dan galat (error) dengan tombol "Coba Lagi".

## Screenshot

| Welcome | Dashboard | Tambah Transaksi |
|---|---|---|
| ![Welcome](screenshots/01_welcome.png) | ![Dashboard](screenshots/02_dashboard.png) | ![Tambah](screenshots/03_tambah_transaksi.png) |

| Riwayat | Detail | Dialog Hapus |
|---|---|---|
| ![Riwayat](screenshots/04_riwayat.png) | ![Detail](screenshots/05_detail.png) | ![Dialog Hapus](screenshots/06_dialog_hapus.png) |

## Teknologi

- Flutter 3.47.4 (Dart 3.13.3), Material 3
- State management: [provider](https://pub.dev/packages/provider)
- Database lokal: [sqflite](https://pub.dev/packages/sqflite) (SQLite) dan [path](https://pub.dev/packages/path)
- Ikon aplikasi: [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons)
- Logo aplikasi: ISI_SUMBER_LOGO (misalnya "dibuat sendiri di Canva")
- Alat bantu AI (Claude) dipakai untuk belajar dan membantu menulis kode. Rinciannya ada di lampiran laporan.

## Struktur Folder

```text
lib/
  constants/app_colors.dart             # warna tema
  models/transaction_item.dart          # model data (toJson/fromJson)
  providers/transaction_provider.dart   # state management (Provider)
  services/database_services.dart       # akses SQLite
  screens/
    welcome_screen.dart
    dashboard_screen.dart
    add_transaction_screen.dart         # form tambah dan ubah
    transaction_detail_screen.dart
  main.dart                             # titik masuk aplikasi
test/
  widget_test.dart                      # unit test model
```

## Cara Menjalankan

Prasyarat: Flutter SDK terpasang dan HP Android (atau emulator) dengan Debugging USB aktif.

```bash
git clone https://github.com/kiyaa482/uas-mobile-701240114-fintrack.git
cd uas-mobile-701240114-fintrack
flutter pub get
flutter run
```

Catatan: aplikasi memakai SQLite (sqflite), sehingga dijalankan di Android, bukan di browser.

Menjalankan pengujian:

```bash
flutter analyze
flutter test
```

## Unduh APK

Unduh APK release di sini: [FinTrack_701240114_v1.0.0.apk](https://github.com/kiyaa482/uas-mobile-701240114-fintrack/releases)

Cara memasang:
1. Unduh file APK di HP Android.
2. Buka file tersebut, izinkan pemasangan dari sumber tidak dikenal bila diminta.
3. Ketuk **Pasang**, lalu buka aplikasi FinTrack.

## Video Penjelasan

[Tonton di sini](ISI_TAUTAN_VIDEO)

## Perangkat Uji

ISI_MEREK_TIPE_ANDROID (contoh format: Realme RMX3710, Android 13)

## Lisensi dan Sumber

Dibuat untuk keperluan Ujian Akhir Semester Pemrograman Mobile. Paket pihak ketiga berasal dari pub.dev sesuai daftar di bagian Teknologi.