// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'worker_search_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

WorkerSearchResult _$WorkerSearchResultFromJson(Map<String, dynamic> json) {
  return _WorkerSearchResult.fromJson(json);
}

/// @nodoc
mixin _$WorkerSearchResult {
  @JsonKey(name: 'worker_id')
  String get workerId => throw _privateConstructorUsedError;
  @JsonKey(name: 'full_name')
  String get fullName => throw _privateConstructorUsedError;
  @JsonKey(name: 'photo_url')
  String? get photoUrl => throw _privateConstructorUsedError;
  @SkillListConverter()
  List<SkillCategory> get skills => throw _privateConstructorUsedError;
  @JsonKey(name: 'average_rating')
  double get averageRating => throw _privateConstructorUsedError;
  @JsonKey(name: 'hourly_rate')
  double get hourlyRate => throw _privateConstructorUsedError;
  @JsonKey(name: 'distance_km')
  double get distanceKm => throw _privateConstructorUsedError;

  /// Serializes this WorkerSearchResult to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of WorkerSearchResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $WorkerSearchResultCopyWith<WorkerSearchResult> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $WorkerSearchResultCopyWith<$Res> {
  factory $WorkerSearchResultCopyWith(
          WorkerSearchResult value, $Res Function(WorkerSearchResult) then) =
      _$WorkerSearchResultCopyWithImpl<$Res, WorkerSearchResult>;
  @useResult
  $Res call(
      {@JsonKey(name: 'worker_id') String workerId,
      @JsonKey(name: 'full_name') String fullName,
      @JsonKey(name: 'photo_url') String? photoUrl,
      @SkillListConverter() List<SkillCategory> skills,
      @JsonKey(name: 'average_rating') double averageRating,
      @JsonKey(name: 'hourly_rate') double hourlyRate,
      @JsonKey(name: 'distance_km') double distanceKm});
}

/// @nodoc
class _$WorkerSearchResultCopyWithImpl<$Res, $Val extends WorkerSearchResult>
    implements $WorkerSearchResultCopyWith<$Res> {
  _$WorkerSearchResultCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of WorkerSearchResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? workerId = null,
    Object? fullName = null,
    Object? photoUrl = freezed,
    Object? skills = null,
    Object? averageRating = null,
    Object? hourlyRate = null,
    Object? distanceKm = null,
  }) {
    return _then(_value.copyWith(
      workerId: null == workerId
          ? _value.workerId
          : workerId // ignore: cast_nullable_to_non_nullable
              as String,
      fullName: null == fullName
          ? _value.fullName
          : fullName // ignore: cast_nullable_to_non_nullable
              as String,
      photoUrl: freezed == photoUrl
          ? _value.photoUrl
          : photoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      skills: null == skills
          ? _value.skills
          : skills // ignore: cast_nullable_to_non_nullable
              as List<SkillCategory>,
      averageRating: null == averageRating
          ? _value.averageRating
          : averageRating // ignore: cast_nullable_to_non_nullable
              as double,
      hourlyRate: null == hourlyRate
          ? _value.hourlyRate
          : hourlyRate // ignore: cast_nullable_to_non_nullable
              as double,
      distanceKm: null == distanceKm
          ? _value.distanceKm
          : distanceKm // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$WorkerSearchResultImplCopyWith<$Res>
    implements $WorkerSearchResultCopyWith<$Res> {
  factory _$$WorkerSearchResultImplCopyWith(_$WorkerSearchResultImpl value,
          $Res Function(_$WorkerSearchResultImpl) then) =
      __$$WorkerSearchResultImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'worker_id') String workerId,
      @JsonKey(name: 'full_name') String fullName,
      @JsonKey(name: 'photo_url') String? photoUrl,
      @SkillListConverter() List<SkillCategory> skills,
      @JsonKey(name: 'average_rating') double averageRating,
      @JsonKey(name: 'hourly_rate') double hourlyRate,
      @JsonKey(name: 'distance_km') double distanceKm});
}

/// @nodoc
class __$$WorkerSearchResultImplCopyWithImpl<$Res>
    extends _$WorkerSearchResultCopyWithImpl<$Res, _$WorkerSearchResultImpl>
    implements _$$WorkerSearchResultImplCopyWith<$Res> {
  __$$WorkerSearchResultImplCopyWithImpl(_$WorkerSearchResultImpl _value,
      $Res Function(_$WorkerSearchResultImpl) _then)
      : super(_value, _then);

  /// Create a copy of WorkerSearchResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? workerId = null,
    Object? fullName = null,
    Object? photoUrl = freezed,
    Object? skills = null,
    Object? averageRating = null,
    Object? hourlyRate = null,
    Object? distanceKm = null,
  }) {
    return _then(_$WorkerSearchResultImpl(
      workerId: null == workerId
          ? _value.workerId
          : workerId // ignore: cast_nullable_to_non_nullable
              as String,
      fullName: null == fullName
          ? _value.fullName
          : fullName // ignore: cast_nullable_to_non_nullable
              as String,
      photoUrl: freezed == photoUrl
          ? _value.photoUrl
          : photoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      skills: null == skills
          ? _value._skills
          : skills // ignore: cast_nullable_to_non_nullable
              as List<SkillCategory>,
      averageRating: null == averageRating
          ? _value.averageRating
          : averageRating // ignore: cast_nullable_to_non_nullable
              as double,
      hourlyRate: null == hourlyRate
          ? _value.hourlyRate
          : hourlyRate // ignore: cast_nullable_to_non_nullable
              as double,
      distanceKm: null == distanceKm
          ? _value.distanceKm
          : distanceKm // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$WorkerSearchResultImpl implements _WorkerSearchResult {
  const _$WorkerSearchResultImpl(
      {@JsonKey(name: 'worker_id') required this.workerId,
      @JsonKey(name: 'full_name') required this.fullName,
      @JsonKey(name: 'photo_url') this.photoUrl,
      @SkillListConverter() required final List<SkillCategory> skills,
      @JsonKey(name: 'average_rating') required this.averageRating,
      @JsonKey(name: 'hourly_rate') required this.hourlyRate,
      @JsonKey(name: 'distance_km') required this.distanceKm})
      : _skills = skills;

  factory _$WorkerSearchResultImpl.fromJson(Map<String, dynamic> json) =>
      _$$WorkerSearchResultImplFromJson(json);

  @override
  @JsonKey(name: 'worker_id')
  final String workerId;
  @override
  @JsonKey(name: 'full_name')
  final String fullName;
  @override
  @JsonKey(name: 'photo_url')
  final String? photoUrl;
  final List<SkillCategory> _skills;
  @override
  @SkillListConverter()
  List<SkillCategory> get skills {
    if (_skills is EqualUnmodifiableListView) return _skills;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_skills);
  }

  @override
  @JsonKey(name: 'average_rating')
  final double averageRating;
  @override
  @JsonKey(name: 'hourly_rate')
  final double hourlyRate;
  @override
  @JsonKey(name: 'distance_km')
  final double distanceKm;

  @override
  String toString() {
    return 'WorkerSearchResult(workerId: $workerId, fullName: $fullName, photoUrl: $photoUrl, skills: $skills, averageRating: $averageRating, hourlyRate: $hourlyRate, distanceKm: $distanceKm)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$WorkerSearchResultImpl &&
            (identical(other.workerId, workerId) ||
                other.workerId == workerId) &&
            (identical(other.fullName, fullName) ||
                other.fullName == fullName) &&
            (identical(other.photoUrl, photoUrl) ||
                other.photoUrl == photoUrl) &&
            const DeepCollectionEquality().equals(other._skills, _skills) &&
            (identical(other.averageRating, averageRating) ||
                other.averageRating == averageRating) &&
            (identical(other.hourlyRate, hourlyRate) ||
                other.hourlyRate == hourlyRate) &&
            (identical(other.distanceKm, distanceKm) ||
                other.distanceKm == distanceKm));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      workerId,
      fullName,
      photoUrl,
      const DeepCollectionEquality().hash(_skills),
      averageRating,
      hourlyRate,
      distanceKm);

  /// Create a copy of WorkerSearchResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$WorkerSearchResultImplCopyWith<_$WorkerSearchResultImpl> get copyWith =>
      __$$WorkerSearchResultImplCopyWithImpl<_$WorkerSearchResultImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$WorkerSearchResultImplToJson(
      this,
    );
  }
}

abstract class _WorkerSearchResult implements WorkerSearchResult {
  const factory _WorkerSearchResult(
          {@JsonKey(name: 'worker_id') required final String workerId,
          @JsonKey(name: 'full_name') required final String fullName,
          @JsonKey(name: 'photo_url') final String? photoUrl,
          @SkillListConverter() required final List<SkillCategory> skills,
          @JsonKey(name: 'average_rating') required final double averageRating,
          @JsonKey(name: 'hourly_rate') required final double hourlyRate,
          @JsonKey(name: 'distance_km') required final double distanceKm}) =
      _$WorkerSearchResultImpl;

  factory _WorkerSearchResult.fromJson(Map<String, dynamic> json) =
      _$WorkerSearchResultImpl.fromJson;

  @override
  @JsonKey(name: 'worker_id')
  String get workerId;
  @override
  @JsonKey(name: 'full_name')
  String get fullName;
  @override
  @JsonKey(name: 'photo_url')
  String? get photoUrl;
  @override
  @SkillListConverter()
  List<SkillCategory> get skills;
  @override
  @JsonKey(name: 'average_rating')
  double get averageRating;
  @override
  @JsonKey(name: 'hourly_rate')
  double get hourlyRate;
  @override
  @JsonKey(name: 'distance_km')
  double get distanceKm;

  /// Create a copy of WorkerSearchResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$WorkerSearchResultImplCopyWith<_$WorkerSearchResultImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
