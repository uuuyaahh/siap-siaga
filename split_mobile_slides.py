file_path = 'presentasi_analisis_desain.html'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Update Slide 11 & Insert New Slide 12
old_slide11_block = '''    <!-- ==================================================== -->
    <!-- SLIDE 11: PROTOTIPE MOBILE FLUTTER                   -->
    <!-- ==================================================== -->
    <section class="slide" id="slide-11"
      data-notes="Tunjukkan prototipe aplikasi mobile Flutter: Alur Warga terdiri dari Beranda Tombol Panik SOS, Layar Countdown 3 Detik dengan tombol Batalkan cepat, Form lapor detail dengan live camera lock, serta Live Timeline status respon armada. Sertakan pula aplikasi pendamping untuk petugas lapangan siagalapor_officer.">
      <div class="slide-tag anim-1"><i class="fab fa-flutter"></i> PROTOTIPE SISTEM 1 • APLIKASI MOBILE (FLUTTER)</div>
      <h2 class="slide-title anim-2">Prototipe Mobile: Aplikasi Warga &amp; Aplikasi Petugas Lapangan</h2>

      <div class="grid-4 anim-3" style="gap: 1rem;">
        <!-- Layar 1: Beranda SOS -->
        <div class="tilt-card" style="padding: 0.65rem; border-top: 3px solid var(--accent-red); text-align: center;">
          <span
            style="font-size:0.68rem; font-weight:800; color:var(--accent-red); display:block; margin-bottom:4px;">1.
            BERANDA SIAGA SOS</span>
          <div class="phone-mockup-compact">
            <div class="phone-screen">
              <div style="display:flex; justify-content:space-between; font-size:6px; color:var(--text-muted);">
                <span>10:45</span><span><i class="fas fa-satellite"></i> GPS &plusmn;5m</span>
              </div>
              <div style="font-size:7px; font-weight:800; color:white; margin:1px 0;">SiagaLapor Mobile</div>
              <div style="flex:1; display:flex; flex-direction:column; justify-content:center; align-items:center;">
                <div
                  style="width:56px; height:56px; border-radius:50%; background:linear-gradient(135deg, #ef4444, #991b1b); display:flex; flex-direction:column; align-items:center; justify-content:center; color:white; font-size:8px; font-weight:900; box-shadow:0 0 14px rgba(239,68,68,0.7); animation:pulseGlow 2s infinite;">
                  <i class="fas fa-triangle-exclamation" style="font-size:12px; margin-bottom:1px;"></i>
                  <span>SOS</span>
                </div>
                <small style="font-size:5.5px; color:#cbd5e1; margin-top:5px;">Sinyal Bahaya 1-Klik</small>
              </div>
              <div style="display:grid; grid-template-columns:1fr 1fr; gap:3px;">
                <div
                  style="background:rgba(239,68,68,0.15); padding:2px; border-radius:4px; font-size:5.5px; color:#fca5a5; font-weight:700;">
                  🚑 Medis 119</div>
                <div
                  style="background:rgba(245,158,11,0.15); padding:2px; border-radius:4px; font-size:5.5px; color:#fed7aa; font-weight:700;">
                  🚒 Damkar Pos</div>
              </div>
            </div>
          </div>
          <strong style="font-size:0.75rem; color:white; display:block;">Beranda &amp; Tombol SOS</strong>
          <small
            style="font-size:0.65rem; color:var(--accent-cyan); font-family:'JetBrains Mono',monospace;">home_screen.dart</small>
        </div>

        <!-- Layar 2: Countdown 3 Detik Batal -->
        <div class="tilt-card" style="padding: 0.65rem; border-top: 3px solid var(--accent-amber); text-align: center;">
          <span
            style="font-size:0.68rem; font-weight:800; color:var(--accent-amber); display:block; margin-bottom:4px;">2.
            HITUNG MUNDUR 3 DETIK</span>
          <div class="phone-mockup-compact">
            <div class="phone-screen" style="background:#0f172a;">
              <div style="font-size:6.5px; font-weight:800; color:var(--accent-amber); margin-bottom:2px;">Transmisi
                Darurat</div>
              <div style="flex:1; display:flex; flex-direction:column; justify-content:center; align-items:center;">
                <div
                  style="width:52px; height:52px; border-radius:50%; border:2px dashed var(--accent-amber); display:flex; align-items:center; justify-content:center; background:rgba(245,158,11,0.1);">
                  <span
                    style="font-size:18px; font-weight:900; color:white; font-family:'Space Grotesk',sans-serif;">3</span>
                </div>
                <span style="font-size:5.5px; color:#fed7aa; margin-top:4px; text-align:center;">Mengirim koordinat ke
                  radar...</span>
              </div>
              <div
                style="background:rgba(239,68,68,0.25); border:1px solid var(--accent-red); padding:3px; border-radius:5px; font-size:5.5px; color:white; font-weight:800;">
                <i class="fas fa-hand"></i> BATALKAN (Anti-Salah Tekan)
              </div>
            </div>
          </div>
          <strong style="font-size:0.75rem; color:white; display:block;">Safety Abort Timer</strong>
          <small
            style="font-size:0.65rem; color:var(--accent-cyan); font-family:'JetBrains Mono',monospace;">sos_countdown_screen.dart</small>
        </div>

        <!-- Layar 3: Form Lapor & Kamera TKP -->
        <div class="tilt-card" style="padding: 0.65rem; border-top: 3px solid var(--accent-cyan); text-align: center;">
          <span
            style="font-size:0.68rem; font-weight:800; color:var(--accent-cyan); display:block; margin-bottom:4px;">3.
            FORM &amp; LIVE KAMERA</span>
          <div class="phone-mockup-compact">
            <div class="phone-screen">
              <div style="font-size:6.5px; font-weight:800; color:var(--accent-cyan);">Form Lapor Insiden</div>
              <div
                style="height:55px; background:#111827; border:1px dashed rgba(255,255,255,0.2); border-radius:6px; display:flex; flex-direction:column; align-items:center; justify-content:center; color:var(--text-muted); font-size:5.5px;">
                <i class="fas fa-camera" style="font-size:10px; color:var(--accent-cyan); margin-bottom:2px;"></i>
                <span>In-App Camera Lock (Anti-Galeri)</span>
              </div>
              <div
                style="background:rgba(255,255,255,0.04); padding:2px 4px; border-radius:4px; font-size:5px; color:#cbd5e1; text-align:left;">
                <div><i class="fas fa-location-dot" style="color:var(--accent-cyan);"></i> Lat: 5.1802, Lng: 97.1420
                </div>
                <div style="margin-top:2px; display:flex; justify-content:space-between;">
                  <span>Mode Anonim UU PDP</span><span
                    style="color:var(--accent-green); font-weight:800;">[AKTIF]</span>
                </div>
              </div>
              <div
                style="margin-top:auto; background:var(--accent-blue); color:white; font-size:5.5px; font-weight:800; padding:3px; border-radius:4px;">
                KIRIM LAPORAN SEKARANG
              </div>
            </div>
          </div>
          <strong style="font-size:0.75rem; color:white; display:block;">Kamera &amp; Toggle Anonim</strong>
          <small
            style="font-size:0.65rem; color:var(--accent-cyan); font-family:'JetBrains Mono',monospace;">report_form_screen.dart</small>
        </div>

        <!-- Layar 4: Live Tracking Stepper -->
        <div class="tilt-card" style="padding: 0.65rem; border-top: 3px solid var(--accent-green); text-align: center;">
          <span
            style="font-size:0.68rem; font-weight:800; color:var(--accent-green); display:block; margin-bottom:4px;">4.
            TIMELINE TRACKING</span>
          <div class="phone-mockup-compact">
            <div class="phone-screen" style="text-align:left;">
              <div style="font-size:6.5px; font-weight:800; color:var(--accent-green); margin-bottom:2px;">Status Respon
                #INC-081</div>
              <div style="display:flex; flex-direction:column; gap:3px; font-size:5.5px; padding:1px;">
                <div style="color:var(--accent-green);"><i class="fas fa-check-circle"></i> 1. Laporan Diterima</div>
                <div style="color:var(--accent-green);"><i class="fas fa-check-circle"></i> 2. Diverifikasi Dispatcher
                </div>
                <div style="color:var(--accent-amber); font-weight:800;"><i class="fas fa-truck-fast fa-beat"></i> 3.
                  Tim Meluncur (OTW)</div>
                <div style="color:var(--text-muted);"><i class="fas fa-circle"></i> 4. Selesai Ditangani</div>
              </div>
              <div
                style="margin-top:auto; background:rgba(16,185,129,0.15); border:1px solid rgba(16,185,129,0.3); padding:3px; border-radius:4px; font-size:5px; color:#a7f3d0; text-align:center;">
                Armada: <strong>Ambulans POS-EMS-01 (ETA 2.8 Mnt)</strong>
              </div>
            </div>
          </div>
          <strong style="font-size:0.75rem; color:white; display:block;">Live Status &amp; ETA Armada</strong>
          <small
            style="font-size:0.65rem; color:var(--accent-cyan); font-family:'JetBrains Mono',monospace;">incident_detail_screen.dart</small>
        </div>
      </div>

      <!-- Pita Aplikasi Petugas -->
      <div class="tilt-card anim-4"
        style="margin-top: 0.85rem; padding: 0.6rem 1rem; display: flex; justify-content: space-between; align-items: center; font-size: 0.73rem; background: rgba(0, 136, 255, 0.08); border-color: rgba(0, 136, 255, 0.3);">
        <span><i class="fas fa-shield-halved" style="color:var(--accent-cyan);"></i> <strong>Ekosistem Mobile
            Komplementer:</strong> Aplikasi Petugas Lapangan terpisah (<code>siagalapor_officer</code>) dengan
          autentikasi Pos Stasiun (<code>POS-DK-01</code>, <code>POS-EMS-01</code>), NIP, dan Peran Regu untuk respon
          terkoordinasi.</span>
        <span class="badge-status badge-done"><i class="fas fa-id-badge"></i> Dual Flutter Apps</span>
      </div>
    </section>'''

new_slide11_and_slide12_block = '''    <!-- ==================================================== -->
    <!-- SLIDE 11: PROTOTIPE MOBILE 1 (WARGA - FLUTTER)       -->
    <!-- ==================================================== -->
    <section class="slide" id="slide-11"
      data-notes="Paparkan 4 layar alur utama aplikasi warga yang telah diimplementasikan di Flutter (siagalapor_app): 1) Beranda Siaga dengan tombol panik darurat SOS dan kategori darurat; 2) Layar Safety Abort Timer 3 detik untuk mencegah salah tekan dan laporan palsu; 3) Form lapor insiden dengan proteksi privasi Mode Anonim UU PDP dan in-app camera lock anti-galeri; serta 4) Pelacakan live timeline status armada penolong dengan kepatuhan metrik Golden Hour SPM di bawah 10 menit.">
      <div class="slide-tag anim-1"><i class="fab fa-flutter"></i> PROTOTIPE SISTEM 1A • APLIKASI MOBILE WARGA (FLUTTER)</div>
      <h2 class="slide-title anim-2">Prototipe Mobile: Aplikasi Warga (SiagaLapor Citizen)</h2>

      <div class="grid-4 anim-3" style="gap: 1rem;">
        <!-- Layar 1: Beranda SOS -->
        <div class="tilt-card" style="padding: 0.65rem; border-top: 3px solid var(--accent-red); text-align: center;">
          <span
            style="font-size:0.68rem; font-weight:800; color:var(--accent-red); display:block; margin-bottom:4px;">1.
            BERANDA SIAGA SOS</span>
          <div class="phone-mockup-compact">
            <div class="phone-screen" style="display:flex; flex-direction:column; padding:6px 5px;">
              <div style="display:flex; justify-content:space-between; align-items:center; font-size:5.5px; color:var(--text-muted); margin-bottom:3px;">
                <span style="font-weight:700; color:white;">10:45</span>
                <span style="color:#34d399; font-weight:700;"><i class="fas fa-satellite"></i> GPS &plusmn;5m</span>
              </div>
              <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:4px;">
                <span style="font-size:6.8px; font-weight:800; color:white;">SiagaLapor Warga</span>
                <span style="background:rgba(16,185,129,0.18); border:1px solid rgba(16,185,129,0.35); color:#34d399; font-size:4.5px; font-weight:800; padding:1px 3px; border-radius:2px;">Anonim PDP</span>
              </div>
              <div style="flex:1; display:flex; flex-direction:column; justify-content:center; align-items:center;">
                <div
                  style="width:58px; height:58px; border-radius:50%; background:linear-gradient(135deg, #ef4444, #991b1b); display:flex; flex-direction:column; align-items:center; justify-content:center; color:white; font-size:8.5px; font-weight:900; box-shadow:0 0 16px rgba(239,68,68,0.75); border:1.5px solid rgba(255,255,255,0.3); animation:pulseGlow 2s infinite;">
                  <i class="fas fa-tower-broadcast" style="font-size:13px; margin-bottom:1px;"></i>
                  <span>SOS</span>
                </div>
                <small style="font-size:5.2px; color:#cbd5e1; margin-top:5px; font-weight:700;">Sinyal Bahaya 1-Sentuh</small>
              </div>
              <div style="display:grid; grid-template-columns:repeat(3, 1fr); gap:2.5px; margin-top:3px;">
                <div style="background:rgba(239,68,68,0.15); border:1px solid rgba(239,68,68,0.3); padding:2px; border-radius:3px; font-size:4.8px; color:#fca5a5; font-weight:700; text-align:center;">
                  🚑 Medis
                </div>
                <div style="background:rgba(245,158,11,0.15); border:1px solid rgba(245,158,11,0.3); padding:2px; border-radius:3px; font-size:4.8px; color:#fed7aa; font-weight:700; text-align:center;">
                  🚒 Damkar
                </div>
                <div style="background:rgba(6,182,212,0.15); border:1px solid rgba(6,182,212,0.3); padding:2px; border-radius:3px; font-size:4.8px; color:#67e8f9; font-weight:700; text-align:center;">
                  🚓 Polisi
                </div>
              </div>
            </div>
          </div>
          <strong style="font-size:0.75rem; color:white; display:block;">Beranda &amp; Tombol SOS</strong>
          <small
            style="font-size:0.65rem; color:var(--accent-cyan); font-family:'JetBrains Mono',monospace;">home_screen.dart</small>
        </div>

        <!-- Layar 2: Countdown 3 Detik Batal -->
        <div class="tilt-card" style="padding: 0.65rem; border-top: 3px solid var(--accent-amber); text-align: center;">
          <span
            style="font-size:0.68rem; font-weight:800; color:var(--accent-amber); display:block; margin-bottom:4px;">2.
            SAFETY ABORT TIMER</span>
          <div class="phone-mockup-compact">
            <div class="phone-screen" style="background:#0f172a; display:flex; flex-direction:column; padding:6px 5px;">
              <div style="font-size:6px; font-weight:800; color:var(--accent-amber); margin-bottom:2px; text-transform:uppercase;">
                Transmisi Koordinat...
              </div>
              <div style="flex:1; display:flex; flex-direction:column; justify-content:center; align-items:center;">
                <div
                  style="width:54px; height:54px; border-radius:50%; border:2px dashed var(--accent-amber); display:flex; align-items:center; justify-content:center; background:rgba(245,158,11,0.12); box-shadow:0 0 12px rgba(245,158,11,0.25);">
                  <span
                    style="font-size:20px; font-weight:900; color:white; font-family:'Space Grotesk',sans-serif;">3</span>
                </div>
                <span style="font-size:5.2px; color:#fed7aa; margin-top:5px; text-align:center; line-height:1.3;">
                  Mengirim titik GPS dalam 3 detik...
                </span>
              </div>
              <div
                style="background:linear-gradient(135deg, #ef4444, #dc2626); border:1px solid rgba(255,255,255,0.3); padding:4px; border-radius:5px; font-size:5.2px; color:white; font-weight:900; box-shadow:0 0 8px rgba(239,68,68,0.5);">
                <i class="fas fa-hand"></i> BATALKAN (Anti-Salah Tekan)
              </div>
            </div>
          </div>
          <strong style="font-size:0.75rem; color:white; display:block;">Safety Abort 3 Detik</strong>
          <small
            style="font-size:0.65rem; color:var(--accent-cyan); font-family:'JetBrains Mono',monospace;">sos_countdown_screen.dart</small>
        </div>

        <!-- Layar 3: Form Lapor & Kamera TKP -->
        <div class="tilt-card" style="padding: 0.65rem; border-top: 3px solid var(--accent-cyan); text-align: center;">
          <span
            style="font-size:0.68rem; font-weight:800; color:var(--accent-cyan); display:block; margin-bottom:4px;">3.
            KAMERA LOCK &amp; PRIVASI</span>
          <div class="phone-mockup-compact">
            <div class="phone-screen" style="display:flex; flex-direction:column; padding:6px 5px;">
              <div style="font-size:6.5px; font-weight:800; color:var(--accent-cyan); margin-bottom:2px;">Form Lapor Insiden</div>
              <div
                style="height:60px; background:#111827; border:1px dashed rgba(6,182,212,0.4); border-radius:6px; display:flex; flex-direction:column; align-items:center; justify-content:center; color:var(--text-muted); font-size:5px; position:relative; overflow:hidden;">
                <i class="fas fa-camera" style="font-size:11px; color:var(--accent-cyan); margin-bottom:2px;"></i>
                <span style="color:#e2e8f0; font-weight:700;">In-App Camera Lock</span>
                <span style="font-size:4.5px; color:#94a3b8;">Watermark GPS Anti-Galeri</span>
              </div>
              <div
                style="background:rgba(255,255,255,0.04); padding:2px 4px; border-radius:4px; font-size:5px; color:#cbd5e1; text-align:left; margin:3px 0;">
                <div><i class="fas fa-location-dot" style="color:var(--accent-cyan);"></i> Lat: 5.1802, Lng: 97.1420</div>
                <div style="margin-top:1px; display:flex; justify-content:space-between; align-items:center;">
                  <span>Mode Anonim UU PDP</span>
                  <span style="color:var(--accent-green); font-weight:800;">[AKTIF ✓]</span>
                </div>
              </div>
              <div
                style="margin-top:auto; background:var(--accent-blue); color:white; font-size:5.2px; font-weight:900; padding:3.5px; border-radius:4px; box-shadow:0 0 8px rgba(0,136,255,0.4);">
                KIRIM LAPORAN SEKARANG
              </div>
            </div>
          </div>
          <strong style="font-size:0.75rem; color:white; display:block;">Kamera &amp; Toggle Anonim</strong>
          <small
            style="font-size:0.65rem; color:var(--accent-cyan); font-family:'JetBrains Mono',monospace;">report_form_screen.dart</small>
        </div>

        <!-- Layar 4: Live Tracking Stepper -->
        <div class="tilt-card" style="padding: 0.65rem; border-top: 3px solid var(--accent-green); text-align: center;">
          <span
            style="font-size:0.68rem; font-weight:800; color:var(--accent-green); display:block; margin-bottom:4px;">4.
            STATUS TRACKING LIVE</span>
          <div class="phone-mockup-compact">
            <div class="phone-screen" style="display:flex; flex-direction:column; padding:6px 5px; text-align:left;">
              <div style="font-size:6.5px; font-weight:800; color:var(--accent-green); margin-bottom:3px;">
                Status Tiket #INC-081
              </div>
              <div style="display:flex; flex-direction:column; gap:2.5px; font-size:5.2px;">
                <div style="color:var(--accent-green);"><i class="fas fa-check-circle"></i> 1. Laporan Diterima</div>
                <div style="color:var(--accent-green);"><i class="fas fa-check-circle"></i> 2. Diverifikasi Dispatcher</div>
                <div style="color:var(--accent-amber); font-weight:800;"><i class="fas fa-truck-fast fa-beat"></i> 3. Tim Meluncur (OTW)</div>
                <div style="color:var(--text-muted);"><i class="fas fa-circle"></i> 4. Selesai Ditangani</div>
              </div>
              <div
                style="margin-top:auto; background:rgba(16,185,129,0.18); border:1px solid rgba(16,185,129,0.35); padding:3.5px; border-radius:4px; font-size:5px; color:#a7f3d0; text-align:center;">
                <div>Armada Ditugaskan:</div>
                <strong style="color:white; font-size:5.5px;">🚑 Ambulans POS-EMS-01</strong>
                <div style="color:#34d399; font-weight:800; margin-top:1px;">ETA 2.8 Menit (SPM &lt; 10m)</div>
              </div>
            </div>
          </div>
          <strong style="font-size:0.75rem; color:white; display:block;">Live Status &amp; ETA Armada</strong>
          <small
            style="font-size:0.65rem; color:var(--accent-cyan); font-family:'JetBrains Mono',monospace;">incident_detail_screen.dart</small>
        </div>
      </div>

      <!-- Pita Komitmen Warga -->
      <div class="tilt-card anim-4"
        style="margin-top: 0.85rem; padding: 0.6rem 1rem; display: flex; justify-content: space-between; align-items: center; font-size: 0.73rem; background: rgba(0, 136, 255, 0.08); border-color: rgba(0, 136, 255, 0.3);">
        <span><i class="fas fa-user-shield" style="color:var(--accent-green);"></i> <strong>Privasi &amp; Ergonomi Warga Terjamin:</strong> Perlindungan data pribadi sesuai UU PDP No. 27/2022 (Mode Anonim, tokenisasi hash satu arah), mitigasi salah tekan 3 detik, dan kepatuhan respon Golden Hour &lt; 10 menit.</span>
        <span class="badge-status badge-done"><i class="fas fa-check"></i> SiagaLapor Citizen</span>
      </div>
    </section>

    <!-- ==================================================== -->
    <!-- SLIDE 12: PROTOTIPE MOBILE 2 (PETUGAS - FLUTTER)     -->
    <!-- ==================================================== -->
    <section class="slide" id="slide-12"
      data-notes="Paparkan 4 layar alur operasional aplikasi khusus petugas lapangan siagalapor_officer: 1) Layar login berbasis NIP dan pos stasiun resmi POS-DK-01, POS-EMS-01, atau Kepolisian; 2) Alert penugasan insiden darurat dengan audio sirine dan tombol klaim tugas cepat; 3) Peta navigasi taktis turn-by-turn dengan panduan rute tercepat menuju TKP; serta 4) Form update status tindakan dan berita acara digital berstempel foto forensik GPS.">
      <div class="slide-tag anim-1"><i class="fas fa-shield-halved"></i> PROTOTIPE SISTEM 1B • APLIKASI MOBILE PETUGAS (FLUTTER)</div>
      <h2 class="slide-title anim-2">Prototipe Mobile: Aplikasi Petugas Lapangan (SiagaLapor Officer)</h2>

      <div class="grid-4 anim-3" style="gap: 1rem;">
        <!-- Layar 1: Login Petugas Pos -->
        <div class="tilt-card" style="padding: 0.65rem; border-top: 3px solid var(--accent-cyan); text-align: center;">
          <span
            style="font-size:0.68rem; font-weight:800; color:var(--accent-cyan); display:block; margin-bottom:4px;">1.
            LOGIN POS DINAS</span>
          <div class="phone-mockup-compact">
            <div class="phone-screen" style="display:flex; flex-direction:column; padding:6px 5px; text-align:left;">
              <div style="display:flex; justify-content:space-between; align-items:center; font-size:5.5px; color:var(--text-muted); margin-bottom:3px;">
                <span style="font-weight:700; color:white;">08:00</span>
                <span style="color:var(--accent-cyan); font-weight:700;"><i class="fas fa-id-badge"></i> Officer Portal</span>
              </div>
              <div style="text-align:center; margin:3px 0;">
                <div style="width:24px; height:24px; border-radius:50%; background:rgba(0,136,255,0.2); border:1px solid var(--accent-cyan); display:inline-flex; align-items:center; justify-content:center; color:var(--accent-cyan); font-size:10px;">
                  <i class="fas fa-shield-halved"></i>
                </div>
                <div style="font-size:6.5px; font-weight:800; color:white; margin-top:2px;">Autentikasi Petugas</div>
              </div>
              <div style="display:flex; flex-direction:column; gap:3px; font-size:5px;">
                <div style="background:rgba(255,255,255,0.05); border:1px solid rgba(255,255,255,0.1); padding:2.5px 4px; border-radius:3px;">
                  <span style="color:#94a3b8;">Pos Stasiun:</span>
                  <div style="color:#38bdf8; font-weight:800;">POS-EMS-01 (Ambulans PMI)</div>
                </div>
                <div style="background:rgba(255,255,255,0.05); border:1px solid rgba(255,255,255,0.1); padding:2.5px 4px; border-radius:3px;">
                  <span style="color:#94a3b8;">NIP/NRP:</span>
                  <div style="color:white; font-family:'JetBrains Mono',monospace;">19890412 201503 1 002</div>
                </div>
              </div>
              <div
                style="margin-top:auto; background:linear-gradient(135deg, #0088ff, #0284c7); color:white; font-size:5.2px; font-weight:900; padding:3.5px; border-radius:4px; text-align:center; box-shadow:0 0 8px rgba(0,136,255,0.4);">
                <i class="fas fa-right-to-bracket"></i> MASUK TUGAS SIAGA
              </div>
            </div>
          </div>
          <strong style="font-size:0.75rem; color:white; display:block;">Autentikasi NIP &amp; Pos</strong>
          <small
            style="font-size:0.65rem; color:var(--accent-cyan); font-family:'JetBrains Mono',monospace;">officer_login_screen.dart</small>
        </div>

        <!-- Layar 2: Radar Penugasan Masuk -->
        <div class="tilt-card" style="padding: 0.65rem; border-top: 3px solid var(--accent-red); text-align: center;">
          <span
            style="font-size:0.68rem; font-weight:800; color:var(--accent-red); display:block; margin-bottom:4px;">2.
            ALERT PENUGASAN DARURAT</span>
          <div class="phone-mockup-compact">
            <div class="phone-screen" style="background:#0f172a; display:flex; flex-direction:column; padding:6px 5px; text-align:left;">
              <div style="display:flex; justify-content:space-between; align-items:center; font-size:5.5px; margin-bottom:2px;">
                <span style="color:#ef4444; font-weight:800;"><i class="fas fa-bell fa-shake"></i> TIKET MASUK!</span>
                <span style="background:rgba(239,68,68,0.2); color:#fca5a5; padding:1px 3px; border-radius:2px; font-size:4.5px; font-weight:800;">PRIORITAS 1</span>
              </div>
              <div style="background:rgba(239,68,68,0.12); border:1px solid rgba(239,68,68,0.3); border-radius:4px; padding:3px; margin:2px 0;">
                <div style="color:white; font-size:6px; font-weight:800;">🚨 #INC-081 Lakalantas</div>
                <div style="color:#fca5a5; font-size:5px;">Jl. Merdeka Barat, Lhokseumawe</div>
                <div style="color:#fbbf24; font-size:4.8px; margin-top:1px;"><i class="fas fa-layer-group"></i> 2 Saksi Tergabung (&lt; 150m)</div>
              </div>
              <div style="flex:1; display:flex; flex-direction:column; justify-content:center; font-size:5px; color:#cbd5e1; gap:2px;">
                <div><i class="fas fa-stopwatch" style="color:#34d399;"></i> Target Tiba: <strong>&lt; 10 Menit (SPM)</strong></div>
                <div><i class="fas fa-route" style="color:var(--accent-cyan);"></i> Jarak Tempuh: <strong>1.85 KM</strong></div>
              </div>
              <div
                style="margin-top:auto; background:linear-gradient(135deg, #10b981, #059669); color:white; font-size:5.2px; font-weight:900; padding:3.5px; border-radius:4px; text-align:center; box-shadow:0 0 8px rgba(16,185,129,0.5);">
                <i class="fas fa-truck-fast"></i> KLAIM &amp; LUNCURKAN ARMADA
              </div>
            </div>
          </div>
          <strong style="font-size:0.75rem; color:white; display:block;">Alert Notifikasi Penugasan</strong>
          <small
            style="font-size:0.65rem; color:var(--accent-cyan); font-family:'JetBrains Mono',monospace;">assignment_alert_screen.dart</small>
        </div>

        <!-- Layar 3: Peta Navigasi Taktis Menuju TKP -->
        <div class="tilt-card" style="padding: 0.65rem; border-top: 3px solid var(--accent-amber); text-align: center;">
          <span
            style="font-size:0.68rem; font-weight:800; color:var(--accent-amber); display:block; margin-bottom:4px;">3.
            NAVIGASI TURN-BY-TURN</span>
          <div class="phone-mockup-compact">
            <div class="phone-screen" style="display:flex; flex-direction:column; padding:0; overflow:hidden; position:relative;">
              <!-- Mini Real Map Container -->
              <div style="flex:1; background:#070c18 url('assets/img/map_dispatcher_dark.png') center/cover no-repeat; position:relative;">
                <!-- Route SVG Line -->
                <svg style="position:absolute; inset:0; width:100%; height:100%; pointer-events:none;">
                  <line x1="25%" y1="75%" x2="55%" y2="50%" stroke="#34d399" stroke-width="2" stroke-dasharray="4,3" />
                  <line x1="55%" y1="50%" x2="70%" y2="35%" stroke="#34d399" stroke-width="2" stroke-dasharray="4,3" />
                </svg>
                <!-- Marker Pos -->
                <div style="position:absolute; left:25%; top:75%; transform:translate(-50%, -50%); width:10px; height:10px; border-radius:50%; background:#10b981; border:1px solid white;"></div>
                <!-- Marker TKP -->
                <div style="position:absolute; left:70%; top:35%; transform:translate(-50%, -50%); width:12px; height:12px; border-radius:50%; background:#ef4444; border:1.5px solid white; box-shadow:0 0 6px #ef4444;"></div>
                <!-- Nav Instruction Banner -->
                <div style="position:absolute; top:4px; left:4px; right:4px; background:rgba(15,23,42,0.92); border:1px solid rgba(255,255,255,0.1); border-radius:3px; padding:2px 4px; font-size:4.8px; color:white;">
                  <div style="color:#38bdf8; font-weight:800;"><i class="fas fa-turn-up"></i> 300m Belok Kanan</div>
                  <div style="color:#cbd5e1;">Jl. Merdeka Barat &bull; ETA 2.8m</div>
                </div>
              </div>
              <div
                style="background:rgba(15,23,42,0.95); padding:3px 5px; border-top:1px solid rgba(255,255,255,0.1); text-align:center;">
                <div
                  style="background:#f59e0b; color:black; font-size:5px; font-weight:900; padding:2.5px; border-radius:3px;">
                  <i class="fas fa-location-crosshairs"></i> TIBA DI TKP (START TINDAKAN)
                </div>
              </div>
            </div>
          </div>
          <strong style="font-size:0.75rem; color:white; display:block;">Peta Navigasi Taktis</strong>
          <small
            style="font-size:0.65rem; color:var(--accent-cyan); font-family:'JetBrains Mono',monospace;">tactical_navigation_screen.dart</small>
        </div>

        <!-- Layar 4: Form Berita Acara & Bukti Forensik Lapangan -->
        <div class="tilt-card" style="padding: 0.65rem; border-top: 3px solid var(--accent-green); text-align: center;">
          <span
            style="font-size:0.68rem; font-weight:800; color:var(--accent-green); display:block; margin-bottom:4px;">4.
            BERITA ACARA DIGITAL</span>
          <div class="phone-mockup-compact">
            <div class="phone-screen" style="display:flex; flex-direction:column; padding:6px 5px; text-align:left;">
              <div style="font-size:6.5px; font-weight:800; color:var(--accent-green); margin-bottom:2px;">
                Berita Acara #INC-081
              </div>
              <div style="height:48px; background:#111827; border:1px dashed rgba(16,185,129,0.4); border-radius:5px; display:flex; flex-direction:column; align-items:center; justify-content:center; color:var(--text-muted); font-size:5px; text-align:center;">
                <i class="fas fa-camera-retro" style="font-size:10px; color:#34d399; margin-bottom:1px;"></i>
                <span style="color:#e2e8f0; font-weight:700;">Bukti Forensik Lapangan</span>
                <span style="font-size:4.5px; color:#94a3b8;">Watermark GPS &amp; Timestamp</span>
              </div>
              <div style="background:rgba(255,255,255,0.04); padding:2px 4px; border-radius:3px; font-size:4.8px; color:#cbd5e1; margin:3px 0;">
                <div>Tindakan: <strong>Evakuasi &amp; P3K Selesai</strong></div>
                <div style="color:#a7f3d0; margin-top:1px;">Rujukan: RSUD Cut Meutia</div>
              </div>
              <div
                style="margin-top:auto; background:linear-gradient(135deg, #10b981, #059669); color:white; font-size:5.2px; font-weight:900; padding:3.5px; border-radius:4px; text-align:center; box-shadow:0 0 8px rgba(16,185,129,0.5);">
                <i class="fas fa-check-double"></i> SELESAI PENANGANAN (TUTUP TIKET)
              </div>
            </div>
          </div>
          <strong style="font-size:0.75rem; color:white; display:block;">Berita Acara &amp; Forensik</strong>
          <small
            style="font-size:0.65rem; color:var(--accent-cyan); font-family:'JetBrains Mono',monospace;">action_report_screen.dart</small>
        </div>
      </div>

      <!-- Pita Komitmen Petugas -->
      <div class="tilt-card anim-4"
        style="margin-top: 0.85rem; padding: 0.6rem 1rem; display: flex; justify-content: space-between; align-items: center; font-size: 0.73rem; background: rgba(0, 136, 255, 0.08); border-color: rgba(0, 136, 255, 0.3);">
        <span><i class="fas fa-arrows-spin" style="color:var(--accent-cyan);"></i> <strong>Interoperabilitas Multi-Instansi Real-Time:</strong> Terhubung otomatis dengan Web Dispatcher Command Center via WebSockets &amp; REST API untuk pembaruan status armada (Standby, Meluncur, Di TKP, Selesai) tanpa lag.</span>
        <span class="badge-status badge-done"><i class="fas fa-id-badge"></i> SiagaLapor Officer</span>
      </div>
    </section>'''

if old_slide11_block in content:
    content = content.replace(old_slide11_block, new_slide11_and_slide12_block, 1)
    print('Slide 11 replaced and Slide 12 inserted successfully!')
else:
    print('old_slide11_block not found')

# 2. Renumber Old Slide 12 through Slide 16 -> New Slide 13 through Slide 17
renames = [
    ('id="slide-12"', 'id="slide-13"'),
    ('id="slide-13"', 'id="slide-14"'),
    ('id="slide-14"', 'id="slide-15"'),
    ('id="slide-15"', 'id="slide-16"'),
    ('id="slide-16"', 'id="slide-17"'),
]

# We must replace from 16 down to 12 so we don't clobber
for old_id, new_id in reversed(renames):
    if old_id in content:
        content = content.replace(old_id, new_id, 1)
        print(f'Renamed {old_id} to {new_id}')
    else:
        print(f'{old_id} not found')

# 3. Update Thumbnail Grid
old_thumbnails = '''      <div class="thumb-card" onclick="goToSlide(10)"><strong>Slide 10</strong><br><small
          style="color:var(--text-muted)">Skema ERD Database</small></div>
      <div class="thumb-card" onclick="goToSlide(11)"><strong>Slide 11</strong><br><small
          style="color:var(--accent-red)">Prototipe Mobile Flutter</small></div>
      <div class="thumb-card" onclick="goToSlide(12)"><strong>Slide 12</strong><br><small
          style="color:var(--accent-cyan)">Prototipe Web Dispatcher Map</small></div>
      <div class="thumb-card" onclick="goToSlide(13)"><strong>Slide 13</strong><br><small
          style="color:var(--accent-amber)">Prototipe Super Admin</small></div>
      <div class="thumb-card" onclick="goToSlide(14)"><strong>Slide 14</strong><br><small
          style="color:var(--text-muted)">Manajemen Risiko Teknis</small></div>
      <div class="thumb-card" onclick="goToSlide(15)"><strong>Slide 15</strong><br><small
          style="color:var(--accent-cyan)">Roadmap Sprint 8-14</small></div>
      <div class="thumb-card" onclick="goToSlide(16)"><strong>Slide 16</strong><br><small
          style="color:var(--accent-green)">Kesimpulan &amp; Sprint 1</small></div>'''

new_thumbnails = '''      <div class="thumb-card" onclick="goToSlide(10)"><strong>Slide 10</strong><br><small
          style="color:var(--text-muted)">Skema ERD Database</small></div>
      <div class="thumb-card" onclick="goToSlide(11)"><strong>Slide 11</strong><br><small
          style="color:var(--accent-red)">Prototipe Mobile Warga</small></div>
      <div class="thumb-card" onclick="goToSlide(12)"><strong>Slide 12</strong><br><small
          style="color:var(--accent-cyan)">Prototipe Mobile Petugas</small></div>
      <div class="thumb-card" onclick="goToSlide(13)"><strong>Slide 13</strong><br><small
          style="color:var(--accent-blue)">Prototipe Web Dispatcher</small></div>
      <div class="thumb-card" onclick="goToSlide(14)"><strong>Slide 14</strong><br><small
          style="color:var(--accent-amber)">Prototipe Super Admin</small></div>
      <div class="thumb-card" onclick="goToSlide(15)"><strong>Slide 15</strong><br><small
          style="color:var(--text-muted)">Manajemen Risiko Teknis</small></div>
      <div class="thumb-card" onclick="goToSlide(16)"><strong>Slide 16</strong><br><small
          style="color:var(--accent-cyan)">Roadmap Sprint 8-14</small></div>
      <div class="thumb-card" onclick="goToSlide(17)"><strong>Slide 17</strong><br><small
          style="color:var(--accent-green)">Kesimpulan &amp; Sprint 1</small></div>'''

if old_thumbnails in content:
    content = content.replace(old_thumbnails, new_thumbnails, 1)
    print('Thumbnails updated!')
else:
    print('old_thumbnails not found')

# 4. Update JS totalSlides = 17 and Dispatcher Map on Slide 13
content = content.replace('const totalSlides = 16;', 'const totalSlides = 17;')

# In showSlide: dispatcher map is now on Slide 13
content = content.replace('if (currentSlide === 12) {\n        setTimeout(initDispatcherMap, 50);', 'if (currentSlide === 13) {\n        setTimeout(initDispatcherMap, 50);')
content = content.replace('if (currentSlide === 12) setTimeout(initDispatcherMap, 100);', 'if (currentSlide === 13) setTimeout(initDispatcherMap, 100);')

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print('presentasi_analisis_desain.html updated with 17 slides.')

