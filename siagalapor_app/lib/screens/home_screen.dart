import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/incident_model.dart';
import '../services/api_service.dart';
import '../theme/siaga_theme.dart';
import 'emergency_flow_screen.dart';
import 'incident_detail_screen.dart';
import 'report_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTabIndex = 0;
  bool _isAnonymous = true;

  List<Incident> _incidents = [];
  bool _isLoading = false;
  String? _loadError;
  String _historyFilter = 'all'; // 'all', 'active', 'resolved'
  double _myLat = 5.1802;
  double _myLng = 97.1420;
  Timer? _autoSyncTimer;

  final List<Map<String, dynamic>> _quickReportCategories = const [
    {
      'id': 'accident',
      'label': 'Lakalantas',
      'subtitle': 'Tabrakan jalan',
      'icon': Icons.car_crash_rounded,
      'color': SiagaColors.accentRed,
    },
    {
      'id': 'fire',
      'label': 'Kebakaran',
      'subtitle': 'Api & kebocoran gas',
      'icon': Icons.local_fire_department_rounded,
      'color': SiagaColors.accentRedMid,
    },
    {
      'id': 'medical',
      'label': 'Medis 119',
      'subtitle': 'Ambulans darurat',
      'icon': Icons.emergency_rounded,
      'color': SiagaColors.accentGreen,
    },
    {
      'id': 'crime',
      'label': 'Kriminal',
      'subtitle': 'Tindak kejahatan',
      'icon': Icons.shield_rounded,
      'color': SiagaColors.accentPurple,
    },
    {
      'id': 'disaster',
      'label': 'Bencana',
      'subtitle': 'Banjir & evakuasi',
      'icon': Icons.thunderstorm_rounded,
      'color': SiagaColors.accentBlue,
    },
    {
      'id': 'suspicious',
      'label': 'Mencurigakan',
      'subtitle': 'Laporan warga',
      'icon': Icons.person_search_rounded,
      'color': SiagaColors.accentAmber,
    },
  ];

  final List<Map<String, dynamic>> _firstAidGuides = const [
    {
      'title': 'Golden Hour: Kecelakaan Lalu Lintas',
      'icon': Icons.car_crash_rounded,
      'color': SiagaColors.accentRed,
      'body':
          '1. Jangan memindahkan korban cedera leher atau tulang belakang kecuali ada bahaya api.\n'
          '2. Tekan luka berdarah dengan kain bersih secara stabil.\n'
          '3. Amankan radius 15 meter dari arus kendaraan sambil menunggu ambulans tiba.',
    },
    {
      'title': 'Mitigasi Awal: Kebakaran & Gas',
      'icon': Icons.local_fire_department_rounded,
      'color': SiagaColors.accentAmber,
      'body':
          '1. Matikan sakelar listrik utama (MCB) apabila aman dijangkau.\n'
          '2. Evakuasi warga dengan posisi merunduk di bawah kepulan asap.\n'
          '3. Jangan menyiram korsleting listrik atau minyak panas menggunakan air biasa.',
    },
    {
      'title': 'Pertolongan Pertama: Korban Pingsan',
      'icon': Icons.medical_services_rounded,
      'color': SiagaColors.accentGreen,
      'body':
          '1. Periksa kesadaran dan pernapasan korban selama 10 detik.\n'
          '2. Longgarkan pakaian di area leher dan dada.\n'
          '3. Lakukan kompresi dada (RJP 100-120x/menit) bila tidak bernapas hingga tim medis tiba.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _detectUserLocation();
    _loadIncidents();

    _autoSyncTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (mounted) _loadIncidents(silent: true);
    });
  }

  @override
  void dispose() {
    _autoSyncTimer?.cancel();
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
    if (!mounted) return;
    setState(() {
      _incidents = list;
      _loadError = ApiService.lastError;
      _isLoading = false;
    });
  }

  void _openServerConfigDialog() {
    final ctrl = TextEditingController(text: ApiService.currentEndpointLabel);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: SiagaColors.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: SiagaColors.borderSubtle),
        ),
        title: Text(
          'Pengaturan Koneksi Server API',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            fontSize: 15.5,
            color: SiagaColors.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tempel domain Vercel Anda (disimpan permanen, path /api/incidents.php diisi otomatis):',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: SiagaColors.textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              style: GoogleFonts.jetBrainsMono(
                color: SiagaColors.textPrimary,
                fontSize: 12,
              ),
              decoration: InputDecoration(
                hintText: 'https://project-anda.vercel.app',
                hintStyle: GoogleFonts.jetBrainsMono(
                  color: SiagaColors.textMuted,
                  fontSize: 12,
                ),
                filled: true,
                fillColor: SiagaColors.bgElevated,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: SiagaColors.borderSubtle),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: SiagaColors.borderSubtle),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: SiagaColors.accentSky),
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
            child: Text(
              'Auto-Detect',
              style: GoogleFonts.plusJakartaSans(
                color: SiagaColors.accentSky,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: SiagaColors.accentGreen,
              foregroundColor: const Color(0xFF052E16),
              minimumSize: const Size(88, 44),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              ApiService.setCustomEndpoint(ctrl.text);
              Navigator.pop(ctx);
              _loadIncidents();
            },
            child: Text(
              'Simpan',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800),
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
              backgroundColor: SiagaColors.bgSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: SiagaColors.accentRed, width: 1.8),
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
                          width: 84,
                          height: 84,
                          child: CircularProgressIndicator(
                            value: secondsLeft / 3,
                            strokeWidth: 6,
                            color: SiagaColors.accentRed,
                            backgroundColor: SiagaColors.bgElevated,
                          ),
                        ),
                        Text(
                          '$secondsLeft',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 34,
                            fontWeight: FontWeight.w700,
                            color: SiagaColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Safety Abort Timer (3 Detik)',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: SiagaColors.accentRed,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Membuka pengiriman sinyal darurat ke Command Center dalam $secondsLeft detik.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        color: SiagaColors.textSecondary,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: SiagaColors.textPrimary,
                          backgroundColor: SiagaColors.bgElevated,
                          side: const BorderSide(color: SiagaColors.borderStrong),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          countdownTimer?.cancel();
                          Navigator.of(dialogCtx).pop();
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(
                              backgroundColor: SiagaColors.accentBlue,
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
                        icon: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
                        label: Text(
                          'Batalkan (Salah Tekan)',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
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
        backgroundColor: res.incident != null ? SiagaColors.accentGreen : SiagaColors.accentRed,
        content: Text(
          res.message,
          style: GoogleFonts.plusJakartaSans(
            color: res.incident != null ? const Color(0xFF052E16) : Colors.white,
            fontWeight: FontWeight.w700,
          ),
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
      backgroundColor: SiagaColors.bgPrimary,
      appBar: AppBar(
        backgroundColor: SiagaColors.bgSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: SiagaColors.borderSubtle),
        ),
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [SiagaColors.accentRed, SiagaColors.accentRedDeep],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.shield_rounded, color: Colors.white, size: 19),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Siap Siaga Emergency',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: SiagaColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Pelaporan Warga · Lhokseumawe',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: SiagaColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 14),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: SiagaColors.accentGreen.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: SiagaColors.accentGreen.withValues(alpha: 0.35)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: SiagaColors.accentGreen,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  'GPS Aktif',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: SiagaColors.accentGreen,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Pengaturan Server API',
            onPressed: _openServerConfigDialog,
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            icon: const Icon(Icons.tune_rounded, color: SiagaColors.textSecondary, size: 21),
          ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _selectedTabIndex,
          children: [
            _buildTab1EmergencyHome(activeAlertsCount),
            _buildTab2NearbyRadar(),
            _buildTab3HistoryTracking(),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: SiagaColors.bgSurface,
          border: Border(top: BorderSide(color: SiagaColors.borderSubtle)),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            backgroundColor: SiagaColors.bgSurface,
            indicatorColor: SiagaColors.accentRed.withValues(alpha: 0.16),
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected ? SiagaColors.textPrimary : SiagaColors.textSecondary,
              );
            }),
          ),
          child: NavigationBar(
            height: 66,
            selectedIndex: _selectedTabIndex,
            onDestinationSelected: (idx) => setState(() => _selectedTabIndex = idx),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.sos_rounded, color: SiagaColors.textSecondary),
                selectedIcon: Icon(Icons.sos_rounded, color: SiagaColors.accentRed),
                label: 'SOS & Lapor',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: activeAlertsCount > 0,
                  backgroundColor: SiagaColors.accentRed,
                  label: Text('$activeAlertsCount'),
                  child: const Icon(Icons.radar_rounded, color: SiagaColors.textSecondary),
                ),
                selectedIcon: Badge(
                  isLabelVisible: activeAlertsCount > 0,
                  backgroundColor: SiagaColors.accentRed,
                  label: Text('$activeAlertsCount'),
                  child: const Icon(Icons.radar_rounded, color: SiagaColors.accentRed),
                ),
                label: 'Radar Warga',
              ),
              const NavigationDestination(
                icon: Icon(Icons.fact_check_outlined, color: SiagaColors.textSecondary),
                selectedIcon: Icon(Icons.fact_check_rounded, color: SiagaColors.accentRed),
                label: 'Status Live',
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- TAB 1: SOS & QUICK REPORT (STATIC, NO BOBBING) ---
  Widget _buildTab1EmergencyHome(int activeAlertsCount) {
    return RefreshIndicator(
      onRefresh: _loadIncidents,
      color: SiagaColors.accentRed,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Compact Telemetry Status Bar (matches EOC style)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: SiagaColors.bgSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: SiagaColors.borderSubtle),
              ),
              child: Row(
                children: [
                  const Icon(Icons.my_location_rounded, color: SiagaColors.accentSky, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${_myLat.toStringAsFixed(4)}, ${_myLng.toStringAsFixed(4)}',
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: SiagaColors.textPrimary,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: activeAlertsCount > 0
                          ? SiagaColors.accentAmber.withValues(alpha: 0.14)
                          : SiagaColors.accentGreen.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '$activeAlertsCount Insiden Aktif',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: activeAlertsCount > 0
                            ? SiagaColors.accentAmber
                            : SiagaColors.accentGreen,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'Segarkan data',
                    onPressed: _isLoading ? null : () => _loadIncidents(),
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                    icon: const Icon(Icons.refresh_rounded, color: SiagaColors.textSecondary, size: 18),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Static Focal SOS Console Card (single glow accent on screen)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              decoration: BoxDecoration(
                color: SiagaColors.bgSurface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: SiagaColors.accentRed.withValues(alpha: 0.28),
                  width: 1.2,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    'Panggilan Darurat Cepat',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: SiagaColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tekan tombol di bawah saat kondisi mengancam jiwa',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: SiagaColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Strictly fixed-size static concentric rings (zero movement)
                  SizedBox(
                    width: 212,
                    height: 212,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 212,
                          height: 212,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: SiagaColors.accentRed.withValues(alpha: 0.24),
                              width: 1.2,
                            ),
                          ),
                        ),
                        Container(
                          width: 188,
                          height: 188,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: SiagaColors.accentRed.withValues(alpha: 0.12),
                          ),
                        ),
                        Container(
                          width: 164,
                          height: 164,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: SiagaColors.accentRed.withValues(alpha: 0.34),
                                blurRadius: 24,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            shape: const CircleBorder(),
                            clipBehavior: Clip.antiAlias,
                            child: Ink(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const RadialGradient(
                                  colors: [
                                    SiagaColors.accentRed,
                                    SiagaColors.accentRedMid,
                                    SiagaColors.accentRedDark,
                                  ],
                                  stops: [0.22, 0.72, 1.0],
                                ),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  width: 2.5,
                                ),
                              ),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: _showEmergencyCountdown,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.warning_amber_rounded,
                                      color: Colors.white,
                                      size: 32,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'SOS',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 34,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                        letterSpacing: 2.4,
                                        height: 1.05,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'TEKAN DARURAT',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white.withValues(alpha: 0.92),
                                        letterSpacing: 0.9,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.timer_outlined, color: SiagaColors.textSecondary, size: 15),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Safety Abort 3 detik · Terhubung ke 7 Pos Siaga',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: SiagaColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Anonymous UU PDP Mode Switch Card
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: SiagaColors.bgSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _isAnonymous
                      ? SiagaColors.accentGreen.withValues(alpha: 0.42)
                      : SiagaColors.borderSubtle,
                  width: 1.2,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _isAnonymous ? Icons.verified_user_rounded : Icons.person_outline_rounded,
                    color: _isAnonymous ? SiagaColors.accentGreen : SiagaColors.textSecondary,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                'Mode Pelapor Anonim',
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                  color: SiagaColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: _isAnonymous
                                    ? SiagaColors.accentGreen.withValues(alpha: 0.16)
                                    : SiagaColors.bgElevated,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                _isAnonymous ? 'UU PDP AKTIF' : 'NONAKTIF',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  color: _isAnonymous
                                      ? SiagaColors.accentGreen
                                      : SiagaColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _isAnonymous
                              ? 'Identitas disamarkan otomatis (SHA-256) sesuai UU No. 27/2022.'
                              : 'Nama & kontak disertakan untuk koordinasi petugas.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            color: SiagaColors.textSecondary,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _isAnonymous,
                    activeThumbColor: SiagaColors.accentGreen,
                    onChanged: (val) => setState(() => _isAnonymous = val),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Quick Non-SOS Category Grid (2 columns, comfortable tap targets)
            Text(
              'Lapor Insiden Terarah',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: SiagaColors.textPrimary,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Pilih kategori kejadian untuk mengirim formulir & bukti foto.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: SiagaColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _quickReportCategories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 2.05,
              ),
              itemBuilder: (context, idx) {
                final cat = _quickReportCategories[idx];
                final col = cat['color'] as Color;
                return Material(
                  color: SiagaColors.bgSurface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: col.withValues(alpha: 0.28)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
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
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: col.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(cat['icon'] as IconData, color: col, size: 20),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cat['label'] as String,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: SiagaColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  cat['subtitle'] as String,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10.5,
                                    color: SiagaColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            // First Aid Pocket Guide
            Text(
              'Panduan Pertolongan Pertama',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: SiagaColors.textPrimary,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Langkah aman sambil menunggu tim petugas tiba di lokasi.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: SiagaColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            ..._firstAidGuides.map((g) {
              final accent = g['color'] as Color;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: SiagaColors.bgSurface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: SiagaColors.borderSubtle),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      leading: Icon(g['icon'] as IconData, color: accent, size: 20),
                      iconColor: SiagaColors.accentSky,
                      collapsedIconColor: SiagaColors.textSecondary,
                      title: Text(
                        g['title'] as String,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: SiagaColors.textPrimary,
                        ),
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            g['body'] as String,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: SiagaColors.textSecondary,
                              height: 1.55,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  // --- TAB 2: NEARBY SAFETY RADAR (STATIC, CLEAN TELEMETRY) ---
  Widget _buildTab2NearbyRadar() {
    final activeList = _incidents
        .where((i) => i.status != 'resolved' && i.status != 'rejected')
        .toList()
      ..sort((a, b) =>
          a.distanceKmFrom(_myLat, _myLng).compareTo(b.distanceKmFrom(_myLat, _myLng)));

    return RefreshIndicator(
      onRefresh: _loadIncidents,
      color: SiagaColors.accentRed,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Static Tactical Radar Box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: SiagaColors.bgSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: SiagaColors.accentSky.withValues(alpha: 0.25)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.radar_rounded, color: SiagaColors.accentSky, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Radar Kewaspadaan Sekitar',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: SiagaColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: SiagaColors.accentAmber.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${activeList.length} Aktif',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                            color: SiagaColors.accentAmber,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 180,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _CitizenRadarPainter(
                        incidents: activeList,
                        myLat: _myLat,
                        myLng: _myLng,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildLegendDot(SiagaColors.accentGreen, 'Posisi Anda'),
                      const SizedBox(width: 14),
                      _buildLegendDot(SiagaColors.accentRed, 'SOS Kritis'),
                      const SizedBox(width: 14),
                      _buildLegendDot(SiagaColors.accentAmber, 'Insiden Aktif'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Titik: ${_myLat.toStringAsFixed(4)}, ${_myLng.toStringAsFixed(4)} · Radius 4 km',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 10.5,
                      color: SiagaColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'Insiden Aktif Terdekat',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: SiagaColors.textPrimary,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Konfirmasi dengan "+1 Saya Melihat" untuk membantu validasi laporan di sekitar Anda.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: SiagaColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),

            if (_isLoading && _incidents.isEmpty)
              _buildStateCard(
                child: const CircularProgressIndicator(color: SiagaColors.accentRed),
                title: 'Memuat data insiden sekitar...',
                subtitle: 'Menghubungkan ke server Command Center.',
              )
            else if (_loadError != null && _incidents.isEmpty)
              _buildErrorCard(_loadError!)
            else if (activeList.isEmpty)
              _buildStateCard(
                child: const Icon(Icons.verified_rounded, color: SiagaColors.accentGreen, size: 38),
                title: 'Lingkungan Sekitar Kondusif',
                subtitle: 'Belum ada laporan insiden aktif di sekitar lokasi Anda.',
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
                      color: SiagaColors.bgSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: inc.isSOS
                            ? SiagaColors.accentRed.withValues(alpha: 0.42)
                            : SiagaColors.borderSubtle,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${inc.categoryLabel} · ${dist.toStringAsFixed(1)} km',
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: SiagaColors.accentSky,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                              decoration: BoxDecoration(
                                color: SiagaColors.accentAmber.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${inc.witnessCount} Saksi',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: SiagaColors.accentAmber,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        Text(
                          inc.title,
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: SiagaColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.place_outlined,
                                size: 14, color: SiagaColors.textSecondary),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                inc.locationName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  color: SiagaColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 44),
                                  side: const BorderSide(color: SiagaColors.accentAmber),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: () => _handleConfirmWitness(inc),
                                icon: const Icon(
                                  Icons.group_add_rounded,
                                  size: 16,
                                  color: SiagaColors.accentAmber,
                                ),
                                label: Text(
                                  '+1 Saya Melihat',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: SiagaColors.accentAmber,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(82, 44),
                                backgroundColor: SiagaColors.bgElevated,
                                foregroundColor: SiagaColors.textPrimary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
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
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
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
      color: SiagaColors.accentRed,
      child: Padding(
        padding: const EdgeInsets.all(16),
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
                    color: SiagaColors.textPrimary,
                  ),
                ),
                IconButton(
                  tooltip: 'Segarkan riwayat',
                  onPressed: _isLoading ? null : () => _loadIncidents(),
                  constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  icon: const Icon(Icons.refresh_rounded, color: SiagaColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('all', 'Semua (${_incidents.length})'),
                  const SizedBox(width: 8),
                  _buildFilterChip('active', 'Aktif'),
                  const SizedBox(width: 8),
                  _buildFilterChip('resolved', 'Selesai'),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: _isLoading && _incidents.isEmpty
                  ? _buildStateCard(
                      child: const CircularProgressIndicator(color: SiagaColors.accentRed),
                      title: 'Memuat riwayat laporan...',
                      subtitle: 'Menyelaraskan status terbaru dengan Command Center.',
                    )
                  : _loadError != null && _incidents.isEmpty
                      ? _buildErrorCard(_loadError!)
                      : filtered.isEmpty
                          ? _buildStateCard(
                              child: const Icon(
                                Icons.inbox_outlined,
                                color: SiagaColors.textSecondary,
                                size: 36,
                              ),
                              title: 'Belum Ada Laporan',
                              subtitle: 'Tidak ada laporan pada filter yang dipilih.',
                            )
                          : ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final inc = filtered[index];
                                final badge = _statusBadgeInfo(inc);
                                return Material(
                                  color: SiagaColors.bgSurface,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: BorderSide(
                                      color: inc.status == 'resolved'
                                          ? SiagaColors.accentGreen.withValues(alpha: 0.32)
                                          : inc.isSOS
                                              ? SiagaColors.accentRed.withValues(alpha: 0.42)
                                              : SiagaColors.borderSubtle,
                                    ),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => IncidentDetailScreen(incident: inc),
                                        ),
                                      ).then((_) => _loadIncidents(silent: true));
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(14),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 42,
                                            height: 42,
                                            decoration: BoxDecoration(
                                              color: (badge['color'] as Color).withValues(alpha: 0.14),
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: Icon(
                                              badge['icon'] as IconData,
                                              color: badge['color'] as Color,
                                              size: 21,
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
                                                      '#${inc.id}',
                                                      style: GoogleFonts.jetBrainsMono(
                                                        fontSize: 11,
                                                        fontWeight: FontWeight.w700,
                                                        color: SiagaColors.accentSky,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Container(
                                                      padding: const EdgeInsets.symmetric(
                                                        horizontal: 6,
                                                        vertical: 2,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: (badge['color'] as Color)
                                                            .withValues(alpha: 0.16),
                                                        borderRadius: BorderRadius.circular(5),
                                                      ),
                                                      child: Text(
                                                        badge['label'] as String,
                                                        style: GoogleFonts.plusJakartaSans(
                                                          fontSize: 9.5,
                                                          fontWeight: FontWeight.w800,
                                                          color: badge['color'] as Color,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  inc.title,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: GoogleFonts.plusJakartaSans(
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 13.5,
                                                    color: SiagaColors.textPrimary,
                                                  ),
                                                ),
                                                const SizedBox(height: 3),
                                                Text(
                                                  inc.assignedUnit.isNotEmpty
                                                      ? 'Unit: ${inc.assignedUnit}'
                                                      : inc.locationName,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: GoogleFonts.plusJakartaSans(
                                                    fontSize: 11.5,
                                                    color: SiagaColors.textSecondary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const Icon(
                                            Icons.chevron_right_rounded,
                                            color: SiagaColors.textSecondary,
                                          ),
                                        ],
                                      ),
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

  Map<String, dynamic> _statusBadgeInfo(Incident inc) {
    if (inc.status == 'resolved') {
      return {
        'label': 'Selesai',
        'color': SiagaColors.accentGreen,
        'icon': Icons.task_alt_rounded,
      };
    }
    if (inc.status == 'rejected') {
      return {
        'label': 'Ditolak',
        'color': SiagaColors.textSecondary,
        'icon': Icons.block_rounded,
      };
    }
    if (inc.officerStatus == 'on_scene') {
      return {
        'label': 'Di TKP',
        'color': SiagaColors.accentAmber,
        'icon': Icons.engineering_rounded,
      };
    }
    if (inc.status == 'responding' || inc.officerStatus == 'en_route') {
      return {
        'label': 'Unit Meluncur',
        'color': SiagaColors.accentSky,
        'icon': Icons.local_shipping_rounded,
      };
    }
    if (inc.status == 'verified') {
      return {
        'label': 'Terverifikasi',
        'color': SiagaColors.accentBlue,
        'icon': Icons.verified_rounded,
      };
    }
    return {
      'label': 'Menunggu',
      'color': inc.isSOS ? SiagaColors.accentRed : SiagaColors.accentAmber,
      'icon': inc.isSOS ? Icons.sos_rounded : Icons.schedule_rounded,
    };
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: SiagaColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildStateCard({
    required Widget child,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: SiagaColors.bgSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: SiagaColors.borderSubtle),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            child,
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: SiagaColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: SiagaColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorCard(String message) {
    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: SiagaColors.bgSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: SiagaColors.accentRed.withValues(alpha: 0.35)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, color: SiagaColors.accentRed, size: 36),
            const SizedBox(height: 10),
            Text(
              'Koneksi Server Terputus',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: SiagaColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: SiagaColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: SiagaColors.accentRed,
                foregroundColor: Colors.white,
                minimumSize: const Size(128, 44),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => _loadIncidents(),
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: Text(
                'Coba Lagi',
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 12.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String key, String label) {
    final selected = _historyFilter == key;
    return Material(
      color: selected ? SiagaColors.accentRed : SiagaColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: selected ? SiagaColors.accentRed : SiagaColors.borderSubtle,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() => _historyFilter = key),
        child: Container(
          constraints: const BoxConstraints(minHeight: 38),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : SiagaColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Static tactical radar visualization (no continuous sweep motion).
class _CitizenRadarPainter extends CustomPainter {
  final List<Incident> incidents;
  final double myLat;
  final double myLng;

  _CitizenRadarPainter({
    required this.incidents,
    required this.myLat,
    required this.myLng,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = min(size.width, size.height) / 2 - 8;

    final fillPaint = Paint()
      ..color = SiagaColors.bgPrimary.withValues(alpha: 0.72)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, maxR, fillPaint);

    final ringPaint = Paint()
      ..color = SiagaColors.accentSky.withValues(alpha: 0.22)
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

    // Subtle static sector tint for radar orientation
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: maxR),
      -pi / 2,
      pi / 3,
      true,
      Paint()
        ..color = SiagaColors.accentSky.withValues(alpha: 0.08)
        ..style = PaintingStyle.fill,
    );

    // Range labels
    _drawLabel(canvas, '1 km', Offset(center.dx + maxR * 0.33 + 3, center.dy - 12));
    _drawLabel(canvas, '4 km', Offset(center.dx + maxR - 26, center.dy - 12));

    // Plot nearby incidents relative to user
    for (final inc in incidents.take(8)) {
      final dxKm = (inc.lng - myLng) * 111.0;
      final dyKm = -(inc.lat - myLat) * 111.0;
      final scale = maxR / 4.0;
      final px = (center.dx + dxKm * scale).clamp(center.dx - maxR + 8, center.dx + maxR - 8);
      final py = (center.dy + dyKm * scale).clamp(center.dy - maxR + 8, center.dy + maxR - 8);

      final blipColor = inc.isSOS ? SiagaColors.accentRed : SiagaColors.accentAmber;
      canvas.drawCircle(
        Offset(px, py),
        7.5,
        Paint()..color = blipColor.withValues(alpha: 0.24),
      );
      canvas.drawCircle(
        Offset(px, py),
        4.0,
        Paint()..color = blipColor,
      );
    }

    // Center user dot
    canvas.drawCircle(
      center,
      8.5,
      Paint()..color = SiagaColors.accentGreen.withValues(alpha: 0.22),
    );
    canvas.drawCircle(center, 4.5, Paint()..color = SiagaColors.accentGreen);
  }

  void _drawLabel(Canvas canvas, String text, Offset offset) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: SiagaColors.textSecondary.withValues(alpha: 0.78),
          fontSize: 9,
          fontFamily: 'monospace',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _CitizenRadarPainter oldDelegate) {
    return oldDelegate.incidents.length != incidents.length ||
        oldDelegate.myLat != myLat ||
        oldDelegate.myLng != myLng;
  }
}
