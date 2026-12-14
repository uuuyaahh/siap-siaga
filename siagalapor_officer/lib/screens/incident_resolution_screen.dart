import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../models/officer_profile.dart';
import '../models/officer_task_model.dart';
import '../services/officer_api_service.dart';

class IncidentResolutionScreen extends StatefulWidget {
  final OfficerTask task;
  final OfficerProfile profile;

  const IncidentResolutionScreen({
    super.key,
    required this.task,
    required this.profile,
  });

  @override
  State<IncidentResolutionScreen> createState() => _IncidentResolutionScreenState();
}

class _IncidentResolutionScreenState extends State<IncidentResolutionScreen> {
  final TextEditingController _notesController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  XFile? _pickedImage;
  Uint8List? _imageBytes;
  bool _isSubmitting = false;

  bool _isSecureChecked = true;
  bool _isUnitReadyChecked = true;

  final List<String> _resolutionTemplates = const [
    'Api berhasil dipadamkan total dan pendinginan selesai dilakukan.',
    'Korban telah mendapat pertolongan pertama dan dievakuasi ke IGD RSUD Cut Meutia.',
    'TKP telah diamankan, barang bukti didata, dan arus lalu lintas kembali normal.',
    'Material penghalang telah dievakuasi bersama tim TRC BPBD, lokasi kondusif.',
  ];

  @override
  void initState() {
    super.initState();
    _notesController.text =
        'Penanganan tuntas oleh ${widget.profile.unitName} (${widget.profile.officerName}). Situasi TKP telah aman terkendali.';
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final photo = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: 80,
      );
      if (photo != null) {
        final bytes = await photo.readAsBytes();
        if (mounted) {
          setState(() {
            _pickedImage = photo;
            _imageBytes = bytes;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFEF4444),
            content: Text(
              'Gagal mengambil foto: $e',
              style: GoogleFonts.plusJakartaSans(color: Colors.white),
            ),
          ),
        );
      }
    }
  }

  Future<void> _submitResolution() async {
    final notes = _notesController.text.trim();
    if (notes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFEF4444),
          content: Text(
            'Mohon isi catatan berita acara penanganan lapangan.',
            style: GoogleFonts.plusJakartaSans(color: Colors.white),
          ),
        ),
      );
      return;
    }

    if (!_isSecureChecked || !_isUnitReadyChecked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFF59E0B),
          content: Text(
            'Harap centang kedua pernyataan verifikasi SOP sebelum menutup tiket.',
            style: GoogleFonts.plusJakartaSans(color: Colors.black, fontWeight: FontWeight.w700),
          ),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final success = await OfficerApiService.resolveIncident(
      incidentId: widget.task.id,
      officerNotes: notes,
      assignedUnit: '[${widget.profile.unitCode}] ${widget.profile.unitName}',
      assignedOfficer: '${widget.profile.officerName} (${widget.profile.unitCode})',
      resolutionPhoto: _pickedImage,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (success) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF111827),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Berita Acara Tersimpan!',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'Tiket #${widget.task.id} resmi ditutup (RESOLVED) dan bukti penanganan langsung tampil di Web Command Center & Aplikasi Warga.',
            style: GoogleFonts.plusJakartaSans(color: Colors.grey[300], fontSize: 13, height: 1.4),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context, true);
              },
              child: Text(
                'KEMBALI SIAGA PANGKALAN',
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, color: Colors.white),
              ),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFEF4444),
          content: Text(
            'Gagal menyimpan berita acara. Periksa koneksi server API.',
            style: GoogleFonts.plusJakartaSans(color: Colors.white),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F19),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111827),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Berita Acara Penanganan',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            fontSize: 15.5,
            color: Colors.white,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.task_alt_rounded, color: Color(0xFF10B981), size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Penutupan Operasi #${widget.task.id}',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            '${widget.profile.unitCode} • ${widget.profile.officerName}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              color: Colors.grey[400],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              Text(
                '1. Foto Bukti Pasca Penanganan TKP',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Dokumentasi akhir menjadi bukti audit akuntabilitas instansi.',
                style: GoogleFonts.plusJakartaSans(fontSize: 11.5, color: Colors.grey[400]),
              ),
              const SizedBox(height: 10),

              if (_imageBytes != null)
                Container(
                  width: double.infinity,
                  height: 185,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF10B981), width: 2),
                    image: DecorationImage(
                      image: MemoryImage(_imageBytes!),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        top: 8,
                        right: 8,
                        child: InkWell(
                          onTap: () => setState(() {
                            _pickedImage = null;
                            _imageBytes = null;
                          }),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Colors.black87,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close, color: Colors.white, size: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.camera_alt_rounded, color: Color(0xFF10B981), size: 36),
                      const SizedBox(height: 8),
                      Text(
                        'Ambil Foto Bukti TKP Kondusif',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF10B981),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: () => _pickPhoto(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                            label: Text(
                              'Kamera',
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.white24),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: () => _pickPhoto(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library, size: 16, color: Colors.white),
                            label: Text(
                              'Galeri',
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 18),

              Text(
                '2. Ringkasan Tindakan (Pilih Cepat / Ketik)',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _resolutionTemplates.map((tpl) {
                  return ActionChip(
                    backgroundColor: const Color(0xFF1E293B),
                    side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                    label: Text(
                      tpl,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.grey[200]),
                    ),
                    onPressed: () => setState(() => _notesController.text = tpl),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: _notesController,
                maxLines: 3,
                style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Tulis berita acara tindakan penanganan di lapangan...',
                  hintStyle: GoogleFonts.plusJakartaSans(color: Colors.grey[500], fontSize: 12),
                  filled: true,
                  fillColor: const Color(0xFF111827),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 14),

              CheckboxListTile(
                value: _isSecureChecked,
                activeColor: const Color(0xFF10B981),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Situasi TKP dipastikan telah aman, kondusif, dan bebas bahaya lanjutan.',
                  style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.grey[300]),
                ),
                onChanged: (val) => setState(() => _isSecureChecked = val ?? false),
              ),
              CheckboxListTile(
                value: _isUnitReadyChecked,
                activeColor: const Color(0xFF10B981),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Armada & personel siap kembali ke status siaga pangkalan.',
                  style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.grey[300]),
                ),
                onChanged: (val) => setState(() => _isUnitReadyChecked = val ?? false),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 4,
                  ),
                  onPressed: _isSubmitting ? null : _submitResolution,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.verified_rounded, color: Colors.white),
                  label: Text(
                    _isSubmitting
                        ? 'MENYIMPAN KE COMMAND CENTER...'
                        : 'KIRIM BERITA ACARA & TUTUP TIKET',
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
}
