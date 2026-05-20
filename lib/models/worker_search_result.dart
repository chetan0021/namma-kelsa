import 'package:freezed_annotation/freezed_annotation.dart';

import 'enums.dart';

part 'worker_search_result.freezed.dart';
part 'worker_search_result.g.dart';

// ---------------------------------------------------------------------------
// Converter: DB TEXT[] → List<SkillCategory>
// ---------------------------------------------------------------------------

/// Converts between the database `TEXT[]` representation (list of strings)
/// and `List<SkillCategory>`.
class SkillListConverter
    implements JsonConverter<List<SkillCategory>, List<dynamic>> {
  const SkillListConverter();

  @override
  List<SkillCategory> fromJson(List<dynamic> json) =>
      json.map((e) => skillCategoryFromJson(e as String)).toList();

  @override
  List<dynamic> toJson(List<SkillCategory> skills) =>
      skills.map((s) => s.toJson()).toList();
}

// ---------------------------------------------------------------------------
// WorkerSearchResult
// ---------------------------------------------------------------------------

@freezed
class WorkerSearchResult with _$WorkerSearchResult {
  const factory WorkerSearchResult({
    @JsonKey(name: 'worker_id') required String workerId,
    @JsonKey(name: 'full_name') required String fullName,
    @JsonKey(name: 'photo_url') String? photoUrl,
    @SkillListConverter() required List<SkillCategory> skills,
    @JsonKey(name: 'average_rating') required double averageRating,
    @JsonKey(name: 'hourly_rate') required double hourlyRate,
    @JsonKey(name: 'distance_km') required double distanceKm,
  }) = _WorkerSearchResult;

  factory WorkerSearchResult.fromJson(Map<String, dynamic> json) =>
      _$WorkerSearchResultFromJson(json);
}
