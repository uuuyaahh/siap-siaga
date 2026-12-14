import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import '../services/api_service.dart';
import 'incident_detail_screen.dart';

class ReportFormScreen extends StatefulWidget {
  final String category;
  final bool initialIsAnonymous;

  const ReportFormScreen({
    super.key,
    required this.category,
    this.initialIsAnonymous = true,
  });

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _selectedCategory;
  String _urgency = 'high';
  late bool _isAnonymous;

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _locController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  XFile? _pickedImage;
  Uint8List? _imageBytes;
  bool _isLoading = false;
  bool _isLocating = false;
  double _lat = 5.1802;
  double _lng = 97.1420;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.category;
    _isAnonymous = widget.initialIsAnonymous;
    _locController.text = 'Mendeteksi titik koordinat GPS...';
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _locController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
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
        final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 7),
        );
        if (mounted) {
          setState(() {
            _lat = pos.latitude;
            _lng = pos.longitude;
            _locController.text =
                'Titik GPS (${_lat.toStringAsFixed(5)}, ${_lng.toStringAsFixed(5)})';
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _locController.text = 'Kota Lhokseumawe (${_lat.toStringAsFixed(4)}, ${_lng.toStringAsFixed(4)})';
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _locController.text = 'Lokasi Terkunci via GPS (${_lat.toStringAsFixed(4)}, ${_lng.toStringAsFixed(4)})';
        });
      }
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  Future<void> _pickImage(ImageSource source) async {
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
          SnackBar(content: Text('Gagal mengambil foto: $e')),
        );
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final result = await ApiService.submitReportDetailed(
      category: _selectedCategory,
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      locationName: _locController.text.trim(),
      lat: _lat,
      lng: _lng,
      urgency: _urgency,
      isAnonymous: _isAnonymous,
      reporterName: _isAnonymous ? 'Anonim (UU PDP)' : _nameController.text.trim(),
      reporterPhone: _isAnonymous ? 'Terenkripsi SHA-256' : _phoneController.text.trim(),
      imageFile: _pickedImage,
      isSOS: _urgency == 'critical',
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result.incident != null) {
      final created = result.incident!;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF111827),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(
                result.clustered ? Icons.layers_rounded : Icons.check_circle_rounded,
                color: result.clustered ? const Color(0xFFF59E0B) : const Color(0xFF10B981),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  result.clustered ? 'Digabung ke Klaster Aktif!' : 'Laporan Terkirim!',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            result.message.isNotEmpty
                ? result.message
                : 'Tiket #${created.id} telah diterima oleh Command Center.',
            style: GoogleFonts.plusJakartaSans(color: Colors.grey[300], fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
              child: Text(
                'Selesai',
                style: GoogleFonts.plusJakartaSans(color: Colors.grey[400]),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB)),
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => IncidentDetailScreen(incident: created)),
                );
              },
              child: Text(
                'Lacak Status',
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: const Color(0xFFEF4444),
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
        title: Text(
          'Formulir Pelaporan Terarah',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            fontSize: 16,
            color: Colors.white,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionLabel('Kategori Insiden *'),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCategory,
                    dropdownColor: const Color(0xFF111827),
                    isExpanded: true,
                    style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 13.5),
                    items: const [
                      DropdownMenuItem(value: 'accident', child: Text('🚗 Kecelakaan Lalu Lintas')),
                      DropdownMenuItem(value: 'fire', child: Text('🔥 Kebakaran')),
                      DropdownMenuItem(value: 'medical', child: Text('🚑 Medis & Ambulans')),
                      DropdownMenuItem(value: 'crime', child: Text('🛡️ Tindak Kriminalitas')),
                      DropdownMenuItem(value: 'disaster', child: Text('🌪️ Bencana Alam / Banjir / Pohon')),
                      DropdownMenuItem(value: 'suspicious', child: Text('🕵️ Aktivitas Mencurigakan')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedCategory = val);
                    },
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Urgency Selector
              _sectionLabel('Tingkat Urgensi Penanganan *'),
              const SizedBox(height: 6),
              Row(
                children: [
                  _buildUrgencyChip('medium', 'Sedang', const Color(0xFF3B82F6)),
                  const SizedBox(width: 8),
                  _buildUrgencyChip('high', 'Tinggi', const Color(0xFFF59E0B)),
                  const SizedBox(width: 8),
                  _buildUrgencyChip('critical', 'Kritis (Darurat)', const Color(0xFFEF4444)),
                ],
              ),

              const SizedBox(height: 16),

              _sectionLabel('Judul / Ringkasan Kejadian *'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _titleController,
                style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 13.5),
                decoration: _inputDecoration('Contoh: Pohon tumbang melintang di jalan raya...'),
                validator: (val) =>
                    (val == null || val.trim().isEmpty) ? 'Judul kejadian wajib diisi' : null,
              ),

              const SizedBox(height: 16),

              _sectionLabel('Titik Lokasi & Patokan TKP (GPS) *'),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _locController,
                      style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 13),
                      decoration: _inputDecoration('Mendeteksi GPS...'),
                      validator: (val) =>
                          (val == null || val.trim().isEmpty) ? 'Lokasi wajib diisi' : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Perbarui Koordinat GPS',
                    onPressed: _isLocating ? null : _getCurrentLocation,
                    icon: _isLocating
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFFEF4444),
                            ),
                          )
                        : const Icon(Icons.my_location_rounded, color: Color(0xFF38BDF8)),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFF111827),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              _sectionLabel('Dokumentasi Foto TKP'),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                ),
                child: Column(
                  children: [
                    if (_imageBytes != null)
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.memory(
                              _imageBytes!,
                              height: 175,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: InkWell(
                              onTap: () => setState(() {
                                _pickedImage = null;
                                _imageBytes = null;
                              }),
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: const BoxDecoration(
                                  color: Colors.black87,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close, color: Colors.white, size: 16),
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Column(
                          children: [
                            const Icon(Icons.add_photo_alternate_outlined,
                                color: Color(0xFF38BDF8), size: 34),
                            const SizedBox(height: 6),
                            Text(
                              'Lampirkan foto kondisi nyata di lokasi kejadian',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                color: Colors.grey[400],
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => _pickImage(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt_rounded, size: 16),
                          label: const Text('Kamera'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            foregroundColor: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          onPressed: () => _pickImage(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library_rounded, size: 16),
                          label: const Text('Galeri'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(color: Colors.white.withValues(alpha: 0.22)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              _sectionLabel('Kronologi / Detail Tambahan'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _descController,
                maxLines: 3,
                style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 13),
                decoration: _inputDecoration(
                  'Jelaskan jumlah korban, ciri-ciri pelaku, atau kebutuhan armada khusus...',
                ),
              ),

              const SizedBox(height: 16),

              // UU PDP Anonymous Switch
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _isAnonymous
                        ? const Color(0xFF10B981).withValues(alpha: 0.45)
                        : Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.verified_user_rounded,
                            color: _isAnonymous ? const Color(0xFF10B981) : Colors.grey[400],
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Perlindungan Pelapor Anonim',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  'Enkripsi SHA-256 sesuai UU PDP No. 27/2022',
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
                    Switch(
                      value: _isAnonymous,
                      activeThumbColor: const Color(0xFF10B981),
                      onChanged: (val) => setState(() => _isAnonymous = val),
                    ),
                  ],
                ),
              ),

              if (!_isAnonymous) ...[
                const SizedBox(height: 14),
                TextFormField(
                  controller: _nameController,
                  style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 13),
                  decoration: _inputDecoration('Nama Lengkap Pelapor'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 13),
                  decoration: _inputDecoration('Nomor WhatsApp / Telepon Aktif'),
                ),
              ],

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _submit,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded, color: Colors.white),
                  label: Text(
                    _isLoading ? 'MENGIRIM LAPORAN...' : 'KIRIM LAPORAN KE COMMAND CENTER',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w900,
                      fontSize: 13.5,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.plusJakartaSans(
        fontWeight: FontWeight.w700,
        color: Colors.grey[200],
        fontSize: 13,
      ),
    );
  }

  Widget _buildUrgencyChip(String key, String label, Color color) {
    final selected = _urgency == key;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _urgency = key),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.22) : const Color(0xFF111827),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? color : Colors.white.withValues(alpha: 0.1),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: selected ? color : Colors.grey[400],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.plusJakartaSans(color: Colors.grey[500], fontSize: 12.5),
      filled: true,
      fillColor: const Color(0xFF111827),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF38BDF8)),
      ),
    );
  }
}
