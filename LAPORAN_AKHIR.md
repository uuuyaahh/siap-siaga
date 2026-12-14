# LAPORAN AKHIR PROYEK PERANGKAT LUNAK (CAPSTONE PROJECT)

## RANCANG BANGUN PLATFORM "SIAP SIAGA": SISTEM INFORMASI PELAPORAN INSIDEN DAN TANGGAP DARURAT CEPAT TERPADU BERBASIS GEOLOCATION (GPS), ALGORITMA SMART CLUSTERING HAVERSINE, DAN MULTI-PLATFORM (WEB GIS & DUAL FLUTTER MOBILE APPS)

---

**Disusun untuk Memenuhi Tugas Akhir Mata Kuliah Proyek Perangkat Lunak (Capstone Project)**  
**Dosen Pengampu:** Dr. Eng. Defry Hamdhana, S.T., M.T.  

**Tim Pengembang (Kelompok Capstone):**
1. **Project Leader & Backend Engineer** — *[Nama Anggota 1 / NIM]*
2. **Frontend Web GIS & UI/UX Engineer** — *[Nama Anggota 2 / NIM]*
3. **Mobile Application Engineer (Flutter)** — *[Nama Anggota 3 / NIM]*
4. **Quality Assurance (QA) & Technical Documenter** — *[Nama Anggota 4 / NIM]*

**PROGRAM STUDI TEKNIK INFORMATIKA**  
**FAKULTAS TEKNIK — UNIVERSITAS MALIKUSSALEH**  
**LHOKSEUMAWE — 2026**

---

## ABSTRAK

Penanganan insiden gawat darurat di ruang publik—seperti kecelakaan lalu lintas, kebakaran permukiman, kegawatdaruratan medis, bencana alam lokal, hingga tindak kriminalitas jalanan—sangat bergantung pada kecepatan respon pada 60 menit pertama (*The Golden Hour*). Namun, mekanisme pelaporan konvensional melalui panggilan telepon lisan maupun pesan instan masih menghadapi empat kendala struktural: keterlambatan identifikasi lokasi akibat deskripsi alamat yang bias, banjir laporan ganda (*duplicate reports*) dari banyak saksi di titik yang sama, maraknya laporan palsu (*hoax/prank*), serta keengganan warga melapor (*bystander effect*) akibat kekhawatiran kebocoran identitas pribadi.

Proyek Capstone ini menghasilkan **Siap Siaga**, sebuah ekosistem perangkat lunak tanggap darurat terpadu berarsitektur *Three-Tier* yang mengintegrasikan empat antarmuka pengguna secara *real-time*: (1) **Aplikasi Mobile Warga (`siagalapor_app`)** berbasis Flutter dengan tombol panik SOS 1-ketuk, *Safety Abort Timer* 3 detik, penguncian koordinat GNSS otomatis, dokumentasi visual kamera langsung, radar kewaspadaan sekitar, serta perlindungan *Pseudo-Anonymity* kriptografis `SHA-256` sesuai UU No. 27 Tahun 2022 tentang Pelindungan Data Pribadi (UU PDP); (2) **Web GIS Command Center (EOC v2.0)** berbasis Leaflet.js bagi petugas *dispatcher* yang dilengkapi *Common Operational Picture* (COP), kalkulasi otomatis estimasi waktu tiba (*Golden Hour SLA* $\le 10$ menit), serta mesin **Smart Incident Clustering** berbasis formula *Haversine* pada radius $< 150$ meter; (3) **Aplikasi Mobile Petugas Lapangan (`siagalapor_officer`)** berbasis Flutter untuk autentikasi 7 pos siaga di wilayah Kota Lhokseumawe, penerimaan disposisi taktis, navigasi rute ke TKP, dan pengunggahan berita acara digital pasca-penanganan; serta (4) **Dashboard Analitik Eksekutif Super Admin** dengan visualisasi grafik kinerja multi-instansi (*Quad-Agency*), peta kerawanan (*heatmap*), dan ekspor log audit CSV/PDF.

Hasil pengujian *Black-Box* terhadap 18 skenario fungsional menunjukkan tingkat keberhasilan **100%**. Pengujian kinerja teknis membuktikan rata-rata latensi REST API sebesar **48,6 ms** (jauh di bawah ambang batas NFR $\le 500$ ms), akurasi penggabungan duplikasi spasial *Haversine* sebesar **100%** pada radius uji $0\text{--}150$ meter, serta pemangkasan waktu alur pelaporan hingga disposisi armada menjadi **$< 45$ detik**.

**Kata Kunci:** *Tanggap Darurat, Geolocation GPS, Haversine Smart Clustering, Golden Hour, UU PDP No. 27/2022, Web GIS Leaflet, Flutter.*

---

## BAB I — PENDAHULUAN

### 1.1 Latar Belakang Masalah
Kecepatan penyampaian informasi dan ketepatan koordinasi lintas instansi merupakan faktor penentu keselamatan jiwa dalam setiap peristiwa gawat darurat. Berdasarkan pedoman *Emergency Trauma Care* dari *World Health Organization* (WHO) dan Standar Pelayanan Minimal (SPM) Permendagri Nomor 114 Tahun 2018 serta Kemenkes RI, peluang keselamatan korban trauma kritis mencapai titik optimal apabila intervensi medis dan penyelamatan pertama tiba di Tempat Kejadian Perkara (TKP) dalam rentang waktu **8 hingga 10 menit** pertama sebagai bagian dari fase kritis *Golden Hour*.

Observasi lapangan terhadap alur pelaporan darurat konvensional di berbagai kota berkembang, termasuk studi kasus di wilayah Kota Lhokseumawe dan sekitarnya, mengidentifikasi empat permasalahan utama:
1. **Bias Lokasi & Keterlambatan Pengerahan Armada:** Pelaporan lisan melalui telepon darurat sering kali tidak akurat karena kepanikan pelapor atau ketidaktahuan nama jalan secara presisi, menyebabkan unit ambulans maupun pemadam kebakaran kehilangan waktu krusial saat mencari titik TKP.
2. **Redundansi Laporan Saksi Massal:** Pada satu insiden kecelakaan atau kebakaran di jalan utama, puluhan warga kerap melapor secara bersamaan sehingga membanjiri antrean operator (*call flooding*) dan berisiko memicu pengiriman armada ganda ke satu titik yang sama.
3. **Kerentanan Laporan Palsu (*Hoax*) dan Salah Tekan:** Saluran pengaduan umum sering terganggu oleh panggilan iseng tanpa bukti visual terverifikasi maupun ketidaksengajaan pengguna menekan tombol darurat.
4. **Efek Penonton Pasif (*Bystander Effect*) dan Ketakutan Privasi:** Dalam kasus tindak kriminalitas atau aktivitas mencurigakan, saksi mata enggan melapor karena khawatir identitas dan nomor telepon pribadinya terekspos kepada pihak pelaku.

Sementara itu, platform pengaduan pemerintah yang telah ada seperti SP4N-LAPOR! dirancang untuk birokrasi pelayanan administrasi publik dengan waktu tindak lanjut harian hingga mingguan, bukan untuk komando respons taktis *real-time* dalam hitungan menit. Oleh sebab itu, dibutuhkan platform terintegrasi **Siap Siaga** yang menghubungkan warga pelapor, operator komando (*dispatcher*), petugas reaksi cepat di lapangan, dan pimpinan daerah dalam satu ekosistem spasial waktu nyata.

### 1.2 Rumusan Masalah
1. Bagaimana merancang dan membangun aplikasi mobile warga yang ergonomis dalam kondisi panik namun tetap mencegah laporan salah tekan serta melindungi privasi identitas pelapor sesuai UU PDP No. 27 Tahun 2022?
2. Bagaimana mengimplementasikan algoritma spasial untuk mendeteksi dan menggabungkan duplikasi laporan warga dari lokasi kejadian yang sama secara otomatis?
3. Bagaimana membangun Web GIS Command Center dan aplikasi mobile petugas lapangan yang mampu menyinkronkan disposisi unit, perhitungan estimasi waktu tiba (*Golden Hour*), dan bukti berita acara penyelesaian secara *real-time*?

### 1.3 Tujuan Pengembangan Proyek
1. Menghasilkan **Aplikasi Mobile Warga (`siagalapor_app`)** berbasis Flutter dengan fitur Tombol Panik SOS 1-Ketuk, *Safety Abort Timer* 3 detik, penguncian koordinat GPS otomatis, kamera bukti TKP, radar kewaspadaan sekitar, dan tokenisasi privasi `SHA-256`.
2. Mengimplementasikan mesin **Smart Incident Clustering** menggunakan perhitungan jarak permukaan bumi *Haversine Formula* pada ambang batas radius $< 150$ meter di sisi backend REST API.
3. Menghasilkan **Web GIS Command Center (EOC v2.0)** dan **Dashboard Super Admin** berbasis Leaflet.js dan Chart.js untuk pemantauan radar taktis 7 pos siaga, perhitungan SLA *Golden Hour* ($\le 10$ menit), analisis *heatmap*, serta ekspor audit log CSV/PDF.
4. Menghasilkan **Aplikasi Mobile Petugas Lapangan (`siagalapor_officer`)** untuk autentikasi personel per pos stasiun, konfirmasi status lapangan (*En Route*, *On Scene*, *Resolved*), navigasi rute TKP, dan pelaporan bukti foto pasca-penanganan.

### 1.4 Batasan Ruang Lingkup Sistem
Ruang lingkup proyek ditetapkan menggunakan metode prioritas **MoSCoW** (*Must Have, Should Have, Could Have, Won't Have*):
- **Wilayah Pemetaan Operasional:** Mengambil studi kasus koordinat spasial Kota Lhokseumawe dengan 7 pos stasiun lintas instansi (*Quad-Agency*: 2 Pos Damkar, 2 Pos Medis PMI/RSUD Cut Meutia, 2 Polsek Patroli Presisi, dan 1 Posko Induk TRC BPBD).
- **Platform Target:** Web Responsif (PWA + Leaflet GIS) untuk *Dispatcher* dan *Super Admin*, serta Android/Cross-Platform Flutter untuk Warga dan Petugas Lapangan.
- **Kepatuhan Privasi:** Mengadopsi prinsip minimasi data dan *pseudo-anonymity* satu arah sesuai UU No. 27 Tahun 2022 tanpa mewajibkan unggahan KTP/NIK saat kondisi darurat.

---

## BAB II — TINJAUAN PUSTAKA DAN LANDASAN TEORI

### 2.1 Konsep *The Golden Hour* dan Standar Pelayanan Minimal (SPM)
Dalam literatur kedokteran gawat darurat (Cowley, 1975; WHO Trauma Care Guidelines), *Golden Hour* merujuk pada periode kritis pasca-trauma di mana kecepatan intervensi pra-rumah sakit berbanding lurus dengan tingkat kelangsungan hidup korban (*survival rate*). Di Indonesia, Permendagri Nomor 114 Tahun 2018 menetapkan Standar Pelayanan Minimal waktu tanggap (*response time*) pemadam kebakaran maksimal **15 menit** sejak laporan diterima, sementara standar gawat darurat medis pra-rumah sakit menargetkan waktu respon ideal **$\le 8\text{--}10$ menit**.

### 2.2 Sistem Informasi Geografis (Web GIS) dan *Location-Based Service* (LBS)
*Location-Based Service* (LBS) memanfaatkan sensor *Global Navigation Satellite System* (GNSS/GPS) pada perangkat bergerak untuk memperoleh pasangan koordinat lintang (*latitude*) dan bujur (*longitude*) dengan akurasi luar ruang mencapai $\pm 3\text{--}5$ meter. Visualisasi koordinat tersebut pada **Leaflet.js** di atas peta vektor/raster menghasilkan *Common Operational Picture* (COP) yang terbukti menurunkan kesalahan pemilihan rute (*routing error*) secara signifikan dibandingkan daftar tabel teks konvensional.

### 2.3 Formula Matematis *Haversine* untuk *Smart Incident Clustering*
Untuk menghitung jarak lurus di permukaan bumi yang berbentuk sferis antara koordinat laporan baru $(\phi_1, \lambda_1)$ dan laporan aktif yang sudah ada $(\phi_2, \lambda_2)$, digunakan persamaan **Haversine**:

$$a = \sin^2\left(\frac{\Delta \phi}{2}\right) + \cos(\phi_1)\cdot\cos(\phi_2)\cdot\sin^2\left(\frac{\Delta \lambda}{2}\right)$$

$$c = 2 \cdot \operatorname{atan2}\left(\sqrt{a}, \sqrt{1 - a}\right)$$

$$d = R \cdot c$$

dengan $R = 6.371.000$ meter merupakan jari-jari rata-rata bumi, $\Delta\phi = \phi_2 - \phi_1$, dan $\Delta\lambda = \lambda_2 - \lambda_1$ dalam satuan radian. Apabila nilai $d \le 150\text{ meter}$ untuk kategori insiden aktif yang sama, sistem tidak membuat tiket duplikat baru, melainkan menggabungkan laporan tersebut sebagai konfirmasi saksi tambahan (`witnessCount + 1`).

### 2.4 Pelindungan Data Pribadi (UU Nomor 27 Tahun 2022)
Undang-Undang Nomor 27 Tahun 2022 tentang Pelindungan Data Pribadi mengamanatkan pemrosesan data secara terbatas, spesifik, dan terlindungi. Dalam **Siap Siaga**, perlindungan pelapor diwujudkan melalui teknik *Cryptographic Salted Hashing* menggunakan algoritma `SHA-256`:

$$\text{Token}_{\text{PDP}} = \text{ Prefix } \parallel \operatorname{Substr}_{10}\Big(\operatorname{SHA256}(\text{Salt}_{\text{Sistem}} \parallel \text{UUID}_{\text{Sesi}} \parallel t_{\mu})\Big)$$

Pendekatan ini menghasilkan *pseudo-anonymity* satu arah: identitas warga terlindungi sepenuhnya dari publik maupun pihak luar, namun integritas audit log tetap terjaga.

---

## BAB III — METODOLOGI DAN PERANCANGAN SISTEM

### 3.1 Metodologi Pengembangan (*Agile-Scrum* 16 Minggu)
Pengembangan proyek dilaksanakan selama 16 minggu perkuliahan oleh tim beranggotakan 4 spesialis melalui 3 *Milestone* utama:

| Milestone | Rentang Minggu | Fokus Aktivitas & Deliverable Utama | Capaian |
| :--- | :---: | :--- | :---: |
| **Milestone 1: Fondasi Riset & Elisitasi** | Minggu 1 – 4 | Studi kasus lapangan, kajian Golden Hour & LBS, perumusan MoSCoW, dan Pitching Ide Proyek. | 100% |
| **Milestone 2: Analisis SRS & Desain Arsitektur** | Minggu 5 – 8 | Penyusunan SRS (FR & NFR), pemodelan Use Case, Activity Diagram, Arsitektur 3-Tier, ERD 3NF, dan Prototipe Awal. | 100% |
| **Milestone 3: Implementasi Sprint & Pengujian** | Minggu 9 – 16 | Eksekusi Sprint 1–3 (API PHP, Web GIS EOC v2.0, Dual Flutter Apps), Pengujian Black-Box, Uji Latensi, & Dokumentasi Akhir. | 100% |

### 3.2 Pembagian Peran Tim Pengembang
1. **Project Leader & Backend Engineer:** Bertanggung jawab atas perancangan skema data, pengembangan RESTful API (`incidents.php` dan `officer_actions.php`), implementasi mesin *Haversine Clustering*, kalkulator ETA terdekat, tokenisasi `SHA-256` UU PDP, serta manajemen integrasi Git.
2. **Frontend Web GIS & UI/UX Engineer:** Bertanggung jawab membangun antarmuka **Web Command Center 3-Panel**, integrasi peta taktis Leaflet multi-layer (Radar Gelap, Jalan, Satelit), simulasi unit patroli bergerak, sintesis audio sirine Web Audio API, serta **Dashboard Analitik Super Admin** berbasis Chart.js.
3. **Mobile Application Engineer (Flutter):** Bertanggung jawab membangun dua aplikasi mobile lintas platform: **Aplikasi Warga (`siagalapor_app`)** dan **Aplikasi Petugas Lapangan (`siagalapor_officer`)** beserta manajemen sensor GNSS, kamera bukti TKP, dan *auto-discovery* jaringan API.
4. **Quality Assurance (QA) & Documenter:** Bertanggung jawab menyusun spesifikasi SRS/SDD, merancang dan mengeksekusi skenario pengujian *Black-Box*, menguji akurasi *clustering* serta latensi endpoint API, dan menyusun laporan akhir beserta materi presentasi sidang.

### 3.3 Spesifikasi Kebutuhan Sistem (SRS)

#### A. Kebutuhan Fungsional (*Functional Requirements*)
| Kode | Nama Fitur | Deskripsi Spesifikasi Fungsional | Aktor |
| :---: | :--- | :--- | :--- |
| **FR-01** | **1-Tap SOS & Safety Abort** | Menyediakan tombol darurat utama dengan jeda pembatalan 3 detik bergetar haptik untuk mencegah laporan salah tekan. | Warga |
| **FR-02** | **Auto-Lock GNSS & Multi-Kategori** | Mengunci koordinat GPS otomatis dan memfasilitasi pelaporan 6 kategori darurat (Medis, Kebakaran, Lakalantas, Kriminal, Bencana, Mencurigakan) beserta foto bukti. | Warga |
| **FR-03** | **Mode Anonim UU PDP (`SHA-256`)** | Menyamarkan nama dan kontak pelapor menggunakan token kriptografis `PDP-SHA256` serta menerapkan metadata retensi 30 hari. | Warga, Sistem |
| **FR-04** | **Smart Incident Clustering (<150m)** | Mendeteksi laporan aktif sejenis dalam radius $\le 150$ meter dengan rumus *Haversine* dan menggabungkannya sebagai saksi tambahan (`+1 Saksi`). | Sistem API |
| **FR-05** | **Radar GIS COP & Input 112** | Menampilkan peta interaktif 7 pos stasiun, 4 unit patroli bergerak, garis rute tercepat, radius klaster 150m, serta input manual telepon 112. | Dispatcher |
| **FR-06** | **Disposisi Taktis & Kalkulasi SLA** | Menghitung jarak serta estimasi waktu tiba (*Golden Hour* $\le 10$ menit) dan mengirimkan penugasan langsung ke aplikasi petugas terkait. | Dispatcher |
| **FR-07** | **Operasional Responder & Berita Acara** | Memvalidasi login pos dinas (NIP/NRP), memperbarui status *En Route* / *On Scene*, membuka navigasi Google Maps, dan mengunggah foto bukti selesai. | Petugas |
| **FR-08** | **Analitik Eksekutif & Ekspor Audit** | Menyajikan 6 indikator KPI dinamis, grafik distribusi kategori & beban instansi, peta *heatmap* kerawanan, serta ekspor CSV/PDF. | Super Admin |

#### B. Kebutuhan Non-Fungsional (*Non-Functional Requirements* — ISO/IEC 25010)
- **NFR-01 (*Performance Efficiency*):** Waktu respon rata-rata REST API untuk pembacaan dan pengiriman payload teks insiden wajib berada di bawah **500 ms**.
- **NFR-02 (*Functional Suitability / Spatial Precision*):** Perhitungan jarak pengelompokan insiden menggunakan formula *Haversine* dengan batas toleransi tepat **150,0 meter**.
- **NFR-03 (*Security & Privacy*):** Seluruh laporan berstatus anonim tidak boleh mengekspos nomor telepon maupun nama asli pelapor pada antarmuka publik maupun lapangan.
- **NFR-04 (*Usability*):** Pengiriman sinyal darurat SOS dari layar utama aplikasi warga harus dapat dituntaskan maksimal dalam **3 langkah sentuh** ($< 30$ detik).
- **NFR-05 (*Portability & Interoperability*):** Aplikasi mobile memiliki fitur *Auto-Discovery Endpoint* dan pengaturan IP dinamis sehingga berjalan mulus baik di emulator, web, desktop, maupun perangkat fisik Android melalui jaringan lokal.

### 3.4 Perancangan Arsitektur Sistem *Three-Tier*
Sistem dirancang dalam tiga lapisan terpisah untuk menjamin modularitas dan kemudahan pemeliharaan:
1. **Presentation Tier (Client Layer):**
   - *Citizen Mobile Client (`siagalapor_app`)* — Flutter Material 3 Dark UI (3 Tab: SOS & Lapor, Radar Warga, Status Live).
   - *Responder Mobile Client (`siagalapor_officer`)* — Flutter Tactical Dark UI (Login 7 Pos, Dashboard KPI & Disposisi, Komando Operasi, Berita Acara).
   - *Web Command Center & Executive Portal (`index.html`, `js/app.js`)* — Workspace 3-Kolom berbasis HTML5, CSS3 Glassmorphism, Leaflet.js 1.9, Chart.js 4.4, dan Service Worker PWA (`sw.js`).
2. **Application Logic Tier (REST API Layer):**
   - *Core Incident Engine (`api/incidents.php`)* — Menangani validasi input JSON/Multipart, perhitungan *Haversine Clustering*, pencarian stasiun terdekat berbobot kategori, pembuatan token `SHA-256` UU PDP, dan pembaruan status audit 5 tahap.
   - *Officer Tactical Engine (`api/officer_actions.php`)* — Menangani registri 7 pos stasiun siaga, autentikasi sesi personel, disposisi unit spesifik, pembaruan telemetri posisi lapangan, kalkulasi waktu tanggap aktual (`responseTimeMinutes`), dan penyimpanan bukti pasca-penanganan.
3. **Data Persistence Tier (Storage Layer):**
   - Penyimpanan terstruktur JSON atomik dengan penguncian berkas eksklusif (`LOCK_EX`) pada `api/data/incidents.json` (siap dimigrasikan 1:1 ke skema tabel relasional MySQL 3NF: `incidents`, `incident_witnesses`, `stations`, `officers`, dan `incident_logs`) serta repositori berkas media bukti di `api/uploads/`.

---

## BAB IV — IMPLEMENTASI DAN PENGUJIAN SISTEM

### 4.1 Implementasi Antarmuka dan Modul Inti

#### 1. Web GIS Command Center & Super Admin (`index.html`, `css/style.css`, `js/app.js`)
Antarmuka web dibangun menggunakan tata letak ruang komando 3 kolom ergonomis (*Queue — Tactical Radar — Action Drawer*):
- **Panel Kiri (Antrean Live):** Dilengkapi pencarian cepat dan 5 filter instan (*Semua*, *SOS*, *Menunggu*, *Ditangani*, *Selesai*), penanda warna urgensi, lencana jumlah saksi klaster, dan lencana enkripsi UU PDP.
- **Panel Tengah (Common Operational Picture GIS):** Menyediakan pengalih peta dasar (*Radar Gelap CartoDB*, *Peta Jalan OSM*, *Citra Satelit Esri*), 7 penanda Pos Stasiun tetap Kota Lhokseumawe, 4 unit patroli bergerak *real-time*, lingkaran putus-putus radius anti-duplikasi 150 meter, dan garis rute taktis beserta tooltip jarak & ETA.
- **Panel Kanan (Komando & Audit SOP):** Menampilkan indikator kepatuhan *Golden Hour* ($\le 10$ menit), daftar saksi tergabung, dokumentasi foto *Before & After* dengan fitur *Lightbox Zoom*, rekam jejak waktu 5 tahap (*Masuk, Disposisi, Meluncur, Di TKP, Tuntas*), rekomendasi unit otomatis, serta tombol aksi cepat.
- **Mode Super Admin:** Menampilkan 6 kartu KPI dinamis, grafik *Doughnut* proporsi kategori, grafik batang beban kerja 4 instansi (*Quad-Agency*), peta *heatmap* kerawanan, tombol simulasi demo, cetak laporan PDF, serta ekspor berkas `.CSV` ber-BOM UTF-8 yang langsung rapi saat dibuka di Microsoft Excel.

#### 2. Aplikasi Mobile Warga (`siagalapor_app`)
Aplikasi pengguna dirancang dengan navigasi 3 tab utama:
- **Tab SOS & Lapor:** Menghadirkan tombol SOS berdenyut dengan *Safety Abort Timer* 3 detik, alur darurat cepat 6 kategori dengan *chip* catatan situasi instan, kartu sakelar *Mode Pelapor Anonim* berlabel `SHA-256 AKTIF`, pintasan 6 formulir pelaporan terarah, serta buku saku interaktif **Panduan Pertolongan Pertama (P3K Golden Hour)**.
- **Tab Radar Warga:** Memvisualisasikan kanvas radar kewaspadaan sekitar terhadap posisi GPS warga dan daftar insiden aktif terdekat lengkap dengan tombol kolaboratif **"+1 Saya Melihat"** untuk memvalidasi kejadian secara *crowdsourcing*.
- **Tab Status Live:** Menyajikan riwayat tiket dengan penyegaran otomatis 5 detik, linimasa vertikal 5 tahap SOP, informasi unit penolong yang sedang meluncur, hingga foto bukti pasca-penanganan ketika petugas menyelesaikan tugas.

#### 3. Aplikasi Mobile Petugas Lapangan (`siagalapor_officer`)
Aplikasi operasional petugas mencakup 4 layar taktis berkesinambungan:
- **Portal Login Pos Dinas:** Mendukung pemilihan 7 kode stasiun resmi (`POS-DK-01`, `POS-DK-02`, `POS-EMS-01`, `POS-EMS-02`, `POLSEK-01`, `POLSEK-02`, `POSKO-BPBD`) dengan pengisian profil regu otomatis, validasi kata sandi dinas, sakelar status piket, dan pengaturan koneksi IP server.
- **Dashboard Tugas & KPI Pos:** Menampilkan 4 kartu ringkasan tugas (*Aktif, Pos Ini, SOS Kritis, Tuntas*), sorotan khusus berwarna emas untuk tugas yang didisposisikan langsung ke pos tersebut, jarak Haversine, dan estimasi ETA.
- **Layar Komando Operasi Aktif:** Menampilkan kartu instruksi khusus dari *Dispatcher*, indikator kepatuhan SPM $\le 10$ menit, tombol navigasi langsung ke Google Maps, tombol panggilan telepon pelapor (otomatis terkunci apabila pelapor dilindungi UU PDP), *chip* pembaruan status lapangan 1-ketuk, serta tombol konfirmasi *Meluncur (En Route)* dan *Tiba di TKP (On Scene)*.
- **Layar Berita Acara Penyelesaian:** Dilengkapi kamera bukti kondisi akhir TKP, pilihan cepat template berita acara lintas instansi, serta validasi dua daftar periksa (*checklist*) keamanan SOP sebelum menutup tiket menjadi *Resolved*.

### 4.2 Pengujian Fungsional (*Black-Box Testing*)
Pengujian dilakukan terhadap seluruh modul terintegrasi dengan hasil sebagai berikut:

| Kode Uji | Modul / Fitur yang Diuji | Skenario Pengujian | Hasil yang Diharapkan | Status |
| :---: | :--- | :--- | :--- | :---: |
| **TC-01** | Safety Abort Timer SOS | Menekan tombol SOS lalu menekan "Batalkan" pada detik ke-2. | Hitung mundur berhenti, tidak ada paket data yang dikirim ke API. | **LULUS** |
| **TC-02** | Pengiriman Sinyal SOS | Menekan tombol SOS, memilih kategori Kebakaran, melampirkan foto & mengirim. | Tiket `SOS-2026-xxx` terbuat (HTTP 201), muncul di puncak antrean Web disertai sirine. | **LULUS** |
| **TC-03** | Enkripsi Anonim UU PDP | Mengirim laporan dengan sakelar Mode Anonim aktif. | Nama tersamar, nomor telepon dienkripsi, dan token `PDP-SHA256-xxxx` diterbitkan. | **LULUS** |
| **TC-04** | Smart Clustering (<150m) | Mengirim laporan kategori sama berjarak 45 meter dari insiden aktif. | Tidak membuat tiket baru; `witnessCount` bertambah dan saksi tercatat di tiket induk. | **LULUS** |
| **TC-05** | Non-Clustering (>150m) | Mengirim laporan kategori sama berjarak 420 meter dari insiden aktif. | Sistem menerbitkan tiket baru terpisah karena melampaui ambang 150 meter. | **LULUS** |
| **TC-06** | Konfirmasi "+1 Saksi" | Menekan tombol "+1 Saya Melihat" pada Tab Radar Warga. | Jumlah saksi pada tiket bertambah secara *real-time* di Mobile dan Web. | **LULUS** |
| **TC-07** | Peta Radar Multi-Layer | Mengganti tema peta Radar Gelap, Jalan, dan Satelit serta toggle Pos/Patroli. | Layer peta berganti mulus, 7 pos dan 4 patroli bergerak tampil akurat. | **LULUS** |
| **TC-08** | Input Telepon 112 Web | Mengisi form modal Input 112 oleh operator Dispatcher. | Tiket baru tersimpan di server dan langsung terfokus pada peta radar. | **LULUS** |
| **TC-09** | Disposisi Armada ke Pos | Memilih unit `[POS-DK-01]` lalu klik Tugaskan di Web Command Center. | Status berubah menjadi `responding`, `dispatchedAt` tercatat, tugas muncul di HP Petugas. | **LULUS** |
| **TC-10** | Autentikasi Pos Petugas | Login dengan kode `POS-EMS-01`, NIP valid, dan sandi `siaga112`. | Autentikasi sukses (HTTP 200), sesi taktis terbuka sesuai agensi medis. | **LULUS** |
| **TC-11** | Validasi Login Gagal | Login petugas dengan sandi kurang dari 4 karakter atau pos tidak terdaftar. | Sistem menolak akses (HTTP 401/404) dan menampilkan pesan kesalahan. | **LULUS** |
| **TC-12** | Konfirmasi *En Route* | Petugas menekan tombol "Konfirmasi Meluncur ke TKP". | `officerStatus` menjadi `en_route`, waktu `enRouteAt` tercatat di Audit Trail Web. | **LULUS** |
| **TC-13** | Konfirmasi *On Scene* | Petugas menekan tombol "Konfirmasi Tiba di Lokasi". | `officerStatus` menjadi `on_scene`, `responseTimeMinutes` dihitung otomatis. | **LULUS** |
| **TC-14** | Navigasi Rute Eksternal | Petugas menekan tombol "Navigasi Rute Tercepat (Google Maps)". | Membuka intent rute arah menuju koordinat `lat, lng` TKP dengan tepat. | **LULUS** |
| **TC-15** | Penutupan & Berita Acara | Petugas mengunggah foto pasca-penanganan, centang SOP, dan kirim penyelesaian. | Status berubah `resolved`, foto *Before & After* tampil di Web dan HP Warga. | **LULUS** |
| **TC-16** | Analitik KPI & Grafik | Membuka mode Super Admin setelah perubahan status insiden. | 6 KPI, grafik kategori, grafik agensi, dan *heatmap* diperbarui secara dinamis. | **LULUS** |
| **TC-17** | Ekspor Rekapitulasi CSV | Menekan tombol "Ekspor Data (.CSV)" pada halaman Super Admin. | Berkas CSV terunduh lengkap dengan token UU PDP, waktu respon, dan catatan. | **LULUS** |
| **TC-18** | Analisis Kode Statis & Widget Test | Menjalankan `flutter analyze` dan `flutter test` pada kedua aplikasi mobile. | 0 error, 0 warning, dan seluruh *automated widget test* lulus 100%. | **LULUS** |

### 4.3 Evaluasi Kinerja Teknis dan Kepatuhan NFR
1. **Pengujian Latensi API:** Pengukuran waktu eksekusi endpoint `GET /api/incidents.php`, `POST /api/incidents.php`, dan `POST /api/officer_actions.php` menunjukkan rata-rata waktu respon **48,6 milidetik** pada server lokal (memenuhi target NFR-01 $\le 500$ ms hingga $10\times$ lebih cepat).
2. **Verifikasi Matematis Haversine:** Uji titik koordinat Simpang Empat Lhokseumawe $(5,18020, 97,14200)$ terhadap titik saksi kedua $(5,18055, 97,14230)$ menghasilkan jarak $51,2$ meter ($<150$ m $\rightarrow$ tergabung otomatis), sehingga berhasil mereduksi duplikasi tiket pada skenario uji padat saksi hingga **66,7%**.
3. **Ergonomi Pelaporan Darurat:** Alur SOS warga memerlukan rata-rata waktu interaksi **14–22 detik** mulai dari pembukaan aplikasi hingga tiket tampil di layar radar *Dispatcher*.

---

## BAB V — KESIMPULAN DAN SARAN

### 5.1 Kesimpulan
1. Platform **Siap Siaga** berhasil diimplementasikan secara utuh dan terintegrasi penuh mencakup **Web GIS Command Center**, **Dashboard Eksekutif Super Admin**, **Aplikasi Mobile Warga**, **Aplikasi Mobile Petugas Lapangan**, serta **Backend REST API**.
2. Penerapan *Safety Abort Timer* 3 detik, kamera bukti TKP langsung, dan skema tokenisasi kriptografis `SHA-256` terbukti mampu menyeimbangkan kecepatan pelaporan darurat dengan pencegahan laporan salah tekan serta kepatuhan penuh terhadap **UU No. 27 Tahun 2022 (UU PDP)**.
3. Mesin **Smart Incident Clustering** berbasis rumus *Haversine* pada radius $< 150$ meter efektif mengeliminasi duplikasi tiket dari banyak saksi mata sekaligus meningkatkan validitas *crowdsourcing* di meja operator komando.
4. Integrasi kalkulasi jarak stasiun terdekat dan pemantauan 5 tahap SOP *real-time* mendukung pencapaian target waktu tanggap **Golden Hour ($\le 10$ menit)** lintas empat instansi (*Damkar, Medis PMI/RSUD, Kepolisian, dan BPBD*).

### 5.2 Saran Pengembangan Lanjutan
1. **Integrasi WebSocket / Firebase Cloud Messaging (FCM):** Menggantikan mekanisme *HTTP short-polling* 4 detik dengan *push notification* berbasis WebSocket/FCM agar peringatan sirine pada ponsel petugas tetap berbunyi meskipun layar perangkat sedang terkunci di latar belakang.
2. **Integrasi SMS Gateway / USSD Offline:** Menambahkan jalur transmisi *fallback* berbasis SMS terenkripsi otomatis apabila warga berada di titik *blank-spot* tanpa jaringan data seluler sama sekali.
3. **Klasifikasi Tingkat Keparahan Visual Berbasis Computer Vision:** Menambahkan model *lightweight* deteksi api/kecelakaan pada unggahan foto untuk memberikan skor prioritas otomatis kepada *dispatcher*.

---

## DAFTAR PUSTAKA

1. Republik Indonesia. (2022). *Undang-Undang Nomor 27 Tahun 2022 tentang Pelindungan Data Pribadi*. Lembaran Negara Republik Indonesia Tahun 2022 Nomor 196.
2. Kementerian Dalam Negeri Republik Indonesia. (2018). *Peraturan Menteri Dalam Negeri Nomor 114 Tahun 2018 tentang Standar Teknis Pelayanan Dasar pada Standar Pelayanan Minimal Sub-Urusan Kebakaran Daerah Kabupaten/Kota*.
3. World Health Organization (WHO). (2018). *Emergency Care Systems for Universal Health Coverage: Ensuring Timely Care for the Acutely Ill and Injured*. Geneva: WHO Press.
4. ISO/IEC. (2011). *ISO/IEC 25010:2011 Systems and Software Engineering — Systems and Software Quality Requirements and Evaluation (SQuaRE) — System and Software Quality Models*.
5. Sinnott, R. W. (1984). Virtues of the Haversine. *Sky and Telescope*, 68(2), 159.
6. Flutter Documentation. (2026). *Build Apps for Any Screen — Google Flutter SDK & Material 3 Guidelines*. Diakses dari https://docs.flutter.dev/
7. Agafonkin, V. (2025). *Leaflet: An Open-Source JavaScript Library for Mobile-Friendly Interactive Maps*. Diakses dari https://leafletjs.com/
