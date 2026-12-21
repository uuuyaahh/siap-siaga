# Siap Siaga: Platform Pelaporan Insiden & Tanggap Darurat Cepat Terpadu

Proyek Akhir Mata Kuliah **Capstone Project**, **Kelompok 10**, Program Studi Teknik Informatika, Jurusan Informatika, Fakultas Teknik, **Universitas Malikussaleh** (2026).

Dosen Pengampu: **Dr.Eng. Defry Hamdhana, S.T., M.Kom.**

Platform tanggap darurat terintegrasi berbasis **Geolocation (GPS)**, **Smart Clustering Haversine (< 150 m)**, perlindungan identitas anonim **UU PDP No. 27/2022 (`SHA-256`)**, **Web GIS Command Center (EOC v2.0)**, dan **Dual Flutter Mobile Apps** (Warga & Petugas Lapangan).

## Anggota Kelompok 10

| Nama Anggota | NIM | Peran |
| :--- | :--- | :--- |
| Muhammad Fachrul | 230170104 | Project Manager & Backend Engineer |
| Elandri Gunawan | 230170123 | System Analyst & QA / Documenter |
| Rahman Shobirin | 230170110 | Frontend Web GIS & UI/UX Engineer |
| Alwandi Hakim | 230170106 | Mobile Flutter Engineer |

## Tautan Produksi Live

- **Web GIS Command Center & Super Admin (Vercel):** https://siap-siaga-ten.vercel.app
- **API Insiden (Live, 25 laporan):** https://siap-siaga-ten.vercel.app/api/incidents.php
- **API Daftar Pos Siaga (Live, 9 pos):** https://siap-siaga-ten.vercel.app/api/officer_actions.php?action=get_stations
- **Rilis APK Android (GitHub Releases):** https://github.com/uuuyaahh/siap-siaga/releases/tag/apk-latest
  - `SiagaLapor-Warga.apk` (Aplikasi pelapor warga, 50,97 MB)
  - `SiagaLapor-Petugas.apk` (Aplikasi petugas lapangan 9 pos, 50,61 MB)

## Dataset Bawaan & Auto-Seed (Sudah Termasuk Saat `git clone`)

Seluruh dataset Kota Lhokseumawe **sudah langsung tersedia di dalam repository ini** sehingga setelah menjalankan `git clone https://github.com/uuuyaahh/siap-siaga.git`, Anda **tidak perlu melakukan impor SQL/CSV manual**:

- **`api/data/incidents.json`**: berisi **25 laporan insiden natural Kota Lhokseumawe** (`SOS-2026-101` s/d `INC-2026-125`, periode 18–21 Desember 2026) mencakup 4 kecamatan (Banda Sakti, Muara Dua, Muara Satu, Blang Mangat), 6 kategori insiden (`fire`, `accident`, `medical`, `crime`, `disaster`, `suspicious`), serta 5 status penanganan (`pending`, `verified`, `responding`, `resolved`, dan 1 kasus `rejected` / hoaks). Dataset ini juga memuat contoh penggabungan saksi (*Smart Clustering* `< 150 m`), pelaporan anonim bertoken `PDP-SHA256`, dan bukti foto penanganan selesai.
- **`images/incidents/`**: berisi **11 foto dokumenter realistis** (`800x450` JPEG) yang langsung disajikan melalui CDN Vercel tanpa ketergantungan pada tautan gambar eksternal.
- **9 Pos Siaga Asli Kota Lhokseumawe** (tersinkronisasi di `server/domain.js`, `js/app.js`, dan `siagalapor_officer/lib/screens/officer_login_screen.dart`):

| Kode Pos | Nama Pos Siaga | Instansi | Alamat |
| :--- | :--- | :--- | :--- |
| `POS-DK-01` | Pos Damkar Sektor Kota (Banda Sakti) | Pemadam Kebakaran | Jl. T. Hamzah Bendahara, Kuta Blang, Banda Sakti |
| `POS-DK-02` | Pos Damkar Induk Alue Awe (Muara Dua) | Pemadam Kebakaran | Jl. Elak, Lr. Tgk. Ie Bungong, Alue Awe, Muara Dua |
| `POS-EMS-01` | Markas PMI & PSC 119 Kota Lhokseumawe | Medis & Ambulans | Jl. Samudera, Mon Geudong, Banda Sakti |
| `POS-EMS-02` | Posko IGD RSUD Cut Meutia | Medis & Trauma Center | Jl. Banda Aceh-Medan Km. 6, Buket Rata, Blang Mangat |
| `POS-EMS-03` | Posko IGD RS Arun Lhokseumawe | Medis & Ambulans | Jl. Plaju, Komplek PT Arun, Batuphat Timur, Muara Satu |
| `POLRES-01` | SPKT Polres Lhokseumawe (Patroli Presisi) | Kepolisian Resor | Jl. Medan-Banda Aceh No. 1, Meunasah Mesjid, Muara Dua |
| `POLSEK-01` | Polsek Banda Sakti | Kepolisian Sektor | Jl. Pase, Keude Aceh, Banda Sakti |
| `POLSEK-02` | Polsek Muara Satu | Kepolisian Sektor | Jl. Medan-Banda Aceh No. 82, Blang Pulo, Muara Satu |
| `POSKO-BPBD` | Posko Induk TRC BPBD Kota Lhokseumawe | Penanggulangan Bencana | Jl. Elak, Lr. Tgk. Ie Bungong, Alue Awe, Muara Dua |

- **Mekanisme Auto-Seed**: saat aplikasi di-deploy ke Vercel dengan **Vercel Blob** baru (snapshot berversi `data/incidents-v3-*.json`) atau **Neon Postgres** opsional (`DATABASE_URL`), backend otomatis mengisi seluruh 25 data dari `api/data/incidents.json` pada permintaan API pertama tanpa konfigurasi database manual.

## Struktur Proyek

| Path | Fungsi |
| :--- | :--- |
| `index.html`, `css/`, `js/`, `icons/`, `manifest.json`, `sw.js` | Web GIS Command Center (EOC v2.0) dan Dashboard Eksekutif Super Admin (PWA, polling 2 detik) |
| `api/data/incidents.json` | Dataset bawaan 25 laporan insiden natural Kota Lhokseumawe (auto-seed) |
| `images/incidents/` | 11 foto dokumenter insiden gaya kamera HP (`800x450` JPEG) |
| `api/`, `server/`, `vercel.json` | Backend REST API Node.js 22 (Vercel Serverless Functions) dengan clustering Haversine, rekomendasi ETA 9 pos siaga, tokenisasi `PDP-SHA256`, dan Vercel Blob versioned snapshots |
| `siagalapor_app/` | Aplikasi mobile Flutter untuk Warga / Pelapor (SOS 1-ketuk + Safety Abort 3 detik, 6 kategori cepat, Radar Warga, +1 Saya Melihat, Status Live 5 tahap) |
| `siagalapor_officer/` | Aplikasi mobile Flutter untuk Petugas Lapangan (Login 9 pos siaga Kota Lhokseumawe, daftar tugas prioritas, navigasi Google Maps, update En Route / On Scene, berita acara foto) |
| `.github/workflows/build-apk.yml` | Pipeline CI/CD GitHub Actions untuk build dan rilis otomatis kedua APK Android |
| `test/` | Unit test domain & route API (`node --test`) |

## Deployment Vercel

Project ini berjalan penuh di Vercel dengan konfigurasi berikut:
- **Framework Preset:** Other (static web + serverless functions di `api/`)
- **Runtime:** Node.js 22.x (`sin1` / Singapura)
- **Storage:** Vercel Blob store (`BLOB_READ_WRITE_TOKEN`) menggunakan snapshot berversi (`data/incidents-v3-<timestamp>-<uuid>.json`) untuk menghindari cache CDN lama (~1,1 detik read-after-write), serta dukungan opsional Neon Postgres (`DATABASE_URL`).
- **Routing:** Rewrite `vercel.json` meneruskan `/api/incidents.php` ke `/api/incidents` dan `/api/officer_actions.php` ke `/api/officer_actions`.

Batas unggahan media per file adalah 3 MB agar sesuai limit serverless function. `DEMO_RESET_ENABLED` nonaktif secara default.

## Pengembangan, Pengujian & Kredensial Demo

### 1. Clone & Unit Test Backend API
```bash
git clone https://github.com/uuuyaahh/siap-siaga.git
cd siap-siaga
npm install
npm test
```

### 2. Aplikasi Flutter Warga & Petugas
```bash
# Aplikasi Warga
cd siagalapor_app
flutter pub get
flutter analyze
flutter test

# Aplikasi Petugas
cd siagalapor_officer
flutter pub get
flutter analyze
flutter test
```

URL produksi sudah tertanam otomatis pada APK rilis dari GitHub Actions melalui `--dart-define`:
- Warga: `SIAGA_API_ENDPOINT=https://siap-siaga-ten.vercel.app/api/incidents.php`
- Petugas: `SIAGA_API_BASE_URL=https://siap-siaga-ten.vercel.app/api`

### 3. Hasil Pengujian
- **Pengujian Black Box (Live):** 38 kasus uji, **37 Sesuai (97,4%)** dan **1 Tidak Sesuai** (`PT-04`: validasi kata sandi salah berpanjang `>= 4` karakter pada mode login demo).
- **Unit Test Backend (`npm test`):** **10/10 lulus**.
- **Analisis Statis & Widget Test Flutter:** lulus (`No issues found!`).

### 4. Kredensial Demo Login Petugas (9 Pos Siaga Kota Lhokseumawe)
- **Aplikasi Warga (`SiagaLapor-Warga.apk`):** langsung aktif tanpa login.
- **Web GIS Command Center & Super Admin:** langsung terbuka di https://siap-siaga-ten.vercel.app tanpa login demo.
- **Aplikasi Petugas (`SiagaLapor-Petugas.apk`):** pilih salah satu kode pos (`POS-DK-01`, `POS-DK-02`, `POS-EMS-01`, `POS-EMS-02`, `POS-EMS-03`, `POLRES-01`, `POLSEK-01`, `POLSEK-02`, atau `POSKO-BPBD`), kata sandi dinas: **`siaga112`**.

## Catatan Keamanan

Alur login dan otorisasi pada repository ini masih berupa prototipe/demo untuk keperluan Capstone Project. Sebelum digunakan pada operasional layanan publik nyata, perkuat autentikasi RBAC petugas/dispatcher, penyimpanan kredensial terenkripsi (`bcrypt`/`Argon2`), migrasi basis data ke PostgreSQL/PostGIS, notifikasi push FCM, akses privat media (*presigned URL*), audit log database, serta proteksi rate limiting.
