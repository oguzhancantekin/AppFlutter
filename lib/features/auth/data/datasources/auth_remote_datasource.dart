import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failue.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import 'dtos/request/login_request_dto.dart';
import 'dtos/request/refresh_token_request_dto.dart';
import 'dtos/request/register_request_dto.dart';
import 'dtos/request/update_user_request_dto.dart';
import 'dtos/response/auth_response_dto.dart';
import 'dtos/response/refresh_token_response_dto.dart';
import 'dtos/response/user_dto.dart';

/// Interface for authentication remote data source
abstract class IAuthRemoteDatasource {
  /// Login with email and password
  Future<Either<Failure, AuthResponseDto>> login(LoginRequestDto request);

  /// Register new user
  Future<Either<Failure, AuthResponseDto>> register(RegisterRequestDto request);

  /// Get current user profile
  Future<Either<Failure, UserDto>> getCurrentUser();

  /// Refresh access token
  Future<Either<Failure, RefreshTokenResponseDto>> refreshToken(
    RefreshTokenRequestDto request,
  );

  /// Update user profile
  Future<Either<Failure, UserDto>> updateUser(UpdateUserRequestDto request);
}

/// Implementation of authentication remote data source
@LazySingleton(as: IAuthRemoteDatasource)
class AuthRemoteDatasourceImpl implements IAuthRemoteDatasource {
  final ApiClient _apiClient;

  AuthRemoteDatasourceImpl(this._apiClient);

  @override
  Future<Either<Failure, AuthResponseDto>> login(
    LoginRequestDto request,
  ) async {
    return await _apiClient.post<AuthResponseDto>(
      ApiEndpoints.login,
      data: request.toJson(),
      fromJson: (json) => AuthResponseDto.fromJson(json as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, AuthResponseDto>> register(
    RegisterRequestDto request,
  ) async {
    return await _apiClient.post<AuthResponseDto>(
      ApiEndpoints.register,
      data: request.toJson(),
      fromJson: (json) => AuthResponseDto.fromJson(json as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, UserDto>> getCurrentUser() async {
    return await _apiClient.get<UserDto>(
      ApiEndpoints.getMe,
      fromJson: (json) => UserDto.fromJson(json as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, RefreshTokenResponseDto>> refreshToken(
    RefreshTokenRequestDto request,
  ) async {
    return await _apiClient.post<RefreshTokenResponseDto>(
      ApiEndpoints.refreshToken,
      data: request.toJson(),
      fromJson: (json) =>
          RefreshTokenResponseDto.fromJson(json as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, UserDto>> updateUser(
    UpdateUserRequestDto request,
  ) async {
    return await _apiClient.put<UserDto>(
      ApiEndpoints.updateProfile,
      data: request.toJson(),
      fromJson: (json) => UserDto.fromJson(json as Map<String, dynamic>),
    );
  }
}
