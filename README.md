# 🚨 Siap Siaga — Platform Pelaporan Insiden & Tanggap Darurat Cepat

Proyek Capstone Sistem Informasi Pelaporan Insiden & Tanggap Darurat Cepat Terpadu berbasis **Geolocation (GPS)**, **Web GIS Leaflet Command Center**, dan **Dual Flutter Mobile Apps** (Warga & Petugas Lapangan).

---

## 📦 Isi Repositori

| Folder / File | Deskripsi |
| :--- | :--- |
| `index.html`, `css/`, `js/`, `sw.js`, `manifest.json` | **Web Command Center (Dispatcher)** & **Super Admin Analytics** berbasis Leaflet GIS + PWA |
| `api/` | **REST API PHP** (`incidents.php`, `officer_actions.php`) dengan penyimpanan JSON (`api/data/incidents.json`) dan algoritma *Smart Clustering* (< 150m Haversine) |
| `siagalapor_app/` | **Aplikasi Mobile Warga (Flutter)**: Tombol panik SOS 1-ketuk, *Safety Abort Timer* 3 detik, pilih kategori darurat, kamera langsung (*In-App Camera Lock*), Mode Anonim UU PDP No. 27/2022, dan pelacakan status live |
| `siagalapor_officer/` | **Aplikasi Mobile Petugas Lapangan (Flutter)**: Autentikasi Pos Dinas & NIP/NRP, notifikasi penugasan darurat, navigasi TKP, dan unggah bukti penyelesaian lapangan |
| `presentasi_analisis_desain.html` | **Slide Presentasi Interaktif (18 Slide)** Analisis & Desain Sistem (Minggu ke-8) lengkap dengan Peta Leaflet GIS live |
| `Presentasi_Analisis_Desain_Sistem.pdf` | Versi PDF siap cetak/presentasi dari dek 18 slide Analisis & Desain Sistem |
| `presentasi.html` | Slide presentasi pitching ide awal |
| `naskah_presentasi_siagalapor.md` | Naskah presentasi rinci kata demi kata (18 slide) |
| `tanya_jawab_presentasi_siagalapor.md` | Kisi-kisi tanya jawab teknis penguji |
| `generate_pdf.py` | Script Python pembangkit file PDF menggunakan Chrome/Edge headless |

---

## 🛠️ Prasyarat di Laptop Lain

Pastikan perangkat lunak berikut sudah terpasang di laptop tujuan:

1. **Git** — untuk meng-clone dan menyinkronkan proyek ([git-scm.com](https://git-scm.com/)).
2. **Laragon** (disarankan) atau **XAMPP** dengan **PHP >= 8.0** dan **Apache**.
3. **Browser Modern** (Google Chrome / Microsoft Edge) — untuk membuka Web Command Center dan Slide Presentasi.
4. *(Khusus menjalankan aplikasi mobile)* **Flutter SDK (>= 3.x)** beserta **Android Studio / Emulator** atau perangkat Android fisik.
   - Versi pengembangan saat ini: **Flutter 3.47.4** / **Dart 3.13.3**, **PHP 8.4**.

---

## 🚀 Langkah Membuka Proyek di Laptop Lain

### 1. Clone Repositori ke Folder Web Server

> **⚠️ PENTING:** Clone repositori ini dengan nama folder **`capstone project`** di dalam `C:\laragon\www\` (atau `C:\xampp\htdocs\`). Hal ini penting agar URL endpoint API default di aplikasi Flutter (`http://localhost/capstone project/api/...`) langsung berfungsi **tanpa perlu mengedit kode**.

**Jika menggunakan Laragon:**
```bash
cd C:\laragon\www
git clone <URL_REPOSITORI_GITHUB_ANDA> "capstone project"
cd "capstone project"
```

**Jika menggunakan XAMPP:**
```bash
cd C:\xampp\htdocs
git clone <URL_REPOSITORI_GITHUB_ANDA> "capstone project"
cd "capstone project"
```

*(Ganti `<URL_REPOSITORI_GITHUB_ANDA>` dengan URL repo GitHub Anda, misalnya `https://github.com/uuuyaahh/siap-siaga.git`.)*

---

### 2. Menjalankan Web Command Center & API Backend PHP

1. Buka aplikasi **Laragon** lalu klik **Start All** *(atau buka **XAMPP Control Panel** lalu klik **Start** pada modul **Apache**)*.
2. Uji coba backend API dengan membuka URL berikut di browser:
   ```text
   http://localhost/capstone%20project/api/incidents.php
   ```
   Jika muncul output JSON berisi `"success": true` dan daftar insiden awal, berarti backend PHP sudah aktif.
3. Buka **Web Command Center (Dispatcher) & Super Admin**:
   ```text
   http://localhost/capstone%20project/index.html
   ```

> **Alternatif Tanpa Laragon/XAMPP (PHP Built-in Server):**
> ```bash
> php -S localhost:8000
> ```
> Lalu akses `http://localhost:8000/index.html`. *(Catatan: Jika memakai mode ini, ubah path URL di file service Flutter agar tidak menyertakan `/capstone project/`).*

---

### 3. Membuka Slide Presentasi & Naskah

1. Buka file presentasi utama melalui browser (pastikan Laragon/Apache aktif agar peta Leaflet di Slide 13 & fitur PDF berjalan optimal):
   ```text
   http://localhost/capstone%20project/presentasi_analisis_desain.html
   ```
2. **Shortcut Keyboard Presentasi:**
   - `→` / `Space` / `PageDown` : Slide berikutnya
   - `←` / `PageUp` : Slide sebelumnya
   - `M` : Grid Overview (lihat & lompat ke semua 18 slide)
   - `N` : Buka/tutup Catatan Pembicara (*Speaker Notes*)
   - `L` : Aktifkan/matikan *Laser Pointer*
   - `F` : Mode Layar Penuh (*Fullscreen*)
   - `P` : Cetak / Simpan sebagai PDF
   - `Esc` : Tutup panel atau grid
3. Jika ingin membuka langsung versi offline tanpa menjalankan web server, buka file PDF:
   - `Presentasi_Analisis_Desain_Sistem.pdf` (18 Slide Lengkap)
4. Panduan bicara dapat dibuka di:
   - `naskah_presentasi_siagalapor.md`
   - `tanya_jawab_presentasi_siagalapor.md`

---

### 4. Menjalankan Aplikasi Mobile Warga (`siagalapor_app`)

Buka terminal baru, masuk ke folder aplikasi warga, unduh dependensi Dart/Flutter, lalu jalankan:

```bash
cd "capstone project/siagalapor_app"
flutter pub get
flutter run
```

- Pilih target perangkat yang tersedia (misalnya **Chrome** untuk cepat mencoba UI di web, **Windows**, atau **Android Emulator**).
- File `android/local.properties` dan folder `.dart_tool/` akan dibuat otomatis oleh Flutter sesuai SDK di laptop baru Anda.

---

### 5. Menjalankan Aplikasi Mobile Petugas (`siagalapor_officer`)

Buka terminal lain untuk menjalankan aplikasi petugas lapangan:

```bash
cd "capstone project/siagalapor_officer"
flutter pub get
flutter run
```

**Kredensial Demo Login Petugas (`officer_login_screen.dart`):**
- **Pos Stasiun:** Pilih salah satu kode pos terdaftar (`POS-DK-01`, `POS-DK-02`, `POS-EMS-01`, `POS-EMS-02`, `POLSEK-01`, `POLSEK-02`, `POSKO-BPBD`)
- **NIP / NRP:** `199203152018011002` *(atau ID personel bebas)*
- **Kata Sandi:** `siaga112` *(minimal 4 karakter pada prototipe API)*

---

## ⚙️ Konfigurasi Koneksi Jaringan Flutter (Jika Menggunakan HP Fisik / Folder Berbeda)

Secara default, kedua aplikasi Flutter mendeteksi platform secara otomatis:
- **Android Emulator:** `http://10.0.2.2/capstone project/api/...`
- **Web (Chrome) / Windows Desktop:** `http://localhost/capstone project/api/...`

Jika Anda menjalankan aplikasi pada **HP Android asli via kabel USB / Wi-Fi** (atau mengubah nama folder proyek), perbarui alamat IP server pada dua file berikut:
1. `siagalapor_app/lib/services/api_service.dart` (`androidEmulatorUrl` / `localhostUrl`)
2. `siagalapor_officer/lib/services/officer_api_service.dart` (`androidEmulatorBase` / `localhostBase`)

Ganti `10.0.2.2` dengan IPv4 Wi-Fi laptop (cek lewat perintah `ipconfig` di CMD/PowerShell), misalnya:
```dart
'http://192.168.1.15/capstone%20project/api'
```
Pastikan HP dan laptop terhubung ke jaringan Wi-Fi yang sama dan Windows Firewall mengizinkan akses port `80` (Apache).

---

## 🔄 Sinkronisasi Perubahan Antar Laptop (Git Workflow)

Setiap kali mulai bekerja di laptop lain, tarik pembaruan terbaru terlebih dahulu:
```bash
git pull origin main
```

Setelah selesai mengedit di salah satu laptop, simpan dan unggah kembali ke GitHub:
```bash
git add .
git commit -m "Deskripsi perubahan"
git push origin main
```

---

## 🛟 Troubleshooting Cepat

- **Android Emulator gagal konek ke API PHP:** Pastikan Laragon/Apache menyala di laptop, folder bernama `capstone project`, dan tidak ada port conflict di port `80`.
- **Error `flutter pub get` atau Android Gradle di laptop baru:** Jalankan `flutter doctor` untuk memastikan Android SDK & Chrome/Edge terdeteksi dengan benar, lalu jalankan `flutter clean && flutter pub get`.
- **Peta Leaflet tidak muncul saat presentasi:** Pastikan laptop terhubung internet (untuk tile OpenStreetMap, CDN Leaflet, FontAwesome, dan Google Fonts) dan buka HTML melalui `http://localhost/...` bukan `file:///...`.
- **Generate ulang PDF presentasi:** Jalankan `python generate_pdf.py` (membutuhkan Python 3 dan Google Chrome/Edge terpasang).
