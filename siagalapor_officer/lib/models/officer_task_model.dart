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
  final String anonymousToken;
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
  final int witnessCount;
  final bool isClustered;
  final bool isDirectAssignment;
  final double? responseTimeMinutes;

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
    this.anonymousToken = '',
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
    this.witnessCount = 1,
    this.isClustered = false,
    this.isDirectAssignment = false,
    this.responseTimeMinutes,
  });

  factory OfficerTask.fromJson(Map<String, dynamic> json) {
    return OfficerTask(
      id: json['id']?.toString() ?? '',
      category: json['category']?.toString() ?? 'accident',
      categoryLabel: json['categoryLabel']?.toString() ?? 'Insiden Darurat',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      locationName: json['locationName']?.toString() ?? 'Titik Koordinat GPS',
      lat: (json['lat'] != null) ? double.tryParse(json['lat'].toString()) ?? 5.1802 : 5.1802,
      lng: (json['lng'] != null) ? double.tryParse(json['lng'].toString()) ?? 97.1420 : 97.1420,
      timestamp: json['timestamp']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      officerStatus: json['officerStatus']?.toString() ?? '',
      urgency: json['urgency']?.toString() ?? 'medium',
      isAnonymous: (json['isAnonymous'] == true || json['isAnonymous']?.toString() == 'true'),
      anonymousToken: json['anonymousToken']?.toString() ?? '',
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
      witnessCount: int.tryParse(json['witnessCount']?.toString() ?? '') ?? 1,
      isClustered: json['isClustered'] == true || json['isClustered']?.toString() == 'true',
      isDirectAssignment: json['isDirectAssignment'] == true,
      responseTimeMinutes: json['responseTimeMinutes'] != null
          ? double.tryParse(json['responseTimeMinutes'].toString())
          : null,
    );
  }

  bool get isSOS => id.startsWith('SOS') || urgency == 'critical';

  bool isAssignedToStation(String stationCode) {
    if (isDirectAssignment) return true;
    return stationCode.isNotEmpty &&
        assignedUnit.toUpperCase().contains(stationCode.toUpperCase());
  }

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

  double estimatedEtaMinutesFrom(double fromLat, double fromLng) {
    final km = distanceKmFrom(fromLat, fromLng);
    return max(1.2, (km / 40.0) * 60.0);
  }

  static double _degreesToRadians(double degrees) {
    return degrees * pi / 180.0;
  }
}
