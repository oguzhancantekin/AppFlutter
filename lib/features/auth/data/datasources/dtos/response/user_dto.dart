import 'package:json_annotation/json_annotation.dart';
import '../../../models/user_model.dart';

part 'user_dto.g.dart';

@JsonSerializable()
class UserDto {
  final String id;
  final String username;
  final String email;

  @JsonKey(name: 'created_at')
  final String createdAt;

  @JsonKey(name: 'updated_at')
  final String updatedAt;

  @JsonKey(name: 'email_verified')
  final bool emailVerified;

  @JsonKey(name: 'is_active')
  final bool isActive;

  const UserDto({
    required this.id,
    required this.username,
    required this.email,
    required this.createdAt,
    required this.updatedAt,
    this.emailVerified = false,
    this.isActive = true,
  });

  factory UserDto.fromJson(Map<String, dynamic> json) =>
      _$UserDtoFromJson(json);

  Map<String, dynamic> toJson() => _$UserDtoToJson(this);
}

/// Extension to convert UserDto to UserModel
extension UserDtoX on UserDto {
  UserModel toModel() {
    return UserModel(
      id: id,
      username: username,
      email: email,
      createdAt: createdAt,
      updatedAt: updatedAt,
      emailVerified: emailVerified,
      isActive: isActive,
    );
  }
}
