import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import '../models/officer_task_model.dart';
import 'endpoint_storage.dart';

class OfficerApiService {
  static const String _storageFile = 'siaga_officer_api_base_url.txt';
  static const String _configuredBaseUrl =
      String.fromEnvironment('SIAGA_API_BASE_URL');
  static String? _customBaseUrl;
  static String? _resolvedBaseUrl;
  static bool _prefsLoaded = false;

  static String normalizeBaseUrl(String raw) {
    var trimmed = raw.trim().replaceAll(RegExp(r'/+$'), '');
    if (trimmed.isEmpty) return '';

    if (!RegExp(r'^https?://', caseSensitive: false).hasMatch(trimmed)) {
      final isLocalHost = RegExp(
        r'^(localhost|127\.|10\.|192\.168\.|172\.)',
        caseSensitive: false,
      ).hasMatch(trimmed);
      trimmed = '${isLocalHost ? 'http' : 'https'}://$trimmed';
    }

    trimmed = trimmed.replaceFirst(
      RegExp(r'/officer_actions(\.php)?$', caseSensitive: false),
      '',
    );
    final uri = Uri.tryParse(trimmed);
    final path = uri?.path ?? '';
    if (!path.endsWith('/api')) {
      trimmed = '$trimmed/api';
    }
    return trimmed;
  }

  static Future<void> loadSavedBaseUrl() async {
    _prefsLoaded = true;
    final saved = await readStoredEndpoint(_storageFile);
    if (saved != null && saved.trim().isNotEmpty) {
      final normalized = normalizeBaseUrl(saved);
      if (normalized.isNotEmpty) {
        _customBaseUrl = normalized;
      }
    }
  }

  static Future<void> _persistCustomBaseUrl(String? value) async {
    await writeStoredEndpoint(_storageFile, value);
  }

  static void setCustomBaseUrl(String? url) {
    final normalized = normalizeBaseUrl(url ?? '');
    _customBaseUrl = normalized.isEmpty ? null : normalized;
    _resolvedBaseUrl = null;
    _prefsLoaded = true;
    _persistCustomBaseUrl(_customBaseUrl);
  }

  static String get currentBaseUrlLabel {
    if (_customBaseUrl != null) return _customBaseUrl!;
    if (_resolvedBaseUrl != null) return _resolvedBaseUrl!;
    return candidateBaseUrls.first;
  }

  static List<String> get candidateBaseUrls {
    if (_customBaseUrl != null) return [_customBaseUrl!];
    if (_configuredBaseUrl.isNotEmpty) return [_configuredBaseUrl];
    final host = (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
        ? '10.0.2.2'
        : 'localhost';
    return [
      if (kIsWeb) '${Uri.base.origin}/api',
      'https://siap-siaga-ten.vercel.app/api',
      'http://$host:8000/api',
      'http://$host/capstone/api',
      'http://$host/capstone%20project/api',
      'http://$host/siap-siaga/api',
    ];
  }

  static Future<String> _resolveBaseUrl() async {
    if (!_prefsLoaded) await loadSavedBaseUrl();
    if (_customBaseUrl != null) return _customBaseUrl!;
    if (_resolvedBaseUrl != null) return _resolvedBaseUrl!;

    for (final base in candidateBaseUrls) {
      try {
        final res = await http
            .get(Uri.parse('$base/officer_actions.php?action=get_stations'))
            .timeout(const Duration(seconds: 3));
        if (res.statusCode == 200 && res.body.contains('"success"')) {
          _resolvedBaseUrl = base;
          return base;
        }
      } catch (_) {}
    }
    return candidateBaseUrls.first;
  }

  /// Officer login authentication
  static Future<Map<String, dynamic>> authenticateOfficer({
    required String unitCode,
    required String officerId,
    required String password,
    required String tacticalRole,
  }) async {
    final primary = await _resolveBaseUrl();
    final bases = [primary, ...candidateBaseUrls.where((b) => b != primary)];

    for (final base in bases) {
      try {
        final url = Uri.parse('$base/officer_actions.php');
        final response = await http
            .post(
              url,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'action': 'officer_login',
                'unitCode': unitCode,
                'officerId': officerId,
                'password': password,
                'tacticalRole': tacticalRole,
              }),
            )
            .timeout(const Duration(seconds: 7));

        final Map<String, dynamic> json = jsonDecode(response.body);
        _resolvedBaseUrl = base;
        return json;
      } catch (e) {
        debugPrint('authenticateOfficer attempt failed ($base): $e');
      }
    }

    return {
      'success': false,
      'message':
          'Tidak dapat terhubung ke server API ($currentBaseUrlLabel). Periksa alamat dan koneksi server.'
    };
  }

  /// Fetch tasks assigned to this unit type / station code
  static Future<List<OfficerTask>> fetchTasks({
    String unitType = 'all',
    String unitCode = '',
  }) async {
    try {
      final base = await _resolveBaseUrl();
      final url = Uri.parse(
        '$base/officer_actions.php?unitType=${Uri.encodeComponent(unitType)}&unitCode=${Uri.encodeComponent(unitCode)}',
      );
      final response = await http.get(url).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        if (json['success'] == true && json['data'] != null) {
          final List<dynamic> list = json['data'];
          return list.map((item) => OfficerTask.fromJson(item)).toList();
        }
      }
    } catch (e) {
      debugPrint('Error fetchTasks: $e');
    }
    return [];
  }

  /// Update operational status: 'en_route' or 'on_scene' + live responder metadata
  static Future<bool> updateOperationalStatus({
    required String incidentId,
    required String officerStatus,
    String officerNotes = '',
    String assignedUnit = '',
    String assignedOfficer = '',
    double? officerLat,
    double? officerLng,
  }) async {
    try {
      final base = await _resolveBaseUrl();
      final url = Uri.parse('$base/officer_actions.php');
      final Map<String, dynamic> payload = {
        'action': 'update_status',
        'incidentId': incidentId,
        'status': 'responding',
        'officerStatus': officerStatus,
        'officerNotes': officerNotes,
      };
      if (assignedUnit.isNotEmpty) {
        payload['assignedUnit'] = assignedUnit;
      }
      if (assignedOfficer.isNotEmpty) {
        payload['assignedOfficer'] = assignedOfficer;
      }
      if (officerLat != null) payload['officerLat'] = officerLat;
      if (officerLng != null) payload['officerLng'] = officerLng;

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        return json['success'] == true;
      }
    } catch (e) {
      debugPrint('Error updateOperationalStatus: $e');
    }
    return false;
  }

  /// Resolve incident with field photo evidence and Berita Acara notes
  static Future<bool> resolveIncident({
    required String incidentId,
    required String officerNotes,
    String assignedUnit = '',
    String assignedOfficer = '',
    XFile? resolutionPhoto,
  }) async {
    try {
      final base = await _resolveBaseUrl();
      final url = Uri.parse('$base/officer_actions.php');
      final request = http.MultipartRequest('POST', url);

      request.fields['action'] = 'resolve_incident';
      request.fields['incidentId'] = incidentId;
      request.fields['officerNotes'] = officerNotes;
      if (assignedUnit.isNotEmpty) {
        request.fields['assignedUnit'] = assignedUnit;
      }
      if (assignedOfficer.isNotEmpty) {
        request.fields['assignedOfficer'] = assignedOfficer;
      }

      if (resolutionPhoto != null) {
        final bytes = await resolutionPhoto.readAsBytes();
        final filename = resolutionPhoto.name.isNotEmpty
            ? resolutionPhoto.name
            : 'evidence_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final lowerName = filename.toLowerCase();
        final mediaSubtype = lowerName.endsWith('.png')
            ? 'png'
            : lowerName.endsWith('.webp')
                ? 'webp'
                : lowerName.endsWith('.gif')
                    ? 'gif'
                    : 'jpeg';

        request.files.add(
          http.MultipartFile.fromBytes(
            'resolutionFile',
            bytes,
            filename: filename,
            contentType: MediaType('image', mediaSubtype),
          ),
        );
      }

      final streamedResponse = await request.send().timeout(const Duration(seconds: 15));
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        return json['success'] == true;
      }
    } catch (e) {
      debugPrint('Error resolveIncident: $e');
    }
    return false;
  }
}
