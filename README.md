# 🚨 Siap Siaga — Platform Pelaporan Insiden & Tanggap Darurat Cepat Terpadu

Proyek Akhir Mata Kuliah **Proyek Perangkat Lunak (Capstone Project)** — **Program Studi Teknik Informatika, Fakultas Teknik, Universitas Malikussaleh** (Dosen Pengampu: **Dr. Eng. Defry Hamdhana, S.T., M.T.**).

Platform tanggap darurat terintegrasi berbasis **Geolocation (GPS)**, **Algoritma Smart Clustering Haversine (< 150m)**, **Kepatuhan Privasi UU PDP No. 27/2022 (`SHA-256`)**, **Web GIS Command Center (EOC v2.0)**, dan **Dual Flutter Mobile Apps** (Warga & Petugas Lapangan).

---

## 📦 Daftar Komponen & Dokumen Utama

| Folder / Berkas | Deskripsi Lengkap |
| :--- | :--- |
| `index.html`, `css/style.css`, `js/app.js`, `sw.js` | **Web GIS Command Center (EOC v2.0)** (Workspace 3-Panel: Antrean Filter, Peta Radar 3-Layer Leaflet, Panel Komando & Audit 5 Tahap, Input 112, Simulasi SOS) + **Dashboard Eksekutif Super Admin** (6 KPI Dinamis, Grafik Chart.js, Heatmap, Ekspor CSV/PDF) |
| `api/incidents.php`, `api/officer_actions.php` | **Backend REST API PHP** dengan penyimpanan atomik (`LOCK_EX`), mesin *Haversine Smart Clustering* ($\le 150\text{m}$), kalkulator pos terdekat (*Golden Hour SLA* $\le 10$ menit), dan tokenisasi privasi `PDP-SHA256` |
| `siagalapor_app/` | **Aplikasi Mobile Pengguna / Warga (Flutter Material 3)**: 3 Tab Terpadu (*SOS & Lapor Cepat* + Safety Abort 3 detik + 6 Kategori + Panduan P3K Golden Hour, *Radar Warga* + Konfirmasi "+1 Saya Melihat", dan *Status Live* 5 Tahap + Foto Bukti Selesai) |
| `siagalapor_officer/` | **Aplikasi Mobile Petugas Lapangan (Flutter)**: Autentikasi 7 Pos Stasiun Kota Lhokseumawe, Dashboard KPI Regu, Prioritas Disposisi Pos, Navigasi Google Maps, Update Status *En Route / On Scene*, dan Berita Acara Penyelesaian wajib SOP |
| `Laporan_Akhir_Siap_Siaga.docx` | **Laporan Akhir Capstone Resmi (Microsoft Word `.docx`)** siap edit nama/NIM dan cetak |
| `Laporan_Akhir_Siap_Siaga.pdf` & `LAPORAN_AKHIR.md` | **Laporan Akhir Capstone versi PDF A4** siap kumpul dan versi Markdown GitHub |
| `Presentasi_Sidang_Akhir_Siap_Siaga.pptx` | **Slide PowerPoint Sidang Akhir (`.pptx` Widescreen 16:9 — 15 Slide)** lengkap dengan diagram arsitektur dan *Speaker Notes* di setiap slide |
| `presentasi_sidang_akhir.html` & `Presentasi_Sidang_Akhir_Siap_Siaga.pdf` | **Slide Presentasi Sidang Akhir Interaktif Web** (dilengkapi peta Leaflet live di Slide 10) serta versi PDF siap tayang |
| `naskah_presentasi_sidang_akhir.md` | **Naskah Bicara Sidang Akhir** per slide beserta panduan tanya jawab (`tanya_jawab_presentasi_siagalapor.md`) |

---

## 🚀 Cara Cepat Menjalankan Proyek (Tanpa Perlu Edit Kode)

Kedua aplikasi Flutter kini dilengkapi fitur **Auto-Discovery Endpoint** dan **Dialog Pengaturan IP Server** di pojok kanan atas aplikasi, sehingga langsung terhubung otomatis baik menggunakan **PHP Built-in Server (`localhost:8000`)** maupun **Laragon / XAMPP**.

### Hosting web dan API di Vercel

Web dashboard tetap berupa berkas statis. API untuk deployment Vercel menggunakan **Vercel Functions (Node.js)**, **Neon Postgres** melalui Vercel Marketplace, dan **Vercel Blob** untuk foto/video. File PHP lokal tetap dipakai untuk cara menjalankan lokal yang dijelaskan di bawah.

1. Import repository ini sebagai project di Vercel. Gunakan root directory repository dan framework **Other**; runtime Node.js harus versi 22 atau lebih baru.
2. Dari Vercel Marketplace, hubungkan database **Neon Postgres** ke project dan buat **Vercel Blob store** dengan akses public untuk media laporan. Pastikan integrasi menambahkan `DATABASE_URL` serta koneksi Blob/OIDC ke Production dan Preview.
3. Deploy project. Saat API pertama kali dipanggil, tabel `incidents` dibuat otomatis dan data demo `api/data/incidents.json` dimasukkan jika database masih kosong.
4. Uji `https://<domain-vercel>/api/incidents.php`; respons sukses berisi data laporan. URL `.php` diteruskan ke Vercel Function yang baru.
5. Untuk web Flutter, API pada domain yang sama terdeteksi otomatis. Di aplikasi Android, buka pengaturan server dan isi `https://<domain-vercel>/api/incidents.php` (Warga) atau `https://<domain-vercel>/api` (Officer). Untuk menanam URL saat membangun APK, gunakan `flutter build apk --dart-define=SIAGA_API_ENDPOINT=https://<domain-vercel>/api/incidents.php` dan `flutter build apk --dart-define=SIAGA_API_BASE_URL=https://<domain-vercel>/api`. Setelah tersambung, laporan dan disposisi memakai database yang sama dengan dashboard.

API membatasi unggahan media sampai 3 MB per file agar sesuai batas request serverless. `DEMO_RESET_ENABLED` tidak aktif secara default. `ALLOWED_ORIGIN` dapat diisi dengan origin web dashboard; jangan menganggap konfigurasi CORS sebagai pengganti autentikasi.

**Penting:** alur login dan otorisasi pada project ini masih berupa prototipe/demo, belum memadai untuk data atau operasi darurat sungguhan. Jangan gunakan untuk layanan publik atau data pribadi sampai autentikasi dispatcher/petugas, pembatasan akses API, audit log, retensi data, dan pengujian operasional diperkuat. Vercel meng-host dashboard/API; aplikasi Flutter tetap perlu dibuild dan dipasang/disalurkan terpisah di HP.

### 1. Menjalankan Backend API & Web Command Center

**Opsi A — Paling Cepat (Langsung dari Folder Proyek via PHP Built-in Server):**
```powershell
cd d:\capstone
php -S 0.0.0.0:8000
```
Lalu buka di browser:
- **Web Command Center & Super Admin:** `http://localhost:8000/index.html`
- **Slide Sidang Akhir Interaktif:** `http://localhost:8000/presentasi_sidang_akhir.html`
- **Cek JSON Endpoint API:** `http://localhost:8000/api/incidents.php`

**Opsi B — Menggunakan Laragon / XAMPP:**
Letakkan folder di dalam `C:\laragon\www\siap-siaga` (atau `capstone project`), nyalakan **Apache**, lalu buka `http://localhost/siap-siaga/index.html`.

---

### 2. Menjalankan Aplikasi Mobile Warga (`siagalapor_app`)

```powershell
cd d:\capstone\siagalapor_app
flutter pub get
flutter run
```
- Pilih perangkat target (**Chrome**, **Windows**, atau **Android Emulator**).
- Jika menggunakan **HP Android fisik via Wi-Fi**, ketuk ikon **Pengaturan Server** (kanan atas AppBar) lalu masukkan `http://<IP-LAPTOP>:8000/api/incidents.php`.

---

### 3. Menjalankan Aplikasi Mobile Petugas (`siagalapor_officer`)

```powershell
cd d:\capstone\siagalapor_officer
flutter pub get
flutter run
```

**Kredensial Demo Login Petugas (7 Pos Siaga Kota Lhokseumawe):**
- **Pos Stasiun:** `POS-DK-01`, `POS-DK-02`, `POS-EMS-01`, `POS-EMS-02`, `POLSEK-01`, `POLSEK-02`, atau `POSKO-BPBD` *(nama personel & NIP otomatis terisi sesuai pos yang dipilih dan dapat diedit)*
- **Kata Sandi Dinas:** `siaga112` *(minimal 4 karakter)*

---

## 🧪 Pengujian Kualitas Kode & Otomatisasi

Jalankan analisis statis dan *automated widget test* pada kedua aplikasi mobile:

```powershell
# Uji Aplikasi Warga
cd d:\capstone\siagalapor_app
flutter analyze
flutter test

# Uji Aplikasi Petugas
cd d:\capstone\siagalapor_officer
flutter analyze
flutter test
```

Untuk mengekspor ulang PDF Laporan Akhir dan PDF Slide Sidang Akhir:
```powershell
cd d:\capstone
python generate_pdf.py
```
