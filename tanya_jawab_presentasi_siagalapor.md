# PANDUAN TANYA JAWAB (Q&A CHEAT-SHEET) PITCHING CAPSTONE: SIAP SIAGA
*Kompilasi Pertanyaan Kritis Dosen Penguji, Argumen Ilmiah, dan Jawaban Teknis Siap Saji*

---

## 🎯 KATEGORI 1: VALIDASI, HOAKS & ANTI-SPAM (Paling Sering Ditanyakan!)

### ❓ Pertanyaan 1 (SANGAT KRUSIAL):
> *"Bagaimana jika ada orang yang sengaja memanfaatkan 'Mode Anonim' untuk membuat laporan palsu (prank, fitnah, atau kepanikan hoaks) karena merasa identitasnya tidak akan ketahuan?"*

#### 💡 Jawaban Cerdas, Ilmiah & Teknis:
*Awali dengan konsep fundamental:*
> *"Terima kasih atas pertanyaannya Bapak/Ibu Dosen. Ini adalah perhatian yang sangat krusial dalam sistem pelaporan publik (civic-tech). Di Siap Siaga, kami menerapkan prinsip **'Pseudo-Anonymity'**: identitas pelapor dirahasiakan 100% dari **publik dan pihak pelaku**, tetapi sistem keamanan tetap memiliki **4 Lapis Pengaman Algoritma (4-Layer Security Barrier)** untuk mendeteksi dan memblokir laporan palsu:"*

1. **🔒 Lapisan 1: Pagar Geofencing GPS Hardware (Tidak Bisa Lapor Jarak Jauh)**
   * Pelapor anonim **tidak bisa mengetik alamat palsu dari rumahnya**. Sensor GPS hardware smartphone (*Geolocator*) mengunci koordinat nyata detik itu juga.
   * Jika seseorang mencoba melaporkan begal di Lokasi A, padahal GPS HP-nya berada 10 km di Lokasi B, sistem backend akan otomatis menandai laporan tersebut sebagai **`High Risk / Flagged`** dan menolak kenaikan status otomatisnya.

2. **📸 Lapisan 2: Wajib Foto Langsung di TKP (Anti-Foto Download)**
   * Untuk laporan anonim, aplikasi mewajibkan pengambilan bukti visual langsung melalui kamera (*In-App Live Camera Capture*).
   * Sistem membaca metadata EXIF dan *timestamp* pengambilan gambar secara seketika, sehingga pengguna **tidak bisa mengunggah foto kecelakaan lama dari galeri HP atau unduhan Google/WhatsApp**.

3. **⭐ Lapisan 3: Sistem Reputasi Perangkat (Device Fingerprint Trust Score)**
   * Meskipun nama/KTP disembunyikan, sistem backend mencatat **Device Hash Token unik** (enkripsi searah dari UUID perangkat).
   * Setiap perangkat memiliki nilai reputasi (*Trust Score*). Jika dispatcher di Command Center memeriksa laporan dan menandainya sebagai tombol **`Tolak (Hoaks)`**, ID perangkat tersebut akan dikenakan penalti:
     * **Pelanggaran 1x:** Cooldown pembatasan lapor selama 24 jam.
     * **Pelanggaran 2x:** Blacklist IP & Device Token selama 30 hari.

4. **👥 Lapisan 4: Validasi Silang Kerumunan (Crowdsourcing Cross-Validation)**
   * Laporan anonim tunggal (hanya 1 pelapor) tetap diproses dengan status **`Menunggu Verifikasi (Pending)`**. Dispatcher akan mengecek kamera CCTV terdekat atau mengontak armada patroli di sektor tersebut terlebih dahulu.
   * Namun jika ada 2 atau lebih warga berbeda di titik koordinat yang sama yang juga mengirimkan sinyal insiden, sistem otomatis mengonfirmasi kejadian sebagai darurat valid.

---

### ❓ Pertanyaan 2:
> *"Bagaimana jika ada beberapa warga sekaligus melaporkan insiden yang sama di lokasi yang sama? Apakah akan terjadi duplikasi data?"*

#### 💡 Jawaban Cerdas & Teknis:
* *"Kami menerapkan konsep **Incident Clustering Spasial** pada Web Command Center. Jika terdapat lebih dari 1 laporan dalam radius < 50 meter dengan kategori insiden yang sama dalam rentang waktu < 15 menit, sistem radar Leaflet.js akan secara otomatis mengelompokkan (*cluster*) laporan-laporan tersebut menjadi satu kesatuan insiden utama."*
* *"Hal ini justru **memvalidasi keabsahan kejadian** (*cross-validation crowdsourcing*): semakin banyak warga yang melapor di titik yang sama, semakin tinggi tingkat urgensi insiden tersebut di layar radar petugas."*

---

## 📡 KATEGORI 2: KONEKTIVITAS, GPS & KENDALA LAPANGAN

### ❓ Pertanyaan 3:
> *"Bagaimana jika insiden terjadi di daerah minim sinyal internet atau koneksi warga tiba-tiba putus saat mengirim laporan?"*

#### 💡 Jawaban Cerdas & Teknis:
1. **Local Caching & Offline-First Queue:**
   * Aplikasi mobile Flutter dilengkapi mekanisme *offline storage* (SQLite/Shared Preferences). Jika koneksi gagal, payload laporan (koordinat GPS dan teks) disimpan secara lokal dalam antrean (*draft queue*) dan akan dikirimkan otomatis (*auto-retry background sync*) seketika perangkat mendeteksi sinyal internet kembali.
2. **Payload Sangat Ringan:**
   * Data teks dan koordinat dikirim dalam format JSON ultra-ringan (< 2 KB), sehingga pengiriman data tetap dapat berhasil meskipun hanya berada di jaringan 2G/EDGE yang lambat.
3. **Fallback SMS Gateway / Direct Hotline (Pengembangan Lanjutan):**
   * Untuk kondisi darurat tanpa paket data sama sekali, tombol SOS menyediakan opsi cadangan pintasan panggilan darurat seluler (110/112).

---

### ❓ Pertanyaan 4:
> *"Seberapa akurat penentuan lokasi GPS jika kejadian berada di dalam gedung (indoor) atau saat cuaca buruk?"*

#### 💡 Jawaban Cerdas & Teknis:
* *"Aplikasi memanfaatkan integrasi **Fused Location Provider** (kombinasi GPS Satelit, Triangulasi Seluler, dan Wi-Fi Location). Akurasi di luar ruangan (outdoor) mencapai $\pm$3–5 meter, sedangkan di dalam ruangan mencapai $\pm$10–15 meter."*
* *"Untuk melengkapi akurasi koordinat satelit, form laporan tetap menyediakan kolom **'Catatan Patokan Lokasi'** (contoh: 'Di depan ruko merah lantai 2') dan bukti foto visual TKP sehingga petugas tidak akan kebingungan mencari titik spesifik."*

---

## 🛠️ KATEGORI 3: ARSITEKTUR SISTEM & KELAYAKAN TEKNIS

### ❓ Pertanyaan 5:
> *"Mengapa Anda memilih stack Flutter (Mobile), PHP REST API, dan Leaflet.js (Web)? Mengapa tidak menggunakan framework lain?"*

#### 💡 Jawaban Cerdas & Teknis:
1. **Flutter (Sisi Warga):**
   * Memberikan performa native 60fps yang sangat responsif di Android maupun iOS. Sangat cepat saat membuka modul sensor kamera dan GPS hardware tanpa lag.
2. **PHP REST API (Sisi Backend):**
   * Sangat stabil, *lightweight*, mudah diintegrasikan dengan web server lokal (Apache/Laragon) maupun hosting cloud, serta memiliki efisiensi tinggi dalam menangani pertukaran payload JSON dan upload file gambar multipart.
3. **Leaflet.js (Sisi Web Command Center):**
   * Lebih ringan (*lightweight*, ~40 KB) dibandingkan Google Maps API, bebas biaya lisensi API key berbayar (*open-source based on OpenStreetMap*), serta sangat fleksibel untuk kustomisasi marker animasi radar dinamis.

---

### ❓ Pertanyaan 6:
> *"Bagaimana mekanisme sinkronisasi data real-time antara aplikasi HP warga dan Command Center web petugas?"*

#### 💡 Jawaban Cerdas & Teknis:
* *"Untuk tahap MVP Capstone ini, kami menerapkan mekanisme **Smart Background Polling Sync** pada interval 3–4 detik di Web Dashboard yang secara efisien meminta *delta update* (laporan terbaru) ke REST API endpoint `api/incidents.php`."*
* *"Ketika ada ID laporan baru terdeteksi, dashboard secara otomatis memicu suara alarm peringatan dan menganimasikan marker baru di atas peta Leaflet tanpa perlu melakukan *full page reload*."*

---

## ⚖️ KATEGORI 4: NOVELTY (NILAI KEBARUAN) & PERBANDINGAN SISTEM

### ❓ Pertanyaan 7:
> *"Pemerintah sudah punya SP4N-LAPOR! dan Call Center 112. Apa urgensi dan perbedaan nyata (novelty) dari Siap Siaga?"*

#### 💡 Jawaban Cerdas & Teknis:
* *"Perbedaan mendasarnya terletak pada **Domain Kasus dan Kecepatan Respon (Golden Hour)**:*
  * **SP4N-LAPOR!:** Didesain untuk **pengaduan administrasi birokrasi & pelayanan publik** (jalan rusak, pungli, izin usaha). Proses validasinya membutuhkan waktu berhari-hari dan wajib verifikasi KTP/NIK.
  * **Call Center 112 (Telepon):** Sering terkendala antrean telepon sibuk (*busy line*), kebingungan pelapor menjelaskan patokan alamat saat panik, dan tidak adanya bukti visual foto TKP.
  * **Siap Siaga:** Dikhususkan untuk **insiden darurat lapangan real-time** (kecelakaan, begal/kriminalitas, kebakaran) dengan target respon **< 1 menit**, penguncian koordinat GPS otomatis $\pm$5m, dan perlindungan saksi anonim 100%."*

---

## ⏱️ KATEGORI 5: RUANG LINGKUP & METODOLOGI CAPSTONE (MoSCoW)

### ❓ Pertanyaan 8:
> *"Apakah ruang lingkup sistem ini (Mobile + Web + API) tidak terlalu luas untuk diselesaikan dalam durasi 1 semester Capstone Project?"*

#### 💡 Jawaban Cerdas & Teknis:
* *"Ruang lingkup proyek telah kami batasi secara ketat dan terukur menggunakan **Metode Elisitasi Kebutuhan MoSCoW** (Slide 11):*
  * **Must Have (MVP Wajib):** Difokuskan penuh pada 4 fitur esensial: Tombol SOS, Form Auto-Lock GPS & Foto, REST API data sinkron, dan Web Radar Leaflet.
  * **Should Have & Nice to Have:** Fitur lanjutan seperti analitik heatmap dan ekspor laporan bersifat pelengkap modular yang tidak akan menghambat penyelesaian fitur inti.
* *Arsitektur dasar dan prototipe konektivitas API telah kami rancang sejak awal sehingga target penyelesaian setiap sprint sangat realistis untuk dicapai tepat waktu."*

---

## 🔒 KATEGORI 6: KEAMANAN & PRIVASI SAKSI

### ❓ Pertanyaan 9:
> *"Bagaimana sistem menjamin bahwa data saksi yang melapor kasus sensitif/kejahatan benar-benar aman dan tidak bisa dilacak oleh pihak ketiga?"*

#### 💡 Jawaban Cerdas & Teknis:
* *"Ketika pengguna mengaktifkan toggle **'Lapor Anonim'**, aplikasi mobile tidak mengirimkan field nama, kontak, maupun ID akun ke payload API. Di level database, record laporan tersebut ditandai dengan flag `is_anonymous = true` dengan nama samaran `Warga Peduli (Anonim)`."*
* *"Dengan demikian, tidak ada jejak identitas pribadi yang tersimpan di server, sehingga baik publik maupun operator tidak memiliki akses terhadap identitas saksi pelapor."*

---

## 💡 TIPS MENTAL SAAT MENJAWAB DOSEN PENGUJI:
1. **Tenang & Apresiatif:** Selalu awali dengan: *"Terima kasih atas pertanyaannya yang sangat baik, Bapak/Ibu Dosen..."*
2. **Kaitkan ke Landasan Riset:** Hubungkan jawaban Anda dengan data riset yang ada di Slide 3, 4, 5, atau 6 (*Golden Hour WHO, Akurasi LBS PLOS ONE, Bystander Effect, atau GIS Routing Esri*).
3. **Tunjukkan Kesiapan Teknis:** Tunjukkan bahwa tim Anda tidak sekadar berteori, namun telah memahami alur arsitektur (*Flutter $\rightarrow$ REST API $\rightarrow$ Leaflet Web*).
