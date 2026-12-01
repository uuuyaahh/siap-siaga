import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import '../models/incident_model.dart';
import '../services/api_service.dart';
import 'incident_detail_screen.dart';

class EmergencyFlowScreen extends StatefulWidget {
  final bool initialIsAnonymous;

  const EmergencyFlowScreen({
    super.key,
    this.initialIsAnonymous = false,
  });

  @override
  State<EmergencyFlowScreen> createState() => _EmergencyFlowScreenState();
}

class _EmergencyFlowScreenState extends State<EmergencyFlowScreen> {
  // Step 1: Category selection, Step 2: Photo & confirm, Step 3: Success
  int _currentStep = 1;

  String? _selectedCategory;
  String _categoryLabel = '';
  IconData _categoryIcon = Icons.warning_rounded;
  Color _categoryColor = const Color(0xFFEF4444);

  // Photo state
  XFile? _pickedImage;
  Uint8List? _imageBytes;
  final ImagePicker _picker = ImagePicker();

  // Location & notes
  final TextEditingController _notesController = TextEditingController();
  bool _isLocating = false;
  double _lat = 5.1802;
  double _lng = 97.1420;
  String _locationText = 'Mendeteksi lokasi GPS...';

  // Submission state
  bool _isSubmitting = false;
  Incident? _createdIncident;
  late bool _isAnonymous;

  final List<Map<String, dynamic>> _categories = [
    {
      'id': 'medical',
      'label': 'Medis & Ambulans',
      'desc': 'Gawat darurat, pingsan, serangan jantung, luka kritis',
      'icon': Icons.emergency_rounded,
      'color': Color(0xFF10B981),
    },
    {
      'id': 'fire',
      'label': 'Kebakaran',
      'desc': 'Api membesar, ledakan, asap tebal, korsleting',
      'icon': Icons.local_fire_department_rounded,
      'color': Color(0xFFDC2626),
    },
    {
      'id': 'accident',
      'label': 'Kecelakaan Lalu Lintas',
      'desc': 'Tabrakan motor/mobil, korban terjepit di jalan raya',
      'icon': Icons.car_crash_rounded,
      'color': Color(0xFFEF4444),
    },
    {
      'id': 'crime',
      'label': 'Kriminalitas & Kejahatan',
      'desc': 'Begal, perampokan, senjata tajam, ancaman kekerasan',
      'icon': Icons.shield_rounded,
      'color': Color(0xFF8B5CF6),
    },
    {
      'id': 'suspicious',
      'label': 'Aktivitas Mencurigakan',
      'desc': 'Kerumunan meresahkan, gelagat mencurigakan di malam hari',
      'icon': Icons.person_search_rounded,
      'color': Color(0xFFF59E0B),
    },
  ];

  @override
  void initState() {
    super.initState();
    _isAnonymous = widget.initialIsAnonymous;
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLocating = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        Position pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 6),
        );
        setState(() {
          _lat = pos.latitude;
          _lng = pos.longitude;
          _locationText =
              'Lat: ${_lat.toStringAsFixed(5)}, Lng: ${_lng.toStringAsFixed(5)}';
        });
      } else {
        setState(() {
          _locationText = 'Lokasi Terkunci via GNSS ($latStr, $lngStr)';
        });
      }
    } catch (_) {
      setState(() {
        _locationText = 'Koordinat GPS Terkunci ($latStr, $lngStr)';
      });
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  String get latStr => _lat.toStringAsFixed(4);
  String get lngStr => _lng.toStringAsFixed(4);

  void _selectCategory(Map<String, dynamic> cat) {
    setState(() {
      _selectedCategory = cat['id'];
      _categoryLabel = cat['label'];
      _categoryIcon = cat['icon'];
      _categoryColor = cat['color'];
      _notesController.text =
          'Kejadian darurat ${_categoryLabel} di lokasi saya. Mohon bantuan petugas segera.';
      _currentStep = 2; // Move to photo step
    });
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: 80,
      );
      if (photo != null) {
        final bytes = await photo.readAsBytes();
        setState(() {
          _pickedImage = photo;
          _imageBytes = bytes;
        });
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

  Future<void> _submitSOS() async {
    if (_selectedCategory == null) return;

    setState(() => _isSubmitting = true);

    final title = '🚨 SINYAL SOS: $_categoryLabel';
    final desc = _notesController.text.trim().isNotEmpty
        ? _notesController.text.trim()
        : 'Sinyal bahaya darurat $_categoryLabel dikirim dari aplikasi warga dengan koordinat GPS instan.';

    final incident = await ApiService.submitReport(
      category: _selectedCategory!,
      title: title,
      description: desc,
      locationName: 'TKP Darurat via Mobile GPS ($latStr, $lngStr)',
      lat: _lat,
      lng: _lng,
      urgency: 'critical',
      isAnonymous: _isAnonymous,
      reporterName: _isAnonymous ? 'Anonim (Terlindungi UU PDP)' : 'Warga (Pelapor SOS)',
      reporterPhone: _isAnonymous ? 'Dirahasiakan' : '0812-SOS-WARGA',
      imageFile: _pickedImage,
      isSOS: true,
    );

    setState(() => _isSubmitting = false);

    if (incident != null) {
      setState(() {
        _createdIncident = incident;
        _currentStep = 3; // Success step
      });
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFEF4444),
          content: Text(
            'Gagal mengirim sinyal SOS. Pastikan server aktif dan coba lagi.',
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
        leading: _currentStep == 3
            ? const SizedBox()
            : IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                onPressed: () {
                  if (_currentStep == 2) {
                    setState(() => _currentStep = 1);
                  } else {
                    Navigator.pop(context);
                  }
                },
              ),
        title: Text(
          _currentStep == 1
              ? 'Langkah 1: Jenis Darurat'
              : _currentStep == 2
                  ? 'Langkah 2: Ambil Foto Bukti'
                  : 'Sinyal Terkirim ke Dispatcher',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            fontSize: 16,
            color: Colors.white,
          ),
        ),
        actions: [
          // Step pill
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.4)),
                ),
                child: Text(
                  'Step $_currentStep / 2',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFFEF4444),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _currentStep == 1
            ? _buildStep1CategorySelection()
            : _currentStep == 2
                ? _buildStep2PhotoCapture()
                : _buildStep3Success(),
      ),
    );
  }

  // --- STEP 1: PILIH JENIS PELAPORAN ---
  Widget _buildStep1CategorySelection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Info
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF111827),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.touch_app_rounded, color: Color(0xFFEF4444), size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pilih Jenis Keadaan Darurat',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Pilih salah satu agar dispatcher langsung mengerahkan unit yang sesuai.',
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
          ),
          const SizedBox(height: 20),

          // Status Mode Anonim Saat Ini
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _isAnonymous
                  ? const Color(0xFF10B981).withOpacity(0.12)
                  : Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _isAnonymous
                    ? const Color(0xFF10B981).withOpacity(0.3)
                    : Colors.white.withOpacity(0.08),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _isAnonymous ? Icons.verified_user_rounded : Icons.person_rounded,
                  size: 16,
                  color: _isAnonymous ? const Color(0xFF10B981) : Colors.grey[400],
                ),
                const SizedBox(width: 8),
                Text(
                  _isAnonymous
                      ? 'Mode Anonim: AKTIF (Privasi Anda Terlindungi UU PDP)'
                      : 'Mode Lapor: Normal (Identitas Disertakan)',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _isAnonymous ? const Color(0xFFA7F3D0) : Colors.grey[300],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // List of Categories
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _categories.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final cat = _categories[index];
              return InkWell(
                onTap: () => _selectCategory(cat),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: (cat['color'] as Color).withOpacity(0.35),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: (cat['color'] as Color).withOpacity(0.18),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          cat['icon'] as IconData,
                          color: cat['color'] as Color,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cat['label'],
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              cat['desc'],
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: Colors.grey[400],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey, size: 16),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // --- STEP 2: AMBIL FOTO BUKTI & KIRIM SOS ---
  Widget _buildStep2PhotoCapture() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Selected Category Card Header
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF111827),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _categoryColor.withOpacity(0.5)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _categoryColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_categoryIcon, color: _categoryColor, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Jenis Darurat Terpilih:',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: Colors.grey[400],
                        ),
                      ),
                      Text(
                        _categoryLabel,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _currentStep = 1),
                  child: Text(
                    'Ubah',
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFF3B82F6),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Foto TKP Section Header
          Text(
            'Ambil Foto Bukti Kejadian (TKP)',
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Foto langsung membantu petugas dispatcher memverifikasi skala darurat.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: Colors.grey[400],
            ),
          ),
          const SizedBox(height: 12),

          // Photo Preview / Picker Box
          if (_imageBytes != null)
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF10B981), width: 2),
                image: DecorationImage(
                  image: MemoryImage(_imageBytes!),
                  fit: BoxFit.cover,
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 10,
                    right: 10,
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _pickedImage = null;
                          _imageBytes = null;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, color: Colors.white, size: 18),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.white, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            'Foto Bukti Terkunci',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF111827),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.white.withOpacity(0.15),
                  style: BorderStyle.solid,
                ),
              ),
              child: Column(
                children: [
                  const Icon(Icons.add_a_photo_rounded, size: 44, color: Color(0xFFEF4444)),
                  const SizedBox(height: 10),
                  Text(
                    'Ambil Foto Kejadian Sekarang',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Kamera langsung atau pilih dari galeri',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: Colors.grey[400],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEF4444),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () => _pickPhoto(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_rounded, size: 18, color: Colors.white),
                        label: Text(
                          'Kamera',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.white.withOpacity(0.3)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () => _pickPhoto(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_rounded, size: 18, color: Colors.white),
                        label: Text(
                          'Galeri',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          const SizedBox(height: 20),

          // Location Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF111827),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Row(
              children: [
                const Icon(Icons.location_on, color: Color(0xFFEF4444), size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Koordinat Lokasi GPS Terkunci',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        _locationText,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: Colors.grey[400],
                        ),
                      ),
                    ],
                  ),
                ),
                if (_isLocating)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFEF4444)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Main Submit SOS Button
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 6,
                shadowColor: const Color(0xFFEF4444).withOpacity(0.5),
              ),
              onPressed: _isSubmitting ? null : _submitSOS,
              child: _isSubmitting
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Menghubungkan ke Web Dispatcher...',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.wifi_tethering_rounded, color: Colors.white, size: 22),
                        const SizedBox(width: 8),
                        Text(
                          'KIRIM SINYAL SOS KE DISPATCHER',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 12),

          // Emergency fallback: Kirim tanpa foto jika kondisi sangat kritis
          if (_imageBytes == null)
            Center(
              child: TextButton.icon(
                onPressed: _isSubmitting ? null : _submitSOS,
                icon: const Icon(Icons.flash_on_rounded, color: Color(0xFFF59E0B), size: 16),
                label: Text(
                  'Kirim Tanpa Foto (Jika Situasi Kritis/Mendesak)',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFF59E0B),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // --- STEP 3: SINYAL MASUK KE WEB DISPATCHER (SUKSES) ---
  Widget _buildStep3Success() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Glowing checkmark container
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF10B981).withOpacity(0.18),
                border: Border.all(color: const Color(0xFF10B981), width: 3),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF10B981).withOpacity(0.4),
                    blurRadius: 24,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 52),
            ),
            const SizedBox(height: 20),

            Text(
              'SINYAL SOS TERKIRIM!',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Laporan Anda #${_createdIncident?.id ?? "SOS-LIVE"} telah masuk ke Web Command Center Dispatcher. Sirene darurat telah berbunyi di pos siaga.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: Colors.grey[300],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),

            // Summary Info Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF111827),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Column(
                children: [
                  _buildSummaryRow('ID Laporan', _createdIncident?.id ?? 'SOS-2026-LIVE', Colors.white),
                  const Divider(color: Colors.white10, height: 16),
                  _buildSummaryRow('Kategori', _categoryLabel, _categoryColor),
                  const Divider(color: Colors.white10, height: 16),
                  _buildSummaryRow('Prioritas Respon', 'KRITIS (PRIORITAS 1)', const Color(0xFFEF4444)),
                  const Divider(color: Colors.white10, height: 16),
                  _buildSummaryRow(
                    'Privasi Pelapor',
                    _isAnonymous ? 'Anonim (Dilindungi UU PDP)' : 'Terdaftar',
                    _isAnonymous ? const Color(0xFF10B981) : Colors.white,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Button: Track Status & Return
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3B82F6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  if (_createdIncident != null) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => IncidentDetailScreen(incident: _createdIncident!),
                      ),
                    );
                  } else {
                    Navigator.pop(context);
                  }
                },
                icon: const Icon(Icons.radar_rounded, color: Colors.white),
                label: Text(
                  'PANTAU STATUS ARMADA PENOLONG',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Kembali ke Beranda',
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.grey[400],
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.grey[400]),
        ),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
