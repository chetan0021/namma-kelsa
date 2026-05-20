// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$BookingImpl _$$BookingImplFromJson(Map<String, dynamic> json) =>
    _$BookingImpl(
      id: json['id'] as String,
      customerId: json['customer_id'] as String,
      workerId: json['worker_id'] as String,
      jobDescription: json['job_description'] as String,
      preferredDate:
          const _DateOnlyConverter().fromJson(json['preferred_date'] as Object),
      preferredStartTime: const _TimeConverter()
          .fromJson(json['preferred_start_time'] as Object),
      status:
          const _BookingStatusConverter().fromJson(json['status'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      workerName: json['worker_name'] as String?,
      workerPhotoUrl: json['worker_photo_url'] as String?,
      workerPhone: json['worker_phone'] as String?,
      customerName: json['customer_name'] as String?,
    );

Map<String, dynamic> _$$BookingImplToJson(_$BookingImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'customer_id': instance.customerId,
      'worker_id': instance.workerId,
      'job_description': instance.jobDescription,
      'preferred_date':
          const _DateOnlyConverter().toJson(instance.preferredDate),
      'preferred_start_time':
          const _TimeConverter().toJson(instance.preferredStartTime),
      'status': const _BookingStatusConverter().toJson(instance.status),
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'worker_name': instance.workerName,
      'worker_photo_url': instance.workerPhotoUrl,
      'worker_phone': instance.workerPhone,
      'customer_name': instance.customerName,
    };
