# Buku Panduan Penggunaan (Manual Book) – ProjectMatch AI
## Platform Link-and-Match Talenta Kampus Berbasis Analisis GitHub & Semantic AI (Web & Mobile)

> **Dokumen Kemitraan & Panduan Pengguna**  
> Disusun dengan struktur standar dokumentasi sistem GEMASTIK yang mudah dipahami oleh **Mitra Industri**, **Mahasiswa**, dan **Pengelola Sistem**, dilengkapi tangkapan layar asli beserta penanda bernomor.

---

## 1. Halaman Sampul (Identitas Dokumen & Tim)

| Informasi | Detail |
|---|---|
| **Judul Dokumen** | Buku Panduan Penggunaan (Manual Book) – **ProjectMatch AI** |
| **Tujuan Dokumen** | Panduan Operasional & Pengenalan Sistem untuk **Mitra Industri / Kerja Sama** |
| **Platform** | Website Portal (Next.js + FastAPI) & Aplikasi Mobile Android (Flutter) |
| **Asal Perguruan Tinggi** | **Universitas Sebelas Maret (UNS)** — D3 Teknik Informatika PSDKU Madiun |
| **Tahun Rilis** | 2026 |

### Identitas Tim Pengembang
| No | Nama Lengkap | NIM | Peran |
|---|---|---|---|
| 1 | Abdullah Abil | V3925001 | Pengembang Sistem & Integrasi |
| 2 | *[Lengkapi Nama Anggota]* | *[NIM]* | *[Peran Tim]* |

---

## 2. Daftar Isi & Gambaran Umum Aplikasi

### Daftar Isi
1. [Halaman Sampul (Identitas Dokumen & Tim)](#1-halaman-sampul-identitas-dokumen--tim)
2. [Daftar Isi & Gambaran Umum Aplikasi](#2-daftar-isi--gambaran-umum-aplikasi)
3. [Spesifikasi & Kebutuhan Sistem (System Requirements)](#3-spesifikasi--kebutuhan-sistem-system-requirements)
4. [Panduan Instalasi & Konfigurasi](#4-panduan-instalasi--konfigurasi)
5. [Panduan Penggunaan Fitur (User Guide)](#5-panduan-penggunaan-fitur-user-guide)
   - [5.1 Halaman Utama (Landing Page)](#51-halaman-utama-landing-page)
   - [5.2 Registrasi Akun Mahasiswa Baru](#52-registrasi-akun-mahasiswa-baru)
   - [5.3 Masuk (Login) ke Akun](#53-masuk-login-ke-akun)
   - [5.4 Dasbor Mahasiswa & Radar Kompetensi 5 Dimensi](#54-dasbor-mahasiswa--radar-kompetensi-5-dimensi)
   - [5.5 Penautan & Sinkronisasi Portofolio GitHub](#55-penautan--sinkronisasi-portofolio-github)
   - [5.6 Eksplorasi, Bookmark, & Melamar Lowongan Riil](#56-eksplorasi-bookmark--melamar-lowongan-riil)
   - [5.7 Dasbor Admin: Monitoring & Statistik Agregasi](#57-dasbor-admin-monitoring--statistik-agregasi)
   - [5.8 Dasbor Admin: Manajemen Akun & Reset Kata Sandi](#58-dasbor-admin-manajemen-akun--reset-kata-sandi)
   - [5.9 Panduan Penggunaan Aplikasi Mobile (Android / Flutter)](#59-panduan-penggunaan-aplikasi-mobile-android--flutter)
6. [Penanganan Masalah (Troubleshooting) & Kontak Bantuan](#6-penanganan-masalah-troubleshooting--kontak-bantuan)

### Deskripsi Singkat & Nilai Kerja Sama untuk Mitra
**ProjectMatch AI** adalah platform pencocokan proyek dan lowongan kerja (*Freelance* & *Part-Time*) berbasis kecerdasan buatan (*Semantic AI Matching*) yang menghubungkan **talenta mahasiswa teknologi** dengan **mitra industri**.

**Keunggulan Utama untuk Mitra Industri:**
- **Bukti Keahlian Nyata, Bukan Sekadar CV**: AI membaca langsung repositori kode publik GitHub mahasiswa (bahasa pemrograman, struktur proyek, dan riwayat kontribusi) lalu memetakannya ke **Radar Kompetensi 5 Dimensi** (*AI & ML, Frontend, Backend, Database, Software Architecture*).
- **Skor Kecocokan Objektif (`% Match`)**: Setiap lowongan/proyek mitra dihitung tingkat kecocokannya secara matematis menggunakan *Sentence Transformer Embedding (384 dimensi)* sehingga proses penyaringan kandidat jauh lebih cepat dan akurat.
- **Akses Multi-Platform (Web & Mobile)**: Tersedia dalam bentuk **Website** (untuk Mahasiswa & Admin Pengelola) serta **Aplikasi Mobile Android** (khusus Mahasiswa dengan notifikasi real-time).

---

## 3. Spesifikasi & Kebutuhan Sistem (System Requirements)

### A. Perangkat Keras (Hardware) Minimum
| Platform | Prosesor (CPU) | RAM | Penyimpanan Kosong | Koneksi |
|---|---|---|---|---|
| **Website (PC / Laptop)** | Dual-Core 1.8 GHz (Intel/AMD/Apple Silicon) | Minimal 4 GB (disarankan 8 GB) | 500 MB | Internet stabil |
| **Aplikasi Mobile (Android)** | Quad-Core ARM64 / Snapdragon / MediaTek | Minimal 3 GB (disarankan 4 GB) | 150 MB untuk APK & cache | Wi-Fi / Data Seluler |

### B. Perangkat Lunak (Software)
- **Akses Website**: Windows 10/11, macOS, atau Linux dengan browser modern (**Google Chrome**, **Microsoft Edge**, **Mozilla Firefox**, atau **Safari** versi terbaru).
- **Akses Aplikasi Mobile**: Sistem operasi **Android 8.0 (Oreo) atau lebih baru** (direkomendasikan Android 12–16).
- **Server & Engine Sistem** *(dikelola oleh tim pengembang)*: Python 3.11+ (FastAPI + Uvicorn), Next.js 16, Flutter 3.x, serta layanan AI Groq Cloud & HuggingFace Sentence Transformers.

---

## 4. Panduan Instalasi & Konfigurasi

### 4.1 Aplikasi Berbasis Web
1. **Alamat Akses (URL)**:
   - Portal Website Utama: `http://localhost:3000` *(atau domain produksi mitra yang disediakan tim)*
   - Dokumentasi API Backend: `http://localhost:8000/api/v1/docs`
2. **Akses Akun & Peran (Role)**:
   - **Mahasiswa / Talenta**: Dapat mendaftar langsung melalui halaman **Daftar Akun** menggunakan NIM dan Username GitHub publik.
   - **Administrator Pengelola**: Menggunakan akun khusus pengelola (`admin@projectmatch.id`) yang bersifat **paten (terkunci)** untuk memantau statistik lowongan dan mengelola akun pengguna. *(Untuk pengujian oleh mitra, silakan hubungi tim pengembang untuk mendapatkan kredensial uji coba sementara.)*

### 4.2 Aplikasi Mobile Android (APK)
1. **Unduh & Instal APK**:
   - Salin file `app-release.apk` (atau `app-debug.apk`) ke HP Android Anda, lalu ketuk file tersebut.
   - Jika muncul peringatan keamanan Android, pilih **Pengaturan → Izinkan dari sumber ini** (*Allow from this source*), lalu ketuk **Instal**.
2. **Izin Akses (Permissions)**:
   - Aplikasi hanya memerlukan izin **Akses Internet** (`INTERNET`) untuk mengambil data lowongan, profil GitHub, dan membuka tautan lamaran ke browser.
3. **Konfigurasi Server (Untuk Pengujian Lokal)**:
   - Ketuk ikon **Pengaturan Server** di pojok kanan atas layar Login (atau di menu **Profil → Pengaturan Server**).
   - Pilih salah satu preset sesuai kondisi perangkat Anda:

| Kondisi Koneksi | Preset di Aplikasi | Alamat Server URL |
|---|---|---|
| **HP & Laptop satu Wi-Fi / Hotspot** | **Wi-Fi / Hotspot Laptop** | `http://10.111.10.56:8000` *(sesuaikan IP laptop aktif)* |
| **HP tersambung Kabel USB ke Laptop** | **USB (`adb reverse`) / Localhost** | `http://127.0.0.1:8000` |
| **Android Emulator di Laptop** | **Android Emulator** | `http://10.0.2.2:8000` |

   - Ketuk tombol **Cek Koneksi** untuk memastikan muncul pesan server aktif, lalu ketuk **Simpan**.

---

## 5. Panduan Penggunaan Fitur (User Guide)

### 5.1 Halaman Utama (Landing Page)

![Halaman Utama ProjectMatch AI](./screenshots/annotated/web_01_landing.png)

**Penjelasan Penanda pada Gambar:**
- **Kotak `[1]` — Tombol `Try it now`**: Mengarahkan pengunjung langsung ke halaman Masuk / Daftar akun.
- **Kotak `[2]` — Tombol `Sign In` & `Get Started`**: Pintasan di menu atas untuk masuk atau membuat akun baru (di sampingnya terdapat tombol ganti tema Terang / Gelap / Redup).
- **Kotak `[3]` — Kartu Simulasi AI Match Convergence**: Memperlihatkan contoh hasil kecocokan skill kandidat terhadap proyek mitra secara instan.
- **Kotak `[4]` — Pilihan Skill Interaktif**: Pengunjung atau mitra dapat mengklik/menggeser tag skill untuk melihat simulasi pencocokan sebelum login.

---

### 5.2 Registrasi Akun Mahasiswa Baru

![Halaman Registrasi Mahasiswa](./screenshots/annotated/web_03_register.png)

**Langkah-langkah Mendaftar:**
1. **Kotak `[1]` — Identitas & Portofolio GitHub**: Isi **Nama Lengkap**, **NIM**, dan **Username GitHub Publik** (cukup tulis username saja tanpa `https://github.com/`).
   > ⚠️ **Aturan Penting:** Sistem menerapkan kebijakan **1 Akun = 1 GitHub Permanen** untuk menjaga keaslian portofolio kandidat.
2. **Kotak `[2]` — Email & Kata Sandi Aman**: Isi alamat email aktif, buat kata sandi minimal 6 karakter, dan ulangi pada kolom **Konfirmasi Kata Sandi**. Gunakan **ikon mata** untuk mengecek ketikan sandi.
3. **Kotak `[3]` — Tombol `Daftar Akun Mahasiswa`**: Klik tombol ini untuk menyelesaikan pendaftaran dan langsung masuk ke Dasbor Mahasiswa.

---

### 5.3 Masuk (Login) ke Akun

![Halaman Login ProjectMatch AI](./screenshots/annotated/web_02_login.png)

**Langkah-langkah Login:**
1. **Kotak `[1]` — Kolom Email & Kata Sandi**: Masukkan email terdaftar dan kata sandi Anda (klik ikon mata jika ingin memastikan tidak ada salah ketik).
2. **Kotak `[2]` — Tombol `Masuk ke Akun`**: Klik untuk masuk. Sistem otomatis mengarahkan akun **Mahasiswa** ke Portal Mahasiswa dan akun **Admin** ke Panel Super Admin.
3. **Kotak `[3]` — Tautan `Daftar akun di sini`**: Klik jika Anda belum memiliki akun mahasiswa.

---

### 5.4 Dasbor Mahasiswa & Radar Kompetensi 5 Dimensi

![Dasbor Mahasiswa dan Radar 5D](./screenshots/annotated/web_04_student_overview.png)

**Penjelasan Penanda pada Gambar:**
- **Kotak `[1]` — Menu Navigasi Kiri**: Berisi 4 menu utama mahasiswa: *Ringkasan & Radar*, *Tautkan Akun GitHub*, *Eksplorasi Lowongan*, dan *Lowongan Tersimpan*.
- **Kotak `[2]` — Tombol Pintasan Cepat**: Klik **Kelola Akun GitHub** untuk memperbarui data portofolio, atau **Jelajahi Lowongan →** untuk langsung mencari pekerjaan.
- **Kotak `[3]` — Radar Chart Kompetensi 5 Dimensi**: Visualisasi kekuatan teknis kandidat pada 5 bidang (*AI & ML*, *Frontend*, *Backend*, *Database*, *Architecture*).
- **Kotak `[4]` — Drill-Down Skor Kategori Skill**: Menampilkan nilai persentase detail di tiap bidang agar mahasiswa dan mitra mudah membaca spesialisasi kandidat.

---

### 5.5 Penautan & Sinkronisasi Portofolio GitHub

![Sinkronisasi Portofolio GitHub](./screenshots/annotated/web_06_student_github.png)

**Penjelasan Penanda pada Gambar:**
- **Kotak `[1]` — Status GitHub Terikat & Tombol Sinkronisasi**: Menampilkan username GitHub yang terikat permanen (`1 AKUN = 1 GITHUB`). Klik **Sinkronkan Ulang Portofolio** setiap kali Anda menambah proyek baru di GitHub agar skor AI diperbarui.
- **Kotak `[2]` — Breakdown Bahasa Pemrograman**: Menampilkan persentase bahasa pemrograman yang paling sering digunakan kandidat pada repositorinya.
- **Kotak `[3]` — Repositori Publik Teratas**: Daftar proyek nyata dari GitHub mahasiswa beserta bahasa utamanya.

---

### 5.6 Eksplorasi, Bookmark, & Melamar Lowongan Riil

![Eksplorasi Lowongan Kerja](./screenshots/annotated/web_05_student_jobs.png)

**Penjelasan Penanda pada Gambar:**
- **Kotak `[1]` — Pencarian & Filter Multi-Platform**: Cari posisi/teknologi, saring berdasarkan platform resmi (**LinkedIn**, **Freelancer.com**, **Kalibrr**, **Remotive**), saring tipe (**Freelance** / **Part-Time**), atau klik ikon segarkan untuk menarik lowongan terbaru.
- **Kotak `[2]` — Badge Persentase Kecocokan (`% Match`)**: Menunjukkan tingkat kecocokan portofolio mahasiswa dengan kebutuhan lowongan tersebut.
- **Kotak `[3]` — Tombol Simpan (`Bookmark`) & Tombol `Lamar`**: Klik ikon pita untuk menyimpan lowongan ke menu **Lowongan Tersimpan**, atau klik tombol ungu **Lamar** untuk **langsung membuka halaman asli lowongan** di platform resminya.

---

### 5.7 Dasbor Admin: Monitoring & Statistik Agregasi

![Dasbor Statistik Admin](./screenshots/annotated/web_07_admin_overview.png)

**Penjelasan Penanda pada Gambar:**
- **Kotak `[1]` — Tombol `Sinkronkan Job Feed`**: Memicu penarikan data lowongan terbaru dari seluruh platform eksternal ke database sistem.
- **Kotak `[2]` — Kartu Ringkasan Statistik**: Menampilkan total mahasiswa terdaftar, total lowongan terbuka (`Open`), jumlah pencocokan AI yang telah dihitung, dan total bookmark mahasiswa.
- **Kotak `[3]` — Sebaran Platform & Tipe Pekerjaan**: Grafik jumlah lowongan aktif per platform (*LinkedIn*, *Freelancer.com*, *Kalibrr*, *Remotive*) serta perbandingan *Freelance* vs *Part-Time*.

---

### 5.8 Dasbor Admin: Manajemen Akun & Reset Kata Sandi

![Manajemen Akun Admin](./screenshots/annotated/web_08_admin_users.png)

**Penjelasan Penanda pada Gambar:**
- **Kotak `[1]` — Pengaturan Role Pengguna**: Mengubah peran akun pengguna biasa (*Mahasiswa* / *Admin*).
- **Kotak `[2]` — Tombol Aksi (`Reset Sandi`, `Nonaktifkan`, `Hapus`)**: Admin dapat membantu mahasiswa yang lupa kata sandi lewat **Reset Sandi**, membekukan akun sementara lewat **Nonaktifkan**, atau menghapus akun non-paten lewat **Hapus**.
- **Kotak `[3]` — Akun Administrator Utama (`ADMIN PATEN`)**: Akun administrator utama terkunci permanen (**Paten**) — peran dan status aktifnya tidak dapat diubah maupun dihapus demi keamanan sistem.

---

### 5.9 Panduan Penggunaan Aplikasi Mobile (Android / Flutter)

Aplikasi mobile Android dirancang khusus untuk **Mahasiswa** agar tetap terhubung dengan peluang proyek secara cepat dari genggaman:
1. **Login & Persistensi Sesi**: Masuk menggunakan email dan kata sandi mahasiswa. Sesi otomatis tersimpan sehingga Anda tidak perlu login ulang setiap membuka aplikasi. *(Akun Admin dikhususkan melalui Website).*
2. **5 Menu Navigasi Bawah (*Floating Navigation Bar*)**:
   - **Beranda (`Home`)**: Ringkasan profil, Radar Kompetensi 5 Dimensi, dan rekomendasi lowongan paling cocok.
   - **Lowongan (`Projects`)**: Daftar lowongan riil multi-platform lengkap dengan pencarian, filter, tombol bookmark, dan tombol **Lamar** (membuka browser ke situs lowongan asli).
   - **Tersimpan (`Bookmarks`)**: Daftar lowongan yang sudah ditandai agar mudah ditinjau kembali.
   - **GitHub**: Melihat status akun GitHub terikat permanen, persentase bahasa pemrograman, dan tombol **Sinkronkan Ulang Portofolio**.
   - **Profil**: Mengubah nama/prodi/angkatan, membuka **Notifikasi**, **Pengaturan Server**, mengatur **Mode Gelap/Terang**, dan tombol **Keluar**.

---

## 6. Penanganan Masalah (Troubleshooting) & Kontak Bantuan

### 6.1 Kendala Umum & Solusinya
| Pesan / Kendala | Penyebab Umum | Solusi |
|---|---|---|
| *"Email sudah terdaftar"*, tetapi login gagal (*"Email atau kata sandi tidak valid"*) | Akun sudah terdaftar sebelumnya, namun kata sandi yang diketik berbeda | Klik ikon mata saat mengetik sandi untuk cek ejaan, atau minta **Admin** mereset sandi lewat menu **Manajemen Akun → Reset Sandi**. |
| Di HP muncul *"Tidak dapat terhubung ke server"* | Server belum aktif atau alamat IP di **Pengaturan Server** berbeda | Pastikan server backend aktif di port `8000`, HP & laptop satu Wi-Fi (atau `adb reverse` aktif via USB), dan cek IP lewat tombol **Cek Koneksi**. |
| Tidak bisa mengganti username GitHub | Kebijakan sistem **1 Akun = 1 GitHub Permanen** | Gunakan tombol **Sinkronkan Ulang Portofolio** untuk memperbarui proyek terbaru dari akun GitHub yang sudah tertaut. |
| Akun Admin tidak bisa login di aplikasi Android | Aplikasi mobile khusus untuk role **Mahasiswa** | Gunakan **Website Portal Admin** (`/admin`) untuk masuk sebagai Administrator. |

### 6.2 Kontak Tim & Kerja Sama Mitra
Untuk keperluan **kerja sama mitra industri**, integrasi proyek kampus, atau bantuan teknis pengujian sistem, silakan hubungi:
- **Email Pengelola / Kemitraan**: `admin@projectmatch.id`
- **WhatsApp Ketua Tim**: `+[Lengkapi Nomor WhatsApp Tim]`
- **Institusi**: Program Studi D3 Teknik Informatika PSDKU Madiun, Universitas Sebelas Maret (UNS)
