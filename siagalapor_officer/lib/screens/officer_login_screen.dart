import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/officer_profile.dart';
import '../services/officer_api_service.dart';
import 'officer_dashboard_screen.dart';

class OfficerLoginScreen extends StatefulWidget {
  const OfficerLoginScreen({super.key});

  @override
  State<OfficerLoginScreen> createState() => _OfficerLoginScreenState();
}

class _OfficerLoginScreenState extends State<OfficerLoginScreen> {
  String _selectedStationCode = 'POS-DK-01';
  final TextEditingController _idController = TextEditingController(text: '199108142016011004');
  final TextEditingController _nameController = TextEditingController(text: 'Danru Taufik Hidayat');
  final TextEditingController _passwordController = TextEditingController(text: 'siaga112');
  String _selectedRole = 'Komandan Regu / Ka. Tim';
  bool _isOnline = true;
  bool _isSubmitting = false;
  bool _obscurePassword = true;

  final List<Map<String, dynamic>> _stationList = const [
    {
      'code': 'POS-DK-01',
      'name': 'Pos Damkar Sektor Kota (Banda Sakti)',
      'agency': 'fire',
      'defaultOfficer': 'Danru Taufik Hidayat',
      'defaultNip': '199108142016011004',
      'defaultRole': 'Komandan Regu / Ka. Tim',
      'icon': Icons.local_fire_department_rounded,
      'color': Color(0xFFDC2626),
    },
    {
      'code': 'POS-DK-02',
      'name': 'Pos Damkar Induk Alue Awe (Muara Dua)',
      'agency': 'fire',
      'defaultOfficer': 'M. Ridwan',
      'defaultNip': '199402102019031002',
      'defaultRole': 'Petugas Pemadam Lapangan',
      'icon': Icons.local_fire_department_rounded,
      'color': Color(0xFFDC2626),
    },
    {
      'code': 'POS-EMS-01',
      'name': 'Markas PMI & PSC 119 Kota Lhokseumawe',
      'agency': 'medical',
      'defaultOfficer': 'dr. Faisal Rahman',
      'defaultNip': '199011222017041001',
      'defaultRole': 'Petugas Medis / Paramedis',
      'icon': Icons.emergency_rounded,
      'color': Color(0xFF10B981),
    },
    {
      'code': 'POS-EMS-02',
      'name': 'Posko IGD RSUD Cut Meutia',
      'agency': 'medical',
      'defaultOfficer': 'Ns. Maya Sari, S.Kep',
      'defaultNip': '199305192018022005',
      'defaultRole': 'Petugas Medis / Paramedis',
      'icon': Icons.local_hospital_rounded,
      'color': Color(0xFF10B981),
    },
    {
      'code': 'POS-EMS-03',
      'name': 'Posko IGD RS Arun Lhokseumawe',
      'agency': 'medical',
      'defaultOfficer': 'Ns. Reza Pahlevi, S.Kep',
      'defaultNip': '199206152018031004',
      'defaultRole': 'Petugas Medis / Paramedis',
      'icon': Icons.local_hospital_rounded,
      'color': Color(0xFF10B981),
    },
    {
      'code': 'POLRES-01',
      'name': 'SPKT Polres Lhokseumawe (Patroli Presisi)',
      'agency': 'police',
      'defaultOfficer': 'Aipda Nazaruddin',
      'defaultNip': '86051124',
      'defaultRole': 'Petugas Patroli Lapangan',
      'icon': Icons.shield_rounded,
      'color': Color(0xFF8B5CF6),
    },
    {
      'code': 'POLSEK-01',
      'name': 'Polsek Banda Sakti',
      'agency': 'police',
      'defaultOfficer': 'Bripka Hendra Kurniawan',
      'defaultNip': '89040312',
      'defaultRole': 'Petugas Patroli Lapangan',
      'icon': Icons.shield_rounded,
      'color': Color(0xFF8B5CF6),
    },
    {
      'code': 'POLSEK-02',
      'name': 'Polsek Muara Satu',
      'agency': 'police',
      'defaultOfficer': 'Briptu Ilham Saputra',
      'defaultNip': '95070188',
      'defaultRole': 'Petugas Patroli Lapangan',
      'icon': Icons.shield_rounded,
      'color': Color(0xFF8B5CF6),
    },
    {
      'code': 'POSKO-BPBD',
      'name': 'Posko Induk TRC BPBD Kota Lhokseumawe',
      'agency': 'disaster',
      'defaultOfficer': 'Ka. Regu Zulkifli',
      'defaultNip': '198809032014061003',
      'defaultRole': 'Komandan Regu / Ka. Tim',
      'icon': Icons.thunderstorm_rounded,
      'color': Color(0xFF3B82F6),
    },
  ];

  final List<String> _roleOptions = const [
    'Komandan Regu / Ka. Tim',
    'Pengemudi Armada (Driver)',
    'Petugas Medis / Paramedis',
    'Petugas Pemadam Lapangan',
    'Petugas Patroli Lapangan',
  ];

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onStationChanged(String? code) {
    if (code == null) return;
    final st = _stationList.firstWhere((s) => s['code'] == code);
    setState(() {
      _selectedStationCode = code;
      _nameController.text = st['defaultOfficer'] as String;
      _idController.text = st['defaultNip'] as String;
      _selectedRole = st['defaultRole'] as String;
    });
  }

  void _openServerConfigDialog() {
    final ctrl = TextEditingController(text: OfficerApiService.currentBaseUrlLabel);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF111827),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Pengaturan Server Komando API',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            fontSize: 15,
            color: Colors.white,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Web memakai API dari domain yang sama. Untuk HP, cukup tempel domain Vercel Anda (disimpan permanen, path /api diisi otomatis):',
              style: GoogleFonts.plusJakartaSans(fontSize: 11.5, color: Colors.grey[400]),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: ctrl,
              style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 12.5),
              decoration: InputDecoration(
                hintText: 'https://project-anda.vercel.app',
                filled: true,
                fillColor: const Color(0xFF1E293B),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              OfficerApiService.setCustomBaseUrl(null);
              Navigator.pop(ctx);
            },
            child: Text('Auto-Detect', style: GoogleFonts.plusJakartaSans(color: const Color(0xFF38BDF8))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF10B981)),
            onPressed: () {
              OfficerApiService.setCustomBaseUrl(ctrl.text);
              Navigator.pop(ctx);
            },
            child: Text(
              'Simpan',
              style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogin() async {
    final officerId = _idController.text.trim();
    final name = _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim()
        : 'Petugas Siaga';
    final password = _passwordController.text.trim();

    if (officerId.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFEF4444),
          content: Text(
            'Mohon isi Kode Unit, NRP/NIP, dan Kata Sandi!',
            style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final response = await OfficerApiService.authenticateOfficer(
      unitCode: _selectedStationCode,
      officerId: officerId,
      password: password,
      tacticalRole: _selectedRole,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (response['success'] == true) {
      final selectedStation = _stationList.firstWhere((s) => s['code'] == _selectedStationCode);
      final profile = OfficerProfile(
        unitType: selectedStation['agency'] as String,
        unitCode: _selectedStationCode,
        unitName: selectedStation['name'] as String,
        officerName: name,
        officerId: officerId,
        tacticalRole: _selectedRole,
        isOnline: _isOnline,
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OfficerDashboardScreen(profile: profile),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFEF4444),
          content: Text(
            response['message']?.toString() ?? 'Autentikasi gagal.',
            style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentStation = _stationList.firstWhere((s) => s['code'] == _selectedStationCode);
    final stationColor = currentStation['color'] as Color;

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F19),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: stationColor,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: stationColor.withValues(alpha: 0.35),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Icon(
                          currentStation['icon'] as IconData,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Siap Siaga Responder',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w900,
                              fontSize: 19,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Portal Taktis Petugas Lapangan (9 Pos Kota)',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              color: Colors.grey[400],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    tooltip: 'Konfigurasi Server API',
                    onPressed: _openServerConfigDialog,
                    icon: const Icon(Icons.tune_rounded, color: Colors.white70),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldHeader(Icons.apartment_rounded, '1. Pilih Pos / Stasiun Pangkalan'),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: stationColor.withValues(alpha: 0.55), width: 1.4),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedStationCode,
                          isExpanded: true,
                          dropdownColor: const Color(0xFF1E293B),
                          icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                          items: _stationList.map((st) {
                            final col = st['color'] as Color;
                            return DropdownMenuItem<String>(
                              value: st['code'] as String,
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: col.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      st['code'] as String,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: col,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      st['name'] as String,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: _onStationChanged,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    _fieldHeader(Icons.badge_rounded, '2. NRP / NIP Personel Dinas'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _idController,
                      style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 13),
                      decoration: _inputDeco('Masukkan NRP / NIP resmi...'),
                    ),
                    const SizedBox(height: 14),

                    _fieldHeader(Icons.person_rounded, '3. Nama Lengkap Petugas'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _nameController,
                      style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 13),
                      decoration: _inputDeco('Nama lengkap personel piket...'),
                    ),
                    const SizedBox(height: 14),

                    _fieldHeader(Icons.lock_rounded, '4. Kata Sandi Operasional'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 13),
                      decoration: _inputDeco('Kata sandi dinas (demo: siaga112)').copyWith(
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_off : Icons.visibility,
                            color: Colors.grey,
                            size: 18,
                          ),
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    _fieldHeader(Icons.military_tech_rounded, '5. Peran Taktis dalam Regu'),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedRole,
                          isExpanded: true,
                          dropdownColor: const Color(0xFF1E293B),
                          icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                          items: _roleOptions.map((role) {
                            return DropdownMenuItem<String>(
                              value: role,
                              child: Text(
                                role,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedRole = val);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _isOnline ? const Color(0xFF10B981) : Colors.grey,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isOnline ? 'Status Piket: Siaga Aktif (Online)' : 'Status Piket: Lepas Dinas',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              _isOnline
                                  ? 'Menerima disposisi langsung dari Command Center'
                                  : 'Tidak menerima bunyi alarm disposisi',
                              style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.grey[400]),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Switch(
                      value: _isOnline,
                      activeThumbColor: const Color(0xFF10B981),
                      onChanged: (val) => setState(() => _isOnline = val),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: stationColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 4,
                  ),
                  onPressed: _isSubmitting ? null : _handleLogin,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.login_rounded, color: Colors.white),
                  label: Text(
                    _isSubmitting ? 'MEMVERIFIKASI POS...' : 'AKTIFKAN RADAR TUGAS LAPANGAN',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fieldHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFEF4444), size: 17),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            fontSize: 12.5,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDeco(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.plusJakartaSans(color: Colors.grey[500], fontSize: 12),
      filled: true,
      fillColor: const Color(0xFF1E293B),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }
}
