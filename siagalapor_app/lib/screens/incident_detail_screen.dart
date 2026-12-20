import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/incident_model.dart';
import '../services/api_service.dart';

class IncidentDetailScreen extends StatefulWidget {
  final Incident incident;

  const IncidentDetailScreen({super.key, required this.incident});

  @override
  State<IncidentDetailScreen> createState() => _IncidentDetailScreenState();
}

class _IncidentDetailScreenState extends State<IncidentDetailScreen> {
  late Incident _inc;
  bool _isRefreshing = false;
  Timer? _livePollTimer;

  @override
  void initState() {
    super.initState();
    _inc = widget.incident;
    _livePollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted && _inc.status != 'resolved') {
        _refreshDetail(silent: true);
      }
    });
  }

  @override
  void dispose() {
    _livePollTimer?.cancel();
    super.dispose();
  }

  Future<void> _refreshDetail({bool silent = false}) async {
    if (!silent) setState(() => _isRefreshing = true);
    final latest = await ApiService.fetchIncidentById(_inc.id);
    if (mounted) {
      setState(() {
        if (latest != null) _inc = latest;
        _isRefreshing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isResolved = _inc.status == 'resolved';
    final isResponding = _inc.status == 'responding';
    final isOnScene = _inc.officerStatus == 'on_scene';
    final isEnRoute = _inc.officerStatus == 'en_route';

    return Scaffold(
      backgroundColor: const Color(0xFF060913),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        elevation: 0,
        title: Text(
          'Pelacakan Tiket #${_inc.id}',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            fontSize: 15.5,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Perbarui Status Live',
            onPressed: _isRefreshing ? null : () => _refreshDetail(),
            icon: _isRefreshing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF38BDF8)),
                  )
                : const Icon(Icons.sync_rounded, color: Colors.white),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshDetail,
        color: const Color(0xFFEF4444),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Summary Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isResolved
                        ? const Color(0xFF10B981).withValues(alpha: 0.45)
                        : const Color(0xFFEF4444).withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFF3B82F6).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _inc.categoryLabel,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF60A5FA),
                            ),
                          ),
                        ),
                        if (_inc.witnessCount > 1)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Klaster ${_inc.witnessCount} Saksi (<150m)',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFFFBBF24),
                              ),
                            ),
                          ),
                        if (_inc.isAnonymous)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              _inc.anonymousToken.isNotEmpty ? _inc.anonymousToken : 'UU PDP ANONIM',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF6EE7B7),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _inc.title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    if (_inc.description.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        _inc.description,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          color: Colors.grey[300],
                          height: 1.4,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded, color: Color(0xFFEF4444), size: 16),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            _inc.locationName,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: Colors.grey[300],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Assigned Responder Card (If Dispatched)
              if (_inc.assignedUnit.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF38BDF8).withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.local_shipping_rounded,
                            color: Color(0xFF38BDF8), size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Armada Penanggap Ditugaskan:',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: Colors.grey[400],
                              ),
                            ),
                            Text(
                              _inc.assignedUnit,
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                                color: Colors.white,
                              ),
                            ),
                            if (_inc.assignedOfficer.isNotEmpty)
                              Text(
                                'Petugas: ${_inc.assignedOfficer}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  color: const Color(0xFF93C5FD),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // 5-Step Real-Time SOP Timeline
              Text(
                'Alur Penanganan Real-Time (SOP 5 Tahap)',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: Column(
                  children: [
                    _buildTimelineStep(
                      title: '1. Laporan & GPS Terkunci di Server',
                      subtitle: 'Koordinat TKP telah tercatat di sistem komando.',
                      isDone: true,
                      isActive: false,
                    ),
                    _buildTimelineStep(
                      title: '2. Verifikasi Dispatcher Command Center',
                      subtitle: _inc.status == 'pending'
                          ? 'Menunggu validasi cepat oleh operator piket...'
                          : 'Laporan telah terverifikasi valid.',
                      isDone: _inc.status != 'pending',
                      isActive: _inc.status == 'pending',
                    ),
                    _buildTimelineStep(
                      title: '3. Pengerahan Armada ke TKP',
                      subtitle: _inc.assignedUnit.isNotEmpty
                          ? 'Unit ${_inc.assignedUnit} sedang bergerak ke lokasi Anda.'
                          : 'Menentukan armada terdekat sesuai Golden Hour (< 10 menit).',
                      isDone: isEnRoute || isOnScene || isResolved,
                      isActive: isResponding && !isOnScene && !isResolved,
                    ),
                    _buildTimelineStep(
                      title: '4. Tindakan Mitigasi di Lokasi (On Scene)',
                      subtitle: _inc.officerNotes.isNotEmpty
                          ? _inc.officerNotes
                          : 'Petugas melakukan penanganan darurat langsung di TKP.',
                      isDone: isOnScene || isResolved,
                      isActive: isOnScene && !isResolved,
                    ),
                    _buildTimelineStep(
                      title: '5. Penanganan Tuntas & Berita Acara',
                      subtitle: isResolved
                          ? (_inc.responseTimeMinutes != null
                              ? 'Tuntas ditangani (Waktu tanggap: ${_inc.responseTimeMinutes} menit).'
                              : 'Situasi dinyatakan aman terkendali oleh petugas lapangan.')
                          : 'Menunggu penyelesaian penanganan di lapangan.',
                      isDone: isResolved,
                      isActive: false,
                      isLast: true,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Citizen TKP Photo
              if (_inc.mediaUrl.isNotEmpty) ...[
                Text(
                  'Dokumentasi Awal TKP (Warga)',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    _inc.mediaUrl,
                    height: 190,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 110,
                      color: const Color(0xFF0F172A),
                      alignment: Alignment.center,
                      child: const Icon(Icons.broken_image_outlined, color: Colors.grey),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Officer Resolution Evidence (If Resolved!)
              if (_inc.resolutionMediaUrl.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.45)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.verified_rounded, color: Color(0xFF10B981), size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Bukti Pasca Penanganan Petugas',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                              color: const Color(0xFF6EE7B7),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          _inc.resolutionMediaUrl,
                          height: 185,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const SizedBox(),
                        ),
                      ),
                      if (_inc.officerNotes.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          'Berita Acara: "${_inc.officerNotes}"',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: Colors.white,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimelineStep({
    required String title,
    required String subtitle,
    required bool isDone,
    required bool isActive,
    bool isLast = false,
  }) {
    Color dotColor = Colors.grey[700]!;
    if (isDone) {
      dotColor = const Color(0xFF10B981);
    } else if (isActive) {
      dotColor = const Color(0xFFF59E0B);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: dotColor,
                boxShadow: (isDone || isActive)
                    ? [BoxShadow(color: dotColor.withValues(alpha: 0.4), blurRadius: 6)]
                    : [],
              ),
              child: isDone
                  ? const Icon(Icons.check, size: 13, color: Colors.white)
                  : isActive
                      ? const Icon(Icons.more_horiz, size: 13, color: Colors.black87)
                      : null,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 46,
                color: isDone ? const Color(0xFF10B981) : Colors.grey[800],
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: isDone || isActive ? Colors.white : Colors.grey[500],
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  color: Colors.grey[400],
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ],
    );
  }
}
