<img src="docs/gambar/ikon.png" width="96" alt="Ikon Prokopa: matahari terbit di balik gunung">

# Prokopa

Aplikasi Android untuk mencatat habit, jurnal, dan jam tidur. Semua data hanya disimpan di HP: tanpa akun, tanpa iklan, dan tanpa internet.

*Offline-first habit, journal, and sleep tracker for Android, built with Flutter. The interface is in Indonesian.*

| Dashboard | Habit | Jurnal | Tidur |
|---|---|---|---|
| ![Dashboard dengan persentase hari ini dan kalender](docs/gambar/dashboard.png) | ![Daftar habit dengan runtunan](docs/gambar/habit.png) | ![Daftar jurnal per bulan](docs/gambar/jurnal.png) | ![Grafik tidur tujuh malam](docs/gambar/tidur.png) |

Semua isi di gambar adalah data contoh.

## Fitur

- **Habit:** jadwal per hari, runtunan, pengingat, urutan bebas, dan arsip. Hari kemarin masih bisa diisi. Mengubah jadwal tidak mengubah riwayat.
- **Jurnal:** satu tulisan per hari dengan mood, pencarian, dan draf yang tersimpan otomatis. Bisa menulis susulan sampai 7 hari ke belakang.
- **Tidur:** geser bulan dan matahari di lingkaran 24 jam. Grafik dan rata-rata 3, 7, atau 30 hari, termasuk tidur lewat tengah malam.
- **Dashboard:** hasil hari ini, kalender, mood sebulan, dan hasil tiap habit.
- **Backup:** ekspor dan impor satu file JSON.

## Privasi

- Aplikasi tidak meminta izin `INTERNET`, jadi tidak bisa mengirim data ke mana pun.
- Backup otomatis Android dimatikan supaya jurnal tidak ikut terunggah ke akun Google.
- Data hilang kalau aplikasinya dihapus. Ekspor dulu lewat **Pengaturan**.
- File ekspor tidak terenkripsi dan berisi jurnal. Simpan di tempat yang aman.

## Memasang

Perlu Android 7.0 ke atas dengan prosesor 64-bit (arm64).

1. Unduh APK dari [halaman Releases](https://github.com/Drayata/Prokopa/releases).
2. Buka filenya di HP dan izinkan pemasangan dari sumber itu kalau diminta.

Versi baru dipasang langsung di atas versi lama, dan datanya tetap ada.

## Membangun sendiri

Perlu Flutter stable dan Android SDK 37.

```sh
flutter pub get
flutter test
flutter build apk --release --target-platform android-arm64
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Jangan memasang dengan `flutter install`, karena perintah itu menghapus aplikasi lama beserta datanya.

Tanpa `android/key.properties`, APK ditandatangani dengan kunci debug. APK seperti itu tidak bisa dipasang di atas APK dari Releases.

Setelah mengubah `lib/data/tables.drift`, jalankan `dart run build_runner build`.

## Isi repo

```
lib/
  app/        router, tema, navbar
  core/       tanggal kalender, format, widget bersama
  domain/     runtunan, persentase, tidur, pengingat (Dart murni)
  data/       tabel Drift, repository, backup, notifikasi
  features/   layar per fitur
test/         mengikuti struktur lib/
docs/         spesifikasi dan panduan desain
design/       gambar dan kode desain asli
```

Dibuat dengan Riverpod, go_router, Drift (SQLite), dan flutter_local_notifications. Aturan lengkap tiap fitur ada di [docs/SPEC.md](docs/SPEC.md).

Beberapa keputusan yang mungkin menarik dibaca:

- [`domain/habit_history.dart`](lib/domain/habit_history.dart): jadwal disimpan per tanggal mulai berlaku, supaya runtunan dan persentase lama tidak berubah.
- [`data/backup_format.dart`](lib/data/backup_format.dart): seluruh isi file diperiksa dulu, lalu data diganti dalam satu transaksi.
- [`data/reminder_sync.dart`](lib/data/reminder_sync.dart): jadwal notifikasi selalu diturunkan dari database.

Font [Red Hat Display](https://github.com/RedHatOfficial/RedHatFont) memakai lisensi [SIL Open Font License 1.1](assets/fonts/OFL.txt).
