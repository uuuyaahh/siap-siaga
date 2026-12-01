import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import '../models/officer_task_model.dart';

class OfficerApiService {
  static const String androidEmulatorBase = 'http://10.0.2.2/capstone%20project/api';
  static const String localhostBase = 'http://localhost/capstone%20project/api';

  static String get baseUrl {
    if (kIsWeb) {
      return localhostBase;
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return androidEmulatorBase;
    }
    return localhostBase;
  }

  /// Officer login authentication
  static Future<Map<String, dynamic>> authenticateOfficer({
    required String unitCode,
    required String officerId,
    required String password,
    required String tacticalRole,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/officer_actions.php');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'action': 'officer_login',
          'unitCode': unitCode,
          'officerId': officerId,
          'password': password,
          'tacticalRole': tacticalRole,
        }),
      ).timeout(const Duration(seconds: 8));

      final Map<String, dynamic> json = jsonDecode(response.body);
      return json;
    } catch (e) {
      debugPrint('Error authenticateOfficer: $e');
      return {'success': false, 'message': 'Koneksi ke server gagal: $e'};
    }
  }

  /// Fetch tasks assigned to this unit type or critical emergencies
  static Future<List<OfficerTask>> fetchTasks({String unitType = 'all'}) async {
    try {
      final url = Uri.parse('$baseUrl/officer_actions.php?unitType=$unitType');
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

  /// Update operational status: 'en_route' (meluncur ke TKP) or 'on_scene' (tiba di TKP)
  static Future<bool> updateOperationalStatus({
    required String incidentId,
    required String officerStatus, // 'en_route' or 'on_scene'
    String officerNotes = '',
  }) async {
    try {
      final url = Uri.parse('$baseUrl/officer_actions.php');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'action': 'update_status',
          'incidentId': incidentId,
          'status': 'responding',
          'officerStatus': officerStatus,
          'officerNotes': officerNotes,
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        return json['success'] == true;
      }
    } catch (e) {
      debugPrint('Error updateOperationalStatus: $e');
    }
    return false;
  }

  /// Resolve incident with field photo evidence and officer notes
  static Future<bool> resolveIncident({
    required String incidentId,
    required String officerNotes,
    XFile? resolutionPhoto,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/officer_actions.php');
      final request = http.MultipartRequest('POST', url);

      request.fields['action'] = 'resolve_incident';
      request.fields['incidentId'] = incidentId;
      request.fields['officerNotes'] = officerNotes;

      if (resolutionPhoto != null) {
        final bytes = await resolutionPhoto.readAsBytes();
        final filename = resolutionPhoto.name.isNotEmpty
            ? resolutionPhoto.name
            : 'evidence_${DateTime.now().millisecondsSinceEpoch}.jpg';

        final multipartFile = http.MultipartFile.fromBytes(
          'resolutionFile',
          bytes,
          filename: filename,
          contentType: MediaType('image', 'jpeg'),
        );
        request.files.add(multipartFile);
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

