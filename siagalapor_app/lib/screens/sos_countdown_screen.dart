import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import '../services/api_service.dart';

class SOSCountdownScreen extends StatefulWidget {
  const SOSCountdownScreen({super.key});

  @override
  State<SOSCountdownScreen> createState() => _SOSCountdownScreenState();
}

class _SOSCountdownScreenState extends State<SOSCountdownScreen> {
  int _countdown = 3;
  Timer? _timer;
  bool _isSending = false;
  bool _isSent = false;
  bool _sendFailed = false;
  String _resultMessage = '';
  String _ticketId = '';

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_countdown > 1) {
        setState(() => _countdown--);
      } else {
        _timer?.cancel();
        _triggerEmergencySOS();
      }
    });
  }

  Future<void> _triggerEmergencySOS() async {
    if (!mounted) return;
    setState(() {
      _isSending = true;
      _isSent = false;
      _sendFailed = false;
    });
    double lat = 5.1802;
    double lng = 97.1420;

    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 4),
      );
      lat = pos.latitude;
      lng = pos.longitude;
    } catch (_) {}

    final result = await ApiService.submitReportDetailed(
      category: 'accident',
      title: '🚨 PANGGILAN DARURAT (1-CLICK SOS DARI MOBILE)',
      description:
          'Warga menekan tombol panik darurat via aplikasi HP. Butuh bantuan aparat dan ambulans sesegera mungkin.',
      locationName: 'Lokasi Terkunci via Tombol SOS Mobile ($lat, $lng)',
      lat: lat,
      lng: lng,
      urgency: 'critical',
      isAnonymous: true,
      reporterName: 'Anonim (UU PDP)',
      reporterPhone: 'Terenkripsi SHA-256',
      isSOS: true,
    );

    if (!mounted) return;
    setState(() {
      _isSending = false;
      if (result.incident != null) {
        _isSent = true;
        _sendFailed = false;
        _ticketId = result.incident!.id;
        _resultMessage = result.message.isNotEmpty
            ? result.message
            : 'Sinyal SOS berhasil diterima oleh Command Center.';
      } else {
        _isSent = false;
        _sendFailed = true;
        _resultMessage = result.message.isNotEmpty
            ? result.message
            : 'Gagal mengirim sinyal SOS ke server Command Center.';
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF060913),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.warning_amber_rounded, size: 64, color: Color(0xFFEF4444)),
              const SizedBox(height: 16),
              Text(
                'PANGGILAN DARURAT SOS',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFFEF4444),
                ),
              ),
              const SizedBox(height: 36),
              if (!_isSending && !_isSent && !_sendFailed) ...[
                Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFEF4444).withValues(alpha: 0.15),
                    border: Border.all(color: const Color(0xFFEF4444), width: 4),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$_countdown',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 56,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFFEF4444),
                    ),
                  ),
                ),
                const SizedBox(height: 48),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _timer?.cancel();
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.close, color: Colors.white),
                    label: Text(
                      'BATALKAN (SAYA TIDAK SENGAJA)',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ] else if (_isSending) ...[
                const SizedBox(
                  width: 48,
                  height: 48,
                  child: CircularProgressIndicator(color: Color(0xFFEF4444), strokeWidth: 4),
                ),
                const SizedBox(height: 18),
                Text(
                  'Mengunci lokasi GPS & mengirim sinyal SOS...',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 14),
                ),
              ] else if (_sendFailed) ...[
                const Icon(Icons.error_outline_rounded, color: Color(0xFFEF4444), size: 52),
                const SizedBox(height: 14),
                Text(
                  _resultMessage,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 13.5),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
                      onPressed: _triggerEmergencySOS,
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      label: const Text('Coba Kirim Ulang', style: TextStyle(color: Colors.white)),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Tutup', style: TextStyle(color: Colors.white70)),
                    ),
                  ],
                ),
              ] else ...[
                const Icon(Icons.check_circle, color: Color(0xFF10B981), size: 48),
                const SizedBox(height: 12),
                if (_ticketId.isNotEmpty)
                  Text(
                    'Tiket #$_ticketId Terkirim',
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFF10B981),
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  _resultMessage,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Kembali'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
