import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../models/incident_model.dart';

class ApiService {
  // Use 10.0.2.2 for Android Emulator, localhost for Web/Windows, or your local machine IP (e.g. 192.168.1.x)
  static const String androidEmulatorUrl = 'http://10.0.2.2/capstone project/api/incidents.php';
  static const String localhostUrl = 'http://localhost/capstone project/api/incidents.php';

  static String get activeUrl {
    if (kIsWeb) {
      return localhostUrl;
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return androidEmulatorUrl;
    }
    return localhostUrl;
  }

  /// Get list of all incidents
  static Future<List<Incident>> fetchIncidents() async {
    try {
      final response = await http.get(Uri.parse(activeUrl)).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        if (body['success'] == true && body['data'] != null) {
          final List<dynamic> list = body['data'];
          return list.map((item) => Incident.fromJson(item)).toList();
        }
      }
    } catch (e) {
      debugPrint('API fetch error: $e');
    }
    return [];
  }

  /// Submit a new Incident Report (Cross-platform with XFile support for Web & Mobile)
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
    try {
      final uri = Uri.parse(activeUrl);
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
          http.MultipartFile.fromBytes('mediaFile', bytes, filename: imageFile.name),
        );
      }

      final streamedResponse = await request.send().timeout(const Duration(seconds: 15));
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        if (body['success'] == true && body['data'] != null) {
          return Incident.fromJson(body['data']);
        }
      }
    } catch (e) {
      debugPrint('API submit error: $e');
    }
    return null;
  }
}
