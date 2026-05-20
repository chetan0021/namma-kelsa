// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worker_search_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$WorkerSearchResultImpl _$$WorkerSearchResultImplFromJson(
        Map<String, dynamic> json) =>
    _$WorkerSearchResultImpl(
      workerId: json['worker_id'] as String,
      fullName: json['full_name'] as String,
      photoUrl: json['photo_url'] as String?,
      skills: const SkillListConverter().fromJson(json['skills'] as List),
      averageRating: (json['average_rating'] as num).toDouble(),
      hourlyRate: (json['hourly_rate'] as num).toDouble(),
      distanceKm: (json['distance_km'] as num).toDouble(),
    );

Map<String, dynamic> _$$WorkerSearchResultImplToJson(
        _$WorkerSearchResultImpl instance) =>
    <String, dynamic>{
      'worker_id': instance.workerId,
      'full_name': instance.fullName,
      'photo_url': instance.photoUrl,
      'skills': const SkillListConverter().toJson(instance.skills),
      'average_rating': instance.averageRating,
      'hourly_rate': instance.hourlyRate,
      'distance_km': instance.distanceKm,
    };
