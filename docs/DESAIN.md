# Desain Prokopa

Frame acuan 390 × 844. Satu piksel CSS sama dengan satu piksel logis Flutter. Layar harus tetap rapi pada lebar 360 sampai 430 dan pada ukuran teks sistem yang lebih besar.

## Cara membaca `design/sumber/`

File `.dc.html` adalah format desain, bukan halaman web biasa. Baca sebagai referensi nilai, jangan dijalankan atau dijadikan WebView.

- Gaya ditulis langsung di atribut `style`.
- `{{ nama }}` berasal dari `renderVals()` di bagian bawah file.
- `<sc-for>` adalah perulangan, `<sc-if>` adalah kondisi, `<dc-import>` memuat file lain.
- Nama, tanggal, dan angka di dalamnya hanya contoh. Hitungan resmi ada di `SPEC.md`.
- Ikon ditulis sebagai path SVG 24 × 24 dengan garis 1,7. Path matahari, gunung, dan jalan ada di `Main.dc.html`.

## Warna

| Peran | Nilai |
|---|---|
| Latar, atas ke bawah | `#1D2420`, `#111613` di 46%, `#0C100E` |
| Kartu | `#1C231F` |
| Isi di dalam kartu | `#29332D` |
| Lembar bawah | `#29332D` |
| Tombol bulat kecil | `#2A332D` |
| Kolom isian di dalam kartu | `#111613` |
| Garis kartu | putih 8% |
| Garis tombol | putih 14% |
| Teks utama | `#F2F4EF` |
| Teks kedua | `#B7C0B7` |
| Teks redup | `#A9B3AA` |
| Tab terpilih | `#4B5A50` |
| Bahaya | `#C94438`, lingkaran ikon `#4A2521`, ikon `#FFB4A8` |

Tiap fitur punya satu warna:

| Fitur | Tombol utama | Teks di atasnya | Lingkaran ikon | Ikon |
|---|---|---|---|---|
| Habit | `#65A848` | `#0C100E` | `#2F4A27` | `#B9E59B` |
| Jurnal | `#E9B44C` | `#1A1408` | `#40331B` | `#F7DDA6` |
| Tidur | `#8DB4E2` | `#0F1A27` | `#22354A` | `#B4D0F0` |

Pilihan aktif: habit `#36552B` dengan garis `#7DBB5C`, tidur `#2D4865` dengan garis `#8DB4E2`. Bar habit `#6DB24E`. Sakelar menyala `#5C9A41`, mati `#59645C`.

## Teks

Font Red Hat Display, bobot 400, 500, 600, dan 700.

| Pemakaian | Ukuran / tinggi baris | Bobot |
|---|---|---|
| Nama aplikasi di layar Mulai | 40 / 46 | 700 |
| Angka besar | 30 / 36 | 700 |
| Judul halaman tab | 26 / 32 | 700 |
| Judul lembar, sapaan, judul layar | 20 / 25 | 600–700 |
| Isi jurnal | 17 / 27 | 400 |
| Judul baris, tombol | 16 / 20 | 600–700 |
| Label | 14 / 18 | 600 |
| Keterangan | 13 / 18 | 400 |
| Label grafik | 12 / 16 | 400 |

## Ukuran

- Tepi layar 20. Jarak antarkartu 14. Isi kartu 16.
- Radius: kartu besar 24, kartu daftar 22, kolom isian 18, lembar bawah 32, tombol setengah tingginya.
- Baris daftar 76. Tombol utama 60. Tombol di lembar 56. Tombol + melayang 64, 28 dari kanan dan 112 dari bawah.
- Navbar tinggi 72, 28 dari kiri dan kanan, 24 dari bawah, latar `#262E29` 90% dengan blur. Tambahkan jarak aman bawah sistem.
- Bilah status Android tidak digambar di desain. Pakai `SafeArea`, bukan jarak tetap 40.

## Perilaku

- Konten bergeser di belakang navbar dan memudar ke warna latar.
- Tahan pada baris habit: warna `#34453A` mengisi dari kiri selama 500 ms.
- Lembar bawah muncul di atas lapisan gelap `rgba(6,9,7,.68)`.
- Animasi singkat, 200 sampai 300 ms. Kalau pengguna mengurangi animasi, langsung tampil di posisi akhir.
