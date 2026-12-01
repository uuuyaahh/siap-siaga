import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import '../models/officer_profile.dart';
import '../models/officer_task_model.dart';
import '../services/officer_api_service.dart';
import 'mission_active_screen.dart';
import 'officer_login_screen.dart';

class OfficerDashboardScreen extends StatefulWidget {
  final OfficerProfile profile;

  const OfficerDashboardScreen({super.key, required this.profile});

  @override
  State<OfficerDashboardScreen> createState() => _OfficerDashboardScreenState();
}

class _OfficerDashboardScreenState extends State<OfficerDashboardScreen> {
  List<OfficerTask> _tasks = [];
  bool _isLoading = true;
  Timer? _pollingTimer;
  double _myLat = 5.1802;
  double _myLng = 97.1420;
  String _selectedFilter = 'all'; // 'all', 'sos', 'resolved'

  @override
  void initState() {
    super.initState();
    _determinePosition();
    _loadTasks();

    // Live polling every 4 seconds to listen for incoming dispatches from Web Command Center
    _pollingTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) {
        _pollTasksSilently();
      }
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  Future<void> _determinePosition() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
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

  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);
    final list = await OfficerApiService.fetchTasks(unitType: widget.profile.unitType);
    if (mounted) {
      setState(() {
        _tasks = list;
        _isLoading = false;
      });
    }
  }

  Future<void> _pollTasksSilently() async {
    final list = await OfficerApiService.fetchTasks(unitType: widget.profile.unitType);
    if (!mounted) return;

    if (list.length > _tasks.length) {
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFEF4444),
          duration: const Duration(seconds: 3),
          content: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '🚨 DISPOSISI BARU MASUK DARI COMMAND CENTER!',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    setState(() {
      _tasks = list;
    });
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'medical':
        return const Color(0xFF10B981);
      case 'fire':
        return const Color(0xFFDC2626);
      case 'accident':
        return const Color(0xFFEF4444);
      case 'crime':
        return const Color(0xFF8B5CF6);
      case 'disaster':
        return const Color(0xFF3B82F6);
      default:
        return const Color(0xFFF59E0B);
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'medical':
        return Icons.emergency_rounded;
      case 'fire':
        return Icons.local_fire_department_rounded;
      case 'accident':
        return Icons.car_crash_rounded;
      case 'crime':
        return Icons.shield_rounded;
      case 'disaster':
        return Icons.thunderstorm_rounded;
      default:
        return Icons.warning_rounded;
    }
  }

  List<OfficerTask> get _filteredTasks {
    if (_selectedFilter == 'sos') {
      return _tasks.where((t) => t.isSOS && t.status != 'resolved').toList();
    } else if (_selectedFilter == 'resolved') {
      return _tasks.where((t) => t.status == 'resolved').toList();
    }
    // 'all' active first
    return _tasks;
  }

  @override
  Widget build(BuildContext context) {
    final activeCount = _tasks.where((t) => t.status != 'resolved').length;
    final sosCount = _tasks.where((t) => t.isSOS && t.status != 'resolved').length;

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F19),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111827),
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.local_shipping_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.profile.unitName,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '${widget.profile.officerName} (${widget.profile.tacticalRole}) • ${widget.profile.unitCode}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: Colors.grey[400],
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Ganti Unit / Keluar',
            icon: const Icon(Icons.logout_rounded, color: Colors.grey, size: 20),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const OfficerLoginScreen()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadTasks,
        color: const Color(0xFFEF4444),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tactical Unit Status Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFF10B981),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'SIAGA TERHUBUNG KE COMMAND CENTER',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF10B981),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$activeCount Tugas Siaga Aktif',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Radar GPS Posisi: ${_myLat.toStringAsFixed(4)}, ${_myLng.toStringAsFixed(4)}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            color: Colors.grey[400],
                          ),
                        ),
                      ],
                    ),
                    if (sosCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFEF4444)),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.warning_amber_rounded, color: Color(0xFFEF4444), size: 20),
                            Text(
                              '$sosCount SOS',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFFEF4444),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Filter Tabs
              Row(
                children: [
                  _buildFilterChip('all', 'Semua (${_tasks.length})'),
                  const SizedBox(width: 8),
                  _buildFilterChip('sos', 'Darurat SOS ($sosCount)'),
                  const SizedBox(width: 8),
                  _buildFilterChip('resolved', 'Tuntas Selesai'),
                ],
              ),

              const SizedBox(height: 16),

              // Task List View
              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(color: Color(0xFFEF4444)),
                  ),
                )
              else if (_filteredTasks.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(0.06)),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF10B981), size: 48),
                      const SizedBox(height: 12),
                      Text(
                        'Tidak Ada Disposisi Mendesak',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Armada Anda berada dalam status siaga pangkalan. Setiap panggilan darurat akan langsung muncul di layar ini.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: Colors.grey[400],
                        ),
                      ),
                    ],
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _filteredTasks.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final task = _filteredTasks[index];
                    return _buildTaskCard(task);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String filterKey, String label) {
    final isSelected = _selectedFilter == filterKey;
    return InkWell(
      onTap: () => setState(() => _selectedFilter = filterKey),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEF4444) : const Color(0xFF111827),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFFEF4444) : Colors.white10,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : Colors.grey[400],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskCard(OfficerTask task) {
    final catColor = _getCategoryColor(task.category);
    final catIcon = _getCategoryIcon(task.category);
    final distance = task.distanceKmFrom(_myLat, _myLng);

    String officerStatusLabel = 'Disposisi Baru';
    Color statusColor = const Color(0xFFF59E0B);

    if (task.officerStatus == 'en_route') {
      officerStatusLabel = 'Sedang Meluncur';
      statusColor = const Color(0xFFF59E0B);
    } else if (task.officerStatus == 'on_scene') {
      officerStatusLabel = 'Tiba di TKP';
      statusColor = const Color(0xFF3B82F6);
    } else if (task.status == 'resolved') {
      officerStatusLabel = 'Tuntas Selesai';
      statusColor = const Color(0xFF10B981);
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: task.isSOS && task.status != 'resolved'
              ? const Color(0xFFEF4444).withOpacity(0.6)
              : Colors.white10,
          width: task.isSOS && task.status != 'resolved' ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.02),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
              border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.06))),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: catColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(catIcon, color: catColor, size: 16),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '#${task.id}',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (task.isSOS)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'PRIORITAS SOS',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: statusColor.withOpacity(0.4)),
                  ),
                  child: Text(
                    officerStatusLabel,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Card Body
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 14, color: Color(0xFFEF4444)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        task.locationName,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: Colors.grey[300],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B82F6).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '± ${distance.toStringAsFixed(1)} km',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF60A5FA),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Privacy Indicator
                Row(
                  children: [
                    Icon(
                      task.isAnonymous ? Icons.verified_user_rounded : Icons.person_rounded,
                      size: 13,
                      color: task.isAnonymous ? const Color(0xFF10B981) : Colors.grey,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      task.isAnonymous
                          ? 'Pelapor: Anonim (Privasi Terlindungi UU PDP)'
                          : 'Pelapor: ${task.reporterName} (${task.reporterPhone})',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: task.isAnonymous ? const Color(0xFFA7F3D0) : Colors.grey[400],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Action Button
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: task.status == 'resolved'
                          ? const Color(0xFF1E293B)
                          : const Color(0xFFEF4444),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MissionActiveScreen(
                            task: task,
                            profile: widget.profile,
                          ),
                        ),
                      ).then((_) => _loadTasks());
                    },
                    icon: Icon(
                      task.status == 'resolved' ? Icons.visibility_rounded : Icons.navigation_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                    label: Text(
                      task.status == 'resolved'
                          ? 'LIHAT BERITA ACARA SELESAI'
                          : 'BUKA OPERASI & NAVIGASI TKP',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

