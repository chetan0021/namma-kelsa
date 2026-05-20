// lib/models/worker_profile.dart
//
// Requirements: 2.1, 3.7, 4.6
// Design: Data Models — WorkerProfile
//
// The DB table `worker_profiles` stores:
//   - snake_case column names  → mapped via @JsonKey
//   - skills as TEXT[]         → converted to/from List<SkillCategory>
//   - location as GEOGRAPHY    → Supabase returns lat/lng separately when
//     selected via PostGIS helpers; the model exposes them as nullable doubles.
//     When reading from the raw `worker_profiles` row the location column is
//     NOT returned as lat/lng, so latitude/longitude default to null unless
//     explicitly provided (e.g. from the search RPC result).

import 'package:freezed_annotation/freezed_annotation.dart';

import 'enums.dart';

part 'worker_profile.freezed.dart';
part 'worker_profile.g.dart';

// ---------------------------------------------------------------------------
// JSON converters for skills (TEXT[] ↔ List<SkillCategory>)
// ---------------------------------------------------------------------------

/// Converts a JSON array of skill strings (from the DB `TEXT[]` column) into
/// a [List<SkillCategory>].
List<SkillCategory> _skillsFromJson(List<dynamic> json) =>
    json.map((e) => skillCategoryFromJson(e as String)).toList();

/// Converts a [List<SkillCategory>] back to a list of strings for JSON/DB.
List<String> _skillsToJson(List<SkillCategory> skills) =>
    skills.map((s) => s.toJson()).toList();

// ---------------------------------------------------------------------------
// WorkerProfile
// ---------------------------------------------------------------------------

@freezed
class WorkerProfile with _$WorkerProfile {
  const factory WorkerProfile({
    /// Primary key — equals the Supabase auth UID.
    required String id,

    /// Worker's display name. DB column: `full_name`.
    @JsonKey(name: 'full_name') required String fullName,

    /// Contact phone number.
    required String phone,

    /// Optional CDN URL for the profile photo. DB column: `photo_url`.
    @JsonKey(name: 'photo_url') String? photoUrl,

    /// Optional short biography (≤ 500 chars).
    String? bio,

    /// Skill categories offered. DB column: `skills` (TEXT[]).
    @JsonKey(fromJson: _skillsFromJson, toJson: _skillsToJson)
    required List<SkillCategory> skills,

    /// Hourly rate in local currency. DB column: `hourly_rate`.
    @JsonKey(name: 'hourly_rate') required double hourlyRate,

    /// City where the worker operates.
    required String city,

    /// Whether the worker is currently accepting bookings. DB column: `is_available`.
    @JsonKey(name: 'is_available') required bool isAvailable,

    /// Computed average rating (0.00–5.00). DB column: `average_rating`.
    @JsonKey(name: 'average_rating') required double averageRating,

    /// Total number of completed bookings. DB column: `completed_bookings_count`.
    @JsonKey(name: 'completed_bookings_count')
    required int completedBookingsCount,

    /// GPS latitude. Not a direct DB column (the DB stores a PostGIS
    /// GEOGRAPHY point in `location`); populated from RPC results or
    /// explicit projection. Nullable when not available.
    double? latitude,

    /// GPS longitude. See [latitude] note above.
    double? longitude,

    /// Timestamp of the last profile update. DB column: `updated_at`.
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _WorkerProfile;

  factory WorkerProfile.fromJson(Map<String, dynamic> json) =>
      _$WorkerProfileFromJson(json);
}
