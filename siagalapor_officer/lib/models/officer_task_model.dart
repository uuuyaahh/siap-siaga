import 'dart:math';

class OfficerTask {
  final String id;
  final String category;
  final String categoryLabel;
  final String title;
  final String description;
  final String locationName;
  final double lat;
  final double lng;
  final String timestamp;
  final String status;
  final String officerStatus;
  final String urgency;
  final bool isAnonymous;
  final String reporterName;
  final String reporterPhone;
  final String mediaUrl;
  final String mediaType;
  final String dispatcherNotes;
  final String assignedUnit;
  final String assignedOfficer;
  final String officerNotes;
  final String resolutionMediaUrl;
  final String resolvedAt;

  OfficerTask({
    required this.id,
    required this.category,
    required this.categoryLabel,
    required this.title,
    required this.description,
    required this.locationName,
    required this.lat,
    required this.lng,
    required this.timestamp,
    required this.status,
    required this.officerStatus,
    required this.urgency,
    required this.isAnonymous,
    required this.reporterName,
    required this.reporterPhone,
    required this.mediaUrl,
    required this.mediaType,
    required this.dispatcherNotes,
    required this.assignedUnit,
    required this.assignedOfficer,
    required this.officerNotes,
    required this.resolutionMediaUrl,
    required this.resolvedAt,
  });

  factory OfficerTask.fromJson(Map<String, dynamic> json) {
    return OfficerTask(
      id: json['id']?.toString() ?? '',
      category: json['category']?.toString() ?? 'accident',
      categoryLabel: json['categoryLabel']?.toString() ?? 'Insiden',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      locationName: json['locationName']?.toString() ?? 'Titik Koordinat',
      lat: (json['lat'] != null) ? double.tryParse(json['lat'].toString()) ?? 5.1802 : 5.1802,
      lng: (json['lng'] != null) ? double.tryParse(json['lng'].toString()) ?? 97.1420 : 97.1420,
      timestamp: json['timestamp']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      officerStatus: json['officerStatus']?.toString() ?? 'dispatched',
      urgency: json['urgency']?.toString() ?? 'medium',
      isAnonymous: (json['isAnonymous'] == true || json['isAnonymous']?.toString() == 'true'),
      reporterName: json['reporterName']?.toString() ?? 'Warga',
      reporterPhone: json['reporterPhone']?.toString() ?? '-',
      mediaUrl: json['mediaUrl']?.toString() ?? '',
      mediaType: json['mediaType']?.toString() ?? 'image',
      dispatcherNotes: json['dispatcherNotes']?.toString() ?? '',
      assignedUnit: json['assignedUnit']?.toString() ?? '',
      assignedOfficer: json['assignedOfficer']?.toString() ?? '',
      officerNotes: json['officerNotes']?.toString() ?? '',
      resolutionMediaUrl: json['resolutionMediaUrl']?.toString() ?? '',
      resolvedAt: json['resolvedAt']?.toString() ?? '',
    );
  }

  bool get isSOS => id.startsWith('SOS') || urgency == 'critical';

  double distanceKmFrom(double fromLat, double fromLng) {
    const double earthRadiusKm = 6371.0;
    final dLat = _degreesToRadians(lat - fromLat);
    final dLng = _degreesToRadians(lng - fromLng);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(fromLat)) *
            cos(_degreesToRadians(lat)) *
            sin(dLng / 2) *
            sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }
}

