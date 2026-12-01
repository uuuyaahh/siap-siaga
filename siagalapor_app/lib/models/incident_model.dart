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
  final String urgency;
  final bool isAnonymous;
  final String reporterName;
  final String reporterPhone;
  final String mediaUrl;
  final String mediaType;
  final String dispatcherNotes;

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
    required this.urgency,
    required this.isAnonymous,
    required this.reporterName,
    required this.reporterPhone,
    required this.mediaUrl,
    required this.mediaType,
    required this.dispatcherNotes,
  });

  factory Incident.fromJson(Map<String, dynamic> json) {
    return Incident(
      id: json['id'] ?? '',
      category: json['category'] ?? 'accident',
      categoryLabel: json['categoryLabel'] ?? 'Insiden',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      locationName: json['locationName'] ?? '',
      lat: (json['lat'] is num) ? (json['lat'] as num).toDouble() : 5.1802,
      lng: (json['lng'] is num) ? (json['lng'] as num).toDouble() : 97.1420,
      timestamp: json['timestamp'] ?? DateTime.now().toIso8601String(),
      status: json['status'] ?? 'pending',
      urgency: json['urgency'] ?? 'medium',
      isAnonymous: json['isAnonymous'] == true || json['isAnonymous'] == 'true',
      reporterName: json['reporterName'] ?? 'Warga',
      reporterPhone: json['reporterPhone'] ?? '',
      mediaUrl: json['mediaUrl'] ?? '',
      mediaType: json['mediaType'] ?? 'image',
      dispatcherNotes: json['dispatcherNotes'] ?? '',
    );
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
      'urgency': urgency,
      'isAnonymous': isAnonymous,
      'reporterName': reporterName,
      'reporterPhone': reporterPhone,
      'mediaUrl': mediaUrl,
      'mediaType': mediaType,
      'dispatcherNotes': dispatcherNotes,
    };
  }
}
