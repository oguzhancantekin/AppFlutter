import 'package:json_annotation/json_annotation.dart';

part 'update_user_request_dto.g.dart';

@JsonSerializable()
class UpdateUserRequestDto {
  final String? username;
  final String? email;

  const UpdateUserRequestDto({
    this.username,
    this.email,
  });

  factory UpdateUserRequestDto.fromJson(Map<String, dynamic> json) =>
      _$UpdateUserRequestDtoFromJson(json);

  Map<String, dynamic> toJson() {
    final json = _$UpdateUserRequestDtoToJson(this);
    // Null değerleri kaldır (PATCH request için önemli)
    json.removeWhere((key, value) => value == null);
    return json;
  }
}
