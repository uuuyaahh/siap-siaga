# 🎙️ NASKAH PRESENTASI SIDANG AKHIR CAPSTONE: SIAP SIAGA

**Mata Kuliah:** Proyek Perangkat Lunak (Capstone Project)  
**Dosen Pengampu:** Dr. Eng. Defry Hamdhana, S.T., M.T.  
**Program Studi:** Teknik Informatika — Universitas Malikussaleh  
**File Presentasi:** `Presentasi_Sidang_Akhir_Siap_Siaga.pptx`, `presentasi_sidang_akhir.html`, & `Presentasi_Sidang_Akhir_Siap_Siaga.pdf`  
**Total Slide:** 15 Slide (Estimasi 12–15 Menit Pemaparan + Live Demo & Tanya Jawab)

---

## 🔹 Slide 1 — Pembuka & Identitas Proyek (1 Menit)
> *"Assalamu’alaikum Warahmatullahi Wabarakatuh. Selamat pagi/siang kami ucapkan kepada yang terhormat Bapak Dosen Pengampu, Dr. Eng. Defry Hamdhana, S.T., M.T., serta rekan-rekan sekalian.*
>
> *Pada sidang akhir proyek perangkat lunak ini, kami memaparkan hasil rancang bangun utuh ekosistem **Siap Siaga**: platform pelaporan insiden dan tanggap darurat cepat terpadu berbasis Geolocation GPS, Smart Clustering Haversine, dan Multi-Platform. Seluruh komponen—mulai dari Web GIS Command Center EOC v2.0, Dashboard Eksekutif Super Admin, Aplikasi Mobile Warga, hingga Aplikasi Mobile Petugas Lapangan—telah selesai diimplementasikan dan diuji 100%."*

## 🔹 Slide 2 — Latar Belakang & Urgensi Golden Hour (1 Menit)
> *"Proyek ini berangkat dari 4 persoalan nyata di lapangan: pertama, risiko hilangnya masa kritis penyelamatan **Golden Hour** akibat waktu respon konvensional yang mencapai 25–45 menit; kedua, bias alamat lisan saat warga panik; ketiga, banjir laporan ganda dari puluhan saksi pada satu titik insiden; dan keempat, ketakutan saksi melaporkan tindak kejahatan karena khawatir identitasnya bocor."*

## 🔹 Slide 3 — Keunggulan Komparatif / Benchmarking (1 Menit)
> *"Dibandingkan panggilan lisan atau grup pesan yang tidak terstruktur, maupun SP4N-LAPOR! yang diperuntukkan bagi pengaduan birokrasi harian, Siap Siaga dirancang khusus untuk respons taktis di bawah 30 detik dengan kunci GPS otomatis, penggabungan duplikasi Haversine < 150 meter, dan tokenisasi privasi SHA-256 sesuai UU PDP."*

## 🔹 Slide 4 — Realisasi Roadmap 16 Minggu & Peran Tim (1 Menit)
> *"Mengikuti metodologi Agile-Scrum 16 minggu, seluruh 3 Milestone dari M1 hingga M16 telah tuntas 100%, dikerjakan secara terukur oleh 4 peran spesialis tanpa tumpang tindih: Leader & Backend, Frontend Web GIS, Mobile Engineer Flutter, serta QA & Dokumentasi."*

## 🔹 Slide 5 — Kepatuhan UU PDP No. 27/2022 & Anti-Hoaks (1 Menit)
> *"Untuk menjembatani keamanan privasi saksi dengan pencegahan laporan palsu, kami menerapkan 4 pilar UU PDP—minimasi data tanpa KTP, token kriptografis satu arah `PDP-SHA256`, pembatasan akses kontak RBAC, dan retensi 30 hari—yang dikombinasikan dengan 4 lapis verifikasi: Safety Abort 3 detik, kunci sensor GNSS asli, bukti kamera TKP, serta konfirmasi '+1 Saksi' dari warga sekitar."*

## 🔹 Slide 6 — Arsitektur Sistem 3-Tier (1 Menit)
> *"Secara teknis, sistem berdiri di atas arsitektur 3-Tier yang memisahkan Presentation Tier (2 aplikasi Flutter dan 2 portal Web), Application Logic Tier (PHP REST API dengan mesin Haversine, kalkulator ETA, dan modul SHA-256), serta Data Persistence Tier berkecepatan tinggi dengan penguncian berkas atomik."*

## 🔹 Slide 7 — Algoritma Haversine & 7 Pos Lhokseumawe (1 Menit)
> *"Ketika laporan baru masuk, mesin Haversine menghitung jarak permukaan bumi terhadap seluruh insiden aktif. Bila berjarak ≤ 150 meter pada kategori yang sama, laporan digabungkan otomatis menjadi penguat jumlah saksi. Sistem juga langsung merekomendasikan pos terdekat dari 7 stasiun siaga nyata di Kota Lhokseumawe demi mengejar target ETA ≤ 10 menit."*

## 🔹 Slide 8 — Implementasi Aplikasi Mobile Warga (1 Menit)
> *"Pada aplikasi pengguna `siagalapor_app`, warga difasilitasi 3 tab utama: Tab SOS & Lapor dengan Safety Abort 3 detik, 6 kategori darurat, dan buku saku Panduan P3K Golden Hour; Tab Radar Warga untuk memantau bahaya sekitar dan memberi konfirmasi '+1 Saya Melihat'; serta Tab Status Live 5 tahap hingga bukti penyelesaian tampil."*

## 🔹 Slide 9 — Implementasi Aplikasi Mobile Petugas (1 Menit)
> *"Pada aplikasi petugas `siagalapor_officer`, personel masuk menggunakan kredensial 7 pos dinas resmi, memantau KPI regu dengan sorotan prioritas tugas posnya, membaca instruksi khusus Dispatcher, membuka navigasi rute Google Maps 1-klik, hingga menutup operasi dengan foto pasca-penanganan dan validasi SOP."*

## 🔹 Slide 10 — Implementasi Web GIS Command Center EOC v2.0 (1.5 Menit)
> *"Pusat kendali operator diwujudkan pada workspace 3 panel Web Command Center: antrean berfilter cerdas di kiri, peta radar Leaflet 3 mode (Gelap, Jalan, Satelit) lengkap dengan 7 pos dan 4 patroli bergerak di tengah, serta panel komando Golden Hour, perbandingan foto Before-After, dan rekam audit 5 tahap di kanan."*

## 🔹 Slide 11 — Implementasi Dashboard Super Admin (1 Menit)
> *"Bagi pimpinan daerah, mode Super Admin menyajikan 6 KPI real-time tanpa angka statis, grafik distribusi kategori dan beban kerja 4 instansi (Medis, Damkar, Polri, BPBD), peta heatmap titik rawan, serta ekspor rekapitulasi CSV siap buka di Microsoft Excel dan cetak PDF."*

## 🔹 Slide 12 & 13 — Pengujian Black-Box & Evaluasi Performa NFR (1.5 Menit)
> *"Seluruh 18 skenario pengujian Black-Box dari hulu ke hilir dinyatakan lulus 100%, didukung pemeriksaan statis `flutter analyze` dan `flutter test` dengan nol warning maupun error. Rata-rata latensi REST API tercatat 48,6 milidetik, mereduksi 66,7% tiket duplikat, dengan rata-rata waktu pelaporan SOS hanya sekitar 18 detik."*

## 🔹 Slide 14 & 15 — Kesimpulan, Saran, & Live Demo (1 Menit)
> *"Sebagai penutup, Siap Siaga membuktikan bahwa kolaborasi teknologi geospasial, mobile native, dan perlindungan privasi kriptografis mampu menghadirkan sistem tanggap darurat yang cepat, tepat, dan terlindungi. Terima kasih banyak atas bimbingan Bapak Dr. Eng. Defry Hamdhana—selanjutnya kami siap mendemonstrasikan alur sistem secara langsung dan menerima pertanyaan. Wassalamu’alaikum Warahmatullahi Wabarakatuh."*
