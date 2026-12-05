# Panduan Urutan Pengerjaan & Upload GitHub Per Tahap

Dokumen ini berisi urutan langkah demi langkah untuk mengerjakan tugas **Tabel Data Mahasiswa Prodi (NIM, Nama, Prodi, Fakultas, Angkatan, Gambar URL)** dan **Aplikasi Flutter 2 Menu (Inventaris & Data Mahasiswa)**, sekaligus perintah **Git & GitHub** di setiap tahap.

---

## 1. Struktur File yang Sudah Disiapkan

- **Database**: `backend/database.sql` (tabel `barang` dan `mahasiswa` di database `praktikum_mobile`).
- **Backend PHP Mahasiswa**:
  - File aktif: `backend/mahasiswa.php`
  - File bertahap: `backend/tahap/Tahap_1_mahasiswa.php` s.d. `Tahap_5_mahasiswa.php`
- **Backend PHP Inventaris (bawaan dosen)**:
  - File aktif: `backend/barang.php` dan `backend/config.php`
  - File bertahap: `backend/tahap/Tahap_1_barang.php` s.d. `Tahap_5_barang.php`
- **Project Flutter**: `kampus_flutter/`
  - File aplikasi aktif: `kampus_flutter/lib/main.dart`
  - File referensi & tahap (di dalam `kampus_flutter/referensi/` agar dikenali Flutter SDK tanpa error merah):
    - `kampus_flutter/referensi/main_gabungan_final.dart`
    - `kampus_flutter/referensi/tahap_gabungan/Tahap_1_main.dart` s.d. `Tahap_6_main.dart`
    - `kampus_flutter/referensi/main_final.dart` dan `kampus_flutter/referensi/tahap/` (referensi dosen)

---

## 2. Persiapan Awal (Sekali Saja)

1. **Nyalakan MySQL** di Laragon.
2. **Import database**: buka phpMyAdmin / HeidiSQL lalu jalankan `backend/database.sql` agar database `praktikum_mobile` memiliki tabel `barang` dan `mahasiswa`.
3. **Jalankan Backend PHP** di terminal (dari folder `backend/`):
   ```powershell
   cd d:\laragon\www\praktikum_mobile\backend
   php -S 127.0.0.1:8000
   ```
   Biarkan terminal ini tetap menyala. Cek di browser:
   - `http://127.0.0.1:8000/barang.php`
   - `http://127.0.0.1:8000/mahasiswa.php`
4. **Jalankan Flutter Web** (project `kampus_flutter` sudah disiapkan dengan package `http`):
   ```powershell
   cd d:\laragon\www\praktikum_mobile\kampus_flutter
   flutter run -d chrome --web-port=3000
   ```
   *(Wajib `--web-port=3000` agar sesuai aturan CORS pada PHP.)*

---

## 3. Urutan Tahap Backend + Upload GitHub

> **Catatan Git awal:** Folder ini sudah terhubung ke `origin` (`https://github.com/arifder/rest-api-php.git`). Jika Anda ingin merapikan struktur folder `backend/` dan referensi dosen terlebih dahulu sebelum mulai tahap mahasiswa, lakukan commit awal struktur:
> ```powershell
> cd d:\laragon\www\praktikum_mobile
> git add README_MULAI_DISINI.md backend/config.php backend/database.sql backend/barang.php backend/README.md backend/tahap/Tahap_*_barang.php kampus_flutter/referensi/README.md kampus_flutter/referensi/main_final.dart kampus_flutter/referensi/tahap/
> git add -u
> git commit -m "Merapikan struktur backend dan referensi flutter dari dosen + database.sql"
> git push origin main
> ```

Setelah itu, kerjakan & upload **Backend Mahasiswa** per tahap dengan menyalin isi `backend/tahap/Tahap_N_mahasiswa.php` ke `backend/mahasiswa.php`:

### Backend Tahap 1 — GET Daftar & Detail Mahasiswa
1. Salin isi `backend/tahap/Tahap_1_mahasiswa.php` ke `backend/mahasiswa.php`.
2. Uji di browser: `http://127.0.0.1:8000/mahasiswa.php` dan `http://127.0.0.1:8000/mahasiswa.php?id=1`.
3. Upload ke GitHub:
   ```powershell
   git add backend/mahasiswa.php backend/tahap/Tahap_1_mahasiswa.php
   git commit -m "Backend Mahasiswa Tahap 1: Endpoint GET"
   git push origin main
   ```

### Backend Tahap 2 — POST (Tambah Mahasiswa)
1. Salin isi `backend/tahap/Tahap_2_mahasiswa.php` ke `backend/mahasiswa.php`.
2. Upload ke GitHub:
   ```powershell
   git add backend/mahasiswa.php backend/tahap/Tahap_2_mahasiswa.php
   git commit -m "Backend Mahasiswa Tahap 2: Endpoint POST"
   git push origin main
   ```

### Backend Tahap 3 — PUT (Edit Seluruh Data Mahasiswa)
1. Salin isi `backend/tahap/Tahap_3_mahasiswa.php` ke `backend/mahasiswa.php`.
2. Upload ke GitHub:
   ```powershell
   git add backend/mahasiswa.php backend/tahap/Tahap_3_mahasiswa.php
   git commit -m "Backend Mahasiswa Tahap 3: Endpoint PUT"
   git push origin main
   ```

### Backend Tahap 4 — PATCH (Ubah Sebagian Atribut Mahasiswa)
1. Salin isi `backend/tahap/Tahap_4_mahasiswa.php` ke `backend/mahasiswa.php`.
2. Upload ke GitHub:
   ```powershell
   git add backend/mahasiswa.php backend/tahap/Tahap_4_mahasiswa.php
   git commit -m "Backend Mahasiswa Tahap 4: Endpoint PATCH"
   git push origin main
   ```

### Backend Tahap 5 — DELETE (Hapus Mahasiswa - Final)
1. Salin isi `backend/tahap/Tahap_5_mahasiswa.php` ke `backend/mahasiswa.php`.
2. Upload ke GitHub:
   ```powershell
   git add backend/mahasiswa.php backend/tahap/Tahap_5_mahasiswa.php
   git commit -m "Backend Mahasiswa Tahap 5: Endpoint DELETE (Final)"
   git push origin main
   ```

---

## 4. Urutan Tahap Flutter (2 Menu: Inventaris & Data Mahasiswa) + Upload GitHub

Pastikan `php -S 127.0.0.1:8000` tetap berjalan di folder `backend/`. Di setiap tahap, salin isi file `kampus_flutter/referensi/tahap_gabungan/Tahap_N_main.dart` ke `kampus_flutter/lib/main.dart`, jalankan/hot-restart di Chrome, lalu upload ke GitHub.

### Flutter Tahap 1 — Kerangka 2 Menu & Model Data (JSON Lokal + Foto URL)
- Fitur: Navigasi 2 menu (**Inventaris** dan **Data Mahasiswa** via menu bawah & tombol link di AppBar) + menampilkan foto mahasiswa dari URL menggunakan data JSON lokal.
1. `kampus_flutter/lib/main.dart` sudah berisi kode Tahap 1 (`kampus_flutter/referensi/tahap_gabungan/Tahap_1_main.dart`).
2. Jalankan `flutter run -d chrome --web-port=3000` di folder `kampus_flutter`.
3. Upload ke GitHub:
   ```powershell
   git add kampus_flutter
   git commit -m "Flutter Tahap 1: Kerangka 2 menu Inventaris & Mahasiswa + foto URL lokal"
   git push origin main
   ```

### Flutter Tahap 2 — GET Data dari API PHP (`barang.php` & `mahasiswa.php`)
- Fitur: Mengambil daftar Inventaris dan Data Mahasiswa langsung dari MySQL via API PHP.
1. Salin `kampus_flutter/referensi/tahap_gabungan/Tahap_2_main.dart` ke `kampus_flutter/lib/main.dart`, tekan `R` (Hot Restart).
2. Upload ke GitHub:
   ```powershell
   git add kampus_flutter/lib/main.dart kampus_flutter/referensi/tahap_gabungan/Tahap_2_main.dart
   git commit -m "Flutter Tahap 2: Integrasi GET API Inventaris dan Mahasiswa"
   git push origin main
   ```

### Flutter Tahap 3 — POST (Tambah Data + Input URL Foto & Live Preview)
- Fitur: Tombol `+` untuk menambah Inventaris dan menambah Mahasiswa (NIM, Nama, Prodi, Fakultas, Angkatan, dan input URL Foto dengan preview gambar langsung).
1. Salin `kampus_flutter/referensi/tahap_gabungan/Tahap_3_main.dart` ke `kampus_flutter/lib/main.dart`, tekan `R`.
2. Upload ke GitHub:
   ```powershell
   git add kampus_flutter/lib/main.dart kampus_flutter/referensi/tahap_gabungan/Tahap_3_main.dart
   git commit -m "Flutter Tahap 3: Fitur POST tambah data dan input URL foto"
   git push origin main
   ```

### Flutter Tahap 4 — PUT (Edit Data Inventaris & Mahasiswa)
- Fitur: Tombol Edit (ikon pensil) untuk memperbarui data Barang maupun Mahasiswa termasuk URL fotonya.
1. Salin `kampus_flutter/referensi/tahap_gabungan/Tahap_4_main.dart` ke `kampus_flutter/lib/main.dart`, tekan `R`.
2. Upload ke GitHub:
   ```powershell
   git add kampus_flutter/lib/main.dart kampus_flutter/referensi/tahap_gabungan/Tahap_4_main.dart
   git commit -m "Flutter Tahap 4: Fitur PUT edit data Inventaris dan Mahasiswa"
   git push origin main
   ```

### Flutter Tahap 5 — PATCH (Update Cepat Stok & Angkatan)
- Fitur: Tombol `+` cepat pada baris item (`+1 Stok` pada Inventaris, `+1 Angkatan` pada Mahasiswa) menggunakan HTTP PATCH.
1. Salin `kampus_flutter/referensi/tahap_gabungan/Tahap_5_main.dart` ke `kampus_flutter/lib/main.dart`, tekan `R`.
2. Upload ke GitHub:
   ```powershell
   git add kampus_flutter/lib/main.dart kampus_flutter/referensi/tahap_gabungan/Tahap_5_main.dart
   git commit -m "Flutter Tahap 5: Fitur PATCH update cepat stok dan angkatan"
   git push origin main
   ```

### Flutter Tahap 6 — DELETE & Detail Mahasiswa (Final)
- Fitur: Konfirmasi hapus data (HTTP DELETE) dan popup detail mahasiswa (menampilkan foto besar dari URL beserta NIM, Prodi, Fakultas, Angkatan).
1. Salin `kampus_flutter/referensi/tahap_gabungan/Tahap_6_main.dart` (atau `kampus_flutter/referensi/main_gabungan_final.dart`) ke `kampus_flutter/lib/main.dart`, tekan `R`.
2. Upload ke GitHub:
   ```powershell
   git add kampus_flutter/lib/main.dart kampus_flutter/referensi/tahap_gabungan/Tahap_6_main.dart kampus_flutter/referensi/main_gabungan_final.dart PANDUAN_URUTAN_DAN_GITHUB.md
   git commit -m "Flutter Tahap 6: Fitur DELETE, detail mahasiswa, dan aplikasi final"
   git push origin main
   ```
