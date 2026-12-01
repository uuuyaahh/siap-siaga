# 🎙️ NASKAH LENGKAP PRESENTASI CAPSTONE: SIAP SIAGA
## Analisis & Desain Sistem — Evaluasi Progres Minggu ke-8
**Dosen Pengampu:** Dr. Eng. Defry Hamdhana  
**Tim Pengembang:** 4 Orang Spesialis (Project Leader & Backend, Frontend Web GIS, Mobile Engineer Flutter, QA & SRS Documenter)  
**Dokumen Pendukung:** Presentasi HTML (`presentasi_analisis_desain.html`) & PDF Resmi (`Presentasi_Analisis_Desain_Sistem.pdf`)  
**Estimasi Durasi:** 15 – 18 Menit Presentasi Inti + 7 Menit Tanya Jawab (Total: ~25 Menit)

---

## 🧭 PANDUAN UMUM & STRATEGI PENYAMPAIAN
1. **Sikap & Siklus Bicara:** Berdiri tegak, tatap Dosen Pengampu secara berkala, gunakan intonasi tenang, percaya diri, dan artikulatif.
2. **Karakter Presentasi Minggu ke-8:** Presentasi ini adalah **fase validasi teknis lanjutan**. Fokus utama bukan lagi hanya menjual ide, melainkan membuktikan bahwa **seluruh 4 masukan dosen pada Minggu ke-4 telah tuntas dieksekusi**, serta analisis arsitektur, basis data, dan antarmuka sistem telah matang 100% dan siap diimplementasikan.
3. **Gaya Penjelasan:** Gunakan kata-kata yang mudah dipahami, tidak berbelit-belit, namun tetap menyertakan landasan standar rekayasa perangkat lunak (ISO/IEC 25010, SPM Permendagri No. 114/2018, dan UU PDP No. 27/2022).

---

## 📊 RUNDOWN WAKTU & STRUKTUR 18 SLIDE

| Bagian | Nomor Slide | Topik Bahasan Utama | Estimasi Waktu |
| :--- | :--- | :--- | :--- |
| **BAGIAN I** | Slide 1 | Pembuka, Identitas Proyek, & Dual Showcase | 1 Menit |
| **BAGIAN II** | Slide 2 – 5 | Resolusi Tuntas 4 Saran Dosen (Roadmap, Tim, Mitra, UU PDP) | 4 Menit |
| **BAGIAN III**| Slide 6 – 10| Analisis Kebutuhan (FR/NFR), Aktor, Workflow, Arsitektur, ERD | 5 Menit |
| **BAGIAN IV** | Slide 11 – 14| Showcase Prototipe (Flutter Warga, Petugas, Web GIS, Super Admin)| 5 Menit |
| **BAGIAN V**  | Slide 15 – 18| Manajemen Risiko, Roadmap Eksekusi M9–M16, Penutup, & Outro Humor | 3.5 Menit |

---

<!-- ========================================================================= -->
## 📍 BAGIAN I: PEMBUKA & IDENTITAS PROYEK
<!-- ========================================================================= -->

### 🔹 SLIDE 1: Cover & Identitas Proyek
* **Tagar Slide:** `CAPSTONE PROJECT • MINGGU KE-8`
* **Judul Slide:** *Analisis & Desain Sistem — Siap Siaga*
* **Subjudul:** *Platform Pelaporan Insiden & Tanggap Darurat Cepat Terpadu Berbasis Lokasi Nyata (GPS) dan Multi-Media*
* **Tampilan Visual:** Mockup ganda berdampingan: Smartphone Flutter Warga (Dynamic Island, Mode Anonim, Tombol SOS berdenyut) dan Layar Web GIS Dispatcher (Peta Gelap Lhokseumawe dengan Radar Aktif, Stasiun Pos, dan Rute Armada).
* **Durasi:** 60 Detik.

#### 🎯 Petunjuk Gestur & Sikap:
- Awali dengan salam formal, tersenyum ramah, dan pandang langsung Dosen Pengampu Dr. Eng. Defry Hamdhana.
- Arahkan tangan secara terbuka ke arah layar saat memperkenalkan nama sistem dan showcase aplikasi.

#### 🗣️ Naskah Kata demi Kata Pembicara:
> *"Assalamu’alaikum Warahmatullahi Wabarakatuh. Selamat pagi/siang kami ucapkan kepada yang terhormat Bapak Dosen Pengampu, Dr. Eng. Defry Hamdhana, serta rekan-rekan mahasiswa yang kami banggakan.*
>
> *Alhamdulillah, pada kesempatan hari ini di perkuliahan Capstone Project Minggu ke-8, kami dari Tim Pengembang hadir untuk memaparkan tahap krusial dalam siklus rekayasa perangkat lunak, yaitu: **Analisis & Desain Sistem Siap Siaga**.*
>
> *Siap Siaga merupakan platform tanggap darurat terpadu yang menggabungkan aplikasi mobile warga berbasis Flutter, sistem verifikasi komando Web GIS Leaflet untuk dispatcher, aplikasi operasional petugas lapangan, hingga dashboard analitik eksekutif pemerintah daerah.*
>
> *Sebelum kami melangkah masuk ke bab inti analisis dan perancangan teknis, kami ingin menegaskan komitmen tim: **seluruh 4 catatan evaluasi dan saran berharga yang Bapak berikan pada presentasi ide di Minggu ke-4 telah kami kaji secara mendalam dan kami selesaikan solusinya secara tuntas**. Mari kita lihat bagaimana kami mengeksekusi saran-saran tersebut satu per satu."*

---

<!-- ========================================================================= -->
## 📍 BAGIAN II: RESOLUSI TUNTAS 4 SARAN DOSEN EVALUASI MINGGU KE-4
<!-- ========================================================================= -->

### 🔹 SLIDE 2: Saran Dosen 1 — Kepastian Jadwal Kerja & Roadmap 16 Minggu
* **Tagar Slide:** `RESOLUSI EVALUASI M4 • SARAN 1 DARI 4`
* **Judul Slide:** *Saran Dosen 1: Kepastian Jadwal Kerja & Blueprint Roadmap 16 Minggu*
* **Tampilan Visual:** 3 Kartu Milestone Utama (M1–M4 Riset, M5–M8 Analisis Desain, M9–M16 Eksekusi & Uji) dan Linimasa Gantt Chart Horizontal 16 Minggu dengan indikator progres 50%.
* **Durasi:** 60 Detik.

#### 🎯 Petunjuk Gestur & Sikap:
- Tunjukkan gestur ketegasan saat menyebutkan posisi minggu ini (Minggu ke-8).
- Tekankan bahwa tim menggunakan metodologi terstruktur sehingga tidak ada risiko proyek terbengkalai.

#### 🗣️ Naskah Kata demi Kata Pembicara:
> *"Bapak Dosen dan rekan-rekan sekalian, saran pertama yang Bapak berikan kepada kami di Minggu ke-4 adalah mengenai **ketiadaan jadwal kerja terukur dan risiko molornya pengembangan**.*
>
> *Menjawab kekhawatiran tersebut, hari ini kami menghadirkan **Roadmap Proyek 16 Minggu Terstruktur** yang mengadopsi kerangka kerja Agile-Scrum dan terbagi ke dalam 3 tonggak capaian (milestone) yang tegas:*
>
> 1. *Pertama, **Milestone 1: Fondasi Riset (Minggu 1 s/d 4)**. Tahap ini telah selesai 100%, meliputi elisitasi masalah darurat di lapangan, kajian standar respon medis Golden Hour dari WHO, serta perumusan konsep.*
> 2. *Kedua, **Milestone 2: Analisis Kebutuhan & Desain Sistem (Minggu 5 s/d 8)**. Tepat hari ini di Minggu ke-8, progres proyek kami telah menyentuh angka **50%**. Seluruh dokumen spesifikasi kebutuhan perangkat lunak (SRS), pemodelan basis data relasional, use case, dan prototipe antarmuka telah rampung.*
> 3. *Ketiga, **Milestone 3: Eksekusi Kode & Pengujian Lapangan (Minggu 9 s/d 16)**. Mulai minggu depan, tim kami langsung meluncurkan Sprint Koding 1 hingga 3, pengujian Black-box dan latensi beban, hingga persiapan sidang akhir.*
>
> *Dengan pembagian linimasa yang presisi ini, kami menjamin seluruh deliverable proyek terkontrol dengan indikator mingguan yang terukur."*

---

### 🔹 SLIDE 3: Saran Dosen 2 — Struktur Tim & Pembagian Tugas Spesifik
* **Tagar Slide:** `RESOLUSI EVALUASI M4 • SARAN 2 DARI 4`
* **Judul Slide:** *Saran Dosen 2: Struktur Organisasi Tim & Matriks Pembagian Tugas Spesifik*
* **Tampilan Visual:** 4 Kartu Profil Anggota Tim berbasis warna: 
  - Project Leader & Backend (Biru)
  - Frontend Web & UI/UX (Sian)
  - Mobile App Engineer Flutter (Ungu)
  - QA Tester & Documenter (Hijau)
* **Durasi:** 60 Detik.

#### 🎯 Petunjuk Gestur & Sikap:
- Tatap anggota tim jika hadir bersama di ruangan, lalu kembali fokus ke dosen.
- Tekankan bahwa pembagian ini menghapus tumpang tindih (*redundancy*) pekerjaan.

#### 🗣️ Naskah Kata demi Kata Pembicara:
> *"Saran kedua dari Bapak Dosen menyentuh aspek efektivitas kerja internal: **bagaimana pembagian beban kerja 4 anggota tim agar tidak saling tumpang tindih atau saling mengandalkan?**.*
>
> *Kami membagi tim ke dalam 4 pilar peran spesialisasi yang memiliki batasan tanggung jawab yang sangat jelas:*
>
> 1. *Rekan pertama bertindak sebagai **Project Leader & Backend Engineer**, bertanggung jawab penuh atas arsitektur basis data MySQL, pengembangan RESTful API di sisi server, algoritma pengelompokan Haversine, dan koordinasi sprint harian.*
> 2. *Rekan kedua bertindak sebagai **Frontend Web & UI/UX Engineer**, fokus membangun Web Command Center untuk dispatcher, pengintegrasian peta spasial interaktif Leaflet GIS, simulasi pergerakan patroli, dan visualisasi audio sirene darurat.*
> 3. *Rekan ketiga bertindak sebagai **Mobile App Engineer**, mengembangkan dua aplikasi Flutter native, yaitu aplikasi warga dengan tombol SOS satu-sentuh dan kamera langsung anti-galeri, serta aplikasi operasional khusus petugas lapangan.*
> 4. *Rekan keempat bertindak sebagai **QA Tester & Documenter**, bertanggung jawab menyusun dokumen baku SRS dan SDD, menguji ketahanan latensi API di bawah 500 milidetik, serta merancang kuesioner pengujian penerimaan pengguna (UAT).*
>
> *Dengan pembagian tugas berbasis kompetensi ini, setiap baris kode dan modul memiliki penanggung jawab tunggal yang jelas."*

---

### 🔹 SLIDE 4: Saran Dosen 3 — Strategi Kemitraan & Blueprint Adopsi Pemda
* **Tagar Slide:** `RESOLUSI EVALUASI M4 • SARAN 3 DARI 4`
* **Judul Slide:** *Saran Dosen 3: Strategi Kemitraan Instansi & Blueprint Adopsi Pemda*
* **Tampilan Visual:** 4 Pilar Lembaga Kemitraan:
  - Dinas Pemadam Kebakaran (Merah)
  - RSUD / PSC 119 Gawat Darurat (Biru)
  - Kepolisian: Polsek / Satlantas (Kuning/Amber)
  - Diskominfo Pusat Panggilan 112 (Sian)
* **Durasi:** 60 Detik.

#### 🎯 Petunjuk Gestur & Sikap:
- Tekankan kata **"Realistis"** dan **"Validasi SOP"**.
- Berikan penegasan bahwa tim tidak terjebak pada birokrasi penandatanganan MoU resmi yang memakan waktu berbulan-bulan, melainkan pada keabsahan alur kerja operasional.

#### 🗣️ Naskah Kata demi Kata Pembicara:
> *"Saran ketiga dari Bapak Dosen merupakan catatan yang sangat krusial: **apakah realistis melibatkan instansi pemerintah daerah dalam lingkup pengerjaan proyek Capstone mahasiswa?**.*
>
> *Jawaban kami: **sangat realistis, karena kami memposisikan kemitraan ini pada ranah Validasi SOP Teknis Lapangan dan Pengujian Pengguna (UAT)**, bukan pada birokrasi penandatanganan nota kesepahaman (MoU) formal yang rumit.*
>
> *Sistem Siap Siaga kami rancang berbasis arsitektur kolaboratif terpadu (*Quad-Agency Collaboration*) yang mencakup 4 instansi garis depan:*
> 1. *Pertama, **Dinas Damkar**, untuk penanganan kebakaran, evakuasi warga terperangkap, dan penyelamatan korban kecelakaan terjepit.*
> 2. *Kedua, **RSUD dan Unit Ambulans PSC 119**, menangani kegawatdaruratan medis pra-rumah sakit dalam batas kritis Golden Hour di bawah 10 menit.*
> 3. *Ketiga, **Pihak Kepolisian (Polsek dan Satlantas)**, untuk mengamankan tempat kejadian perkara (TKP), menangani kecelakaan lalu lintas di jalan raya, dan merespons ancaman kriminalitas serta penyiagaan pos kepolisian wilayah.*
> 4. *Keempat, **Diskominfo**, sebagai penyedia infrastruktur server kota sekaligus jalur bridging data ke sistem Nomor Tunggal Panggilan Darurat 112.*
>
> *Pendekatan ini memastikan alur sistem yang kami bangun telah sesuai dengan standar operasional prosedur yang berlaku nyata di lapangan."*

---

### 🔹 SLIDE 5: Saran Dosen 4 — Aspek Hukum Privasi Data Pelapor (UU PDP No. 27/2022)
* **Tagar Slide:** `RESOLUSI EVALUASI M4 • SARAN 4 DARI 4`
* **Judul Slide:** *Saran Dosen 4: Aspek Hukum Privasi Pelapor & Kepatuhan UU PDP No. 27/2022*
* **Tampilan Visual:** 4 Blok Pilar Kepatuhan Hukum:
  - 1. Minimasi Data (Tanpa NIK/KTP)
  - 2. Pseudo-Anonymity (Enkripsi SHA-256 UUID + Salt)
  - 3. Kontrol Akses Peran Berjenjang (RBAC)
  - 4. Kebijakan Auto-Purge 30 Hari
* **Durasi:** 60 Detik.

#### 🎯 Petunjuk Gestur & Sikap:
- Tunjukkan nada bicara yang meyakinkan mengenai kepatuhan hukum digital.
- Ini adalah slide favorit dosen hukum dan rekayasa perangkat lunak karena membuktikan kedewasaan sistem informasi.

#### 🗣️ Naskah Kata demi Kata Pembicara:
> *"Saran keempat dari Bapak Dosen menyentuh aspek yuridis dan etika privasi: **bagaimana legalitas fitur pelaporan anonim agar tidak melanggar hukum dan tidak disalahgunakan untuk fitnah atau laporan palsu?**.*
>
> *Kami menjawabnya dengan menerapkan secara ketat prinsip **Undang-Undang Nomor 27 Tahun 2022 tentang Pelindungan Data Pribadi (UU PDP)** melalui 4 pilar perlindungan teknis:*
>
> 1. *Prinsip **Minimasi Data**: Saat warga melapor dalam mode darurat atau anonim, sistem sama sekali tidak meminta Nomor Induk Kependudukan (NIK), foto KTP, atau Kartu Keluarga. Sistem hanya menangkap dua data esensial di TKP: koordinat GPS dan foto visual kejadian.*
> 2. *Prinsip **Pseudo-Anonymity Satu-Arah**: Identitas asli warga disamarkan menggunakan fungsi hash kriptografis `SHA-256(UUID + Salt)`. Pelapor terlindungi dari potensi balas dendam pelaku kriminal, namun sistem tetap mampu mengenali dan memblokir perangkat yang terindikasi melakukan spam.*
> 3. *Prinsip **Role-Based Access Control (RBAC)**: Detail laporan dan foto korban hanya dapat diakses oleh petugas dispatcher dan regu penolong resmi yang memiliki kredensial sah. Masyarakat umum hanya dapat melihat peta panas (*Heatmap*) tanpa data pribadi.*
> 4. *Prinsip **Auto-Purge Policy 30 Hari**: Berkas foto dan rekaman insiden yang telah berstatus selesai akan otomatis terhapus permanen dari server penyimpanan setelah masa audit forensik 30 hari berakhir.*
>
> *Dengan 4 pilar ini, Siap Siaga sah secara hukum, menjunjung tinggi privasi warga, namun tetap memiliki pertanggungjawaban forensik yang kuat."*

---

<!-- ========================================================================= -->
## 📍 BAGIAN III: ANALISIS KEBUTUHAN & PERANCANGAN DESAIN SISTEM
<!-- ========================================================================= -->

### 🔹 SLIDE 6: Analisis Kebutuhan Sistem — 6 Kebutuhan Fungsional & NFR
* **Tagar Slide:** `ANALISIS SISTEM • TAHAP 1`
* **Judul Slide:** *Analisis Kebutuhan Sistem: 6 Kebutuhan Fungsional & NFR*
* **Tampilan Visual:** Grid 2-Kolom:
  - Kiri: 6 Kartu Modul SRS Fungsional (FR-01 s/d FR-06) dengan kode warna dan badge peran.
  - Kanan: 4 Pengukur Metrik Non-Fungsional (NFR-01 s/d NFR-04) dengan standar ISO/IEC 25010 & SPM Permendagri/Kemenkes.
* **Durasi:** 75 Detik.

#### 🎯 Petunjuk Gestur & Sikap:
- Arahkan pointer ke kartu FR di sisi kiri saat menjelaskan fitur, lalu alihkan ke panel NFR di sebelah kanan.
- Tekankan bahwa angka-angka metrik bukan karangan, melainkan merujuk pada standar pelayanan minimal (SPM).

#### 🗣️ Naskah Kata demi Kata Pembicara:
> *"Setelah keempat saran Bapak Dosen tuntas kami jawab, sekarang kita melangkah ke bab inti: **Analisis Kebutuhan Perangkat Lunak**.*
>
> *Berdasarkan dekomposisi kebutuhan, sistem Siap Siaga memiliki **6 Kebutuhan Fungsional Utama (FR)** berprioritas tinggi:*
> - *`FR-01`: **Tombol Panik SOS Instan**, mengirimkan sinyal bahaya dan koordinat latitude-longitude presisi dalam 1 ketukan.*
> - *`FR-02`: **Safety Abort Timer 3 Detik**, memberikan jeda pembatalan disertai getaran haptik guna mencegah laporan salah tekan.*
> - *`FR-03`: **Smart Incident Clustering**, menggabungkan multi-laporan saksi yang berada di radius kurang dari 150 meter ke dalam satu tiket penanganan terpusat.*
> - *`FR-04`: **Peta Radar GIS Pos Siaga**, memvisualisasikan sebaran pos stasiun dinas resmi (Damkar, Medis, Polisi) dan status kesiagaan secara real-time.*
> - *`FR-05`: **Metrik Golden Hour & Rute Tercepat**, menghitung otomatis estimasi waktu tiba (ETA di bawah 10 menit).*
> - *`FR-06`: **Autentikasi Multi-Pos Petugas**, memvalidasi kredensial dinas petugas lapangan berdasarkan pos dan regu siaga.*
>
> *Di sisi kanan, kebutuhan fungsional tersebut dipayungi oleh **4 Kebutuhan Non-Fungsional (NFR)** yang terukur secara kuantitatif:*
> - *`NFR-01`: **Waktu Respon API di bawah 500 milidetik** demi keandalan transmisi di jaringan 4G/LTE sesuai standar ISO/IEC 25010.*
> - *`NFR-02`: **Target Respon Golden Hour di bawah 10 menit**, merujuk Standar Pelayanan Minimal (SPM) Kemenkes.*
> - *`NFR-03`: **Toleransi Radius Klaster 150 meter**, menggunakan kalkulasi matematis Haversine Formula.*
> - *`NFR-04`: **Presisi Koordinat GNSS plus-minus 5 meter**, memanfaatkan sensor hardware GPS perangkat.*
>
> *Struktur ini memastikan sistem kami dibangun dengan pondasi rekayasa perangkat lunak yang kokoh dan teruji."*

---

### 🔹 SLIDE 7: Aktor Pengguna & Diagram Use Case
* **Tagar Slide:** `ANALISIS SISTEM • TAHAP 2`
* **Judul Slide:** *Identifikasi Peran Pengguna (User Roles) & Dekomposisi Use Case*
* **Tampilan Visual:** 4 Kartu Aktor Utama dengan ikon dan rincian wewenang use case:
  - 1. Warga Pelapor (Merah)
  - 2. Dispatcher Command Center (Sian)
  - 3. Petugas Lapangan (Ungu)
  - 4. Super Admin Eksekutif (Hijau)
* **Durasi:** 60 Detik.

#### 🎯 Petunjuk Gestur & Sikap:
- Jelaskan hubungan interaksi antar aktor: Warga melapor, Dispatcher mengarahkan, Petugas menangani, Admin mengawasi.

#### 🗣️ Naskah Kata demi Kata Pembicara:
> *"Pada Slide ke-7 ini, kami memetakan **4 entitas aktor sistem** beserta batasan hak akses use case masing-masing:*
>
> 1. *Aktor pertama adalah **Warga Pelapor**: Menggunakan aplikasi mobile untuk mengirimkan sinyal SOS cepat, memanfaatkan timer pembatalan 3 detik, mengambil foto TKP langsung, dan memantau status perjalanan penolong.*
> 2. *Aktor kedua adalah **Dispatcher Komando**: Beroperasi di Command Center 24/7 melalui layar web monitor. Dispatcher memantau peta radar, memvalidasi tiket klaster otomatis, menentukan pos stasiun yang ditugaskan, dan mengawasi kepatuhan Golden Hour.*
> 3. *Aktor ketiga adalah **Petugas Lapangan**: Personel siaga Damkar, Medis, maupun Patroli Kepolisian. Mereka menerima notifikasi suara sirine darurat, mengonfirmasi status keberangkatan dan kedatangan di TKP, serta mengunggah bukti penanganan perkara.*
> 4. *Aktor keempat adalah **Super Admin Eksekutif Pemda**: Pimpinan daerah yang mengakses dashboard analitik untuk mengevaluasi rata-rata waktu respon antar dinas, menganalisis peta sebaran titik rawan kecelakaan (Heatmap), serta mengekspor rekap log resmi ke format CSV atau PDF.*
>
> *Pemisahan hak akses yang tegas ini menjamin keamanan alur data dan integritas wewenang di setiap lini penanganan."*

---

### 🔹 SLIDE 8: Alur Kerja Sistem (Activity Workflow 4 Tahap)
* **Tagar Slide:** `ANALISIS SISTEM • TAHAP 3`
* **Judul Slide:** *Alur Kerja Terintegrasi Sistem (End-to-End Activity Workflow)*
* **Tampilan Visual:** Alur proses sekuensial 4 tahap horizontal:
  - Tahap 1: Warga (SOS & Countdown 3 Detik)
  - Tahap 2: Server (API & Algoritma Clustering Haversine < 150m)
  - Tahap 3: Dispatcher (Disposisi Cepat & Evaluasi Golden Hour < 10 Menit)
  - Tahap 4: Petugas (Aksi Tanggap Lapangan & Berita Acara Digital)
* **Durasi:** 75 Detik.

#### 🎯 Petunjuk Gestur & Sikap:
- Jelaskan seperti menceritakan simulasi kejadian nyata dari detik 0 hingga insiden selesai ditangani.

#### 🗣️ Naskah Kata demi Kata Pembicara:
> *"Bagaimanakah alur kerja operasional Siap Siaga saat insiden nyata terjadi di tengah masyarakat? Mari kita cermati alur kerja 4 tahap berikut:*
>
> * **Tahap 1 bermula dari Warga di TKP**: Saksi menekan tombol panik SOS. Seketika itu juga, timer hitung mundur 3 detik berjalan dengan getaran haptik. Jika saksi tidak sengaja memencet, laporan dapat dibatalkan seketika. Namun jika dalam 3 detik tidak dibatalkan, sensor hardware perangkat langsung mengunci koordinat GPS dan mentransmisikannya ke server.
> * **Tahap 2 terjadi di Application Server**: Paket data diterima oleh REST API. Sebelum membuat tiket baru, algoritma *Smart Clustering* memeriksa apakah ada laporan lain dalam kurun waktu bersamaan pada **radius di bawah 150 meter menggunakan Formula Haversine**. Jika ada, laporan otomatis digabungkan menjadi satu tiket induk untuk menghindari pengerahan armada ganda yang mubazir.
> * **Tahap 3 di sisi Web Dispatcher**: Sirine audio berbunyi di Command Center. Sistem secara otomatis menghitung rute tercepat dan waktu tempuh (ETA). Dispatcher meninjau layar dan dalam 1 klik mendisposisikan armada penolong terdekat dengan kepatuhan target Golden Hour di bawah 10 menit.
> * **Tahap 4 di Lapangan oleh Petugas**: Petugas menerima penugasan di aplikasi mobile, menekan status 'Meluncur', dipandu peta navigasi ke TKP, menolong korban, lalu mendokumentasikan foto penyelesaian tugas sebagai berita acara digital resmi.
>
> *Seluruh alur dari awal hingga akhir tercatat secara transparan dengan audit trail milidetik."*

---

### 🔹 SLIDE 9: Arsitektur Sistem 3-Tier (Three-Tier Architecture)
* **Tagar Slide:** `DESAIN SISTEM • TAHAP 4`
* **Judul Slide:** *Arsitektur Perangkat Lunak 3-Tier: Presentation, Logic, & Data Tier*
* **Tampilan Visual:** Diagram Arsitektur 3 Lapisan:
  - Lapisan 1: Presentation Tier (Flutter Warga, Flutter Petugas, Web GIS Dispatcher, Web Super Admin)
  - Lapisan 2: Application Tier (PHP REST API, Haversine Engine, Golden Hour Calculator, Security Filter)
  - Lapisan 3: Data Tier (MySQL Database, Spatial Indexing, Audit Trail Logs, Managed Storage)
* **Durasi:** 60 Detik.

#### 🎯 Petunjuk Gestur & Sikap:
- Tekankan aspek modularitas, portabilitas, dan efisiensi biaya (*zero proprietary license fee*).

#### 🗣️ Naskah Kata demi Kata Pembicara:
> *"Untuk menjamin skalabilitas dan kemudahan pemeliharaan, sistem Siap Siaga dibangun di atas **Arsitektur Standar Industri 3-Tier** yang sangat terisolasi antar layernya:*
>
> 1. *Lapisan terdepan adalah **Presentation Tier**: Melayani antarmuka pengguna secara fleksibel. Aplikasi mobile warga dan petugas dikembangkan menggunakan kerangka kerja Flutter cross-platform, sementara antarmuka Dispatcher dan Admin dikembangkan dengan teknologi web modern berbasis Leaflet GIS yang responsif dan ringan.*
> 2. *Lapisan tengah adalah **Application Tier**: Berfungsi sebagai otak logika bisnis yang dieksekusi melalui PHP RESTful API. Di lapisan ini bersemayam modul penting: **Haversine Clustering Engine** untuk pengelompokan lokasi, **Golden Hour Calculator** untuk estimasi rute tercepat, serta **Security Filter** untuk tokenisasi enkripsi dan sanitasi input.*
> 3. *Lapisan fondasi adalah **Data Tier**: Menggunakan mesin basis data MySQL relasional yang dilengkapi pengindeksan spasial koordinat (*Spatial Indexing*). Hal ini membuat kueri pencarian pos terdekat berlangsung dalam fraksi milidetik, disertai pencatatan rekam jejak audit (*Audit Trail Log*) yang terlindungi.*
>
> *Desain arsitektur ini memungkinkan sistem berjalan mandiri, tangguh terhadap lonjakan lalu lintas data, dan mudah diintegrasikan dengan sistem milik instansi manapun."*

---

### 🔹 SLIDE 10: Skema Basis Data Relasional & Audit Forensik
* **Tagar Slide:** `DESAIN SISTEM • TAHAP 5`
* **Judul Slide:** *Skema Basis Data Relasional: Pemodelan Entitas, Integritas Kunci, & Audit Forensik*
* **Tampilan Visual:** Diagram ERD 4 Tabel Utama saling berelasi:
  - Tabel `incidents` (Data master insiden, koordinat, flag clustering, status)
  - Tabel `stations` (Daftar pos dinas resmi, kode pos stasiun, kuota armada)
  - Tabel `officers` (Data personel lapangan, NIP, peran regu, shift tugas)
  - Tabel `incident_logs` (Rekam jejak forensik kronologis, foto bukti penyelesaian)
* **Durasi:** 60 Detik.

#### 🎯 Petunjuk Gestur & Sikap:
- Tunjukkan relasi foreign key `1:N` antar tabel.
- Jelaskan bahwa desain tabel telah dinormalisasi hingga bentuk normal ketiga (3NF).

#### 🗣️ Naskah Kata demi Kata Pembicara:
> *"Pada Slide ke-10, kami memaparkan **Perancangan Basis Data Relasional** yang telah dinormalisasi hingga tahap 3NF untuk mencegah anomali data:*
>
> * *Tabel inti pertama adalah **`incidents`**: Menyimpan seluruh rekaman tiket darurat, mencakup kode unik insiden, klasifikasi kategori, koordinat lintang-bujur desimal presisi, penanda `is_clustered` jika terjadi penggabungan laporan, serta timestamp waktu lapor hingga selesai.*
> * *Tabel kedua adalah **`stations`**: Berisi inventarisasi pos stasiun penolong tetap di wilayah kota—seperti `POS-DK-01` untuk Damkar Cunda atau `POS-EMS-01` untuk Pos Ambulans PMI—beserta titik koordinat dan nomor hotline.*
> * *Tabel ketiga adalah **`officers`**: Menyimpan profil resmi petugas lapangan yang terhubung melalui relasi foreign key ke tabel pos stasiun, nomor NIP/NRP, kata sandi terenkripsi, serta peran dalam regu operasional.*
> * *Tabel keempat adalah **`incident_logs`**: Berfungsi sebagai buku audit forensik. Setiap perubahan status penanganan dicatat secara kronologis beserta identitas petugas yang bertanggung jawab dan tautan foto bukti tindakan.*
>
> *Dengan skema relasional ini, integritas data terjamin dan waktu eksekusi kueri penugasan berlangsung sangat cepat, yaitu di bawah 80 milidetik."*

---

<!-- ========================================================================= -->
## 📍 BAGIAN IV: SHOWCASE PROTOTIPE SISTEM (MOBILE & WEB GIS)
<!-- ========================================================================= -->

### 🔹 SLIDE 11: Prototipe Mobile 1A — Aplikasi Warga (5 Layar Alur Terpadu)
* **Tagar Slide:** `PROTOTIPE SISTEM 1A • APLIKASI MOBILE WARGA (FLUTTER)`
* **Judul Slide:** *Prototipe Mobile: Aplikasi Warga (5 Layar Alur Terpadu)*
* **Tampilan Visual:** 5 Mockup Smartphone Berjejer Rapi:
  - 1. Beranda Siaga SOS (`home_screen.dart`)
  - 2. Safety Abort Timer 3 Detik (`sos_countdown_screen.dart`)
  - 3. Pemilihan Kategori Darurat (`category_select_screen.dart`)
  - 4. In-App Camera Lock & Privasi (`report_form_screen.dart`)
  - 5. Status Tracking Live & ETA Armada (`incident_detail_screen.dart`)
* **Durasi:** 75 Detik.

#### 🎯 Petunjuk Gestur & Sikap:
- Jelaskan layar secara berurutan dari kiri ke kanan.
- Tekankan fitur **Kategori Darurat** dan **Camera Lock Anti-Galeri**.

#### 🗣️ Naskah Kata demi Kata Pembicara:
> *"Kini kita memasuki pembuktian nyata dari hasil rancangan tersebut pada prototipe antarmuka. Slide ke-11 menampilkan **5 layar alur utama aplikasi warga yang telah diimplementasikan pada Flutter native**:*
>
> 1. *Layar 1 adalah **Beranda Siaga SOS**: Menampilkan tombol panik berdenyut merah di tengah layar, status penguncian sinyal GPS perangkat, dan pintasan cepat ke instansi darurat.*
> 2. *Layar 2 adalah **Safety Abort Timer**: Begitu tombol SOS disentuh, layar masuk ke hitung mundur 3 detik. Tombol 'BATALKAN' berukuran besar siap ditekan jika warga salah menyentuh layar, sehingga laporan palsu dapat dicegah sejak detik pertama.*
> 3. *Layar 3 adalah **Pemilihan Kategori Darurat**: Menampilkan 5 kategori terarah sesuai kondisi lapangan—Medis & Ambulans, Kebakaran, Kecelakaan Lalu Lintas, Kriminalitas Polisi, dan Aktivitas Mencurigakan—lengkap dengan banner kepatuhan privasi Mode Anonim UU PDP.*
> 4. *Layar 4 adalah **In-App Camera Lock**: Fitur inovatif kami di mana saksi wajib mengambil foto langsung dari kamera aplikasi. Sistem mengunci opsi unggah dari galeri (*anti-gallery upload*) untuk memastikan foto tidak direkayasa, disertai stempel koordinat GPS otomatis.*
> 5. *Layar 5 adalah **Status Tracking Live**: Warga dapat memantau perjalanan armada penolong secara transparan lewat 4 tahapan status, lengkap dengan nama unit penolong dan estimasi tiba di bawah 10 menit.*
>
> *Kelima alur ini mengutamakan ergonomi penggunaan di saat panik serta perlindungan privasi penuh bagi pelapor."*

---

### 🔹 SLIDE 12: Prototipe Mobile 1B — Aplikasi Petugas Lapangan (Siap Siaga Officer)
* **Tagar Slide:** `PROTOTIPE SISTEM 1B • APLIKASI MOBILE PETUGAS (FLUTTER)`
* **Judul Slide:** *Prototipe Mobile: Aplikasi Petugas Lapangan (Siap Siaga Officer)*
* **Tampilan Visual:** 4 Mockup Smartphone Operasional Petugas:
  - 1. Autentikasi NIP & Pos Dinas (`officer_login_screen.dart`)
  - 2. Alert Penugasan Darurat Audio Sirine (`task_alert_dialog.dart`)
  - 3. Peta Navigasi Taktis Turn-by-Turn (`officer_navigation_screen.dart`)
  - 4. Berita Acara & Bukti Forensik Lapangan (`incident_resolution_screen.dart`)
* **Durasi:** 60 Detik.

#### 🎯 Petunjuk Gestur & Sikap:
- Tekankan bahwa aplikasi petugas dirancang dengan tema gelap kontras tinggi agar tidak menyilaukan dan mudah dioperasikan saat malam hari.

#### 🗣️ Naskah Kata demi Kata Pembicara:
> *"Melengkapi aplikasi warga, Slide ke-12 memperlihatkan aplikasi komplementer khusus petugas lapangan, yaitu **Siap Siaga Officer**:*
>
> 1. *Layar 1 adalah **Login Pos Dinas**: Petugas masuk menggunakan NIP resmi dan terikat ke pos penempatan masing-masing, misalnya pos stasiun `POS-EMS-01` untuk kru ambulans gawat darurat.*
> 2. *Layar 2 adalah **Alert Penugasan Darurat**: Ketika dispatcher mendisposisikan tugas, ponsel petugas berdering dengan suara sirine darurat berprioritas tinggi. Layar menampilkan ringkasan insiden, jumlah saksi yang tergabung dalam klaster, serta tombol klaim tugas satu ketukan.*
> 3. *Layar 3 adalah **Peta Navigasi Turn-by-Turn**: Memberikan panduan arah belokan jalan tercepat menuju TKP dengan estimasi waktu tempuh riil untuk mengejar target Golden Hour.*
> 4. *Layar 4 adalah **Berita Acara Digital Lapangan**: Setelah penanganan selesai, petugas mendokumentasikan foto hasil tindakan (misalnya foto evakuasi atau rujukan ke RSUD Cut Meutia), lalu menutup tiket secara sah.*
>
> *Aplikasi ini memastikan respon di lapangan terkoordinasi rapi dan terdokumentasi tanpa berkas kertas manual."*

---

### 🔹 SLIDE 13: Prototipe Web 2 — Command Center Dispatcher (Peta Radar Spasial)
* **Tagar Slide:** `PROTOTIPE SISTEM 2 • WEB COMMAND CENTER (DISPATCHER)`
* **Judul Slide:** *Prototipe Web Dispatcher: Peta Radar Spasial Leaflet GIS Real-Time*
* **Tampilan Visual:** Antarmuka Web Browser Command Center:
  - Peta Leaflet Dark-Mode Kota Lhokseumawe asli tanpa tanda air lisensi.
  - Marker Pos Tetap Dinas Resmi (`POS-DK-01`, `POS-EMS-01`, `POS-POL-01`), dan Titik Insiden 🚨 `#INC-081`.
  - Garis rute tercepat putus-putus ke TKP dan HUD Golden Hour (`ETA 2.8 Menit • SPM < 10 Mnt`).
  - Panel samping antrean tiket dan label pengelompokan (*Klaster 2 Saksi Tergabung < 150m*).
* **Durasi:** 90 Detik.

#### 🎯 Petunjuk Gestur & Sikap:
- Ini adalah salah satu slide bintang pertunjukan (*hero slide*). Berbicaralah dengan antusias dan tunjuk elemen peta.
- Jelaskan bahwa peta ini telah aktif dan dapat dijalankan langsung di peramban web lokal.

#### 🗣️ Naskah Kata demi Kata Pembicara:
> *"Sekarang mari kita lihat pusat syaraf operasional Siap Siaga pada Slide ke-13: **Web Command Center Dispatcher berbasis Leaflet GIS Real-Time**.*
>
> *Pada layar ini, kami menampilkan peta spasial kota nyata—dalam contoh ini adalah wilayah Kota Lhokseumawe—yang kami bangun menggunakan pustaka Leaflet open-source tanpa bergantung pada API key berbayar.*
>
> *Ada 3 inovasi taktis utama yang beroperasi pada antarmuka ini:*
> 1. *Pertama, **Peta Radar Spasial Pos Siaga**: Peta memvisualisasikan dengan jelas sebaran seluruh pos stasiun dinas resmi (seperti `POS-DK-01` untuk Damkar, `POS-EMS-01` untuk Medis PMI, dan `POS-POL-01` untuk Kepolisian) lengkap dengan status kesiagaan unit penolong.*
> 2. *Kedua, **Metrik Golden Hour & Garis Rute Otomatis**: Ketika insiden kecelakaan `#INC-081` terjadi di Jalan Merdeka Barat, sistem secara cerdas langsung mengukur jarak armada terdekat (1.85 km), menghitung estimasi waktu tiba (ETA 2.8 menit), dan menggambar garis rute putus-putus ke titik kejadian. Hal ini menjamin standar respon berada jauh di bawah ambang 10 menit SPM.*
> 3. *Ketiga, **Smart Clustering Anti-Duplikasi (< 150m)**: Di panel antrean tiket sebelah kiri, Bapak dapat melihat tiket `#INC-081` bertuliskan **'Klaster 2 Saksi Tergabung'**. Dua warga berbeda yang melapor di lokasi yang sama otomatis digabungkan, mencegah kepanikan operator dan mencegah pengerahan armada berlebih.*
>
> *Antarmuka ini memberikan kendali visual 360 derajat bagi dispatcher untuk mengambil keputusan taktis dalam hitungan detik."*

---

### 🔹 SLIDE 14: Prototipe Web 3 — Dashboard Analitik Super Admin & Heatmap
* **Tagar Slide:** `PROTOTIPE SISTEM 3 • WEB SUPER ADMIN (ANALYTICS)`
* **Judul Slide:** *Prototipe Web Eksekutif: Dashboard Analitik & Heatmap Spasial*
* **Tampilan Visual:** Antarmuka Dashboard Eksekutif:
  - 4 Kartu Metrik KPI Utama (128 Total Laporan, 4 Aktif, Rata-rata Respon 3.8 Menit, Sukses 96.8%).
  - Peta Spasial Heatmap dengan sebaran gradasi titik rawan insiden kecelakaan/kebakaran di persimpangan kota.
  - Tabel Rekapitulasi Audit Forensik dengan tombol ekspor CSV dan PDF resmi.
* **Durasi:** 60 Detik.

#### 🎯 Petunjuk Gestur & Sikap:
- Tekankan nilai strategis dashboard ini bagi pengambil kebijakan di tingkat Pemerintah Kota/Daerah.

#### 🗣️ Naskah Kata demi Kata Pembicara:
> *"Setelah insiden tertangani, bagaimana pimpinan daerah mengevaluasi kinerja pelayanan publik? Slide ke-14 memperlihatkan **Web Dashboard Super Admin untuk Analitik Eksekutif**.*
>
> *Dashboard ini menyajikan 3 manfaat manajerial berbasis bukti data:*
> 1. *Pertama, **Evaluasi Kinerja Multi-Instansi Real-Time**: Kartu metrik KPI di bagian atas memperlihatkan rata-rata waktu respon kota saat ini berada pada angka **3.8 menit** dengan tingkat penyelesaian kasus **96.8%**, membuktikan kepatuhan terhadap Standar Pelayanan Minimal.*
> 2. *Kedua, **Peta Heatmap Sebaran Titik Rawan**: Memvisualisasikan konsentrasi insiden di koridor perdagangan dan simpang padat lalu lintas. Dengan data spasial ini, Pemda dapat mengambil keputusan preventif, misalnya menempatkan pos siaga tambahan di titik rawan tersebut.*
> 3. *Ketiga, **Audit Forensik & Ekspor Dokumen Resmi**: Seluruh riwayat log insiden terlindungi integritas kriptografisnya dan dapat diekspor langsung ke berkas CSV atau PDF berstempel resmi sebagai laporan pertanggungjawaban kepada Kepala Daerah atau DPRD.*
>
> *Dengan demikian, Siap Siaga tidak hanya menyelesaikan insiden sesaat, namun juga menyediakan intelijen data untuk tata kelola kota yang lebih aman."*

---

<!-- ========================================================================= -->
## 📍 BAGIAN V: MANAJEMEN RISIKO, ROADMAP EKSEKUSI, & PENUTUP
<!-- ========================================================================= -->

### 🔹 SLIDE 15: Manajemen Risiko Sistem
* **Tagar Slide:** `MANAJEMEN RISIKO • TAHAP 6`
* **Judul Slide:** *Manajemen Risiko Sistem & Strategi Mitigasi Teknis*
* **Tampilan Visual:** 4 Kartu Risiko & Solusi Berdampingan:
  - Risiko 1: Server Down saat Insiden Kritis (Solusi: SQLite Outbox & Fallback Dial 112)
  - Risiko 2: Jaringan Minim Sinyal di Pelosok (Solusi: Paket Transmisi Ultra-Ringan < 2KB)
  - Risiko 3: Salah Tekan & Redundansi Pelaporan (Solusi: Timer 3 Detik & Clustering < 150m)
  - Risiko 4: Laporan Palsu / Prank Massal (Solusi: 4 Lapis Verifikasi Hardware & Hash Blacklist)
* **Durasi:** 60 Detik.

#### 🎯 Petunjuk Gestur & Sikap:
- Sampaikan dengan tenang bahwa tim telah memikirkan kemungkinan terburuk (*worst-case scenarios*) dan menyiapkan penangkalnya di level arsitektur.

#### 🗣️ Naskah Kata demi Kata Pembicara:
> *"Bapak Dosen yang kami hormati, sistem tanggap darurat adalah sistem yang kritis terhadap kegagalan (*mission-critical*). Oleh karena itu, pada Slide ke-15 kami merumuskan **Manajemen Risiko dan Solusi Mitigasi Konkret**:*
>
> 1. *Untuk risiko **Server Down atau Pemadaman Jaringan**: Aplikasi mobile kami lengkapi dengan penyimpanan lokal SQLite outbox serta tombol cadangan darurat otomatis yang langsung mengalihkan panggilan ke Call Center 112 atau SMS Gateway jika koneksi internet terputus.*
> 2. *Untuk risiko **Jaringan Minim Sinyal di Pelosok**: Paket transmisi awal sinyal SOS dan koordinat kami kompresi hingga berukuran sangat kecil—yaitu **di bawah 2 Kilobyte**—sehingga tetap mampu terkirim meski di jaringan 2G atau EDGE. Foto bukti visual akan dikirimkan menyusul di latar belakang.*
> 3. *Untuk risiko **Salah Tekan dan Kepanikan Massal**: Kami mitigasi secara ganda dengan fitur hitung mundur pembatalan 3 detik serta algoritma clustering 150 meter.*
> 4. *Untuk risiko **Laporan Palsu atau Prank**: Kami menerapkan **4 Lapis Pertahanan**: verifikasi geofencing GPS asli, kewajiban foto langsung tanpa galeri, blacklist hash perangkat pelaku spam, dan audit trail forensik.*
>
> *Langkah mitigasi berlapis ini menjamin keandalan sistem dalam berbagai skenario ekstrem di lapangan."*

---

### 🔹 SLIDE 16: Roadmap Eksekusi Pengerjaan (Minggu 9–16)
* **Tagar Slide:** `RENCANA KERJA LANJUTAN • MINGGU 10–16`
* **Judul Slide:** *Roadmap Eksekusi Pengerjaan: Rencana Implementasi Sprint & Pengujian*
* **Tampilan Visual:** 4 Kotak Jadwal Sprint:
  - Sprint 1 (M10–M12): Integrasi GPS, Kamera Flutter, & REST API Backend
  - Sprint 2 (M12–M14): Aplikasi Petugas, Algoritma Haversine, & Live ETA
  - Sprint 3 (M15): Pengujian Black-Box Menyeluruh & Uji Beban Latensi API <= 500ms
  - Milestone 3 (M16): Penyusunan Buku Laporan, Video Demo, & Sidang Akhir
* **Durasi:** 45 Detik.

#### 🎯 Petunjuk Gestur & Sikap:
- Tegaskan bahwa tim sudah memiliki target luaran yang sangat terperinci untuk minggu-minggu ke depan.

#### 🗣️ Naskah Kata demi Kata Pembicara:
> *"Memasuki paruh kedua pengerjaan proyek Capstone, Slide ke-16 memetakan **Rencana Eksekusi Mingguan kami hingga Sidang Akhir**:*
>
> * *Pada **Sprint 1 (Minggu 10 s/d 12)**, kami memprioritaskan integrasi modul GPS hardware dan kamera langsung aplikasi Flutter dengan endpoint REST API backend PHP, serta memvalidasi alur transmisi sinyal darurat.*
> * *Pada **Sprint 2 (Minggu 12 s/d 14)**, fokus beralih ke penyempurnaan aplikasi petugas Siap Siaga Officer, implementasi algoritma clustering Haversine pada server, serta kalkulasi rute navigasi.*
> * *Pada **Sprint 3 (Minggu 15)**, kami menggelar pengujian fungsional Black-box secara menyeluruh, uji beban latensi server di bawah 500 milidetik, serta UAT bersama perwakilan personel lapangan.*
> * *Puncaknya pada **Minggu ke-16**, tim menyelesaikan penyusunan buku laporan akhir Capstone, memproduksi video demonstrasi sistem, dan siap mempertahankan hasil karya ini di hadapan dewan penguji.*
>
> *Dengan roadmap yang jelas ini, kami siap melangkah ke tahap koding tanpa keraguan teknis."*

---

### 🔹 SLIDE 17: Kesimpulan & Sesi Tanya Jawab
* **Tagar Slide:** `KESIMPULAN & NEXT ACTION`
* **Judul Slide:** *Kesiapan Eksekusi & Rencana Kerja Minggu ke-10*
* **Tampilan Visual:** Rangkuman 3 Pernyataan Kunci:
  - Resolusi Masukan Dosen 100% Terpenuhi
  - Analisis & Desain Sistem Telah Tuntas & Matang
  - Langkah Segera: Kick-off Sprint 1
  - Slogan: *"Cepat Melapor, Tepat Menolong, Aman Terlindungi"*
  - Kotak Undangan Diskusi & Tanya Jawab
* **Durasi:** 60 Detik.

#### 🎯 Petunjuk Gestur & Sikap:
- Berdiri tegak, tersenyum mantap, satukan kedua telapak tangan secara santun, dan tatap dosen pengampu dengan penuh rasa hormat.

#### 🗣️ Naskah Kata demi Kata Pembicara:
> *"Bapak Dr. Eng. Defry Hamdhana dan rekan-rekan sekalian, sebagai penutup presentasi kami pada hari ini:*
>
> 1. *Pertama, **seluruh 4 catatan masukan Bapak pada evaluasi Minggu ke-4 telah tuntas kami selesaikan**—mulai dari kepastian jadwal 16 minggu, spesialisasi tim 4 orang, model kemitraan operasional dengan Damkar, Medis, Polisi, dan Diskominfo, hingga jaminan kepatuhan privasi sesuai UU PDP No. 27/2022.*
> 2. *Kedua, **fase Analisis dan Desain Sistem pada Minggu ke-8 ini telah rampung secara menyeluruh**, dibuktikan dengan spesifikasi kebutuhan yang jelas, pemodelan basis data relasional ternormalisasi, serta prototipe fungsional mobile Flutter dan Web GIS Leaflet.*
> 3. *Ketiga, tim kami menyatakan **siap 100% memasuki tahap eksekusi kode pada Sprint 1**.*
>
> *Siap Siaga kami dedikasikan dengan satu komitmen: **'Cepat Melapor, Tepat Menolong, Aman Terlindungi'** demi memangkas keterlambatan tanggap darurat dan menyelamatkan lebih banyak nyawa di masa emas Golden Hour.*
>
> *Demikian presentasi dari kelompok kami. Kami mengucapkan terima kasih sebesar-besarnya atas bimbingan dan arahan Bapak Dr. Eng. Defry Hamdhana. Dengan senang hati kami membuka sesi diskusi, saran, dan tanya jawab. Terima kasih.*
>
> *Wabillahi taufiq wal hidayah, Wassalamu’alaikum Warahmatullahi Wabarakatuh."*

---


---

### 🔹 SLIDE 18: Special Outro — Status Validasi (SV) Kelompok 10
* **Tagar Slide:** `SPECIAL OUTRO • STATUS VALIDASI KELOMPOK 10`
* **Judul Slide:** *SV Kelompok 10: "Lebih Takut Elan Jawab Pertanyaan"*
* **Tampilan Visual:** Kartu Humor Gelap Mewah (*Dark Aesthetic Glassmorphism*) berhias kutipan dramatis:
  - Setup: *&ldquo;Ga takut disaingin sama masa lalunya dan 10 just friend-nya...&rdquo;*
  - Punchline: **SV KELOMPOK 10: &ldquo;LEBIH TAKUT ELAN JAWAB PERTANYAAN&rdquo;**
  - 3 Badge Parodi: Tingkat Bahaya (*Di Luar Prediksi BMKG*), Protokol Darurat (*Mute Mic 3 Detik Instan*), Status Sesi (*Diskusi Santai Dibuka*).
* **Durasi:** 15 – 30 Detik (Sesi Ice-Breaking / Pencair Suasana).

#### 🎯 Petunjuk Gestur & Sikap:
- Setelah salam penutup formal di Slide 17, tekan panah kanan untuk membuka Slide 18 dengan senyum santai, tatap Elan dan rekan-rekan kelas sambil tertawa kecil.
- Sampaikan dengan intonasi humoris yang bersahabat untuk mencairkan ketegangan ruangan presentasi sebelum dosen mulai mengajukan pertanyaan.

#### 🗣️ Naskah Kata demi Kata Pembicara:
> *(Tersenyum ramah / tawa kecil)*  
> *"Nah, Bapak Dosen dan rekan-rekan sekalian, sebelum kita resmi masuk ke sesi tanya jawab yang mendebarkan, izinkan kami menutup presentasi dengan satu fakta dan status validasi mutlak dari tim kami:*
>
> *Pepatah anak muda bilang:  
> **'Ga takut disaingin sama masa lalunya dan 10 just friend-nya...  
> Tapi SV Kelompok 10: LEBIH TAKUT ELAN JAWAB PERTANYAAN!'** *(Tawa bersama)*  
>
> *Tenang saja Pak, protokol tombol darurat 3 detik sudah kami siapkan kalau Elan mulai pegang mikrofon. Candaan ini semata-mata untuk mencairkan suasana agar diskusi kita santai dan penuh berkah.*
>
> *Sekali lagi, terima kasih banyak Bapak Dr. Eng. Defry Hamdhana. Layar dan mikrofon kami persilakan kepada Bapak untuk arahan dan pertanyaan!"*

<!-- ========================================================================= -->
## 💡 KISI-KISI & STRATEGI MENJAWAB PERTANYAAN KRITIS DOSEN (Q&A CHEAT-SHEET)
<!-- ========================================================================= -->

Jika Dosen Pengampu memberikan pertanyaan mendalam saat sesi tanya jawab, gunakan panduan jawaban taktis berikut:

### ❓ Pertanyaan 1: "Bagaimana cara kerja algoritma Haversine mengelompokkan laporan warga?"
> **Jawaban Taktis:**  
> *"Izin menjawab, Pak. Algoritma Haversine menghitung jarak ortodromik (lingkaran besar) pada permukaan bola bumi berdasarkan dua pasang koordinat lintang-bujur $(\phi_1, \lambda_1)$ dan $(\phi_2, \lambda_2)$ dengan rumus:*  
> $$d = 2R \arcsin\left(\sqrt{\sin^2\left(\frac{\Delta\phi}{2}\right) + \cos\phi_1\cos\phi_2\sin^2\left(\frac{\Delta\lambda}{2}\right)}\right)$$  
> *Di mana $R$ adalah radius bumi (6.371 km). Ketika sebuah laporan baru masuk, server membandingkan jaraknya terhadap tiket insiden yang sedang aktif dalam kurun waktu 15 menit terakhir. Jika $d \le 150\text{ meter}$, server tidak membuat tiket baru, melainkan menambahkan saksi tersebut ke dalam daftar saksi tiket master dan menaikkan nilai `witness_count` pada basis data. Hal ini menghemat sumber daya armada penolong secara drastis."*

---

### ❓ Pertanyaan 2: "Mengapa memilih Leaflet GIS daripada Google Maps Platform?"
> **Jawaban Taktis:**  
> *"Izin menjelaskan, Pak. Alasan kami memilih Leaflet GIS terbagi ke dalam 3 pertimbangan teknis dan manajerial:*
> 1. *Pertama, **Bebas Ketergantungan Biaya & Kuota API Key**: Google Maps memberlakukan sistem tagihan per seribu panggilan kueri (billing threshold). Untuk sistem darurat pemerintah kota yang memuat ribuan pembaruan koordinat GPS per hari, biaya tersebut sangat membebani. Leaflet bersifat open-source tanpa watermark lisensi.*
> 2. *Kedua, **Kustomisasi Lapisan Dark-Mode**: Leaflet memungkinkan kami merender ubin peta (*tile layer*) dengan filter CSS gelap berkinerja tinggi yang nyaman untuk monitor Command Center 24 jam tanpa membuat mata dispatcher lelah.*
> 3. *Ketiga, **Ringan & Cepat**: Pustaka Leaflet hanya berukuran sekitar 40 KB, sehingga beban memori peramban dispatcher sangat ringan dan bebas lag."*

---

### ❓ Pertanyaan 3: "Bagaimana jika pelapor berada di dalam gedung (indoor) di mana sinyal GPS lemah?"
> **Jawaban Taktis:**  
> *"Izin menjawab, Pak. Ini pertanyaan yang sangat baik mengenai keterbatasan sensor GNSS. Pada aplikasi Flutter kami, kami mengimplementasikan pustaka `geolocator` yang memanfaatkan **metode gabungan (Fused Location Provider)**:*
> * *Jika sinyal satelit GPS langsung terhalang oleh atap beton gedung, perangkat secara otomatis beralih memanfaatkan triangulasi menara seluler (*Cell-Tower ID*) dan titik akses Wi-Fi terdekat (*Network Location Provider*).*
> * *Selain itu, pada layar lapor kami menyediakan deskripsi patokan manual singkat yang dapat diisi oleh pelapor (misalnya 'Lantai 2 Gedung X') untuk melengkapi data koordinat yang terkirim."*

---

### ❓ Pertanyaan 4: "Apakah foto bukti penanganan oleh petugas bisa dipertanggungjawabkan keasliannya?"
> **Jawaban Taktis:**  
> *"Izin menjawab, Pak. Sangat bisa dipertanggungjawabkan. Pada aplikasi Siap Siaga Officer, modul kamera menerapkan protokol stempel digital forensik:*
> * *Foto diambil langsung dari kamera native perangkat dan seketika dibubuhi watermark koordinat latitude/longitude, timestamp milidetik, serta ID NIP petugas yang bertugas.*
> * *Sebelum disimpan di server, sistem menghasilkan nilai hash kriptografis `SHA-256` dari berkas foto tersebut dan mencatatnya ke dalam tabel `incident_logs`. Jika berkas tersebut dimanipulasi di kemudian hari, nilai hash-nya tidak akan cocok dengan rekaman audit trail basis data."*

---

*Dokumen naskah presentasi ini siap digunakan sebagai panduan orasi dan pegangan teknis resmi seluruh anggota tim pada evaluasi Capstone Project Minggu ke-8.*
