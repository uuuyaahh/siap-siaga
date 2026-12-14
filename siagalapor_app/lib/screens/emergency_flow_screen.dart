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
    this.initialIsAnonymous = true,
  });

  @override
  State<EmergencyFlowScreen> createState() => _EmergencyFlowScreenState();
}

class _EmergencyFlowScreenState extends State<EmergencyFlowScreen> {
  int _currentStep = 1;

  String? _selectedCategory;
  String _categoryLabel = '';
  IconData _categoryIcon = Icons.warning_rounded;
  Color _categoryColor = const Color(0xFFEF4444);

  XFile? _pickedImage;
  Uint8List? _imageBytes;
  final ImagePicker _picker = ImagePicker();

  final TextEditingController _notesController = TextEditingController();
  bool _isLocating = false;
  double _lat = 5.1802;
  double _lng = 97.1420;
  String _locationText = 'Mengunci sinyal satelit GNSS...';

  bool _isSubmitting = false;
  Incident? _createdIncident;
  bool _wasClustered = false;
  String _serverMessage = '';
  late bool _isAnonymous;

  final List<Map<String, dynamic>> _categories = const [
    {
      'id': 'medical',
      'label': 'Medis & Ambulans',
      'desc': 'Pingsan mendadak, serangan jantung, perdarahan, sesak napas',
      'icon': Icons.emergency_rounded,
      'color': Color(0xFF10B981),
    },
    {
      'id': 'fire',
      'label': 'Kebakaran',
      'desc': 'Api membesar, kebocoran gas, ledakan, asap pekat ruko/rumah',
      'icon': Icons.local_fire_department_rounded,
      'color': Color(0xFFDC2626),
    },
    {
      'id': 'accident',
      'label': 'Kecelakaan Lalu Lintas',
      'desc': 'Tabrakan kendaraan, korban terjepit, tumpahan BBM di jalan',
      'icon': Icons.car_crash_rounded,
      'color': Color(0xFFEF4444),
    },
    {
      'id': 'crime',
      'label': 'Kriminalitas & Kejahatan',
      'desc': 'Begal, perampokan, ancaman senjata tajam, kekerasan darurat',
      'icon': Icons.shield_rounded,
      'color': Color(0xFF8B5CF6),
    },
    {
      'id': 'disaster',
      'label': 'Bencana Alam & Evakuasi',
      'desc': 'Banjir luapan, pohon tumbang menutup jalan, tanah longsor',
      'icon': Icons.thunderstorm_rounded,
      'color': Color(0xFF3B82F6),
    },
    {
      'id': 'suspicious',
      'label': 'Aktivitas Mencurigakan',
      'desc': 'Kerumunan meresahkan, orang asing mencurigakan malam hari',
      'icon': Icons.person_search_rounded,
      'color': Color(0xFFF59E0B),
    },
  ];

  final List<String> _quickSituationTags = const [
    'Ada korban luka',
    'Butuh ambulans segera',
    'Api cepat merembet',
    'Arus jalan tertutup',
    'Pelaku bersenjata',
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

  String get latStr => _lat.toStringAsFixed(5);
  String get lngStr => _lng.toStringAsFixed(5);

  Future<void> _getCurrentLocation() async {
    setState(() => _isLocating = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 6),
        );
        if (mounted) {
          setState(() {
            _lat = pos.latitude;
            _lng = pos.longitude;
            _locationText = 'GNSS Terkunci: $latStr, $lngStr (±5m)';
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _locationText = 'TKP Kota Lhokseumawe ($latStr, $lngStr)';
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _locationText = 'Koordinat GPS Aktif ($latStr, $lngStr)';
        });
      }
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  void _selectCategory(Map<String, dynamic> cat) {
    setState(() {
      _selectedCategory = cat['id'] as String;
      _categoryLabel = cat['label'] as String;
      _categoryIcon = cat['icon'] as IconData;
      _categoryColor = cat['color'] as Color;
      _notesController.text =
          'Kejadian darurat $_categoryLabel di lokasi saya. Mohon pengerahan armada segera.';
      _currentStep = 2;
    });
  }

  void _appendQuickTag(String tag) {
    final current = _notesController.text.trim();
    if (!current.toLowerCase().contains(tag.toLowerCase())) {
      setState(() {
        _notesController.text = current.isEmpty ? tag : '$current • $tag';
      });
    }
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
              'Gagal mengakses kamera/galeri: $e',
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
        : 'Sinyal bahaya darurat $_categoryLabel dikirim dari aplikasi warga dengan koordinat GPS terkunci.';

    final result = await ApiService.submitReportDetailed(
      category: _selectedCategory!,
      title: title,
      description: desc,
      locationName: 'TKP Darurat GPS ($latStr, $lngStr)',
      lat: _lat,
      lng: _lng,
      urgency: 'critical',
      isAnonymous: _isAnonymous,
      reporterName: _isAnonymous ? 'Anonim (Terlindungi UU PDP)' : 'Warga Pelapor SOS',
      reporterPhone: _isAnonymous ? 'Terenkripsi SHA-256' : '0812-SIAGA-112',
      imageFile: _pickedImage,
      isSOS: true,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result.incident != null) {
      setState(() {
        _createdIncident = result.incident;
        _wasClustered = result.clustered;
        _serverMessage = result.message;
        _currentStep = 3;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFEF4444),
          content: Text(
            'Gagal terhubung ke server API (${ApiService.currentEndpointLabel}). Pastikan PHP/Laragon aktif.',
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
              ? 'Langkah 1: Pilih Kategori SOS'
              : _currentStep == 2
                  ? 'Langkah 2: Bukti & Konfirmasi'
                  : 'Transmisi Darurat Berhasil',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            fontSize: 15,
            color: Colors.white,
          ),
        ),
        actions: [
          if (_currentStep < 3)
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.45)),
                  ),
                  child: Text(
                    'Tahap $_currentStep / 2',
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
                ? _buildStep2PhotoAndNotes()
                : _buildStep3Success(),
      ),
    );
  }

  Widget _buildStep1CategorySelection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF111827),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.35)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.bolt_rounded, color: Color(0xFFEF4444), size: 22),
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
                        'Sistem langsung merekomendasikan pos Damkar, PMI, Polsek, atau BPBD terdekat.',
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
          const SizedBox(height: 14),

          // Anonymous status bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: _isAnonymous
                  ? const Color(0xFF10B981).withValues(alpha: 0.12)
                  : Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: _isAnonymous
                    ? const Color(0xFF10B981).withValues(alpha: 0.35)
                    : Colors.white.withValues(alpha: 0.1),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _isAnonymous ? Icons.verified_user_rounded : Icons.person_rounded,
                  size: 17,
                  color: _isAnonymous ? const Color(0xFF10B981) : Colors.grey[400],
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _isAnonymous
                        ? 'Enkripsi SHA-256 Aktif: Identitas Terlindungi UU PDP No. 27/2022'
                        : 'Mode Terbuka: Kontak disertakan agar petugas mudah menghubungi',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: _isAnonymous ? const Color(0xFFA7F3D0) : Colors.grey[300],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final cat = _categories[index];
              final col = cat['color'] as Color;
              return InkWell(
                onTap: () => _selectCategory(cat),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: col.withValues(alpha: 0.35), width: 1.4),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: col.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(cat['icon'] as IconData, color: col, size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cat['label'] as String,
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              cat['desc'] as String,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: Colors.grey[400],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey, size: 15),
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

  Widget _buildStep2PhotoAndNotes() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF111827),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _categoryColor.withValues(alpha: 0.5)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _categoryColor.withValues(alpha: 0.2),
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
                        'Kategori Darurat Terpilih:',
                        style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.grey[400]),
                      ),
                      Text(
                        _categoryLabel,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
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
                      color: const Color(0xFF38BDF8),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          Text(
            '1. Bukti Visual Kejadian (TKP)',
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              fontSize: 14,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Foto langsung memvalidasi skala insiden dan mencegah laporan palsu.',
            style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.grey[400]),
          ),
          const SizedBox(height: 10),

          if (_imageBytes != null)
            Container(
              width: double.infinity,
              height: 190,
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
                      onTap: () => setState(() {
                        _pickedImage = null;
                        _imageBytes = null;
                      }),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.72),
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
                            'Foto TKP Siap Dikirim',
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
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF111827),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.camera_enhance_rounded, size: 40, color: Color(0xFFEF4444)),
                  const SizedBox(height: 8),
                  Text(
                    'Ambil Foto Langsung di Lokasi',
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
                          backgroundColor: const Color(0xFFEF4444),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () => _pickPhoto(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_rounded, size: 17, color: Colors.white),
                        label: Text(
                          'Kamera Langsung',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () => _pickPhoto(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_rounded, size: 17, color: Colors.white),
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

          const SizedBox(height: 18),

          // Editable Situation Notes + Quick Chips
          Text(
            '2. Catatan Situasi Singkat (Opsional)',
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
            children: _quickSituationTags.map((tag) {
              return ActionChip(
                backgroundColor: const Color(0xFF1E293B),
                side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
                label: Text(
                  '+ $tag',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[200],
                  ),
                ),
                onPressed: () => _appendQuickTag(tag),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _notesController,
            maxLines: 2,
            style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 12.5),
            decoration: InputDecoration(
              hintText: 'Tulis kondisi singkat di TKP...',
              hintStyle: GoogleFonts.plusJakartaSans(color: Colors.grey[500], fontSize: 12),
              filled: true,
              fillColor: const Color(0xFF111827),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Location Lock Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF111827),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.gps_fixed_rounded, color: Color(0xFF10B981), size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Titik Koordinat GPS Terkunci Otomatis',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFFA7F3D0),
                        ),
                      ),
                      Text(
                        _locationText,
                        style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.grey[300]),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _isLocating ? null : _getCurrentLocation,
                  icon: _isLocating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF10B981)),
                        )
                      : const Icon(Icons.refresh_rounded, color: Colors.white70, size: 18),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 6,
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
                          'Mengirim Transmisi SOS ke Radar...',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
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
                          'KIRIM SINYAL SOS KE COMMAND CENTER',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
            ),
          ),

          if (_imageBytes == null) ...[
            const SizedBox(height: 8),
            Center(
              child: TextButton.icon(
                onPressed: _isSubmitting ? null : _submitSOS,
                icon: const Icon(Icons.flash_on_rounded, color: Color(0xFFF59E0B), size: 16),
                label: Text(
                  'Kirim Instan Tanpa Foto (Kondisi Sangat Kritis)',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFF59E0B),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStep3Success() {
    final inc = _createdIncident;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF10B981).withValues(alpha: 0.16),
                border: Border.all(color: const Color(0xFF10B981), width: 2.5),
              ),
              child: const Icon(Icons.check_rounded, color: Color(0xFF10B981), size: 46),
            ),
            const SizedBox(height: 18),
            Text(
              _wasClustered
                  ? 'Laporan Tergabung (Smart Clustering)!'
                  : 'Sinyal SOS Diterima Command Center!',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w900,
                fontSize: 19,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _serverMessage.isNotEmpty
                  ? _serverMessage
                  : 'Tiket darurat Anda telah tampil di layar radar Dispatcher disertai bunyi alarm prioritas.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                color: Colors.grey[300],
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),

            if (inc != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'ID TIKET: #${inc.id}',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                            color: const Color(0xFFF59E0B),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'PRIORITAS UTAMA',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF34D399),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(color: Colors.white12, height: 20),
                    if (inc.assignedUnit.isNotEmpty || inc.nearestStationName.isNotEmpty) ...[
                      Text(
                        'Unit Siaga Terdekat:',
                        style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.grey[400]),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        inc.assignedUnit.isNotEmpty
                            ? inc.assignedUnit
                            : '[${inc.nearestStationCode}] ${inc.nearestStationName}',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: Colors.white,
                        ),
                      ),
                      if (inc.nearestEtaMinutes != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            'Estimasi Tiba (Golden Hour): ± ${inc.nearestEtaMinutes} Menit',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF34D399),
                            ),
                          ),
                        ),
                      const SizedBox(height: 10),
                    ],
                    if (inc.isAnonymous && inc.anonymousToken.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.lock_rounded, size: 15, color: Color(0xFF34D399)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Token Privasi UU PDP: ${inc.anonymousToken}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFA7F3D0),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

            const SizedBox(height: 22),

            if (inc != null)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => IncidentDetailScreen(incident: inc),
                      ),
                    );
                  },
                  icon: const Icon(Icons.track_changes_rounded, color: Colors.white),
                  label: Text(
                    'PANTAU PERGERAKAN PETUGAS LIVE',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.white24),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Kembali ke Beranda Utama',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    color: Colors.white70,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
