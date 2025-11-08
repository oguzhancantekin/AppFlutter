import 'package:json_annotation/json_annotation.dart';

part 'error_response_dto.g.dart';

@JsonSerializable()
class ErrorResponseDto {
  final String message;

  @JsonKey(name: 'status_code')
  final int? statusCode;

  @JsonKey(name: 'errors')
  final Map<String, dynamic>? errors;

  final String? error;

  const ErrorResponseDto({
    required this.message,
    this.statusCode,
    this.errors,
    this.error,
  });

  factory ErrorResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ErrorResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ErrorResponseDtoToJson(this);

  /// Validation hatalarını string listesi olarak döndürür
  List<String> getValidationErrors() {
    if (errors == null) return [];

    final List<String> errorMessages = [];
    errors!.forEach((field, value) {
      if (value is List) {
        errorMessages.addAll(value.map((e) => e.toString()));
      } else if (value is String) {
        errorMessages.add(value);
      }
    });
    return errorMessages;
  }

  /// Tüm hataları tek bir string olarak döndürür
  String getFullErrorMessage() {
    final validationErrors = getValidationErrors();
    if (validationErrors.isNotEmpty) {
      return validationErrors.join('\n');
    }
    return message;
  }
}
