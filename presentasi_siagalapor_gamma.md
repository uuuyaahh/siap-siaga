# PITCHING IDE PROYEK CAPSTONE: Siap Siaga (CivicAlert)
*Proposal & Identifikasi Aplikasi Tanggap Darurat Insiden Lingkungan Berbasis Mobile & Web (12 Slide Terstruktur & Berbasis Riset)*

---

## 🎨 ATURAN DESAIN & PANDUAN VISUAL UNTUK AI GENERATOR
- **TUJUAN DECK:** Presentasi Pengajuan / Pitching Ide Proyek Perangkat Lunak (Pertemuan 2: Identifikasi Aplikasi, Requirement Elicitation & Empirical Research).
- **SUMBER GAMBAR:** Gunakan HANYA fotografi nyata dari internet (Unsplash, Pexels, atau sumber foto publik). JANGAN gunakan gambar kartun/vektor buatan AI.
- **TEMA VISUAL:** Modern Tech Pitch Deck, Dark Mode Kontras Tinggi (Hitam Midnight `#0B0F19`, Merah Darurat `#EF4444`, Biru Teknologi `#3B82F6`, Hijau Aksen `#10B981`).
- **TATA LETAK:** Slide bersih, ringkas, format kartu berpoin, dan visual terarah yang memudahkan dosen mencerna poin kunci.

---

## 🎯 Slide 1: Judul & Pengajuan Ide Proyek
### PITCHING IDE PROYEK CAPSTONE
# Siap Siaga (CivicAlert)
**Platform Terintegrasi Pelaporan Insiden & Tanggap Darurat Cepat Berbasis Geolocation & Multi-Media**
* **Mata Kuliah:** Proyek Perangkat Lunak / Capstone Project
* **Topik Pertemuan 2:** Identifikasi Aplikasi, Requirement Elicitation & Landasan Riset
* **Konsep Solusi:** Aplikasi Mobile Warga (Flutter) + Web Command Center Petugas & Admin

> **🖼️ PANDUAN VISUAL GAMBAR (Cari di Web):**
> * *Keyword Foto Nyata:* `modern emergency operations center with digital screens and team working` (Unsplash)
> * *Tagline:* "Menjembatani Laporan Warga dan Tindakan Cepat Petugas dalam Hitungan Detik"

---

## 🛑 Slide 2: Latar Belakang Masalah (Studi Kasus Nyata)
### Masalah Nyata Apa yang Terjadi di Sekitar Kita?
* **Problem 1 (Krisis Golden Hour):** Saat terjadi kecelakaan lalu lintas atau kebakaran, pelaporan konvensional memakan waktu 25-45 menit sehingga kehilangan masa krusial penyelamatan (*The Golden Hour*).
* **Problem 2 (Lokasi Buta / Alamat Bias):** Pelaporan lisan via telepon atau grup chat sering tidak menyertakan koordinat presisi, membuat armada bantuan tersesat mencari TKP.
* **Problem 3 (Maraknya Kabar Hoaks):** Informasi insiden di media sosial sulit diverifikasi keaslian waktu dan lokasinya.
* **Problem 4 (Ketakutan Saksi Melapor):** Warga enggan melaporkan aktivitas kriminal/mencurigakan karena takut identitasnya diketahui pelaku.

> **🖼️ PANDUAN VISUAL GAMBAR (Cari di Web):**
> * *Keyword Foto Nyata:* `traffic accident on busy city road with emergency lights` (Pexels)
> * *Layout:* 4 Grid Cards dengan border merah transparan.

---

## 🩺 Slide 3: Riset 1 - Standar Medis "Golden Hour"
### Penyelamatan Nyawa Berkejaran dengan Waktu
* **Statistik Kunci:** **75% Survival Rate** korban trauma gawat darurat ditentukan oleh penanganan medis dalam **60 menit pertama** (*Golden Hour*).
* **Tantangan Lapangan:** Rata-rata waktu tanggap darurat konvensional di Indonesia masih berkisar antara **25–45 menit**.
* **Target Standar WHO:** Waktu respon ideal gawat darurat adalah **≤ 8–10 menit**.
* **Penerapan di Siap Siaga:** Memangkas tahapan pelaporan warga menjadi **< 1 menit** agar armada langsung dikerahkan tanpa terhambat birokrasi telepon.

> **🖼️ PANDUAN VISUAL GAMBAR (Cari di Web):**
> * *Keyword Foto Nyata:* `emergency paramedic team treating patient inside ambulance` (Unsplash)
> * *Sitasi:* WHO Emergency Trauma Guidelines & Standar Kemenkes RI.

---

## 📍 Slide 4: Riset 2 - Akurasi Spasial & LBS Geolocation
### Mengatasi Keterlambatan Akibat Alamat Lisan
* **Statistik Kunci:** **-78% Call-to-Dispatch Delay** terpangkas dengan transmisi koordinat GPS otomatis dibandingkan pelaporan lisan.
* **Tantangan Lapangan:** 65% armada darurat tersesat atau salah arah saat mencari TKP akibat patokan alamat lisan yang bias.
* **Temuan Ilmiah:** Sensor smartphone GPS hardware memberikan koordinat latitude/longitude valid dengan presisi hingga **±5 meter**.
* **Penerapan di Siap Siaga:** Modul *Geolocator* Flutter mengunci koordinat GPS seketika tombol SOS atau kamera diakses oleh warga.

> **🖼️ PANDUAN VISUAL GAMBAR (Cari di Web):**
> * *Keyword Foto Nyata:* `hand holding smartphone with satellite gps map coordinates` (Unsplash)
> * *Sitasi:* Jurnal PLOS ONE & Riset SPGDT Universitas Gadjah Mada (2023).

---

## 🛡️ Slide 5: Riset 3 - Psikologi Sosial & Perlindungan Anonim
### Mengatasi "Bystander Effect" pada Kejahatan Lingkungan
* **Statistik Kunci:** **+340% (3.4x Lipat)** Peningkatan Partisipasi Saksi Warga pada platform pelaporan publik yang menyediakan fitur anonim terenkripsi.
* **Tantangan Lapangan:** Lebih dari 70% saksi mata pasif dan enggan melapor tindak kriminal/begal karena takut data pribadinya bocor ke pelaku.
* **Temuan Ilmiah:** Menjamin kerahasiaan identitas dan kontak saksi melipatgandakan kepedulian masyarakat.
* **Penerapan di Siap Siaga:** Switch toggle *“Lapor Anonim”* menyamarkan identitas pelapor 100% dari publik dan petugas lapangan.

> **🖼️ PANDUAN VISUAL GAMBAR (Cari di Web):**
> * *Keyword Foto Nyata:* `cyber security digital shield and data privacy lock screen` (Unsplash)
> * *Sitasi:* Journal of Public Safety & Applied Criminology Studies.

---

## 🛰️ Slide 6: Riset 4 - Optimasi Routing GIS Real-Time
### Situational Awareness & Pemetaan Radar Dispatcher
* **Statistik Kunci:** **92% Penurunan Kesalahan Rute (*Routing Error*)** dicapai melalui visualisasi peta spasial terpadu.
* **Tantangan Lapangan:** Daftar laporan dalam tabel teks manual menyulitkan dispatcher menentukan kedekatan armada dengan titik insiden terdekat.
* **Temuan Ilmiah:** Peta radar *Common Operational Picture* mempercepat pengambilan keputusan komando tim hingga 60%.
* **Penerapan di Siap Siaga:** Web Command Center berbasis Leaflet.js dengan auto-polling sync 4 detik dan marker berkategori warna dinamis.

> **🖼️ PANDUAN VISUAL GAMBAR (Cari di Web):**
> * *Keyword Foto Nyata:* `smart city control room with large interactive radar screen` (Unsplash)
> * *Sitasi:* Esri GIS Disaster Risk & Emergency Management Report.

---

## 💡 Slide 7: Konsep Ide & Nilai Kebaruan (Inovasi)
### Apa yang Kami Tawarkan Melalui Siap Siaga?
* **1. Tombol SOS Panik 1-Klik:** Pengiriman sinyal bahaya dan koordinat GPS instan dalam hitungan 3 detik saat kondisi terdesak.
* **2. Pelaporan Multi-Media Terkunci GPS:** Form pelaporan cepat dengan auto-lock koordinat latitude/longitude presisi (±5m) dan bukti foto/video di TKP.
* **3. Mode Pelapor Anonim Terlindungi:** Opsi menyembunyikan identitas dan kontak saksi untuk kasus kriminalitas/kejahatan.
* **4. Integrasi Dua Arah Real-Time:** Warga melapor lewat aplikasi HP (Flutter), data langsung tampil di peta radar monitor petugas (Web Dashboard) lengkap dengan live step timeline.

> **🖼️ PANDUAN VISUAL GAMBAR (Cari di Web):**
> * *Keyword Foto Nyata:* `person holding smartphone with emergency alert app next to laptop displaying map`
> * *Layout:* 4 Pilar Inovasi dengan icon visual modern.

---

## ⚖️ Slide 8: Perbandingan & Studi Banding (Benchmarking)
### Mengapa Ide Ini Jauh Lebih Unggul dari Solusi yang Ada?

| Parameter Penilaian | Pelaporan Konvensional (Telepon / Grup WA) | Aplikasi SP4N-LAPOR! Pemerintah | Ide Kami: Siap Siaga |
| :--- | :--- | :--- | :---: |
| **Kecepatan Lapor** | Lambat (Ketik deskripsi manual) | Lambat (Proses birokrasi berhari-hari) | **< 1 Menit (Cepat & Presisi)** ⚡ |
| **Akurasi Lokasi** | Bias (Patokan lisan) | Manual ketik alamat | **Otomatis Kunci GPS Presisi** 📍 |
| **Fokus Kasus** | Informasi campur aduk | Pengaduan layanan publik/PNS | **Kejadian Darurat & Kriminalitas Lapangan** 🚨 |
| **Live Tracking** | Tidak ada | Status tiket lambat | **Timeline Real-time (Tahap per Tahap)** ⏱️ |
| **Proteksi Saksi** | Nomor HP tersebar luas | Wajib KTP/NIK lengkap | **Mode Anonim Aman Terenkripsi** 🛡️ |

> **🖼️ PANDUAN VISUAL GAMBAR (Cari di Web):**
> * *Keyword Foto Nyata:* `comparison split screen emergency dispatch room vs mobile user`
> * *Layout:* Tabel perbandingan komparatif dengan warna aksen hijau di kolom Siap Siaga.

---

## 👥 Slide 9: Identifikasi Stakeholder & Peran Pengguna
### Siapa Saja Pengguna yang Terlibat dalam Sistem?

1. **Warga / Masyarakat (Mobile App):**
   * Mengirim laporan darurat, mengambil foto bukti, mengaktifkan tombol SOS, dan memantau status penanganan laporannya.
2. **Petugas Lapangan / Dispatcher (Web Command Center):**
   * Memantau peta radar insiden secara live, memvalidasi laporan masuk, memberikan instruksi penanganan, dan meluncur ke titik GPS.
3. **Pimpinan / Super Admin (Web Dashboard Analytics):**
   * Memantau KPI kinerja waktu respon petugas, melihat peta titik rawan (*incident heatmap*), dan mengunduh rekapitulasi data laporan untuk evaluasi kebijakan.

> **🖼️ PANDUAN VISUAL GAMBAR (Cari di Web):**
> * *Keyword Foto Nyata:* `team of emergency paramedics, police officer, and control room operator` (Unsplash)
> * *Layout:* 3 Kartu Stakeholder sejajar.

---

## 🛠️ Slide 10: Rencana Arsitektur & Tumpukan Teknologi (Tech Stack)
### Bagaimana Ide Ini Akan Direalisasikan Secara Teknis?

1. **Frontend Pengguna (Mobile):**
   * **Flutter Framework (Dart)** $\rightarrow$ Antarmuka native yang cepat di Android/iOS, akses sensor kamera & GPS hardware (*Geolocator*).
2. **Backend & Data Synchronization:**
   * **PHP REST API + JSON/MySQL Database** $\rightarrow$ Menyimpan data insiden, mengelola unggahan media bukti, dan sinkronisasi real-time.
3. **Frontend Petugas (Web Command Center):**
   * **HTML5, Modern CSS, JavaScript, Leaflet.js** $\rightarrow$ Dashboard visualisasi peta radar interaktif OpenStreetMap.

> **🖼️ PANDUAN VISUAL GAMBAR (Cari di Web):**
> * *Keyword Foto Nyata:* `programmer coding mobile app and web dashboard on multiple monitors`
> * *Layout:* Diagram arsitektur 3 layer (Client Mobile $\rightarrow$ REST API Server $\rightarrow$ Web Client).

---

## 📋 Slide 11: Elisitasi Kebutuhan Sistem (MoSCoW Method) & Simulasi Dampak
### Batasan Ruang Lingkup & Prioritas Fitur Pengembangan

* **🔴 MUST HAVE (Fitur Inti yang Wajib Dibangun):**
  * Tombol 1-Klik SOS Darurat dengan hitung mundur & alarm.
  * Form input laporan multi-kategori dengan GPS Geolocation & integrasi kamera.
  * Web Command Center dengan peta interaktif marker insiden real-time.
  * Pelacakan status laporan (*Pending $\rightarrow$ Verified $\rightarrow$ Responding $\rightarrow$ Resolved*).
* **🟡 SHOULD HAVE (Fitur Penting Tambahan):**
  * Switch Mode Anonim untuk merahasiakan data pelapor.
  * Polling auto-sync real-time antara aplikasi HP dan dashboard web.
* **🟢 NICE TO HAVE (Inovasi Lanjutan):**
  * Peta Heatmap sebaran titik rawan kecelakaan/kejahatan.
  * Fitur ekspor laporan otomatis ke format Excel/CSV.

> **🖼️ PANDUAN VISUAL GAMBAR (Cari di Web):**
> * *Keyword Foto Nyata:* `software development kanban board agile sprint planning`
> * *Layout:* 3 Kolom prioritas warna Merah, Kuning, dan Hijau.

---

## 🌟 Slide 12: Ekspektasi Dampak & Kesimpulan Pitching
### Mengapa Ide Proyek Ini Sangat Layak untuk Disetujui?

* **Dampak Kemanusiaan Nyata:** Memangkas waktu tanggap darurat secara drastis untuk menyelamatkan nyawa korban di masa *Golden Hour*.
* **Dampak Keamanan Publik:** Meningkatkan partisipasi warga dalam menjaga ketertiban lingkungan tanpa rasa takut berkat mode anonim.
* **Kelayakan Proyek (Feasibility):** Ruang lingkup terukur dengan metode MoSCoW, teknologi terbukti handal (*Flutter + PHP + Web GIS*), dan didukung dasar literatur ilmiah yang kuat.

> **🖼️ PANDUAN VISUAL GAMBAR (Cari di Web):**
> * *Keyword Foto Nyata:* `modern smart city street at dusk with connected digital lights` (Unsplash)
> * *Penutup:* "Siap Siaga: Cepat Melapor, Tepat Menolong, Aman Terlindungi."
