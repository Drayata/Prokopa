# Prokopa

Aplikasi Android berbasis Flutter untuk mencatat habit, jurnal, dan jam tidur. Semua data hanya disimpan di HP, tanpa akun dan tanpa internet. Dipakai sendiri oleh pembuatnya dan dirilis di GitHub sebagai portofolio.

## Baca dulu

- `docs/SPEC.md`: aturan aplikasi, struktur data, dan contoh uji. Ini acuan utama.
- `docs/DESAIN.md`: warna, ukuran, komponen, dan cara membaca file desain.
- `design/png/`: tampilan tiap layar, 390 × 844 pada skala 2×.
- `design/sumber/`: kode desain asli untuk nilai yang tepat.

Kalau desain dan SPEC berbeda, ikuti SPEC untuk perilaku dan desain untuk tampilan. Kalau SPEC tidak menjawab sesuatu yang memengaruhi data atau alur, tanya dulu. Untuk hal kecil, pilih yang paling sederhana lalu sebutkan pilihannya.

## Teknologi

- Flutter stable, target Android saja.
- State: Riverpod. Navigasi: go_router dengan `StatefulShellRoute` untuk empat tab.
- Database: Drift (SQLite) lewat `drift_flutter`.
- Notifikasi: `flutter_local_notifications` dan `timezone`, jadwal inexact.
- Berkas backup: `file_picker`. Tanggal: `intl` dengan locale `id_ID`.
- Font: Red Hat Display disimpan di `assets/fonts/` beserta lisensi OFL-nya. Jangan mengambil font dari internet saat aplikasi berjalan.

Pasang paket dengan `flutter pub add`, jangan menulis nomor versi dari ingatan. Cek dokumentasi versi yang terpasang sebelum memakai API-nya. Jangan menambah paket lain tanpa bertanya.

## Struktur

```
lib/
  app/        router, tema, main shell dan navbar
  core/       CalendarDate, format tanggal, widget bersama
  domain/     hitungan streak, persentase, tidur (Dart murni, tanpa Flutter dan Drift)
  data/       tabel Drift, repository, backup
  features/   onboarding, dashboard, habits, journal, sleep, settings
test/         mengikuti struktur lib/
```

Widget tidak menghitung streak atau persentase sendiri, dan tidak mengakses database langsung. Alurnya widget → provider → repository, dengan hitungan di `domain/`.

## Aturan yang tidak boleh dilanggar

1. Tanggal adalah tanggal kalender lokal (`YYYY-MM-DD`), bukan `DateTime` UTC. "Hari ini" datang dari satu provider jam supaya bisa diganti saat pengujian.
2. Mengubah jadwal habit tidak boleh mengubah riwayat. Jadwal disimpan per tanggal mulai berlaku.
3. Impor memeriksa seluruh isi file dulu, lalu mengganti data dalam satu transaksi. Kalau gagal, data lama tetap utuh.
4. Isi jurnal tidak boleh masuk ke log, notifikasi, atau pesan error.
5. Setiap perubahan skema menaikkan `schemaVersion` dan disertai migrasi.
6. Aplikasi tidak meminta izin `INTERNET` di build rilis.

## Gaya kode

- Nama kode dalam bahasa Inggris, teks di layar dalam bahasa Indonesia.
- Area sentuh minimal 44 × 44. Tombol yang hanya ikon wajib punya label semantik.
- Hormati ukuran teks sistem dan pengaturan kurangi animasi.
- Warna, radius, dan teks diambil dari tema, tidak ditulis langsung di widget.

## Cara kerja

Kerjakan satu tahap di `docs/SPEC.md` bagian "Tahap pengerjaan" dalam satu waktu. Di akhir tahap:

1. Jalankan `dart format .`, `flutter analyze`, dan `flutter test`. Semuanya harus bersih.
2. Ringkas apa yang dibuat dan apa yang perlu dicoba di HP.
3. Berhenti dan tunggu persetujuan sebelum tahap berikutnya.

Jalankan `dart run build_runner build` setelah mengubah tabel Drift.

Repo ini publik. Jangan commit file backup, database, keystore, `key.properties`, atau tangkapan layar berisi jurnal asli.
