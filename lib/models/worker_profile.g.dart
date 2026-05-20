// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worker_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$WorkerProfileImpl _$$WorkerProfileImplFromJson(Map<String, dynamic> json) =>
    _$WorkerProfileImpl(
      id: json['id'] as String,
      fullName: json['full_name'] as String,
      phone: json['phone'] as String,
      photoUrl: json['photo_url'] as String?,
      bio: json['bio'] as String?,
      skills: _skillsFromJson(json['skills'] as List),
      hourlyRate: (json['hourly_rate'] as num).toDouble(),
      city: json['city'] as String,
      isAvailable: json['is_available'] as bool,
      averageRating: (json['average_rating'] as num).toDouble(),
      completedBookingsCount: (json['completed_bookings_count'] as num).toInt(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$$WorkerProfileImplToJson(_$WorkerProfileImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'full_name': instance.fullName,
      'phone': instance.phone,
      'photo_url': instance.photoUrl,
      'bio': instance.bio,
      'skills': _skillsToJson(instance.skills),
      'hourly_rate': instance.hourlyRate,
      'city': instance.city,
      'is_available': instance.isAvailable,
      'average_rating': instance.averageRating,
      'completed_bookings_count': instance.completedBookingsCount,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'updated_at': instance.updatedAt.toIso8601String(),
    };
