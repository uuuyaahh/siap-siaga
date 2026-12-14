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
  late bool _isDutyOnline;
  Timer? _pollingTimer;
  double _myLat = 5.1802;
  double _myLng = 97.1420;
  String _selectedFilter = 'all'; // 'all', 'assigned', 'sos', 'resolved'

  @override
  void initState() {
    super.initState();
    _isDutyOnline = widget.profile.isOnline;
    _determinePosition();
    _loadTasks();

    _pollingTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted && _isDutyOnline) {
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
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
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
    final list = await OfficerApiService.fetchTasks(
      unitType: widget.profile.unitType,
      unitCode: widget.profile.unitCode,
    );
    if (mounted) {
      setState(() {
        _tasks = list;
        _isLoading = false;
      });
    }
  }

  Future<void> _pollTasksSilently() async {
    final list = await OfficerApiService.fetchTasks(
      unitType: widget.profile.unitType,
      unitCode: widget.profile.unitCode,
    );
    if (!mounted) return;

    final prevAssignedCount = _tasks
        .where((t) => t.isAssignedToStation(widget.profile.unitCode) && t.status != 'resolved')
        .length;
    final newAssignedCount = list
        .where((t) => t.isAssignedToStation(widget.profile.unitCode) && t.status != 'resolved')
        .length;

    if (list.length > _tasks.length || newAssignedCount > prevAssignedCount) {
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
                  '🚨 DISPOSISI BARU DITERIMA DARI COMMAND CENTER!',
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
    if (_selectedFilter == 'assigned') {
      return _tasks
          .where((t) => t.isAssignedToStation(widget.profile.unitCode) && t.status != 'resolved')
          .toList();
    } else if (_selectedFilter == 'sos') {
      return _tasks.where((t) => t.isSOS && t.status != 'resolved').toList();
    } else if (_selectedFilter == 'resolved') {
      return _tasks.where((t) => t.status == 'resolved').toList();
    }
    return _tasks;
  }

  @override
  Widget build(BuildContext context) {
    final activeCount = _tasks.where((t) => t.status != 'resolved').length;
    final assignedToMeCount = _tasks
        .where((t) => t.isAssignedToStation(widget.profile.unitCode) && t.status != 'resolved')
        .length;
    final sosCount = _tasks.where((t) => t.isSOS && t.status != 'resolved').length;
    final resolvedCount = _tasks.where((t) => t.status == 'resolved').length;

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
                color: const Color(0xFFEF4444),
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(Icons.local_shipping_rounded, color: Colors.white, size: 19),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.profile.unitName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '${widget.profile.officerName} • ${widget.profile.unitCode}',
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
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Perbarui Data',
            icon: const Icon(Icons.sync_rounded, color: Colors.white70, size: 20),
            onPressed: _loadTasks,
          ),
          IconButton(
            tooltip: 'Ganti Pos / Keluar',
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
              // Duty Status & GPS Telemetry Header Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _isDutyOnline
                        ? const Color(0xFF10B981).withValues(alpha: 0.4)
                        : Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _isDutyOnline ? const Color(0xFF10B981) : Colors.grey,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _isDutyOnline
                                    ? 'TERHUBUNG KE RADAR COMMAND CENTER'
                                    : 'MODE JEDA / LEPAS PIKET',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: _isDutyOnline ? const Color(0xFF34D399) : Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            widget.profile.tacticalRole,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'GNSS Armada: ${_myLat.toStringAsFixed(4)}, ${_myLng.toStringAsFixed(4)}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: Colors.grey[400],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _isDutyOnline,
                      activeThumbColor: const Color(0xFF10B981),
                      onChanged: (val) {
                        setState(() {
                          _isDutyOnline = val;
                          widget.profile.isOnline = val;
                        });
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // 4 Tactical KPI Mini-Cards
              Row(
                children: [
                  _buildKpiMiniCard('Aktif', '$activeCount', const Color(0xFF38BDF8)),
                  const SizedBox(width: 8),
                  _buildKpiMiniCard('Pos Ini', '$assignedToMeCount', const Color(0xFFF59E0B)),
                  const SizedBox(width: 8),
                  _buildKpiMiniCard('SOS Kritis', '$sosCount', const Color(0xFFEF4444)),
                  const SizedBox(width: 8),
                  _buildKpiMiniCard('Tuntas', '$resolvedCount', const Color(0xFF10B981)),
                ],
              ),

              const SizedBox(height: 16),

              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('all', 'Semua (${_tasks.length})'),
                    const SizedBox(width: 8),
                    _buildFilterChip('assigned', 'Disposisi Pos ($assignedToMeCount)'),
                    const SizedBox(width: 8),
                    _buildFilterChip('sos', 'Darurat SOS ($sosCount)'),
                    const SizedBox(width: 8),
                    _buildFilterChip('resolved', 'Selesai ($resolvedCount)'),
                  ],
                ),
              ),

              const SizedBox(height: 14),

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
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.verified_rounded, color: Color(0xFF10B981), size: 46),
                      const SizedBox(height: 12),
                      Text(
                        'Belum Ada Penugasan pada Kategori Ini',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Unit ${widget.profile.unitCode} siaga penuh memantau transmisi dari Command Center.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.grey[400]),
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
                  itemBuilder: (context, index) => _buildTaskCard(_filteredTasks[index]),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKpiMiniCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w900,
                fontSize: 17,
                color: color,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: Colors.grey[400],
              ),
            ),
          ],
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
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEF4444) : const Color(0xFF111827),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFFEF4444) : Colors.white.withValues(alpha: 0.1),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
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
    final eta = task.estimatedEtaMinutesFrom(_myLat, _myLng);
    final isMyAssignment = task.isAssignedToStation(widget.profile.unitCode);
    final isResolved = task.status == 'resolved';

    String officerStatusLabel = 'Menunggu Respon';
    Color statusColor = const Color(0xFFF59E0B);

    if (task.officerStatus == 'en_route') {
      officerStatusLabel = 'Sedang Meluncur';
      statusColor = const Color(0xFFF59E0B);
    } else if (task.officerStatus == 'on_scene') {
      officerStatusLabel = 'Tiba di TKP';
      statusColor = const Color(0xFF3B82F6);
    } else if (isResolved) {
      officerStatusLabel = 'Tuntas Selesai';
      statusColor = const Color(0xFF10B981);
    } else if (isMyAssignment) {
      officerStatusLabel = 'Disposisi Pos Anda';
      statusColor = const Color(0xFFF59E0B);
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: !isResolved && isMyAssignment
              ? const Color(0xFFF59E0B).withValues(alpha: 0.75)
              : task.isSOS && !isResolved
                  ? const Color(0xFFEF4444).withValues(alpha: 0.6)
                  : Colors.white.withValues(alpha: 0.08),
          width: (!isResolved && (isMyAssignment || task.isSOS)) ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isResolved && isMyAssignment)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.18),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(13)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.campaign_rounded, size: 15, color: Color(0xFFFBBF24)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'TUGAS DISPOSISI LANGSUNG KE ${widget.profile.unitCode}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFFFBBF24),
                      ),
                    ),
                  ),
                ],
              ),
            ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.06))),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: catColor.withValues(alpha: 0.2),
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
                    if (task.isSOS) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'SOS',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                    if (task.witnessCount > 1) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '${task.witnessCount} Saksi',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFFFBBF24),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: statusColor.withValues(alpha: 0.45)),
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

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded, size: 14, color: Color(0xFFEF4444)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        task.locationName,
                        style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.grey[300]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        '${distance.toStringAsFixed(1)} km • ETA ${eta.toStringAsFixed(1)}m',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF34D399),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      task.isAnonymous ? Icons.verified_user_rounded : Icons.person_rounded,
                      size: 13,
                      color: task.isAnonymous ? const Color(0xFF10B981) : Colors.grey,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        task.isAnonymous
                            ? 'Pelapor Anonim (${task.anonymousToken.isNotEmpty ? task.anonymousToken : "UU PDP"})'
                            : 'Pelapor: ${task.reporterName} (${task.reporterPhone})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: task.isAnonymous ? const Color(0xFFA7F3D0) : Colors.grey[400],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isResolved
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
                            officerLat: _myLat,
                            officerLng: _myLng,
                          ),
                        ),
                      ).then((_) => _loadTasks());
                    },
                    icon: Icon(
                      isResolved ? Icons.description_rounded : Icons.navigation_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                    label: Text(
                      isResolved
                          ? 'LIHAT BERITA ACARA PENYELESAIAN'
                          : 'BUKA KOMANDO OPERASI & NAVIGASI TKP',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 11.5,
                        color: Colors.white,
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
