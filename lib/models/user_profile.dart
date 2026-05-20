import 'package:freezed_annotation/freezed_annotation.dart';
import 'enums.dart';

part 'user_profile.freezed.dart';
part 'user_profile.g.dart';

/// Custom [JsonConverter] that maps between [UserRole] and its snake_case
/// DB string representation using the enum's own [toJson]/[userRoleFromJson].
class _UserRoleConverter implements JsonConverter<UserRole, String> {
  const _UserRoleConverter();

  @override
  UserRole fromJson(String json) => userRoleFromJson(json);

  @override
  String toJson(UserRole role) => role.toJson();
}

@freezed
class UserProfile with _$UserProfile {
  const factory UserProfile({
    required String id,
    @JsonKey(name: 'full_name') required String fullName,
    required String email,
    required String phone,
    @_UserRoleConverter() required UserRole role,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _UserProfile;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);
}
