import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MediaService {
  final ImagePicker _picker = ImagePicker();
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Pick an image from local device gallery
  Future<File?> pickImageFromGallery() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (image != null) return File(image.path);
    return null;
  }

  /// Pick short video from local gallery for TikTok-style feeds
  Future<File?> pickVideoFromGallery() async {
    final XFile? video = await _picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(minutes: 2),
    );
    if (video != null) return File(video.path);
    return null;
  }

  /// Upload file to targeted Supabase Storage Bucket
  Future<String?> uploadMedia({
    required File file,
    required String bucketName,
    required String folderPath,
  }) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';
      final fullPath = '$folderPath/$fileName';

      await _supabase.storage.from(bucketName).upload(
        fullPath,
        file,
        fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
      );

      return _supabase.storage.from(bucketName).getPublicUrl(fullPath);
    } catch (e) {
      debugPrint('Media Upload Error: $e');
      return null;
    }
  }
}