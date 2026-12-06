class PointsTransaction {
  final String id;
  final String userId;
  final String type; // 'earn', 'spend'
  final int points;
  final DateTime timestamp;
  final String reason;

  PointsTransaction({
    required this.id,
    required this.userId,
    required this.type,
    required this.points,
    required this.timestamp,
    required this.reason,
  });

  factory PointsTransaction.fromMap(Map<String, dynamic> map) {
    return PointsTransaction(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      type: map['type'] ?? 'earn',
      points: map['points'] ?? 0,
      timestamp: map['timestamp'] is String
          ? DateTime.parse(map['timestamp'])
          : (map['timestamp'] as dynamic).toDate(),
      reason: map['reason'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'type': type,
      'points': points,
      'timestamp': timestamp,
      'reason': reason,
    };
  }
}
