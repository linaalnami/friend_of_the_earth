class RecyclingLocation {
  final String id;
  final String title;
  final double latitude;
  final double longitude;
  final String type; // 'bin', 'center'
  final double distanceKm;

  RecyclingLocation({
    required this.id,
    required this.title,
    required this.latitude,
    required this.longitude,
    required this.type,
    required this.distanceKm,
  });

  factory RecyclingLocation.fromMap(Map<String, dynamic> map) {
    return RecyclingLocation(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      latitude: (map['latitude'] ?? 0.0).toDouble(),
      longitude: (map['longitude'] ?? 0.0).toDouble(),
      type: map['type'] ?? 'bin',
      distanceKm: (map['distanceKm'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'latitude': latitude,
      'longitude': longitude,
      'type': type,
      'distanceKm': distanceKm,
    };
  }
}
