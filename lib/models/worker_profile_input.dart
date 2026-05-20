import 'dart:io';

import 'enums.dart';

/// Input data for creating or updating a worker profile.
///
/// This is a plain input class (no JSON serialisation needed) used to pass
/// data from the UI layer to [WorkerService.createOrUpdateProfile].
class WorkerProfileInput {
  final String fullName;
  final String phone;

  /// Optional photo file to upload to Supabase Storage.
  final File? photoFile;

  final String? bio;
  final List<SkillCategory> skills;
  final double hourlyRate;
  final String city;

  /// Optional GPS latitude for location-based search.
  final double? latitude;

  /// Optional GPS longitude for location-based search.
  final double? longitude;

  const WorkerProfileInput({
    required this.fullName,
    required this.phone,
    this.photoFile,
    this.bio,
    required this.skills,
    required this.hourlyRate,
    required this.city,
    this.latitude,
    this.longitude,
  });
}
