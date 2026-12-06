import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a single chat message in the AI chatbot conversation.
///
/// [imagePath] stores only the relative path (e.g. "/uploads/abc.jpg").
/// When displaying, prepend [ApiConfig.aiServerBaseUrl] to form the full URL.
class ChatMessage {
  final String id;
  final String userId;
  final String text;
  final bool isUser;
  final String? imagePath; // relative path, no base URL
  final DateTime timestamp;

  ChatMessage({
    required this.id,
    required this.userId,
    required this.text,
    required this.isUser,
    this.imagePath,
    required this.timestamp,
  });

  factory ChatMessage.fromMap(Map<String, dynamic> map, String docId) {
    return ChatMessage(
      id: docId,
      userId: map['userId'] ?? '',
      text: map['text'] ?? '',
      isUser: map['isUser'] ?? true,
      imagePath: map['imagePath'],
      timestamp: map['timestamp'] != null
          ? (map['timestamp'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'text': text,
      'isUser': isUser,
      'imagePath': imagePath,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}
