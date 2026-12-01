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

  const MissionActiveScreen({
    super.key,
    required this.task,
    required this.profile,
  });

  @override
  State<MissionActiveScreen> createState() => _MissionActiveScreenState();
}

class _MissionActiveScreenState extends State<MissionActiveScreen> {
  late String _currentOfficerStatus;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _currentOfficerStatus = widget.task.officerStatus;
  }

  Future<void> _openGoogleMaps() async {
    final lat = widget.task.lat;
    final lng = widget.task.lng;
    final uri = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(uri);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFEF4444),
            content: Text('Gagal membuka peta: $e', style: GoogleFonts.plusJakartaSans(color: Colors.white)),
          ),
        );
      }
    }
  }

  Future<void> _updateStatus(String newStatus, String label) async {
    setState(() => _isUpdating = true);
    final success = await OfficerApiService.updateOperationalStatus(
      incidentId: widget.task.id,
      officerStatus: newStatus,
      officerNotes: 'Unit ${widget.profile.unitName} (${widget.profile.officerName}) mengonfirmasi: $label.',
    );
    setState(() => _isUpdating = false);

    if (success) {
      setState(() {
        _currentOfficerStatus = newStatus;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF10B981),
            content: Text(
              'Status operasional diperbarui: $label. Command Center terhubung.',
              style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isResolved = widget.task.status == 'resolved' || _currentOfficerStatus == 'resolved';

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
              'Detail Operasi #${widget.task.id}',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: Colors.white,
              ),
            ),
            Text(
              widget.task.categoryLabel,
              style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.grey[400]),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Emergency Mission Header Banner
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isResolved ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isResolved ? 'INSIDEN TUNTAS' : 'PRIORITAS RESPON LAPANGAN',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Text(
                          widget.task.timestamp.isNotEmpty
                              ? widget.task.timestamp.substring(0, 10)
                              : 'Hari ini',
                          style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.grey[300]),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.task.title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.task.description.isNotEmpty
                          ? widget.task.description
                          : 'Tidak ada catatan tambahan dari pelapor.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: Colors.grey[200],
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Tactical Stepper Progress
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status Alur Lapangan (Real-Time)',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _buildStepNode(1, 'Disposisi', true),
                        _buildStepLine(_currentOfficerStatus == 'en_route' ||
                            _currentOfficerStatus == 'on_scene' ||
                            isResolved),
                        _buildStepNode(2, 'Meluncur',
                            _currentOfficerStatus == 'en_route' ||
                                _currentOfficerStatus == 'on_scene' ||
                                isResolved),
                        _buildStepLine(_currentOfficerStatus == 'on_scene' || isResolved),
                        _buildStepNode(3, 'Tiba di TKP',
                            _currentOfficerStatus == 'on_scene' || isResolved),
                        _buildStepLine(isResolved),
                        _buildStepNode(4, 'Selesai', isResolved),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Location & Direct Navigation Button
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Color(0xFFEF4444), size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Titik Lokasi TKP',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.grey[400],
                                ),
                              ),
                              Text(
                                widget.task.locationName,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'Koordinat GNSS: ${widget.task.lat.toStringAsFixed(5)}, ${widget.task.lng.toStringAsFixed(5)}',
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
                    const SizedBox(height: 14),

                    // Direct Open Navigation Map Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3B82F6),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: _openGoogleMaps,
                        icon: const Icon(Icons.directions_car_rounded, color: Colors.white),
                        label: Text(
                          'BUKA NAVIGASI RUTE (GOOGLE MAPS)',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: Colors.white,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Citizen Photo Evidence (TKP Awal)
              if (widget.task.mediaUrl.isNotEmpty) ...[
                Text(
                  'Foto Bukti TKP (Dikirim oleh Pelapor)',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white10),
                    image: DecorationImage(
                      image: NetworkImage(widget.task.mediaUrl),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Citizen Identity & UU PDP Protection
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: widget.task.isAnonymous
                      ? const Color(0xFF10B981).withOpacity(0.12)
                      : const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: widget.task.isAnonymous
                        ? const Color(0xFF10B981).withOpacity(0.4)
                        : Colors.white10,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      widget.task.isAnonymous
                          ? Icons.verified_user_rounded
                          : Icons.person_rounded,
                      color: widget.task.isAnonymous
                          ? const Color(0xFF10B981)
                          : const Color(0xFF3B82F6),
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.task.isAnonymous
                                ? 'Identitas Pelapor Dirahasiakan (UU No. 27/2022 PDP)'
                                : 'Pelapor: ${widget.task.reporterName}',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            widget.task.isAnonymous
                                ? 'Data pribadi pelapor disamarkan oleh sistem demi keamanan pelapor.'
                                : 'Kontak: ${widget.task.reporterPhone}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: Colors.grey[300],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Operational Action Buttons
              if (!isResolved) ...[
                if (_currentOfficerStatus != 'en_route' && _currentOfficerStatus != 'on_scene')
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF59E0B),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _isUpdating ? null : () => _updateStatus('en_route', 'Meluncur ke TKP'),
                      icon: const Icon(Icons.local_shipping_rounded, color: Color(0xFF111827)),
                      label: Text(
                        'KONFIRMASI MELUNCUR KE TKP (EN ROUTE)',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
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
                        backgroundColor: const Color(0xFF3B82F6),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _isUpdating ? null : () => _updateStatus('on_scene', 'Tiba di Lokasi Kejadian'),
                      icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
                      label: Text(
                        'KONFIRMASI TIBA DI TKP (ON SCENE)',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 12),

                // Resolve button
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
                      nav.push(
                        MaterialPageRoute(
                          builder: (_) => IncidentResolutionScreen(
                            task: widget.task,
                            profile: widget.profile,
                          ),
                        ),
                      ).then((resolved) {
                        if (resolved == true) {
                          nav.pop(true);
                        }
                      });
                    },
                    icon: const Icon(Icons.assignment_turned_in_rounded, color: Colors.white),
                    label: Text(
                      'PENANGANAN SELESAI (ISI BERITA ACARA & FOTO)',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ] else ...[
                // Already resolved banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF10B981)),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 36),
                      const SizedBox(height: 8),
                      Text(
                        'Insiden Berhasil Ditangani Tuntas',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.task.officerNotes.isNotEmpty
                            ? 'Laporan Petugas: "${widget.task.officerNotes}"'
                            : 'Situasi aman terkendali. Laporan telah diarsip di Command Center.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: Colors.grey[300],
                        ),
                      ),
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

  Widget _buildStepNode(int number, String label, bool isActive) {
    return Column(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? const Color(0xFFEF4444) : Colors.white10,
            border: Border.all(
              color: isActive ? const Color(0xFFEF4444) : Colors.white24,
            ),
          ),
          child: Center(
            child: Text(
              '$number',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 12,
                color: Colors.white,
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
        color: isActive ? const Color(0xFFEF4444) : Colors.white10,
      ),
    );
  }
}
