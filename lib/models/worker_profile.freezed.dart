// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'worker_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

WorkerProfile _$WorkerProfileFromJson(Map<String, dynamic> json) {
  return _WorkerProfile.fromJson(json);
}

/// @nodoc
mixin _$WorkerProfile {
  /// Primary key — equals the Supabase auth UID.
  String get id => throw _privateConstructorUsedError;

  /// Worker's display name. DB column: `full_name`.
  @JsonKey(name: 'full_name')
  String get fullName => throw _privateConstructorUsedError;

  /// Contact phone number.
  String get phone => throw _privateConstructorUsedError;

  /// Optional CDN URL for the profile photo. DB column: `photo_url`.
  @JsonKey(name: 'photo_url')
  String? get photoUrl => throw _privateConstructorUsedError;

  /// Optional short biography (≤ 500 chars).
  String? get bio => throw _privateConstructorUsedError;

  /// Skill categories offered. DB column: `skills` (TEXT[]).
  @JsonKey(fromJson: _skillsFromJson, toJson: _skillsToJson)
  List<SkillCategory> get skills => throw _privateConstructorUsedError;

  /// Hourly rate in local currency. DB column: `hourly_rate`.
  @JsonKey(name: 'hourly_rate')
  double get hourlyRate => throw _privateConstructorUsedError;

  /// City where the worker operates.
  String get city => throw _privateConstructorUsedError;

  /// Whether the worker is currently accepting bookings. DB column: `is_available`.
  @JsonKey(name: 'is_available')
  bool get isAvailable => throw _privateConstructorUsedError;

  /// Computed average rating (0.00–5.00). DB column: `average_rating`.
  @JsonKey(name: 'average_rating')
  double get averageRating => throw _privateConstructorUsedError;

  /// Total number of completed bookings. DB column: `completed_bookings_count`.
  @JsonKey(name: 'completed_bookings_count')
  int get completedBookingsCount => throw _privateConstructorUsedError;

  /// GPS latitude. Not a direct DB column (the DB stores a PostGIS
  /// GEOGRAPHY point in `location`); populated from RPC results or
  /// explicit projection. Nullable when not available.
  double? get latitude => throw _privateConstructorUsedError;

  /// GPS longitude. See [latitude] note above.
  double? get longitude => throw _privateConstructorUsedError;

  /// Timestamp of the last profile update. DB column: `updated_at`.
  @JsonKey(name: 'updated_at')
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this WorkerProfile to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of WorkerProfile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $WorkerProfileCopyWith<WorkerProfile> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $WorkerProfileCopyWith<$Res> {
  factory $WorkerProfileCopyWith(
          WorkerProfile value, $Res Function(WorkerProfile) then) =
      _$WorkerProfileCopyWithImpl<$Res, WorkerProfile>;
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'full_name') String fullName,
      String phone,
      @JsonKey(name: 'photo_url') String? photoUrl,
      String? bio,
      @JsonKey(fromJson: _skillsFromJson, toJson: _skillsToJson)
      List<SkillCategory> skills,
      @JsonKey(name: 'hourly_rate') double hourlyRate,
      String city,
      @JsonKey(name: 'is_available') bool isAvailable,
      @JsonKey(name: 'average_rating') double averageRating,
      @JsonKey(name: 'completed_bookings_count') int completedBookingsCount,
      double? latitude,
      double? longitude,
      @JsonKey(name: 'updated_at') DateTime updatedAt});
}

/// @nodoc
class _$WorkerProfileCopyWithImpl<$Res, $Val extends WorkerProfile>
    implements $WorkerProfileCopyWith<$Res> {
  _$WorkerProfileCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of WorkerProfile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? fullName = null,
    Object? phone = null,
    Object? photoUrl = freezed,
    Object? bio = freezed,
    Object? skills = null,
    Object? hourlyRate = null,
    Object? city = null,
    Object? isAvailable = null,
    Object? averageRating = null,
    Object? completedBookingsCount = null,
    Object? latitude = freezed,
    Object? longitude = freezed,
    Object? updatedAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      fullName: null == fullName
          ? _value.fullName
          : fullName // ignore: cast_nullable_to_non_nullable
              as String,
      phone: null == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
      photoUrl: freezed == photoUrl
          ? _value.photoUrl
          : photoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      bio: freezed == bio
          ? _value.bio
          : bio // ignore: cast_nullable_to_non_nullable
              as String?,
      skills: null == skills
          ? _value.skills
          : skills // ignore: cast_nullable_to_non_nullable
              as List<SkillCategory>,
      hourlyRate: null == hourlyRate
          ? _value.hourlyRate
          : hourlyRate // ignore: cast_nullable_to_non_nullable
              as double,
      city: null == city
          ? _value.city
          : city // ignore: cast_nullable_to_non_nullable
              as String,
      isAvailable: null == isAvailable
          ? _value.isAvailable
          : isAvailable // ignore: cast_nullable_to_non_nullable
              as bool,
      averageRating: null == averageRating
          ? _value.averageRating
          : averageRating // ignore: cast_nullable_to_non_nullable
              as double,
      completedBookingsCount: null == completedBookingsCount
          ? _value.completedBookingsCount
          : completedBookingsCount // ignore: cast_nullable_to_non_nullable
              as int,
      latitude: freezed == latitude
          ? _value.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double?,
      longitude: freezed == longitude
          ? _value.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double?,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$WorkerProfileImplCopyWith<$Res>
    implements $WorkerProfileCopyWith<$Res> {
  factory _$$WorkerProfileImplCopyWith(
          _$WorkerProfileImpl value, $Res Function(_$WorkerProfileImpl) then) =
      __$$WorkerProfileImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'full_name') String fullName,
      String phone,
      @JsonKey(name: 'photo_url') String? photoUrl,
      String? bio,
      @JsonKey(fromJson: _skillsFromJson, toJson: _skillsToJson)
      List<SkillCategory> skills,
      @JsonKey(name: 'hourly_rate') double hourlyRate,
      String city,
      @JsonKey(name: 'is_available') bool isAvailable,
      @JsonKey(name: 'average_rating') double averageRating,
      @JsonKey(name: 'completed_bookings_count') int completedBookingsCount,
      double? latitude,
      double? longitude,
      @JsonKey(name: 'updated_at') DateTime updatedAt});
}

/// @nodoc
class __$$WorkerProfileImplCopyWithImpl<$Res>
    extends _$WorkerProfileCopyWithImpl<$Res, _$WorkerProfileImpl>
    implements _$$WorkerProfileImplCopyWith<$Res> {
  __$$WorkerProfileImplCopyWithImpl(
      _$WorkerProfileImpl _value, $Res Function(_$WorkerProfileImpl) _then)
      : super(_value, _then);

  /// Create a copy of WorkerProfile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? fullName = null,
    Object? phone = null,
    Object? photoUrl = freezed,
    Object? bio = freezed,
    Object? skills = null,
    Object? hourlyRate = null,
    Object? city = null,
    Object? isAvailable = null,
    Object? averageRating = null,
    Object? completedBookingsCount = null,
    Object? latitude = freezed,
    Object? longitude = freezed,
    Object? updatedAt = null,
  }) {
    return _then(_$WorkerProfileImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      fullName: null == fullName
          ? _value.fullName
          : fullName // ignore: cast_nullable_to_non_nullable
              as String,
      phone: null == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
      photoUrl: freezed == photoUrl
          ? _value.photoUrl
          : photoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      bio: freezed == bio
          ? _value.bio
          : bio // ignore: cast_nullable_to_non_nullable
              as String?,
      skills: null == skills
          ? _value._skills
          : skills // ignore: cast_nullable_to_non_nullable
              as List<SkillCategory>,
      hourlyRate: null == hourlyRate
          ? _value.hourlyRate
          : hourlyRate // ignore: cast_nullable_to_non_nullable
              as double,
      city: null == city
          ? _value.city
          : city // ignore: cast_nullable_to_non_nullable
              as String,
      isAvailable: null == isAvailable
          ? _value.isAvailable
          : isAvailable // ignore: cast_nullable_to_non_nullable
              as bool,
      averageRating: null == averageRating
          ? _value.averageRating
          : averageRating // ignore: cast_nullable_to_non_nullable
              as double,
      completedBookingsCount: null == completedBookingsCount
          ? _value.completedBookingsCount
          : completedBookingsCount // ignore: cast_nullable_to_non_nullable
              as int,
      latitude: freezed == latitude
          ? _value.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double?,
      longitude: freezed == longitude
          ? _value.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double?,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$WorkerProfileImpl implements _WorkerProfile {
  const _$WorkerProfileImpl(
      {required this.id,
      @JsonKey(name: 'full_name') required this.fullName,
      required this.phone,
      @JsonKey(name: 'photo_url') this.photoUrl,
      this.bio,
      @JsonKey(fromJson: _skillsFromJson, toJson: _skillsToJson)
      required final List<SkillCategory> skills,
      @JsonKey(name: 'hourly_rate') required this.hourlyRate,
      required this.city,
      @JsonKey(name: 'is_available') required this.isAvailable,
      @JsonKey(name: 'average_rating') required this.averageRating,
      @JsonKey(name: 'completed_bookings_count')
      required this.completedBookingsCount,
      this.latitude,
      this.longitude,
      @JsonKey(name: 'updated_at') required this.updatedAt})
      : _skills = skills;

  factory _$WorkerProfileImpl.fromJson(Map<String, dynamic> json) =>
      _$$WorkerProfileImplFromJson(json);

  /// Primary key — equals the Supabase auth UID.
  @override
  final String id;

  /// Worker's display name. DB column: `full_name`.
  @override
  @JsonKey(name: 'full_name')
  final String fullName;

  /// Contact phone number.
  @override
  final String phone;

  /// Optional CDN URL for the profile photo. DB column: `photo_url`.
  @override
  @JsonKey(name: 'photo_url')
  final String? photoUrl;

  /// Optional short biography (≤ 500 chars).
  @override
  final String? bio;

  /// Skill categories offered. DB column: `skills` (TEXT[]).
  final List<SkillCategory> _skills;

  /// Skill categories offered. DB column: `skills` (TEXT[]).
  @override
  @JsonKey(fromJson: _skillsFromJson, toJson: _skillsToJson)
  List<SkillCategory> get skills {
    if (_skills is EqualUnmodifiableListView) return _skills;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_skills);
  }

  /// Hourly rate in local currency. DB column: `hourly_rate`.
  @override
  @JsonKey(name: 'hourly_rate')
  final double hourlyRate;

  /// City where the worker operates.
  @override
  final String city;

  /// Whether the worker is currently accepting bookings. DB column: `is_available`.
  @override
  @JsonKey(name: 'is_available')
  final bool isAvailable;

  /// Computed average rating (0.00–5.00). DB column: `average_rating`.
  @override
  @JsonKey(name: 'average_rating')
  final double averageRating;

  /// Total number of completed bookings. DB column: `completed_bookings_count`.
  @override
  @JsonKey(name: 'completed_bookings_count')
  final int completedBookingsCount;

  /// GPS latitude. Not a direct DB column (the DB stores a PostGIS
  /// GEOGRAPHY point in `location`); populated from RPC results or
  /// explicit projection. Nullable when not available.
  @override
  final double? latitude;

  /// GPS longitude. See [latitude] note above.
  @override
  final double? longitude;

  /// Timestamp of the last profile update. DB column: `updated_at`.
  @override
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  @override
  String toString() {
    return 'WorkerProfile(id: $id, fullName: $fullName, phone: $phone, photoUrl: $photoUrl, bio: $bio, skills: $skills, hourlyRate: $hourlyRate, city: $city, isAvailable: $isAvailable, averageRating: $averageRating, completedBookingsCount: $completedBookingsCount, latitude: $latitude, longitude: $longitude, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$WorkerProfileImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.fullName, fullName) ||
                other.fullName == fullName) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.photoUrl, photoUrl) ||
                other.photoUrl == photoUrl) &&
            (identical(other.bio, bio) || other.bio == bio) &&
            const DeepCollectionEquality().equals(other._skills, _skills) &&
            (identical(other.hourlyRate, hourlyRate) ||
                other.hourlyRate == hourlyRate) &&
            (identical(other.city, city) || other.city == city) &&
            (identical(other.isAvailable, isAvailable) ||
                other.isAvailable == isAvailable) &&
            (identical(other.averageRating, averageRating) ||
                other.averageRating == averageRating) &&
            (identical(other.completedBookingsCount, completedBookingsCount) ||
                other.completedBookingsCount == completedBookingsCount) &&
            (identical(other.latitude, latitude) ||
                other.latitude == latitude) &&
            (identical(other.longitude, longitude) ||
                other.longitude == longitude) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      fullName,
      phone,
      photoUrl,
      bio,
      const DeepCollectionEquality().hash(_skills),
      hourlyRate,
      city,
      isAvailable,
      averageRating,
      completedBookingsCount,
      latitude,
      longitude,
      updatedAt);

  /// Create a copy of WorkerProfile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$WorkerProfileImplCopyWith<_$WorkerProfileImpl> get copyWith =>
      __$$WorkerProfileImplCopyWithImpl<_$WorkerProfileImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$WorkerProfileImplToJson(
      this,
    );
  }
}

abstract class _WorkerProfile implements WorkerProfile {
  const factory _WorkerProfile(
          {required final String id,
          @JsonKey(name: 'full_name') required final String fullName,
          required final String phone,
          @JsonKey(name: 'photo_url') final String? photoUrl,
          final String? bio,
          @JsonKey(fromJson: _skillsFromJson, toJson: _skillsToJson)
          required final List<SkillCategory> skills,
          @JsonKey(name: 'hourly_rate') required final double hourlyRate,
          required final String city,
          @JsonKey(name: 'is_available') required final bool isAvailable,
          @JsonKey(name: 'average_rating') required final double averageRating,
          @JsonKey(name: 'completed_bookings_count')
          required final int completedBookingsCount,
          final double? latitude,
          final double? longitude,
          @JsonKey(name: 'updated_at') required final DateTime updatedAt}) =
      _$WorkerProfileImpl;

  factory _WorkerProfile.fromJson(Map<String, dynamic> json) =
      _$WorkerProfileImpl.fromJson;

  /// Primary key — equals the Supabase auth UID.
  @override
  String get id;

  /// Worker's display name. DB column: `full_name`.
  @override
  @JsonKey(name: 'full_name')
  String get fullName;

  /// Contact phone number.
  @override
  String get phone;

  /// Optional CDN URL for the profile photo. DB column: `photo_url`.
  @override
  @JsonKey(name: 'photo_url')
  String? get photoUrl;

  /// Optional short biography (≤ 500 chars).
  @override
  String? get bio;

  /// Skill categories offered. DB column: `skills` (TEXT[]).
  @override
  @JsonKey(fromJson: _skillsFromJson, toJson: _skillsToJson)
  List<SkillCategory> get skills;

  /// Hourly rate in local currency. DB column: `hourly_rate`.
  @override
  @JsonKey(name: 'hourly_rate')
  double get hourlyRate;

  /// City where the worker operates.
  @override
  String get city;

  /// Whether the worker is currently accepting bookings. DB column: `is_available`.
  @override
  @JsonKey(name: 'is_available')
  bool get isAvailable;

  /// Computed average rating (0.00–5.00). DB column: `average_rating`.
  @override
  @JsonKey(name: 'average_rating')
  double get averageRating;

  /// Total number of completed bookings. DB column: `completed_bookings_count`.
  @override
  @JsonKey(name: 'completed_bookings_count')
  int get completedBookingsCount;

  /// GPS latitude. Not a direct DB column (the DB stores a PostGIS
  /// GEOGRAPHY point in `location`); populated from RPC results or
  /// explicit projection. Nullable when not available.
  @override
  double? get latitude;

  /// GPS longitude. See [latitude] note above.
  @override
  double? get longitude;

  /// Timestamp of the last profile update. DB column: `updated_at`.
  @override
  @JsonKey(name: 'updated_at')
  DateTime get updatedAt;

  /// Create a copy of WorkerProfile
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$WorkerProfileImplCopyWith<_$WorkerProfileImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
