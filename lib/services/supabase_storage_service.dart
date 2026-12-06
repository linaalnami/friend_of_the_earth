import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseStorageService {
  static const String _bucketName = 'report-images';

  SupabaseClient get _client => Supabase.instance.client;

  Future<String> uploadReportImage({
    required String filePath,
    required String reportId,
  }) async {
    final file = File(filePath);
    final fileExt = filePath.split('.').last;
    final fileName =
        '${reportId}_${DateTime.now().millisecondsSinceEpoch}.$fileExt';
    final storagePath = 'reports/$fileName';

    await _client.storage.from(_bucketName).upload(
          storagePath,
          file,
          fileOptions: const FileOptions(
            cacheControl: '3600',
            upsert: true,
          ),
        );

    final publicUrl =
        _client.storage.from(_bucketName).getPublicUrl(storagePath);

    return publicUrl;
  }

  Future<void> deleteReportImage(String imageUrl) async {
    try {
      final uri = Uri.parse(imageUrl);
      final pathSegments = uri.pathSegments;
      final bucketIndex =
          pathSegments.indexOf('object') + 2; // skip 'object/public'
      if (bucketIndex < pathSegments.length) {
        final storagePath =
            pathSegments.sublist(bucketIndex + 1).join('/'); // skip bucket name
        await _client.storage.from(_bucketName).remove([storagePath]);
      }
    } catch (e) {
      // Silently fail on delete
    }
  }
}
