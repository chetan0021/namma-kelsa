/// Profile photo picker widget.
///
/// Shows the worker's current profile photo (or a placeholder avatar).
/// Tapping the widget opens the image picker; the selected image is uploaded
/// via [StorageService] and the URL is passed back via [onPhotoUploaded].
///
/// Requirements: 2.5–2.8
library profile_photo_picker;

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/exceptions.dart';
import '../../../services/storage_service.dart';

class ProfilePhotoPicker extends ConsumerStatefulWidget {
  const ProfilePhotoPicker({
    required this.userId,
    required this.currentPhotoUrl,
    required this.onPhotoUploaded,
    super.key,
  });

  final String userId;
  final String? currentPhotoUrl;
  final ValueChanged<String> onPhotoUploaded;

  @override
  ConsumerState<ProfilePhotoPicker> createState() => _ProfilePhotoPickerState();
}

class _ProfilePhotoPickerState extends ConsumerState<ProfilePhotoPicker> {
  bool _uploading = false;

  Future<void> _pickAndUpload() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    setState(() => _uploading = true);
    try {
      final url = await StorageService().uploadProfilePhoto(
            userId: widget.userId,
            imageFile: File(picked.path),
          );
      widget.onPhotoUploaded(url);
    } on StorageException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        children: [
          GestureDetector(
            onTap: _uploading ? null : _pickAndUpload,
            child: CircleAvatar(
              radius: 52,
              backgroundColor:
                  Theme.of(context).colorScheme.primaryContainer,
              backgroundImage: widget.currentPhotoUrl != null
                  ? NetworkImage(widget.currentPhotoUrl!)
                  : null,
              child: widget.currentPhotoUrl == null
                  ? Icon(
                      Icons.person,
                      size: 52,
                      color:
                          Theme.of(context).colorScheme.onPrimaryContainer,
                    )
                  : null,
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(6),
              child: _uploading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.edit, size: 16, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
