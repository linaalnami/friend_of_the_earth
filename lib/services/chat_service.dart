import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/chat_message.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _chatsCollection => _firestore.collection('chats');

  /// Stream of chat messages for a specific user, ordered by timestamp.
  Stream<List<ChatMessage>> getMessages(String userId) {
    return _chatsCollection
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                ChatMessage.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  /// Add a message to Firestore.
  Future<void> addMessage(ChatMessage message) async {
    await _chatsCollection.doc(message.id).set(message.toMap());
  }

  /// Upload an image to the server and return the relative path.
  Future<String> uploadImage(String filePath) async {
    final uploadUri = Uri.parse('${ApiConfig.aiServerBaseUrl}/upload');
    final uploadRequest = http.MultipartRequest('POST', uploadUri);
    uploadRequest.files
        .add(await http.MultipartFile.fromPath('file', filePath));

    final streamedResponse = await uploadRequest.send().timeout(
          const Duration(seconds: 30),
        );
    final uploadResponse = await http.Response.fromStream(streamedResponse);

    if (uploadResponse.statusCode == 200) {
      final responseData = json.decode(uploadResponse.body);
      return responseData['path']; // relative path, e.g. /uploads/abc.jpg
    } else {
      throw Exception('Image upload failed: ${uploadResponse.body}');
    }
  }

  /// Send image to AI and get classification result text.
  Future<String> classifyImage(String filePath) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiConfig.aiServerBaseUrl}${ApiConfig.classifyEndpoint}'),
    );
    request.files.add(await http.MultipartFile.fromPath('file', filePath));

    final streamedResponse =
        await request.send().timeout(ApiConfig.aiTimeout);
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);

      final localCnn =
          data['local_cnn_prediction'] as Map<String, dynamic>? ?? {};
      final gemini =
          data['gemini_prediction'] as Map<String, dynamic>? ?? {};

      final cnnClass = localCnn['classification'] ?? 'Unknown';
      final cnnConf = localCnn['confidence'];
      final geminiClass = gemini['classification'] ?? '';
      final suggestions = gemini['suggestions'] as List<dynamic>? ?? [];

      final buffer = StringBuffer();
      buffer.writeln('🔍 Classification Result:');
      if (cnnConf != null) {
        buffer.writeln(
            '• CNN: $cnnClass (${(cnnConf * 100).toStringAsFixed(1)}%)');
      } else {
        buffer.writeln('• CNN: $cnnClass');
      }
      if (geminiClass.isNotEmpty) {
        buffer.writeln('• AI: $geminiClass');
      }
      if (suggestions.isNotEmpty) {
        buffer.writeln('');
        buffer.writeln('♻️ Suggestions:');
        for (final s in suggestions) {
          buffer.writeln('  • $s');
        }
      }
      return buffer.toString().trim();
    } else {
      throw Exception('AI classification failed (${response.statusCode})');
    }
  }
}
