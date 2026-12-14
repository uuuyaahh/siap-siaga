import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/officer_profile.dart';
import '../models/officer_task_model.dart';
import '../services/officer_api_service.dart';
import 'incident_resolution_screen.dart';

class MissionActiveScreen extends StatefulWidget {
  final OfficerTask task;
  final OfficerProfile profile;
  final double officerLat;
  final double officerLng;

  const MissionActiveScreen({
    super.key,
    required this.task,
    required this.profile,
    this.officerLat = 5.1802,
    this.officerLng = 97.1420,
  });

  @override
  State<MissionActiveScreen> createState() => _MissionActiveScreenState();
}

class _MissionActiveScreenState extends State<MissionActiveScreen> {
  late String _currentOfficerStatus;
  late String _latestOfficerNote;
  bool _isUpdating = false;

  final List<String> _tacticalQuickNotes = const [
    'Jalur lancar, armada segera tiba di TKP',
    'Lalu lintas padat, mengambil jalur alternatif',
    'Sedang mengevakuasi korban & pengamanan radius TKP',
    'Membutuhkan dukungan ambulans / unit tambahan',
  ];

  @override
  void initState() {
    super.initState();
    _currentOfficerStatus = widget.task.officerStatus;
    _latestOfficerNote = widget.task.officerNotes;
  }

  Future<void> _openGoogleMaps() async {
    final lat = widget.task.lat;
    final lng = widget.task.lng;
    final uri = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng');
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFEF4444),
            content: Text(
              'Gagal membuka Google Maps: $e',
              style: GoogleFonts.plusJakartaSans(color: Colors.white),
            ),
          ),
        );
      }
    }
  }

  Future<void> _callReporter() async {
    if (widget.task.isAnonymous || widget.task.reporterPhone.isEmpty) return;
    final cleanPhone = widget.task.reporterPhone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleanPhone.isEmpty) return;
    final uri = Uri.parse('tel:$cleanPhone');
    try {
      await launchUrl(uri);
    } catch (_) {}
  }

  Future<void> _updateStatus(String newStatus, String noteLabel) async {
    setState(() => _isUpdating = true);
    final unitFull = '[${widget.profile.unitCode}] ${widget.profile.unitName}';
    final officerFull = '${widget.profile.officerName} (${widget.profile.unitCode})';

    final success = await OfficerApiService.updateOperationalStatus(
      incidentId: widget.task.id,
      officerStatus: newStatus,
      officerNotes: noteLabel,
      assignedUnit: unitFull,
      assignedOfficer: officerFull,
      officerLat: widget.officerLat,
      officerLng: widget.officerLng,
    );

    if (!mounted) return;
    setState(() => _isUpdating = false);

    if (success) {
      setState(() {
        _currentOfficerStatus = newStatus;
        _latestOfficerNote = noteLabel;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF10B981),
          content: Text(
            'Terkirim ke Command Center: $noteLabel',
            style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFEF4444),
          content: Text(
            'Gagal memperbarui status ke server Command Center. Periksa koneksi.',
            style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isResolved =
        widget.task.status == 'resolved' || _currentOfficerStatus == 'resolved';
    final distKm = widget.task.distanceKmFrom(widget.officerLat, widget.officerLng);
    final etaMin = widget.task.estimatedEtaMinutesFrom(widget.officerLat, widget.officerLng);
    final isGoldenHour = etaMin <= 10.0;

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F19),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111827),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Komando Operasi #${widget.task.id}',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 15.5,
                color: Colors.white,
              ),
            ),
            Text(
              '${widget.task.categoryLabel} • ${widget.profile.unitCode}',
              style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.grey[400]),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Emergency Header Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isResolved
                        ? [const Color(0xFF064E3B), const Color(0xFF111827)]
                        : [const Color(0xFF7F1D1D), const Color(0xFF1E293B)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isResolved ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                            color: isResolved ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isResolved ? 'OPERASI TUNTAS' : 'RESPON TAKTIS PRIORITAS',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        if (widget.task.witnessCount > 1)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF59E0B),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Klaster ${widget.task.witnessCount} Saksi (<150m)',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: Colors.black,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.task.title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.task.description.isNotEmpty
                          ? widget.task.description
                          : 'Tidak ada deskripsi tambahan dari warga.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        color: Colors.grey[200],
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Golden Hour SLA & Distance HUD
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: (isGoldenHour ? const Color(0xFF10B981) : const Color(0xFFF59E0B))
                        .withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _hudMetric('Jarak TKP', '${distKm.toStringAsFixed(2)} km', Colors.white),
                    Container(width: 1, height: 32, color: Colors.white12),
                    _hudMetric(
                      isResolved && widget.task.responseTimeMinutes != null
                          ? 'Respon Aktual'
                          : 'Target ETA',
                      isResolved && widget.task.responseTimeMinutes != null
                          ? '${widget.task.responseTimeMinutes} Mnt'
                          : '${etaMin.toStringAsFixed(1)} Mnt',
                      const Color(0xFF34D399),
                    ),
                    Container(width: 1, height: 32, color: Colors.white12),
                    _hudMetric(
                      'Standar SPM',
                      isGoldenHour ? '≤ 10m AMAN' : 'PERCEPAT',
                      isGoldenHour ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Dispatcher Command Note
              if (widget.task.dispatcherNotes.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.headset_mic_rounded, color: Color(0xFFFBBF24), size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Instruksi Dispatcher Command Center:',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w800,
                                fontSize: 11.5,
                                color: const Color(0xFFFBBF24),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.task.dispatcherNotes,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: Colors.white,
                                height: 1.35,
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

              // 4-Stage Tactical Stepper
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tahap Operasional Lapangan',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildStepNode(1, 'Disposisi', true),
                        _buildStepLine(_currentOfficerStatus == 'en_route' ||
                            _currentOfficerStatus == 'on_scene' ||
                            isResolved),
                        _buildStepNode(
                          2,
                          'Meluncur',
                          _currentOfficerStatus == 'en_route' ||
                              _currentOfficerStatus == 'on_scene' ||
                              isResolved,
                        ),
                        _buildStepLine(_currentOfficerStatus == 'on_scene' || isResolved),
                        _buildStepNode(
                          3,
                          'Di TKP',
                          _currentOfficerStatus == 'on_scene' || isResolved,
                        ),
                        _buildStepLine(isResolved),
                        _buildStepNode(4, 'Tuntas', isResolved),
                      ],
                    ),
                    if (_latestOfficerNote.isNotEmpty) ...[
                      const Divider(color: Colors.white12, height: 20),
                      Text(
                        'Laporan Lapangan Terakhir: "$_latestOfficerNote"',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          color: const Color(0xFF6EE7B7),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Location & Navigation Card
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded, color: Color(0xFFEF4444), size: 22),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.task.locationName,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'GNSS: ${widget.task.lat.toStringAsFixed(5)}, ${widget.task.lng.toStringAsFixed(5)}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  color: const Color(0xFF38BDF8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2563EB),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: _openGoogleMaps,
                        icon: const Icon(Icons.directions_car_rounded, color: Colors.white),
                        label: Text(
                          'NAVIGASI RUTE TERCEPAT (GOOGLE MAPS)',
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

              const SizedBox(height: 14),

              // Citizen Evidence Photo
              if (widget.task.mediaUrl.isNotEmpty) ...[
                Text(
                  'Foto Kondisi Awal TKP (Dari Warga)',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    widget.task.mediaUrl,
                    height: 185,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 100,
                      color: const Color(0xFF111827),
                      alignment: Alignment.center,
                      child: const Icon(Icons.broken_image_outlined, color: Colors.grey),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Reporter / UU PDP Privacy Card
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: widget.task.isAnonymous
                      ? const Color(0xFF10B981).withValues(alpha: 0.1)
                      : const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: widget.task.isAnonymous
                        ? const Color(0xFF10B981).withValues(alpha: 0.4)
                        : Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      widget.task.isAnonymous ? Icons.verified_user_rounded : Icons.person_rounded,
                      color: widget.task.isAnonymous
                          ? const Color(0xFF10B981)
                          : const Color(0xFF38BDF8),
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.task.isAnonymous
                                ? 'Pelapor Anonim Terlindungi UU PDP'
                                : 'Pelapor: ${widget.task.reporterName}',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            widget.task.isAnonymous
                                ? 'Token: ${widget.task.anonymousToken.isNotEmpty ? widget.task.anonymousToken : "SHA-256 MASKED"}'
                                : 'Telepon: ${widget.task.reporterPhone}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: Colors.grey[300],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!widget.task.isAnonymous)
                      IconButton(
                        tooltip: 'Hubungi Pelapor',
                        onPressed: _callReporter,
                        icon: const Icon(Icons.phone_in_talk_rounded, color: Color(0xFF10B981)),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Operational Action Controls
              if (!isResolved) ...[
                Text(
                  'Kirim Pembaruan Taktis Cepat (1-Ketuk):',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                    color: Colors.grey[300],
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _tacticalQuickNotes.map((note) {
                    return ActionChip(
                      backgroundColor: const Color(0xFF1E293B),
                      side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
                      label: Text(
                        note,
                        style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.white),
                      ),
                      onPressed: _isUpdating
                          ? null
                          : () => _updateStatus(
                                _currentOfficerStatus.isEmpty
                                    ? 'en_route'
                                    : _currentOfficerStatus,
                                note,
                              ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                if (_currentOfficerStatus != 'en_route' && _currentOfficerStatus != 'on_scene')
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF59E0B),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _isUpdating
                          ? null
                          : () => _updateStatus(
                                'en_route',
                                'Armada ${widget.profile.unitCode} sedang meluncur ke TKP.',
                              ),
                      icon: const Icon(Icons.local_shipping_rounded, color: Color(0xFF111827)),
                      label: Text(
                        'KONFIRMASI MELUNCUR KE TKP (EN ROUTE)',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w900,
                          fontSize: 12.5,
                          color: const Color(0xFF111827),
                        ),
                      ),
                    ),
                  ),

                if (_currentOfficerStatus == 'en_route')
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _isUpdating
                          ? null
                          : () => _updateStatus(
                                'on_scene',
                                'Petugas ${widget.profile.unitCode} tiba di TKP dan memulai penanganan.',
                              ),
                      icon: const Icon(Icons.where_to_vote_rounded, color: Colors.white),
                      label: Text(
                        'KONFIRMASI TIBA DI LOKASI (ON SCENE)',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w900,
                          fontSize: 12.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      final nav = Navigator.of(context);
                      nav
                          .push(
                        MaterialPageRoute(
                          builder: (_) => IncidentResolutionScreen(
                            task: widget.task,
                            profile: widget.profile,
                          ),
                        ),
                      )
                          .then((resolved) {
                        if (resolved == true) {
                          nav.pop(true);
                        }
                      });
                    },
                    icon: const Icon(Icons.assignment_turned_in_rounded, color: Colors.white),
                    label: Text(
                      'TUTUP OPERASI (ISI BERITA ACARA & FOTO)',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w900,
                        fontSize: 12.5,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ] else ...[
                // Resolved Berita Acara Summary + Resolution Photo
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF10B981)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.verified_rounded, color: Color(0xFF10B981), size: 26),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Berita Acara Penyelesaian Lapangan',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w900,
                                fontSize: 14.5,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.task.officerNotes.isNotEmpty
                            ? '"${widget.task.officerNotes}"'
                            : 'Penanganan tuntas di lapangan dan situasi dinyatakan kondusif.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          color: Colors.grey[200],
                          height: 1.4,
                        ),
                      ),
                      if (widget.task.resolutionMediaUrl.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            widget.task.resolutionMediaUrl,
                            height: 180,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const SizedBox(),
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

  Widget _hudMetric(String label, String val, Color valColor) {
    return Column(
      children: [
        Text(
          val,
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w900,
            fontSize: 14,
            color: valColor,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(fontSize: 10.5, color: Colors.grey[400]),
        ),
      ],
    );
  }

  Widget _buildStepNode(int number, String label, bool isActive) {
    return Column(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? const Color(0xFF10B981) : Colors.white10,
            border: Border.all(
              color: isActive ? const Color(0xFF10B981) : Colors.white24,
            ),
          ),
          child: Center(
            child: isActive
                ? const Icon(Icons.check, size: 15, color: Colors.white)
                : Text(
                    '$number',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            color: isActive ? Colors.white : Colors.grey[500],
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine(bool isActive) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 16),
        color: isActive ? const Color(0xFF10B981) : Colors.white10,
      ),
    );
  }
}
