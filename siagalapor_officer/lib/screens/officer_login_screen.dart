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
  final TextEditingController _idController = TextEditingController(text: '199203152018011002');
  final TextEditingController _nameController = TextEditingController(text: 'Bripka Hendra Kurniawan');
  final TextEditingController _passwordController = TextEditingController(text: 'siaga112');
  String _selectedRole = 'Komandan Regu / Ka. Tim';
  bool _isOnline = true;
  bool _isSubmitting = false;
  bool _obscurePassword = true;

  final List<Map<String, dynamic>> _stationList = [
    {
      'code': 'POS-DK-01',
      'name': 'Pos Damkar Sektor Kota (Banda Sakti)',
      'agency': 'fire',
      'icon': Icons.local_fire_department_rounded,
      'color': Color(0xFFDC2626),
    },
    {
      'code': 'POS-DK-02',
      'name': 'Pos Damkar Sektor Muara Satu',
      'agency': 'fire',
      'icon': Icons.local_fire_department_rounded,
      'color': Color(0xFFDC2626),
    },
    {
      'code': 'POS-EMS-01',
      'name': 'Markas Ambulans PMI Kota',
      'agency': 'medical',
      'icon': Icons.emergency_rounded,
      'color': Color(0xFF10B981),
    },
    {
      'code': 'POS-EMS-02',
      'name': 'Posko IGD RSUD Cut Meutia',
      'agency': 'medical',
      'icon': Icons.local_hospital_rounded,
      'color': Color(0xFF10B981),
    },
    {
      'code': 'POLSEK-01',
      'name': 'Polsek Banda Sakti (Patroli Presisi)',
      'agency': 'police',
      'icon': Icons.shield_rounded,
      'color': Color(0xFF8B5CF6),
    },
    {
      'code': 'POLSEK-02',
      'name': 'Polsek Muara Satu (Patroli Presisi)',
      'agency': 'police',
      'icon': Icons.shield_rounded,
      'color': Color(0xFF8B5CF6),
    },
    {
      'code': 'POSKO-BPBD',
      'name': 'Posko Induk TRC BPBD Kota',
      'agency': 'disaster',
      'icon': Icons.thunderstorm_rounded,
      'color': Color(0xFF3B82F6),
    },
  ];

  final List<String> _roleOptions = [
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

  Future<void> _handleLogin() async {
    final officerId = _idController.text.trim();
    final name = _nameController.text.trim().isNotEmpty ? _nameController.text.trim() : 'Petugas Siaga';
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

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OfficerDashboardScreen(profile: profile),
        ),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFEF4444),
          content: Text(
            response['message'] ?? 'Autentikasi gagal.',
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
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              // App Brand Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFEF4444).withValues(alpha: 0.35),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.security_rounded, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Siap Siaga Responder',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w900,
                          fontSize: 20,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        'Portal Autentikasi Taktis Petugas Siaga',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: Colors.grey[400],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Form Container Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Field 1: Kode Pos / Stasiun Tugas
                    Row(
                      children: [
                        const Icon(Icons.apartment_rounded, color: Color(0xFFEF4444), size: 18),
                        const SizedBox(width: 8),
                        Text(
                          '1. Kode Stasiun / Pos Pangkalan',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: stationColor.withValues(alpha: 0.5), width: 1.5),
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
                              value: st['code'],
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: col.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      st['code'],
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: col,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      st['name'],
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
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedStationCode = val);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Field 2: NRP / NIP Personel
                    Row(
                      children: [
                        const Icon(Icons.badge_rounded, color: Color(0xFFEF4444), size: 18),
                        const SizedBox(width: 8),
                        Text(
                          '2. Nomor Registrasi Pokok / NIP',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _idController,
                      style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Masukkan NRP / NIP Dinas resmi...',
                        hintStyle: GoogleFonts.plusJakartaSans(color: Colors.grey[500], fontSize: 12),
                        filled: true,
                        fillColor: const Color(0xFF1E293B),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Field 3: Nama Personel
                    Row(
                      children: [
                        const Icon(Icons.person_rounded, color: Color(0xFFEF4444), size: 18),
                        const SizedBox(width: 8),
                        Text(
                          '3. Nama Personel / Petugas',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _nameController,
                      style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Nama lengkap personel siaga...',
                        hintStyle: GoogleFonts.plusJakartaSans(color: Colors.grey[500], fontSize: 12),
                        filled: true,
                        fillColor: const Color(0xFF1E293B),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Field 4: Kata Sandi / Password
                    Row(
                      children: [
                        const Icon(Icons.lock_rounded, color: Color(0xFFEF4444), size: 18),
                        const SizedBox(width: 8),
                        Text(
                          '4. Kata Sandi Keamanan Dinas',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Masukkan kata sandi akun...',
                        hintStyle: GoogleFonts.plusJakartaSans(color: Colors.grey[500], fontSize: 12),
                        filled: true,
                        fillColor: const Color(0xFF1E293B),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_off : Icons.visibility,
                            color: Colors.grey,
                            size: 18,
                          ),
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        ),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Field 5: Peran Taktis dalam Regu
                    Row(
                      children: [
                        const Icon(Icons.military_tech_rounded, color: Color(0xFFEF4444), size: 18),
                        const SizedBox(width: 8),
                        Text(
                          '5. Peran Taktis dalam Regu',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white10),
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
                                  fontSize: 12,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedRole = val);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Standby Status Card
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white10),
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
                              _isOnline ? 'Status Dinas: Siaga Pangkalan (Online)' : 'Status Dinas: Non-Aktif',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              _isOnline ? 'Menerima panggilan disposisi darurat' : 'Lepas piket',
                              style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.grey[400]),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Switch(
                      value: _isOnline,
                      activeColor: const Color(0xFF10B981),
                      onChanged: (val) => setState(() => _isOnline = val),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 4,
                  ),
                  onPressed: _isSubmitting ? null : _handleLogin,
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.login_rounded, color: Colors.white),
                            const SizedBox(width: 10),
                            Text(
                              'MASUK & AKTIFKAN SIAGA OPERASI',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
