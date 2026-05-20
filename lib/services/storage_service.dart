import 'dart:io';

import 'package:mime/mime.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants.dart';
import '../core/exceptions.dart';
import '../core/supabase_client.dart';

/// Handles uploading worker profile photos to Supabase Storage.
///
/// Requirements: 2.5, 2.6, 2.7, 2.8
class StorageService {
  /// Validates [imageFile] for MIME type and size, then uploads it to the
  /// `profile-photos` bucket under `{userId}/avatar.{ext}`.
  ///
  /// Returns the public URL of the uploaded photo.
  ///
  /// Throws [StorageException] if:
  /// - The file is not a JPEG or PNG image (Requirement 2.7).
  /// - The file exceeds 5 MB (Requirement 2.8).
  ///
  /// Throws [StorageException] if the Supabase upload fails.
  Future<String> uploadProfilePhoto({
    required String userId,
    required File imageFile,
  }) async {
    // 1. Validate MIME type (Requirement 2.7)
    final mimeType = lookupMimeType(imageFile.path);
    if (mimeType != 'image/jpeg' && mimeType != 'image/png') {
      throw const StorageException('Only JPEG and PNG images are supported.');
    }

    // 2. Validate file size ≤ 5 MB (Requirement 2.8)
    const int maxSizeBytes = 5242880; // 5 * 1024 * 1024
    final int fileSize = imageFile.lengthSync();
    if (fileSize > maxSizeBytes) {
      throw const StorageException('Image size must not exceed 5 MB.');
    }

    // 3. Determine file extension from MIME type
    final String ext = mimeType == 'image/jpeg' ? 'jpg' : 'png';

    // 4. Upload to Supabase Storage with upsert to overwrite any existing photo
    final String storagePath = '$userId/avatar.$ext';
    try {
      await supabaseClient.storage.from(kProfilePhotosBucket).upload(
            storagePath,
            imageFile,
            fileOptions: const FileOptions(upsert: true),
          );
    } on StorageException {
      rethrow;
    } on Exception catch (e) {
      throw StorageException('Failed to upload profile photo: $e');
    }

    // 5. Return the public URL
    final String publicUrl = supabaseClient.storage
        .from(kProfilePhotosBucket)
        .getPublicUrl(storagePath);

    return publicUrl;
  }
}
