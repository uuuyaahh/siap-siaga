import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../models/incident_model.dart';
import 'endpoint_storage.dart';

class SubmitReportResult {
  final Incident? incident;
  final bool clustered;
  final String message;

  const SubmitReportResult({
    this.incident,
    this.clustered = false,
    this.message = '',
  });
}

class ApiService {
  static const String _storageFile = 'siaga_custom_api_endpoint.txt';
  static const String _configuredEndpoint =
      String.fromEnvironment('SIAGA_API_ENDPOINT');
  static String? _customEndpoint;
  static String? _resolvedEndpoint;
  static bool _prefsLoaded = false;
  static String? lastError;

  static String normalizeEndpoint(String raw) {
    var trimmed = raw.trim().replaceAll(RegExp(r'/+$'), '');
    if (trimmed.isEmpty) return '';

    if (!RegExp(r'^https?://', caseSensitive: false).hasMatch(trimmed)) {
      final isLocalHost = RegExp(
        r'^(localhost|127\.|10\.|192\.168\.|172\.)',
        caseSensitive: false,
      ).hasMatch(trimmed);
      trimmed = '${isLocalHost ? 'http' : 'https'}://$trimmed';
    }

    final uri = Uri.tryParse(trimmed);
    final path = uri?.path ?? '';
    if (!path.endsWith('/incidents.php') && !path.endsWith('/incidents')) {
      if (path.endsWith('/api')) {
        trimmed = '$trimmed/incidents.php';
      } else {
        trimmed = '$trimmed/api/incidents.php';
      }
    }
    return trimmed;
  }

  static Future<void> loadSavedEndpoint() async {
    _prefsLoaded = true;
    final saved = await readStoredEndpoint(_storageFile);
    if (saved != null && saved.trim().isNotEmpty) {
      final normalized = normalizeEndpoint(saved);
      if (normalized.isNotEmpty) {
        _customEndpoint = normalized;
      }
    }
  }

  static Future<void> _persistCustomEndpoint(String? value) async {
    await writeStoredEndpoint(_storageFile, value);
  }

  static void setCustomEndpoint(String? url) {
    final normalized = normalizeEndpoint(url ?? '');
    _customEndpoint = normalized.isEmpty ? null : normalized;
    _resolvedEndpoint = null;
    _prefsLoaded = true;
    _persistCustomEndpoint(_customEndpoint);
  }

  static String get currentEndpointLabel {
    if (_customEndpoint != null) return _customEndpoint!;
    if (_resolvedEndpoint != null) return _resolvedEndpoint!;
    return candidateEndpoints.first;
  }

  /// Ordered candidate endpoints so the app works seamlessly on PHP built-in server (:8000),
  /// Laragon/XAMPP `/capstone project`, or `/siap-siaga` without manual code edits.
  static List<String> get candidateEndpoints {
    if (_customEndpoint != null) {
      return [_customEndpoint!];
    }
    if (_configuredEndpoint.isNotEmpty) {
      return [_configuredEndpoint];
    }
    final host = (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
        ? '10.0.2.2'
        : 'localhost';

    return [
      if (kIsWeb) '${Uri.base.origin}/api/incidents.php',
      'https://siap-siaga-ten.vercel.app/api/incidents.php',
      'http://$host:8000/api/incidents.php',
      'http://$host/capstone/api/incidents.php',
      'http://$host/capstone%20project/api/incidents.php',
      'http://$host/siap-siaga/api/incidents.php',
    ];
  }

  static Future<String> _resolveWorkingEndpoint() async {
    if (!_prefsLoaded) await loadSavedEndpoint();
    if (_customEndpoint != null) return _customEndpoint!;
    if (_resolvedEndpoint != null) return _resolvedEndpoint!;

    for (final url in candidateEndpoints) {
      try {
        final res = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 3));
        if (res.statusCode == 200 && res.body.contains('"success"')) {
          _resolvedEndpoint = url;
          return url;
        }
      } catch (_) {}
    }
    return candidateEndpoints.first;
  }

  /// Fetch all incidents
  static Future<List<Incident>> fetchIncidents() async {
    final primary = await _resolveWorkingEndpoint();
    final urlsToTry = [
      primary,
      ...candidateEndpoints.where((u) => u != primary),
    ];

    for (final url in urlsToTry) {
      try {
        final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 6));
        if (response.statusCode == 200) {
          final Map<String, dynamic> body = jsonDecode(response.body);
          if (body['success'] == true && body['data'] != null) {
            _resolvedEndpoint = url;
            lastError = null;
            final List<dynamic> list = body['data'];
            return list.map((item) => Incident.fromJson(item)).toList();
          }
        }
      } catch (e) {
        debugPrint('API fetch attempt failed ($url): $e');
      }
    }
    lastError = 'Tidak dapat terhubung ke server Command Center. Periksa koneksi internet Anda.';
    return [];
  }

  /// Fetch single incident by ID for live detail refresh
  static Future<Incident?> fetchIncidentById(String id) async {
    try {
      final endpoint = await _resolveWorkingEndpoint();
      final uri = Uri.parse('$endpoint?id=${Uri.encodeComponent(id)}');
      final response = await http.get(uri).timeout(const Duration(seconds: 6));
      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        if (body['success'] == true && body['data'] != null) {
          return Incident.fromJson(body['data']);
        }
      }
    } catch (e) {
      debugPrint('API fetchIncidentById error: $e');
    }
    return null;
  }

  /// Confirm witness (+1 Saksi) on nearby active incident
  static Future<SubmitReportResult> confirmWitness({
    required String incidentId,
    bool isAnonymous = true,
    String reporterName = 'Warga Sekitar',
    String description = 'Saya berada di sekitar lokasi dan turut melihat kejadian ini.',
  }) async {
    try {
      final endpoint = await _resolveWorkingEndpoint();
      final response = await http
          .post(
            Uri.parse(endpoint),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'action': 'confirm_witness',
              'incidentId': incidentId,
              'isAnonymous': isAnonymous,
              'reporterName': reporterName,
              'description': description,
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        if (body['success'] == true && body['data'] != null) {
          return SubmitReportResult(
            incident: Incident.fromJson(body['data']),
            clustered: true,
            message: body['message']?.toString() ?? 'Konfirmasi saksi berhasil dicatat.',
          );
        }
      }
    } catch (e) {
      debugPrint('API confirmWitness error: $e');
    }
    return const SubmitReportResult(message: 'Gagal mengirim konfirmasi saksi.');
  }

  /// Submit a new Incident Report with detailed clustering result
  static Future<SubmitReportResult> submitReportDetailed({
    required String category,
    required String title,
    required String description,
    required String locationName,
    required double lat,
    required double lng,
    required String urgency,
    required bool isAnonymous,
    required String reporterName,
    required String reporterPhone,
    XFile? imageFile,
    bool isSOS = false,
  }) async {
    try {
      final endpoint = await _resolveWorkingEndpoint();
      final uri = Uri.parse(endpoint);
      final request = http.MultipartRequest('POST', uri);

      request.fields['category'] = category;
      request.fields['title'] = title;
      request.fields['description'] = description;
      request.fields['locationName'] = locationName;
      request.fields['lat'] = lat.toString();
      request.fields['lng'] = lng.toString();
      request.fields['urgency'] = urgency;
      request.fields['isAnonymous'] = isAnonymous ? 'true' : 'false';
      request.fields['reporterName'] = reporterName;
      request.fields['reporterPhone'] = reporterPhone;
      request.fields['isSOS'] = isSOS ? 'true' : 'false';

      if (imageFile != null) {
        final bytes = await imageFile.readAsBytes();
        request.files.add(
          http.MultipartFile.fromBytes(
            'mediaFile',
            bytes,
            filename: imageFile.name.isNotEmpty ? imageFile.name : 'tkp_photo.jpg',
          ),
        );
      }

      final streamedResponse = await request.send().timeout(const Duration(seconds: 15));
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        if (body['success'] == true && body['data'] != null) {
          return SubmitReportResult(
            incident: Incident.fromJson(body['data']),
            clustered: body['clustered'] == true,
            message: body['message']?.toString() ?? 'Laporan berhasil dikirim.',
          );
        }
      }
    } catch (e) {
      debugPrint('API submit error: $e');
    }
    return const SubmitReportResult(message: 'Gagal terhubung ke server Command Center.');
  }

  /// Backwards-compatible helper returning Incident?
  static Future<Incident?> submitReport({
    required String category,
    required String title,
    required String description,
    required String locationName,
    required double lat,
    required double lng,
    required String urgency,
    required bool isAnonymous,
    required String reporterName,
    required String reporterPhone,
    XFile? imageFile,
    bool isSOS = false,
  }) async {
    final res = await submitReportDetailed(
      category: category,
      title: title,
      description: description,
      locationName: locationName,
      lat: lat,
      lng: lng,
      urgency: urgency,
      isAnonymous: isAnonymous,
      reporterName: reporterName,
      reporterPhone: reporterPhone,
      imageFile: imageFile,
      isSOS: isSOS,
    );
    return res.incident;
  }
}
