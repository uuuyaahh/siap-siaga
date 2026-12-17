import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import '../models/incident_model.dart';
import '../services/api_service.dart';
import 'emergency_flow_screen.dart';
import 'incident_detail_screen.dart';
import 'report_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  int _selectedTabIndex = 0;
  bool _isAnonymous = true;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  List<Incident> _incidents = [];
  bool _isLoading = false;
  String _historyFilter = 'all'; // 'all', 'active', 'resolved'
  double _myLat = 5.1802;
  double _myLng = 97.1420;
  Timer? _autoSyncTimer;

  final List<Map<String, dynamic>> _quickReportCategories = const [
    {'id': 'accident', 'label': 'Lakalantas', 'icon': Icons.car_crash_rounded, 'color': Color(0xFFEF4444)},
    {'id': 'fire', 'label': 'Kebakaran', 'icon': Icons.local_fire_department_rounded, 'color': Color(0xFFDC2626)},
    {'id': 'medical', 'label': 'Medis 119', 'icon': Icons.emergency_rounded, 'color': Color(0xFF10B981)},
    {'id': 'crime', 'label': 'Kriminal', 'icon': Icons.shield_rounded, 'color': Color(0xFF8B5CF6)},
    {'id': 'disaster', 'label': 'Bencana', 'icon': Icons.thunderstorm_rounded, 'color': Color(0xFF3B82F6)},
    {'id': 'suspicious', 'label': 'Mencurigakan', 'icon': Icons.person_search_rounded, 'color': Color(0xFFF59E0B)},
  ];

  final List<Map<String, String>> _firstAidGuides = const [
    {
      'title': 'Panduan Golden Hour: Kecelakaan Lalu Lintas',
      'body':
          '1. Jangan memindahkan korban cedera leher/tulang belakang kecuali ada bahaya api.\n2. Tekan luka berdarah dengan kain bersih.\n3. Amankan radius 15 meter dari arus kendaraan sambil menunggu ambulans tiba.'
    },
    {
      'title': 'Mitigasi Awal: Kebakaran & Kebocoran Gas',
      'body':
          '1. Matikan sakelar listrik utama (MCB) bila aman.\n2. Evakuasi warga merunduk di bawah kepulan asap.\n3. Jangan menyiram korsleting listrik atau minyak panas dengan air biasa.'
    },
    {
      'title': 'Pertolongan Pertama: Korban Pingsan / Henti Jantung',
      'body':
          '1. Periksa kesadaran dan pernapasan dalam 10 detik.\n2. Longgarkan pakaian di area leher/dada.\n3. Lakukan kompresi dada (RJP 100-120x/menit) bila korban tidak bernapas hingga tim medis PMI/RSUD tiba.'
    },
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _detectUserLocation();
    _loadIncidents();

    _autoSyncTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (mounted) _loadIncidents(silent: true);
    });
  }

  @override
  void dispose() {
    _autoSyncTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _detectUserLocation() async {
    try {
      LocationPermission p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) {
        p = await Geolocator.requestPermission();
      }
      if (p == LocationPermission.whileInUse || p == LocationPermission.always) {
        final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
          timeLimit: const Duration(seconds: 5),
        );
        if (mounted) {
          setState(() {
            _myLat = pos.latitude;
            _myLng = pos.longitude;
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _loadIncidents({bool silent = false}) async {
    if (!silent) setState(() => _isLoading = true);
    final list = await ApiService.fetchIncidents();
    if (mounted) {
      setState(() {
        _incidents = list;
        _isLoading = false;
      });
    }
  }

  void _openServerConfigDialog() {
    final ctrl = TextEditingController(text: ApiService.currentEndpointLabel);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF111827),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Pengaturan Koneksi Server API',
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
              'Web memakai API dari domain yang sama. Untuk HP, cukup tempel domain Vercel Anda (disimpan permanen, path /api/incidents.php diisi otomatis):',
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
              ApiService.setCustomEndpoint(null);
              Navigator.pop(ctx);
              _loadIncidents();
            },
            child: Text('Auto-Detect', style: GoogleFonts.plusJakartaSans(color: const Color(0xFF38BDF8))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF10B981)),
            onPressed: () {
              ApiService.setCustomEndpoint(ctrl.text);
              Navigator.pop(ctx);
              _loadIncidents();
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

  void _showEmergencyCountdown() {
    HapticFeedback.heavyImpact();
    int secondsLeft = 3;
    Timer? countdownTimer;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            countdownTimer ??= Timer.periodic(const Duration(seconds: 1), (timer) {
              if (secondsLeft > 1) {
                setDialogState(() => secondsLeft--);
                HapticFeedback.mediumImpact();
              } else {
                timer.cancel();
                Navigator.of(dialogCtx).pop();
                Navigator.push(
                  this.context,
                  MaterialPageRoute(
                    builder: (_) => EmergencyFlowScreen(initialIsAnonymous: _isAnonymous),
                  ),
                ).then((_) => _loadIncidents());
              }
            });

            return Dialog(
              backgroundColor: const Color(0xFF111827),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Color(0xFFEF4444), width: 2),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 86,
                          height: 86,
                          child: CircularProgressIndicator(
                            value: secondsLeft / 3,
                            strokeWidth: 6,
                            color: const Color(0xFFEF4444),
                            backgroundColor: Colors.white10,
                          ),
                        ),
                        Text(
                          '$secondsLeft',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'SAFETY ABORT TIMER (3 DETIK)',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                        color: const Color(0xFFEF4444),
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Membuka transmisi sinyal darurat ke Command Center dalam $secondsLeft detik...',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: Colors.grey[300],
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.12),
                          side: const BorderSide(color: Colors.white24),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          countdownTimer?.cancel();
                          Navigator.of(dialogCtx).pop();
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(
                              backgroundColor: const Color(0xFF2563EB),
                              duration: const Duration(seconds: 2),
                              content: Text(
                                'Panggilan SOS dibatalkan. Tidak ada alarm yang dikirim.',
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.close_rounded, color: Colors.white),
                        label: Text(
                          'BATALKAN (SALAH TEKAN)',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _handleConfirmWitness(Incident inc) async {
    final res = await ApiService.confirmWitness(
      incidentId: inc.id,
      isAnonymous: _isAnonymous,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: res.incident != null ? const Color(0xFF10B981) : const Color(0xFFEF4444),
        content: Text(
          res.message,
          style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
    );
    if (res.incident != null) {
      _loadIncidents(silent: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeAlertsCount =
        _incidents.where((i) => i.status != 'resolved' && i.status != 'rejected').length;

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F19),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111827),
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFEF4444), Color(0xFFB91C1C)],
                ),
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(Icons.shield_rounded, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Siap Siaga Emergency',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      fontSize: 15.5,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Pelaporan Warga & Perlindungan UU PDP',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      color: Colors.grey[400],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.4)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFF10B981),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  'GPS Aktif',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF10B981),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Pengaturan Server API',
            onPressed: _openServerConfigDialog,
            icon: const Icon(Icons.tune_rounded, color: Colors.white70, size: 20),
          ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _selectedTabIndex,
          children: [
            _buildTab1EmergencyHome(),
            _buildTab2NearbyRadar(),
            _buildTab3HistoryTracking(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: const Color(0xFF111827),
          indicatorColor: const Color(0xFFEF4444).withValues(alpha: 0.2),
          labelTextStyle: WidgetStateProperty.all(
            GoogleFonts.plusJakartaSans(fontSize: 11.5, fontWeight: FontWeight.w700),
          ),
        ),
        child: NavigationBar(
          height: 64,
          selectedIndex: _selectedTabIndex,
          onDestinationSelected: (idx) => setState(() => _selectedTabIndex = idx),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.sos_rounded, color: Colors.grey),
              selectedIcon: Icon(Icons.sos_rounded, color: Color(0xFFEF4444)),
              label: 'SOS & Lapor',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: activeAlertsCount > 0,
                label: Text('$activeAlertsCount'),
                child: const Icon(Icons.radar_rounded, color: Colors.grey),
              ),
              selectedIcon: Badge(
                isLabelVisible: activeAlertsCount > 0,
                label: Text('$activeAlertsCount'),
                child: const Icon(Icons.radar_rounded, color: Color(0xFFEF4444)),
              ),
              label: 'Radar Warga',
            ),
            const NavigationDestination(
              icon: Icon(Icons.fact_check_outlined, color: Colors.grey),
              selectedIcon: Icon(Icons.fact_check_rounded, color: Color(0xFFEF4444)),
              label: 'Status Live',
            ),
          ],
        ),
      ),
    );
  }

  // --- TAB 1: SOS & QUICK REPORT ---
  Widget _buildTab1EmergencyHome() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Hint Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF111827),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Row(
              children: [
                const Icon(Icons.bolt_rounded, color: Color(0xFFF59E0B), size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Tekan tombol SOS untuk keadaan gawat darurat kritis, atau pilih kategori laporan di bawah.',
                    style: GoogleFonts.plusJakartaSans(fontSize: 11.5, color: Colors.grey[300]),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // Giant Animated SOS Button
          Center(
            child: Column(
              children: [
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 220 * _pulseAnimation.value,
                          height: 220 * _pulseAnimation.value,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFEF4444).withValues(alpha: 0.12),
                          ),
                        ),
                        Container(
                          width: 192 * _pulseAnimation.value,
                          height: 192 * _pulseAnimation.value,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFEF4444).withValues(alpha: 0.22),
                          ),
                        ),
                        GestureDetector(
                          onTap: _showEmergencyCountdown,
                          child: Container(
                            width: 168,
                            height: 168,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const RadialGradient(
                                colors: [Color(0xFFEF4444), Color(0xFFDC2626), Color(0xFF991B1B)],
                                stops: [0.2, 0.72, 1.0],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFEF4444).withValues(alpha: 0.45),
                                  blurRadius: 28,
                                  spreadRadius: 3,
                                ),
                              ],
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.85),
                                width: 3.5,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.warning_amber_rounded,
                                    color: Colors.white, size: 36),
                                Text(
                                  'SOS',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 34,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    letterSpacing: 2.5,
                                  ),
                                ),
                                Text(
                                  '1-KLIK DARURAT',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white.withValues(alpha: 0.9),
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 10),
                Text(
                  'Dilengkapi Safety Abort 3 Detik • Terhubung ke 7 Pos Siaga',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[400],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // Anonymous UU PDP Mode Switch Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF111827),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _isAnonymous
                    ? const Color(0xFF10B981).withValues(alpha: 0.45)
                    : Colors.white.withValues(alpha: 0.1),
                width: 1.3,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: _isAnonymous
                        ? const Color(0xFF10B981).withValues(alpha: 0.16)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _isAnonymous ? Icons.verified_user_rounded : Icons.person_rounded,
                    color: _isAnonymous ? const Color(0xFF10B981) : Colors.grey[400],
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Mode Pelapor Anonim',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: _isAnonymous
                                  ? const Color(0xFF10B981).withValues(alpha: 0.2)
                                  : Colors.grey.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              _isAnonymous ? 'SHA-256 AKTIF' : 'MATI',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                                color: _isAnonymous ? const Color(0xFF34D399) : Colors.grey,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _isAnonymous
                            ? 'Identitas disamarkan otomatis sesuai UU No. 27/2022 PDP.'
                            : 'Nama & kontak disertakan untuk koordinasi petugas.',
                        style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.grey[400]),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _isAnonymous,
                  activeThumbColor: const Color(0xFF10B981),
                  onChanged: (val) => setState(() => _isAnonymous = val),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // Quick Non-SOS Category Grid
          Text(
            'Pelaporan Insiden Terarah (Formulir Lengkap)',
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              fontSize: 14,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _quickReportCategories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.15,
            ),
            itemBuilder: (context, idx) {
              final cat = _quickReportCategories[idx];
              final col = cat['color'] as Color;
              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReportFormScreen(
                        category: cat['id'] as String,
                        initialIsAnonymous: _isAnonymous,
                      ),
                    ),
                  ).then((_) => _loadIncidents());
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: col.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(cat['icon'] as IconData, color: col, size: 26),
                      const SizedBox(height: 6),
                      Text(
                        cat['label'] as String,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 22),

          // First Aid Pocket Guide (Golden Hour P3K)
          Text(
            'Panduan Pertolongan Pertama (Sambil Menunggu Tim)',
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              fontSize: 14,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          ..._firstAidGuides.map((g) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: const Color(0xFF111827),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                ),
                clipBehavior: Clip.antiAlias,
                child: ExpansionTile(
                  iconColor: const Color(0xFF38BDF8),
                  collapsedIconColor: Colors.grey,
                  title: Text(
                    g['title']!,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                      color: Colors.white,
                    ),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  children: [
                    Text(
                      g['body']!,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: Colors.grey[300],
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // --- TAB 2: NEARBY SAFETY RADAR & +1 WITNESS ---
  Widget _buildTab2NearbyRadar() {
    final activeList = _incidents
        .where((i) => i.status != 'resolved' && i.status != 'rejected')
        .toList()
      ..sort((a, b) =>
          a.distanceKmFrom(_myLat, _myLng).compareTo(b.distanceKmFrom(_myLat, _myLng)));

    return RefreshIndicator(
      onRefresh: _loadIncidents,
      color: const Color(0xFFEF4444),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Visual Tactical Radar Box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF111827),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: 0.3)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.radar_rounded, color: Color(0xFF38BDF8), size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Radar Kewaspadaan Sekitar',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${activeList.length} Aktif',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                          color: const Color(0xFFF59E0B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 165,
                    width: double.infinity,
                    child: AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, _) {
                        return CustomPaint(
                          painter: _CitizenRadarPainter(
                            sweepProgress: _pulseController.value,
                            incidents: activeList,
                            myLat: _myLat,
                            myLng: _myLng,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Titik Anda: ${_myLat.toStringAsFixed(4)}, ${_myLng.toStringAsFixed(4)} • Radius Pantau Kota',
                    style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.grey[400]),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            Text(
              'Peringatan Insiden Aktif Terdekat',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 14.5,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Bantu validasi kebenaran insiden di sekitar Anda dengan tombol "+1 Saya Melihat" (Smart Clustering < 150m).',
              style: GoogleFonts.plusJakartaSans(fontSize: 11.5, color: Colors.grey[400]),
            ),
            const SizedBox(height: 12),

            if (activeList.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.verified_rounded, color: Color(0xFF10B981), size: 42),
                    const SizedBox(height: 10),
                    Text(
                      'Lingkungan Sekitar Kondusif',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: activeList.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, idx) {
                  final inc = activeList[idx];
                  final dist = inc.distanceKmFrom(_myLat, _myLng);
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF111827),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: inc.isSOS
                            ? const Color(0xFFEF4444).withValues(alpha: 0.45)
                            : Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${inc.categoryLabel} • ± ${dist.toStringAsFixed(1)} km',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF38BDF8),
                              ),
                            ),
                            Text(
                              '${inc.witnessCount} Saksi',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFFFBBF24),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          inc.title,
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          inc.locationName,
                          style: GoogleFonts.plusJakartaSans(fontSize: 11.5, color: Colors.grey[400]),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Color(0xFFF59E0B)),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                onPressed: () => _handleConfirmWitness(inc),
                                icon: const Icon(Icons.group_add_rounded,
                                    size: 16, color: Color(0xFFFBBF24)),
                                label: Text(
                                  '+1 Saya Melihat',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFFFBBF24),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1E293B),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => IncidentDetailScreen(incident: inc),
                                  ),
                                );
                              },
                              child: Text(
                                'Detail',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  // --- TAB 3: LIVE TRACKING & HISTORY ---
  Widget _buildTab3HistoryTracking() {
    final filtered = _incidents.where((inc) {
      if (_historyFilter == 'active') {
        return inc.status != 'resolved' && inc.status != 'rejected';
      }
      if (_historyFilter == 'resolved') {
        return inc.status == 'resolved';
      }
      return true;
    }).toList();

    return RefreshIndicator(
      onRefresh: _loadIncidents,
      color: const Color(0xFFEF4444),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Riwayat & Pelacakan Laporan',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                IconButton(
                  onPressed: () => _loadIncidents(),
                  icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildFilterChip('all', 'Semua (${_incidents.length})'),
                const SizedBox(width: 8),
                _buildFilterChip('active', 'Sedang Ditangani'),
                const SizedBox(width: 8),
                _buildFilterChip('resolved', 'Selesai'),
              ],
            ),
            const SizedBox(height: 14),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFFEF4444)))
                  : filtered.isEmpty
                      ? Center(
                          child: Text(
                            'Belum ada data laporan pada filter ini.',
                            style: GoogleFonts.plusJakartaSans(color: Colors.grey[400]),
                          ),
                        )
                      : ListView.separated(
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final inc = filtered[index];
                            final isDone = inc.status == 'resolved';
                            return InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => IncidentDetailScreen(incident: inc),
                                  ),
                                ).then((_) => _loadIncidents(silent: true));
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF111827),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isDone
                                        ? const Color(0xFF10B981).withValues(alpha: 0.35)
                                        : inc.isSOS
                                            ? const Color(0xFFEF4444).withValues(alpha: 0.45)
                                            : Colors.white.withValues(alpha: 0.08),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: (isDone
                                                ? const Color(0xFF10B981)
                                                : inc.isSOS
                                                    ? const Color(0xFFEF4444)
                                                    : const Color(0xFF3B82F6))
                                            .withValues(alpha: 0.18),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        isDone
                                            ? Icons.task_alt_rounded
                                            : inc.isSOS
                                                ? Icons.sos_rounded
                                                : Icons.assignment_late_rounded,
                                        color: isDone
                                            ? const Color(0xFF10B981)
                                            : inc.isSOS
                                                ? const Color(0xFFEF4444)
                                                : const Color(0xFF60A5FA),
                                        size: 22,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '#${inc.id} • ${inc.categoryLabel}',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: const Color(0xFFFBBF24),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            inc.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13.5,
                                              color: Colors.white,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            inc.assignedUnit.isNotEmpty
                                                ? 'Unit: ${inc.assignedUnit}'
                                                : 'Status: ${inc.status.toUpperCase()}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              color: Colors.grey[400],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String key, String label) {
    final selected = _historyFilter == key;
    return InkWell(
      onTap: () => setState(() => _historyFilter = key),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEF4444) : const Color(0xFF111827),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? const Color(0xFFEF4444) : Colors.white.withValues(alpha: 0.1),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : Colors.grey[400],
          ),
        ),
      ),
    );
  }
}

class _CitizenRadarPainter extends CustomPainter {
  final double sweepProgress;
  final List<Incident> incidents;
  final double myLat;
  final double myLng;

  _CitizenRadarPainter({
    required this.sweepProgress,
    required this.incidents,
    required this.myLat,
    required this.myLng,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = min(size.width, size.height) / 2 - 6;

    final ringPaint = Paint()
      ..color = const Color(0xFF38BDF8).withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawCircle(center, maxR, ringPaint);
    canvas.drawCircle(center, maxR * 0.66, ringPaint);
    canvas.drawCircle(center, maxR * 0.33, ringPaint);

    canvas.drawLine(
      Offset(center.dx - maxR, center.dy),
      Offset(center.dx + maxR, center.dy),
      ringPaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - maxR),
      Offset(center.dx, center.dy + maxR),
      ringPaint,
    );

    // Sweep glow
    final sweepAngle = sweepProgress * 2 * pi;
    final sweepPaint = Paint()
      ..color = const Color(0xFF38BDF8).withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: maxR),
      sweepAngle,
      0.65,
      true,
      sweepPaint,
    );

    // Center user dot
    final mePaint = Paint()..color = const Color(0xFF10B981);
    canvas.drawCircle(center, 5, mePaint);

    // Plot nearby incidents relative to user
    for (final inc in incidents.take(8)) {
      final dxKm = (inc.lng - myLng) * 111.0;
      final dyKm = -(inc.lat - myLat) * 111.0;
      final scale = maxR / 4.0; // 4 km radar view
      final px = (center.dx + dxKm * scale).clamp(center.dx - maxR + 8, center.dx + maxR - 8);
      final py = (center.dy + dyKm * scale).clamp(center.dy - maxR + 8, center.dy + maxR - 8);

      final blipColor = inc.isSOS ? const Color(0xFFEF4444) : const Color(0xFFF59E0B);
      canvas.drawCircle(
        Offset(px, py),
        8,
        Paint()..color = blipColor.withValues(alpha: 0.28),
      );
      canvas.drawCircle(
        Offset(px, py),
        4.2,
        Paint()..color = blipColor,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CitizenRadarPainter oldDelegate) => true;
}
