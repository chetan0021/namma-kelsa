// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rating.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$RatingImpl _$$RatingImplFromJson(Map<String, dynamic> json) => _$RatingImpl(
      id: json['id'] as String,
      bookingId: json['booking_id'] as String,
      workerId: json['worker_id'] as String,
      customerId: json['customer_id'] as String,
      score: (json['score'] as num).toInt(),
      reviewText: json['review_text'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$RatingImplToJson(_$RatingImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'booking_id': instance.bookingId,
      'worker_id': instance.workerId,
      'customer_id': instance.customerId,
      'score': instance.score,
      'review_text': instance.reviewText,
      'created_at': instance.createdAt.toIso8601String(),
    };
