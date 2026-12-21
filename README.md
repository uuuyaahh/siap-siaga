# Siap Siaga: Platform Pelaporan Insiden & Tanggap Darurat Cepat Terpadu

Proyek Akhir Mata Kuliah **Capstone Project**, **Kelompok 10**, Program Studi Teknik Informatika, Fakultas Teknik, Universitas Malikussaleh.

Platform tanggap darurat terintegrasi berbasis **Geolocation (GPS)**, **Smart Clustering Haversine (< 150 m)**, perlindungan identitas anonim **UU PDP No. 27/2022 (`SHA-256`)**, **Web GIS Command Center (EOC v2.0)**, dan **Dual Flutter Mobile Apps** (Warga & Petugas Lapangan).

## Tautan Produksi

- **Web GIS Command Center & Super Admin (Vercel):** https://siap-siaga-ten.vercel.app
- **API Insiden (Live):** https://siap-siaga-ten.vercel.app/api/incidents.php
- **Rilis APK Android (GitHub Releases):** https://github.com/uuuyaahh/siap-siaga/releases/tag/apk-latest
  - `SiagaLapor-Warga.apk` (Aplikasi pelapor warga)
  - `SiagaLapor-Petugas.apk` (Aplikasi petugas lapangan)

## Struktur Proyek

| Path | Fungsi |
| :--- | :--- |
| `index.html`, `css/`, `js/`, `icons/`, `manifest.json`, `sw.js` | Web GIS Command Center (EOC v2.0) dan Dashboard Eksekutif Super Admin (PWA) |
| `api/`, `server/`, `vercel.json` | Backend REST API Node.js 22 (Vercel Serverless Functions) dengan mesin clustering Haversine, kalkulator ETA 7 pos siaga, tokenisasi `PDP-SHA256`, dan storage Vercel Blob (versioned snapshots) |
| `siagalapor_app/` | Aplikasi mobile Flutter untuk Warga / Pelapor (SOS 1-ketuk + Safety Abort 3 detik, 6 kategori cepat, Radar Warga, +1 Saya Melihat, Status Live 5 tahap) |
| `siagalapor_officer/` | Aplikasi mobile Flutter untuk Petugas Lapangan (Login 7 pos stasiun Kota Lhokseumawe, daftar tugas prioritas, navigasi Google Maps, update En Route / On Scene, berita acara foto) |
| `.github/workflows/build-apk.yml` | Pipeline CI/CD GitHub Actions untuk build dan rilis otomatis kedua APK Android |
| `test/` | Unit test domain & route API (`node --test`) |

## Deployment Vercel

Project ini berjalan penuh di Vercel dengan konfigurasi berikut:
- **Framework Preset:** Other (static web + serverless functions di `api/`)
- **Runtime:** Node.js 22.x (`sin1` / Singapura)
- **Storage:** Vercel Blob store (`BLOB_READ_WRITE_TOKEN`) menggunakan snapshot berversi (`data/incidents-<timestamp>-<uuid>.json`) untuk menghindari cache CDN lama, serta dukungan opsional Neon Postgres (`DATABASE_URL`).
- **Routing:** Rewrite `vercel.json` meneruskan `/api/incidents.php` ke `/api/incidents` dan `/api/officer_actions.php` ke `/api/officer_actions`.

Batas unggahan media per file adalah 3 MB agar sesuai limit serverless function. `DEMO_RESET_ENABLED` nonaktif secara default.

## Pengembangan & Pengujian

### Backend API & Unit Test
```bash
npm install
npm test
```

### Aplikasi Flutter Warga & Petugas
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

**Kredensial Demo Login Petugas (7 Pos Siaga Kota Lhokseumawe):**
- Pos Stasiun: `POS-DK-01`, `POS-DK-02`, `POS-EMS-01`, `POS-EMS-02`, `POLSEK-01`, `POLSEK-02`, atau `POSKO-BPBD`
- Kata Sandi Dinas: `siaga112`

## Catatan Keamanan

Alur login dan otorisasi pada repository ini masih berupa prototipe/demo untuk keperluan Capstone Project. Sebelum digunakan pada operasional layanan publik nyata, perkuat autentikasi RBAC petugas/dispatcher, penyimpanan kredensial terenkripsi, akses privat media (presigned URL), audit log database, serta proteksi rate limiting.
