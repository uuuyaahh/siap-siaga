import 'dart:math';

class Incident {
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
  final String resolutionMediaUrl;
  final String dispatcherNotes;
  final String assignedUnit;
  final String assignedOfficer;
  final String officerNotes;
  final int witnessCount;
  final bool isClustered;
  final double? responseTimeMinutes;
  final String nearestStationCode;
  final String nearestStationName;
  final double? nearestEtaMinutes;
  final String dispatchedAt;
  final String enRouteAt;
  final String onSceneAt;
  final String resolvedAt;

  Incident({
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
    this.officerStatus = '',
    required this.urgency,
    required this.isAnonymous,
    this.anonymousToken = '',
    required this.reporterName,
    required this.reporterPhone,
    required this.mediaUrl,
    required this.mediaType,
    this.resolutionMediaUrl = '',
    required this.dispatcherNotes,
    this.assignedUnit = '',
    this.assignedOfficer = '',
    this.officerNotes = '',
    this.witnessCount = 1,
    this.isClustered = false,
    this.responseTimeMinutes,
    this.nearestStationCode = '',
    this.nearestStationName = '',
    this.nearestEtaMinutes,
    this.dispatchedAt = '',
    this.enRouteAt = '',
    this.onSceneAt = '',
    this.resolvedAt = '',
  });

  bool get isSOS => id.startsWith('SOS') || urgency == 'critical';

  factory Incident.fromJson(Map<String, dynamic> json) {
    final nearest = json['nearestResponder'] is Map<String, dynamic>
        ? json['nearestResponder'] as Map<String, dynamic>
        : null;

    return Incident(
      id: json['id']?.toString() ?? '',
      category: json['category']?.toString() ?? 'accident',
      categoryLabel: json['categoryLabel']?.toString() ?? 'Laporan Insiden',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      locationName: json['locationName']?.toString() ?? 'Titik Koordinat GPS',
      lat: (json['lat'] is num)
          ? (json['lat'] as num).toDouble()
          : double.tryParse(json['lat']?.toString() ?? '') ?? 5.1802,
      lng: (json['lng'] is num)
          ? (json['lng'] as num).toDouble()
          : double.tryParse(json['lng']?.toString() ?? '') ?? 97.1420,
      timestamp: json['timestamp']?.toString() ?? DateTime.now().toIso8601String(),
      status: json['status']?.toString() ?? 'pending',
      officerStatus: json['officerStatus']?.toString() ?? '',
      urgency: json['urgency']?.toString() ?? 'medium',
      isAnonymous: json['isAnonymous'] == true || json['isAnonymous']?.toString() == 'true',
      anonymousToken: json['anonymousToken']?.toString() ?? '',
      reporterName: json['reporterName']?.toString() ?? 'Warga Siaga',
      reporterPhone: json['reporterPhone']?.toString() ?? '-',
      mediaUrl: json['mediaUrl']?.toString() ?? '',
      mediaType: json['mediaType']?.toString() ?? 'image',
      resolutionMediaUrl: json['resolutionMediaUrl']?.toString() ?? '',
      dispatcherNotes: json['dispatcherNotes']?.toString() ?? '',
      assignedUnit: json['assignedUnit']?.toString() ?? '',
      assignedOfficer: json['assignedOfficer']?.toString() ?? '',
      officerNotes: json['officerNotes']?.toString() ?? '',
      witnessCount: int.tryParse(json['witnessCount']?.toString() ?? '') ?? 1,
      isClustered: json['isClustered'] == true || json['isClustered']?.toString() == 'true',
      responseTimeMinutes: json['responseTimeMinutes'] != null
          ? double.tryParse(json['responseTimeMinutes'].toString())
          : null,
      nearestStationCode: nearest?['code']?.toString() ?? '',
      nearestStationName: nearest?['name']?.toString() ?? '',
      nearestEtaMinutes: nearest?['etaMinutes'] != null
          ? double.tryParse(nearest!['etaMinutes'].toString())
          : null,
      dispatchedAt: json['dispatchedAt']?.toString() ?? '',
      enRouteAt: json['enRouteAt']?.toString() ?? '',
      onSceneAt: json['onSceneAt']?.toString() ?? '',
      resolvedAt: json['resolvedAt']?.toString() ?? '',
    );
  }

  double distanceKmFrom(double fromLat, double fromLng) {
    const double r = 6371.0;
    final dLat = (lat - fromLat) * pi / 180.0;
    final dLng = (lng - fromLng) * pi / 180.0;
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(fromLat * pi / 180.0) * cos(lat * pi / 180.0) * sin(dLng / 2) * sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return r * c;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'categoryLabel': categoryLabel,
      'title': title,
      'description': description,
      'locationName': locationName,
      'lat': lat,
      'lng': lng,
      'timestamp': timestamp,
      'status': status,
      'officerStatus': officerStatus,
      'urgency': urgency,
      'isAnonymous': isAnonymous,
      'anonymousToken': anonymousToken,
      'reporterName': reporterName,
      'reporterPhone': reporterPhone,
      'mediaUrl': mediaUrl,
      'mediaType': mediaType,
      'resolutionMediaUrl': resolutionMediaUrl,
      'dispatcherNotes': dispatcherNotes,
      'assignedUnit': assignedUnit,
      'assignedOfficer': assignedOfficer,
      'officerNotes': officerNotes,
      'witnessCount': witnessCount,
      'isClustered': isClustered,
    };
  }
}
