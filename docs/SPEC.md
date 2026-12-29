# Spesifikasi Prokopa v1

Istilah: **terjadwal** berarti habit aktif pada tanggal itu dan harinya dipilih di "Ulangi setiap". **Selesai** berarti dicentang.

## 1. Navigasi

Navbar melayang berisi empat tab: Dashboard, Habit, Jurnal, Tidur. Tab Habit, Jurnal, dan Tidur punya tombol + melayang di kanan bawah. Pengaturan dibuka dari ikon di kanan atas Dashboard.

| Layar | Gambar di `design/png/` |
|---|---|
| Mulai | `mulai` |
| Dashboard | `dashboard`, `dashboard-penuh`, `dashboard-kosong` |
| Habit | `habit`, `habit-kemarin`, `habit-kosong` |
| Buat dan edit habit | `habit-tambah`, `edit-habit`, `edit-habit-pilihan`, `edit-habit-hapus` |
| Jurnal | `daftar-jurnal`, `baca-jurnal`, `tulis-jurnal`, `tulis-jurnal-tanggal`, `jurnal-kosong` |
| Tidur | `grafik-tidur`, `catat-jam-tidur`, `tidur-kosong` |
| Pengaturan | `pengaturan`, `pengaturan-arsip`, `pengaturan-ekspor`, `pengaturan-impor` |

"Habit kemarin" bukan halaman terpisah, melainkan halaman Habit pada tab "Kemarin".

## 2. Tanggal

- Hari berganti pukul 00.00 waktu lokal.
- Saat aplikasi kembali dibuka setelah tengah malam, "hari ini" dan semua layar ikut diperbarui.
- Minggu dimulai hari Senin.

Batas pengisian susulan:

| Data | Tanggal yang bisa diisi |
|---|---|
| Habit | hari ini dan kemarin |
| Tidur | tanggal bangun hari ini dan kemarin |
| Jurnal baru | hari ini sampai 7 hari ke belakang |
| Jurnal yang sudah ada | bisa diedit kapan saja |

Repository juga menolak tanggal di luar batas ini, tidak hanya tampilannya.

## 3. Struktur data

```sql
CREATE TABLE habits (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL CHECK (length(trim(name)) BETWEEN 1 AND 40),
  category TEXT NOT NULL,
  target TEXT,
  reminder_minutes INTEGER CHECK (reminder_minutes BETWEEN 0 AND 1439),
  sort_order INTEGER NOT NULL,
  created_on TEXT NOT NULL,
  archived_on TEXT
);

CREATE TABLE habit_schedules (
  habit_id INTEGER NOT NULL REFERENCES habits(id) ON DELETE CASCADE,
  effective_from TEXT NOT NULL,
  weekdays INTEGER NOT NULL CHECK (weekdays BETWEEN 0 AND 127),
  PRIMARY KEY (habit_id, effective_from)
);

CREATE TABLE habit_entries (
  habit_id INTEGER NOT NULL REFERENCES habits(id) ON DELETE CASCADE,
  date TEXT NOT NULL,
  logged_at INTEGER NOT NULL,
  PRIMARY KEY (habit_id, date)
);

CREATE TABLE journals (
  date TEXT PRIMARY KEY,
  mood INTEGER CHECK (mood BETWEEN 0 AND 4),
  title TEXT NOT NULL DEFAULT '',
  body TEXT NOT NULL DEFAULT '',
  created_on TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);

CREATE TABLE sleeps (
  wake_date TEXT PRIMARY KEY,
  bed_minutes INTEGER NOT NULL CHECK (bed_minutes BETWEEN 0 AND 1439),
  wake_minutes INTEGER NOT NULL CHECK (wake_minutes BETWEEN 0 AND 1439),
  quality INTEGER NOT NULL CHECK (quality BETWEEN 0 AND 2),
  CHECK (bed_minutes <> wake_minutes)
);

CREATE TABLE settings (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);
```

Catatan:

- Tulis sebagai tabel Drift. Aktifkan `PRAGMA foreign_keys = ON`.
- `weekdays` adalah bitmask: Senin 1, Selasa 2, Rabu 4, Kamis 8, Jumat 16, Sabtu 32, Minggu 64. Setiap hari = 127, tidak aktif = 0.
- Jadwal pada sebuah tanggal adalah baris dengan `effective_from` terbesar yang tidak melewati tanggal itu. Sebelum baris pertama, habit belum ada.
- `habit_entries` hanya menyimpan yang selesai. Membatalkan centang menghapus barisnya.
- `mood`: 0 Berat, 1 Lesu, 2 Biasa, 3 Baik, 4 Senang. `quality`: 0 Gelisah, 1 Cukup, 2 Nyenyak.
- `category`: `sport`, `health`, `food`, `study`, `work`, `finance`, `worship`, `mind`, `hobby`, `home`, `social`, `other`. Kategori hanya menentukan ikon.
- `created_on` di `journals` adalah tanggal lokal saat ditulis, dipakai untuk label "ditulis 21 Des".
- Kunci `settings`: `name`, `onboarding_done`, `last_export_on`, `dismissed_yesterday_note`.

## 4. Habit

**Membuat.** Isi nama dan kategori. Jadwal awal setiap hari, tanpa target, tanpa pengingat, dan berlaku mulai hari ini.

**Mencentang.** Ketuk sekali untuk mencentang atau membatalkan. Tahan 500 ms untuk membuka edit, dengan warna yang mengisi baris selama ditahan. Pembaca layar juga harus bisa membuka edit lewat aksi semantik.

**Daftar.** Hanya habit yang terjadwal pada tab yang dipilih, ditambah habit yang sudah dicentang hari itu. Di tab "Kemarin" tombol + disembunyikan. Titik hijau di tab "Kemarin" tampil kalau ada habit terjadwal kemarin yang belum dicentang.

**Mengurutkan.** Geser ikon kategori ke atas atau ke bawah, di tab mana pun. Urutannya berlaku di semua layar dan ikut diekspor. Habit yang sedang tidak tampil tetap di posisinya. Pembaca layar memakai aksi semantik untuk memindahkan. Menahan ikon tidak membuka edit.

**Target.** Hanya teks keterangan. Tidak dihitung.

**Mengubah jadwal.** Berlaku mulai hari ini. Simpan sebagai baris baru di `habit_schedules`, atau timpa baris hari ini kalau sudah ada. Minimal satu hari harus dipilih.

**Mengarsipkan.** Isi `archived_on` dan simpan jadwal bernilai 0 mulai hari ini. Pengingat dibatalkan. Riwayat tetap dihitung di bulan-bulan sebelumnya.

**Memulihkan.** Kosongkan `archived_on` dan simpan jadwal mulai hari ini dengan nilai terakhir yang bukan 0, atau setiap hari kalau tidak ada. Pengingat dijadwalkan lagi. Masa arsip tidak memutus streak.

**Menghapus permanen.** Setelah konfirmasi, hapus habit beserta jadwal, catatan, dan pengingatnya.

## 5. Hitungan

### Persentase harian

- `dihitung` = habit yang terjadwal **atau** sudah dicentang pada tanggal itu.
- `persen` = selesai ÷ dihitung.
- Kalau `dihitung` = 0, hari itu tidak punya persentase dan tampil netral, bukan 0%.

### Warna kalender

| Tingkat | Rentang | Warna |
|---|---|---|
| 0 | 0% | `#29332D` |
| 1 | di atas 0% sampai 20% | `#2B4427` |
| 2 | di atas 20% sampai 40% | `#365C2D` |
| 3 | di atas 40% sampai 60% | `#457A37` |
| 4 | di atas 60%, di bawah 100% | `#6DB24E` |
| 5 | 100% | `#A9E584` |

Bandingkan dengan bilangan bulat (`selesai * 100 <= dihitung * 20`) supaya tidak salah karena pembulatan desimal.

### Per habit dalam sebulan

Tampilkan `selesai/terjadwal`, misalnya `22/24`. Penyebutnya memakai aturan `dihitung` di atas, sampai hari ini untuk bulan berjalan. Habit yang diarsipkan tetap muncul di bulan saat ia masih aktif.

### Streak

Untuk sebuah habit pada tanggal acuan:

1. Telusuri tanggal mundur dari tanggal acuan sampai jadwal pertama.
2. Lewati tanggal yang tidak terjadwal dan tidak dicentang.
3. Tanggal yang dicentang menambah 1.
4. Tanggal terjadwal yang belum dicentang menghentikan hitungan, **kecuali** tanggal itu hari ini, karena harinya belum selesai.

Satuannya "hari beruntun" kalau jadwal saat ini setiap hari, selain itu "kali beruntun". Kalau 0, tampilkan "belum ada runtunan". Pada tab "Kemarin", tanggal acuannya kemarin dan habit yang belum dicentang menampilkan "belum dicatat".

Api hijau tampil mulai streak 2, dan tingkatnya naik pada 4, 7, dan 30.

### Contoh uji

Semua contoh memakai hari ini = Kamis, 24 Desember 2026. "Belum" berarti terjadwal tapi tidak dicentang. Jadikan tes sebelum menulis implementasinya.

**Streak**

| Keadaan | Hasil |
|---|---|
| Setiap hari, dicentang 14–24 Des | 11 |
| Setiap hari, dicentang 20–23 Des, hari ini belum | 4 |
| Setiap hari, dicentang 21–22 Des, kemarin belum | 0 |
| Sama, lalu kemarin dicentang susulan | 3 |
| Sen, Rab, Jum, dicentang 18, 21, 23 Des, 16 belum | 3 |
| Sen, Rab, Jum, dicentang 18 dan 23 Des, 21 belum | 1 |
| Sen, Rab, Jum sampai 20 Des, setiap hari mulai 21 Des, dicentang 16, 18, 21–24 Des, 14 belum | 6 |
| Mulai 1 Des setiap hari, dicentang 1–10 Des, diarsipkan 11 Des, dipulihkan 23 Des, dicentang 23 Des | 11 |
| Dibuat hari ini, belum dicentang | 0 |
| Tanggal acuan kemarin: setiap hari, dicentang 21–23 Des, 20 belum | 3 |

**Persentase dan tingkat warna**

| Selesai | Dihitung | Persentase | Tingkat |
|---|---|---|---|
| 3 | 5 | 60% | 3 |
| 1 | 5 | 20% | 1 |
| 1 | 3 | 33% | 2 |
| 4 | 5 | 80% | 4 |
| 2 | 3 | 67% | 4 |
| 5 | 5 | 100% | 5 |
| 0 | 4 | 0% | 0 |
| 0 | 0 | tidak ada | netral |

**Dicentang di luar jadwal.** Hari Kamis ada 4 habit terjadwal dan 2 di antaranya selesai. Olahraga (Sen, Rab, Jum) juga dicentang, karena jadwalnya baru diubah setelah itu. Hasilnya 3 dari 5, tingkat 3.

## 6. Dashboard

- Sapaan: 04–10 pagi, 11–14 siang, 15–17 sore, 18–03 malam.
- **Baris kemarin:** "1 habit kemarin belum dicatat", tampil hanya kalau jumlahnya lebih dari 0. Diketuk membuka Habit pada tab "Kemarin". Tombol × menyembunyikannya untuk tanggal itu saja.
- **Kartu gunung:** posisi matahari di lengkungan mengikuti persentase hari ini. Tulisan bawahnya `selesai:dihitung habit selesai`. Kalau tidak ada habit terjadwal, tampilkan "Tidak ada jadwal hari ini". Kalau belum punya habit, pakai tampilan kosong.
- **Tidur:** catatan dengan tanggal bangun hari ini. Lengkungan = durasi ÷ 8 jam, paling banyak penuh. Kalau kosong, tampilkan "Catat".
- **Jurnal:** membuka Tulis jurnal. Kalau jurnal hari ini sudah ada, teksnya menjadi "Lihat jurnal hari ini" dan membuka Baca jurnal.
- **Kalender, tingkat kebahagiaan, per habit:** mengikuti bulan yang dipilih. Panah mundur berhenti di bulan data pertama, panah maju berhenti di bulan ini.
- **Tingkat kebahagiaan:** diambil dari `mood` jurnal. Hari tanpa mood tidak diberi titik.

## 7. Jurnal

- Satu jurnal per tanggal.
- Mood, judul, dan isi boleh kosong, tetapi minimal salah satunya terisi supaya bisa disimpan.
- Pemilih tanggal menampilkan 8 hari. Titik kuning menandai tanggal yang sudah ada jurnalnya, dan mengetuknya membuka jurnal itu.
- Kalau `created_on` lebih baru dari `date`, tampilkan "ditulis 21 Des" di daftar dan saat menulis.
- Tulisan yang belum disimpan tidak boleh hilang saat aplikasi ditutup. Saat menutup layar dengan perubahan yang belum disimpan, minta konfirmasi.
- Pencarian mencocokkan judul dan isi, tanpa membedakan huruf besar dan kecil.
- Baca jurnal menampilkan hasil habit dan durasi tidur tanggal itu, serta tombol ke jurnal sebelumnya dan berikutnya.

## 8. Tidur

- Satu catatan per tanggal bangun. Tidur siang tidak dicatat.
- `durasi = (bangun - tidur + 1440) % 1440`.
- Mengubah jam per 5 menit dengan menggeser pegangan bulan (mulai tidur) dan matahari (bangun) di lingkaran. Mengetuk jam membuka pemilih waktu. Tombol − dan + di file desain tidak dipakai.
- Grafik punya rentang 3, 7, dan 30 hari. Malam tanpa catatan dibiarkan kosong dan tidak ikut rata-rata.
- Sumbu grafik minimal 22.00 sampai 08.00, lalu melebar per 2 jam kalau ada tidur di luar rentang itu.
- Rata-rata jam melewati tengah malam, jadi hitung sebagai menit sejak pukul 12.00 siang: `mulai = (tidur - 720 + 1440) % 1440`, `selesai = mulai + durasi`. Rata-ratakan keduanya, lalu ubah kembali ke jam.

Contoh rata-rata: 23.40–06.10, 00.20–07.20, 00.10–08.00, 23.00–06.00, 23.30–05.50, 22.50–06.20, 23.10–06.25 menghasilkan durasi 7j 04m, mulai 23.31, bangun 06.35.

## 9. Pengaturan dan backup

- Nama panggilan paling panjang 20 huruf. Kalau dikosongkan, kembali ke nama sebelumnya.
- Mode terang tampil nonaktif dengan tulisan "Segera hadir".
- **Ekspor:** setelah peringatan privasi, simpan `prokopa-2026-12-24.json` ke lokasi pilihan pengguna.

```json
{
  "app": "prokopa",
  "formatVersion": 1,
  "exportedAt": "2026-12-24T07:30:00+07:00",
  "data": { "habits": [], "habitSchedules": [], "habitEntries": [], "journals": [], "sleeps": [], "settings": {} }
}
```

- **Impor:** baca file, periksa `app`, `formatVersion`, tipe, batas nilai, dan rujukan antartabel. Simpan salinan data lama di folder aplikasi, ganti data dalam satu transaksi, lalu jadwalkan ulang pengingat. File yang tidak dikenal atau versinya lebih baru ditolak dengan pesan yang jelas.
- Matikan backup otomatis Android (`allowBackup="false"` dan aturan ekstraksi data) supaya jurnal tidak ikut terunggah ke akun Google.

## 10. Pengingat

- Hanya per habit, pada hari yang terjadwal, dengan jam yang dipilih per 15 menit.
- Mengetuk jamnya membuka pemilih waktu, hasilnya dibulatkan ke 15 menit.
- Pengingat tetap muncul walau habitnya sudah dicentang hari itu.
- Izin juga diminta setelah impor kalau isinya punya pengingat aktif.
- Izin notifikasi diminta saat pengingat pertama dinyalakan. Kalau ditolak, sakelar kembali mati dan muncul penjelasan singkat.
- Jadwal inexact, jadi bisa terlambat beberapa menit. Tidak perlu izin alarm tepat waktu.
- Isi: nama habit saja, misalnya "Waktunya Meditasi pagi".
- Jadwalkan ulang setelah HP dinyalakan ulang, zona waktu berubah, habit diedit, diarsipkan, dipulihkan, dihapus, atau setelah impor.

### Layar Mulai

Tampil hanya di HP yang belum punya data apa pun dan belum melewatinya. Nama boleh dikosongkan. "Buat habit pertama" membuka Habit baru, "Nanti saja" membuka Dashboard.

## 11. Belum dikerjakan di v1

Mode terang, hari cadangan, sinkronisasi cloud, kunci PIN atau sidik jari, target yang dihitung, tidur siang, iOS, dan menghapus jurnal. Jangan membuat kerangka untuk fitur-fitur ini.

## 12. Tahap pengerjaan

| Tahap | Isi | Selesai kalau |
|---|---|---|
| 1. Fondasi | Proyek Flutter, tema, font, navbar, empat tab kosong | Bisa dibuka di HP dan pindah tab |
| 2. Hitungan dan data | `domain/`, tabel Drift, repository | Semua contoh di bagian 5 dan 8 lulus tes |
| 3. Habit | Daftar, centang, Kemarin, buat, edit, arsip, hapus | Centang bertahan setelah aplikasi ditutup |
| 4. Dashboard | Semua kartu, kalender, grafik | Angkanya cocok dengan halaman Habit |
| 5. Jurnal | Daftar, cari, baca, tulis, susulan | Draf tidak hilang saat aplikasi ditutup |
| 6. Tidur | Catat, grafik, rata-rata | Tidur lewat tengah malam tampil benar |
| 7. Pengaturan dan backup | Nama, arsip, ekspor, impor | Ekspor lalu impor menghasilkan data yang sama |
| 8. Pengingat dan layar awal | Notifikasi, Mulai, kondisi kosong | Pengingat tetap ada setelah HP dinyalakan ulang |
| 9. Rilis GitHub | README, ikon, tangkapan layar berisi data contoh, APK di GitHub Releases | APK rilis bisa dipasang di HP |

Sebelum tahap 9, simpan cadangan keystore di tempat aman di luar repo. Tanpa keystore yang sama, versi baru tidak bisa dipasang di atas versi lama.
