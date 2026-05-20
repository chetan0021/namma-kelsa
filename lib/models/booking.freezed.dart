// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'booking.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

Booking _$BookingFromJson(Map<String, dynamic> json) {
  return _Booking.fromJson(json);
}

/// @nodoc
mixin _$Booking {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'customer_id')
  String get customerId => throw _privateConstructorUsedError;
  @JsonKey(name: 'worker_id')
  String get workerId => throw _privateConstructorUsedError;
  @JsonKey(name: 'job_description')
  String get jobDescription => throw _privateConstructorUsedError;
  @JsonKey(name: 'preferred_date')
  @_DateOnlyConverter()
  DateTime get preferredDate => throw _privateConstructorUsedError;
  @JsonKey(name: 'preferred_start_time')
  @_TimeConverter()
  DateTime get preferredStartTime => throw _privateConstructorUsedError;
  @_BookingStatusConverter()
  BookingStatus get status => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'updated_at')
  DateTime? get updatedAt =>
      throw _privateConstructorUsedError; // Joined fields (populated on fetch, not stored in bookings table)
  @JsonKey(name: 'worker_name')
  String? get workerName => throw _privateConstructorUsedError;
  @JsonKey(name: 'worker_photo_url')
  String? get workerPhotoUrl => throw _privateConstructorUsedError;
  @JsonKey(name: 'worker_phone')
  String? get workerPhone => throw _privateConstructorUsedError;
  @JsonKey(name: 'customer_name')
  String? get customerName => throw _privateConstructorUsedError;

  /// Serializes this Booking to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Booking
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BookingCopyWith<Booking> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BookingCopyWith<$Res> {
  factory $BookingCopyWith(Booking value, $Res Function(Booking) then) =
      _$BookingCopyWithImpl<$Res, Booking>;
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'customer_id') String customerId,
      @JsonKey(name: 'worker_id') String workerId,
      @JsonKey(name: 'job_description') String jobDescription,
      @JsonKey(name: 'preferred_date')
      @_DateOnlyConverter()
      DateTime preferredDate,
      @JsonKey(name: 'preferred_start_time')
      @_TimeConverter()
      DateTime preferredStartTime,
      @_BookingStatusConverter() BookingStatus status,
      @JsonKey(name: 'created_at') DateTime createdAt,
      @JsonKey(name: 'updated_at') DateTime? updatedAt,
      @JsonKey(name: 'worker_name') String? workerName,
      @JsonKey(name: 'worker_photo_url') String? workerPhotoUrl,
      @JsonKey(name: 'worker_phone') String? workerPhone,
      @JsonKey(name: 'customer_name') String? customerName});
}

/// @nodoc
class _$BookingCopyWithImpl<$Res, $Val extends Booking>
    implements $BookingCopyWith<$Res> {
  _$BookingCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Booking
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? customerId = null,
    Object? workerId = null,
    Object? jobDescription = null,
    Object? preferredDate = null,
    Object? preferredStartTime = null,
    Object? status = null,
    Object? createdAt = null,
    Object? updatedAt = freezed,
    Object? workerName = freezed,
    Object? workerPhotoUrl = freezed,
    Object? workerPhone = freezed,
    Object? customerName = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      customerId: null == customerId
          ? _value.customerId
          : customerId // ignore: cast_nullable_to_non_nullable
              as String,
      workerId: null == workerId
          ? _value.workerId
          : workerId // ignore: cast_nullable_to_non_nullable
              as String,
      jobDescription: null == jobDescription
          ? _value.jobDescription
          : jobDescription // ignore: cast_nullable_to_non_nullable
              as String,
      preferredDate: null == preferredDate
          ? _value.preferredDate
          : preferredDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      preferredStartTime: null == preferredStartTime
          ? _value.preferredStartTime
          : preferredStartTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as BookingStatus,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      workerName: freezed == workerName
          ? _value.workerName
          : workerName // ignore: cast_nullable_to_non_nullable
              as String?,
      workerPhotoUrl: freezed == workerPhotoUrl
          ? _value.workerPhotoUrl
          : workerPhotoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      workerPhone: freezed == workerPhone
          ? _value.workerPhone
          : workerPhone // ignore: cast_nullable_to_non_nullable
              as String?,
      customerName: freezed == customerName
          ? _value.customerName
          : customerName // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$BookingImplCopyWith<$Res> implements $BookingCopyWith<$Res> {
  factory _$$BookingImplCopyWith(
          _$BookingImpl value, $Res Function(_$BookingImpl) then) =
      __$$BookingImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'customer_id') String customerId,
      @JsonKey(name: 'worker_id') String workerId,
      @JsonKey(name: 'job_description') String jobDescription,
      @JsonKey(name: 'preferred_date')
      @_DateOnlyConverter()
      DateTime preferredDate,
      @JsonKey(name: 'preferred_start_time')
      @_TimeConverter()
      DateTime preferredStartTime,
      @_BookingStatusConverter() BookingStatus status,
      @JsonKey(name: 'created_at') DateTime createdAt,
      @JsonKey(name: 'updated_at') DateTime? updatedAt,
      @JsonKey(name: 'worker_name') String? workerName,
      @JsonKey(name: 'worker_photo_url') String? workerPhotoUrl,
      @JsonKey(name: 'worker_phone') String? workerPhone,
      @JsonKey(name: 'customer_name') String? customerName});
}

/// @nodoc
class __$$BookingImplCopyWithImpl<$Res>
    extends _$BookingCopyWithImpl<$Res, _$BookingImpl>
    implements _$$BookingImplCopyWith<$Res> {
  __$$BookingImplCopyWithImpl(
      _$BookingImpl _value, $Res Function(_$BookingImpl) _then)
      : super(_value, _then);

  /// Create a copy of Booking
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? customerId = null,
    Object? workerId = null,
    Object? jobDescription = null,
    Object? preferredDate = null,
    Object? preferredStartTime = null,
    Object? status = null,
    Object? createdAt = null,
    Object? updatedAt = freezed,
    Object? workerName = freezed,
    Object? workerPhotoUrl = freezed,
    Object? workerPhone = freezed,
    Object? customerName = freezed,
  }) {
    return _then(_$BookingImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      customerId: null == customerId
          ? _value.customerId
          : customerId // ignore: cast_nullable_to_non_nullable
              as String,
      workerId: null == workerId
          ? _value.workerId
          : workerId // ignore: cast_nullable_to_non_nullable
              as String,
      jobDescription: null == jobDescription
          ? _value.jobDescription
          : jobDescription // ignore: cast_nullable_to_non_nullable
              as String,
      preferredDate: null == preferredDate
          ? _value.preferredDate
          : preferredDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      preferredStartTime: null == preferredStartTime
          ? _value.preferredStartTime
          : preferredStartTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as BookingStatus,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      workerName: freezed == workerName
          ? _value.workerName
          : workerName // ignore: cast_nullable_to_non_nullable
              as String?,
      workerPhotoUrl: freezed == workerPhotoUrl
          ? _value.workerPhotoUrl
          : workerPhotoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      workerPhone: freezed == workerPhone
          ? _value.workerPhone
          : workerPhone // ignore: cast_nullable_to_non_nullable
              as String?,
      customerName: freezed == customerName
          ? _value.customerName
          : customerName // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$BookingImpl implements _Booking {
  const _$BookingImpl(
      {required this.id,
      @JsonKey(name: 'customer_id') required this.customerId,
      @JsonKey(name: 'worker_id') required this.workerId,
      @JsonKey(name: 'job_description') required this.jobDescription,
      @JsonKey(name: 'preferred_date')
      @_DateOnlyConverter()
      required this.preferredDate,
      @JsonKey(name: 'preferred_start_time')
      @_TimeConverter()
      required this.preferredStartTime,
      @_BookingStatusConverter() required this.status,
      @JsonKey(name: 'created_at') required this.createdAt,
      @JsonKey(name: 'updated_at') this.updatedAt,
      @JsonKey(name: 'worker_name') this.workerName,
      @JsonKey(name: 'worker_photo_url') this.workerPhotoUrl,
      @JsonKey(name: 'worker_phone') this.workerPhone,
      @JsonKey(name: 'customer_name') this.customerName});

  factory _$BookingImpl.fromJson(Map<String, dynamic> json) =>
      _$$BookingImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'customer_id')
  final String customerId;
  @override
  @JsonKey(name: 'worker_id')
  final String workerId;
  @override
  @JsonKey(name: 'job_description')
  final String jobDescription;
  @override
  @JsonKey(name: 'preferred_date')
  @_DateOnlyConverter()
  final DateTime preferredDate;
  @override
  @JsonKey(name: 'preferred_start_time')
  @_TimeConverter()
  final DateTime preferredStartTime;
  @override
  @_BookingStatusConverter()
  final BookingStatus status;
  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @override
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;
// Joined fields (populated on fetch, not stored in bookings table)
  @override
  @JsonKey(name: 'worker_name')
  final String? workerName;
  @override
  @JsonKey(name: 'worker_photo_url')
  final String? workerPhotoUrl;
  @override
  @JsonKey(name: 'worker_phone')
  final String? workerPhone;
  @override
  @JsonKey(name: 'customer_name')
  final String? customerName;

  @override
  String toString() {
    return 'Booking(id: $id, customerId: $customerId, workerId: $workerId, jobDescription: $jobDescription, preferredDate: $preferredDate, preferredStartTime: $preferredStartTime, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, workerName: $workerName, workerPhotoUrl: $workerPhotoUrl, workerPhone: $workerPhone, customerName: $customerName)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BookingImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.customerId, customerId) ||
                other.customerId == customerId) &&
            (identical(other.workerId, workerId) ||
                other.workerId == workerId) &&
            (identical(other.jobDescription, jobDescription) ||
                other.jobDescription == jobDescription) &&
            (identical(other.preferredDate, preferredDate) ||
                other.preferredDate == preferredDate) &&
            (identical(other.preferredStartTime, preferredStartTime) ||
                other.preferredStartTime == preferredStartTime) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.workerName, workerName) ||
                other.workerName == workerName) &&
            (identical(other.workerPhotoUrl, workerPhotoUrl) ||
                other.workerPhotoUrl == workerPhotoUrl) &&
            (identical(other.workerPhone, workerPhone) ||
                other.workerPhone == workerPhone) &&
            (identical(other.customerName, customerName) ||
                other.customerName == customerName));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      customerId,
      workerId,
      jobDescription,
      preferredDate,
      preferredStartTime,
      status,
      createdAt,
      updatedAt,
      workerName,
      workerPhotoUrl,
      workerPhone,
      customerName);

  /// Create a copy of Booking
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BookingImplCopyWith<_$BookingImpl> get copyWith =>
      __$$BookingImplCopyWithImpl<_$BookingImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$BookingImplToJson(
      this,
    );
  }
}

abstract class _Booking implements Booking {
  const factory _Booking(
      {required final String id,
      @JsonKey(name: 'customer_id') required final String customerId,
      @JsonKey(name: 'worker_id') required final String workerId,
      @JsonKey(name: 'job_description') required final String jobDescription,
      @JsonKey(name: 'preferred_date')
      @_DateOnlyConverter()
      required final DateTime preferredDate,
      @JsonKey(name: 'preferred_start_time')
      @_TimeConverter()
      required final DateTime preferredStartTime,
      @_BookingStatusConverter() required final BookingStatus status,
      @JsonKey(name: 'created_at') required final DateTime createdAt,
      @JsonKey(name: 'updated_at') final DateTime? updatedAt,
      @JsonKey(name: 'worker_name') final String? workerName,
      @JsonKey(name: 'worker_photo_url') final String? workerPhotoUrl,
      @JsonKey(name: 'worker_phone') final String? workerPhone,
      @JsonKey(name: 'customer_name')
      final String? customerName}) = _$BookingImpl;

  factory _Booking.fromJson(Map<String, dynamic> json) = _$BookingImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'customer_id')
  String get customerId;
  @override
  @JsonKey(name: 'worker_id')
  String get workerId;
  @override
  @JsonKey(name: 'job_description')
  String get jobDescription;
  @override
  @JsonKey(name: 'preferred_date')
  @_DateOnlyConverter()
  DateTime get preferredDate;
  @override
  @JsonKey(name: 'preferred_start_time')
  @_TimeConverter()
  DateTime get preferredStartTime;
  @override
  @_BookingStatusConverter()
  BookingStatus get status;
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;
  @override
  @JsonKey(name: 'updated_at')
  DateTime?
      get updatedAt; // Joined fields (populated on fetch, not stored in bookings table)
  @override
  @JsonKey(name: 'worker_name')
  String? get workerName;
  @override
  @JsonKey(name: 'worker_photo_url')
  String? get workerPhotoUrl;
  @override
  @JsonKey(name: 'worker_phone')
  String? get workerPhone;
  @override
  @JsonKey(name: 'customer_name')
  String? get customerName;

  /// Create a copy of Booking
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BookingImplCopyWith<_$BookingImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
