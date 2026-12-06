import 'classification_result.dart';

class WasteReport {
  final String id;
  final String reporterId;
  final String imagePath;
  final double latitude;
  final double longitude;
  final String? description;
  final String? address;
  final String? topic;
  String status; // 'pending', 'approved', 'rejected', 'resolved'
  final String ticketNumber;
  final DateTime submittedAt;
  DateTime? municipalityResponseAt;
  final ClassificationResult? classification;

  WasteReport({
    required this.id,
    required this.reporterId,
    required this.imagePath,
    required this.latitude,
    required this.longitude,
    this.description,
    this.address,
    this.topic,
    required this.status,
    required this.ticketNumber,
    required this.submittedAt,
    this.municipalityResponseAt,
    this.classification,
  });

  factory WasteReport.fromMap(Map<String, dynamic> map) {
    return WasteReport(
      id: map['id'] ?? '',
      reporterId: map['reporterId'] ?? '',
      imagePath: map['imagePath'] ?? '',
      latitude: (map['latitude'] ?? 0.0).toDouble(),
      longitude: (map['longitude'] ?? 0.0).toDouble(),
      description: map['description'],
      address: map['address'],
      topic: map['topic'],
      status: map['status'] ?? 'pending',
      ticketNumber: map['ticketNumber'] ?? '',
      submittedAt: map['submittedAt'] is String
          ? DateTime.parse(map['submittedAt']) // Handle String for old data
          : (map['submittedAt'] as dynamic).toDate(), // Handle Timestamp
      municipalityResponseAt: map['municipalityResponseAt'] != null
          ? (map['municipalityResponseAt'] is String
              ? DateTime.parse(map['municipalityResponseAt'])
              : (map['municipalityResponseAt'] as dynamic).toDate())
          : null,
      classification: map['classification'] != null ? ClassificationResult.fromMap(map['classification']) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'reporterId': reporterId,
      'imagePath': imagePath,
      'latitude': latitude,
      'longitude': longitude,
      'description': description,
      'address': address,
      'topic': topic,
      'status': status,
      'ticketNumber': ticketNumber,
      'submittedAt': submittedAt, // Firestore can handle DateTime
      'municipalityResponseAt': municipalityResponseAt,
      'classification': classification?.toMap(),
    };
  }

  void markApproved() {
    status = 'approved';
    municipalityResponseAt = DateTime.now();
  }

  void markRejected() {
    status = 'rejected';
    municipalityResponseAt = DateTime.now();
  }

  void markResolved() {
    status = 'resolved';
    municipalityResponseAt = DateTime.now();
  }
}
