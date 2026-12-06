import 'package:cloud_firestore/cloud_firestore.dart';

class User {
  final String id;
  final String name;
  final String email;
  final String location;
  final String role; // 'user' or 'admin'
  int points;
  int imagesUploaded;
  int reportsSubmitted;
  final bool isBlocked;
  final DateTime joinedAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.location,
    this.role = 'user',
    this.points = 0,
    this.imagesUploaded = 0,
    this.reportsSubmitted = 0,
    this.isBlocked = false,
    required this.joinedAt,
  });

  factory User.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return User(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      location: data['location'] ?? '',
      role: data['role'] ?? 'user',
      points: data['points'] ?? 0,
      imagesUploaded: data['imagesUploaded'] ?? 0,
      reportsSubmitted: data['reportsSubmitted'] ?? 0,
      isBlocked: data['isBlocked'] ?? false,
      joinedAt: data['joinedAt'] != null
          ? (data['joinedAt'] is String
              ? DateTime.parse(data['joinedAt'])
              : (data['joinedAt'] as dynamic).toDate())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'location': location,
      'role': role,
      'points': points,
      'imagesUploaded': imagesUploaded,
      'reportsSubmitted': reportsSubmitted,
      'isBlocked': isBlocked,
      'joinedAt': joinedAt.toIso8601String(),
    };
  }

  // Keeping existing fromJson/toJson for compatibility if needed, but updated
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      location: json['location'] ?? '',
      role: json['role'] ?? 'user',
      points: json['points'] ?? 0,
      imagesUploaded: json['imagesUploaded'] ?? 0,
      reportsSubmitted: json['reportsSubmitted'] ?? 0,
      isBlocked: json['isBlocked'] ?? false,
      joinedAt: json['joinedAt'] != null
          ? DateTime.parse(json['joinedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'location': location,
      'role': role,
      'points': points,
      'imagesUploaded': imagesUploaded,
      'reportsSubmitted': reportsSubmitted,
      'isBlocked': isBlocked,
      'joinedAt': joinedAt.toIso8601String(),
    };
  }

  void addPoints(int amount) {
    points += amount;
  }

  void redeemPoints(int amount) {
    if (points >= amount) {
      points -= amount;
    }
  }
}
