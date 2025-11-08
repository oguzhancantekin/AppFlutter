import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import 'package:scan_me_app/core/error/failue.dart';
import 'package:scan_me_app/core/storage/secure_storage_service.dart';
import 'package:scan_me_app/features/auth/auth_bloc/auth_bloc.dart';
import 'package:scan_me_app/features/auth/domain/repositories/repositories.dart';
import '../../domain/entities/user_entity.dart';
import '../datasources/auth_remote_datasource.dart';
import '../datasources/dtos/request/login_request_dto.dart';
import '../datasources/dtos/request/register_request_dto.dart';
import '../datasources/dtos/response/user_dto.dart';
import '../models/user_model.dart';

@LazySingleton(as: IAuthRepository)
class AuthRepositoryImpl implements IAuthRepository {
  final IAuthRemoteDatasource _remoteDatasource;
  final SecureStorageService _secureStorageService;

  late final StreamController<AuthStatus> _statusController;
  late final StreamController<UserEntity?> _userController;

  AuthRepositoryImpl(this._remoteDatasource, this._secureStorageService) {
    _statusController = StreamController<AuthStatus>.broadcast();
    _userController = StreamController<UserEntity?>.broadcast();
    checkInitialAuthStatus();
  }

  // --- PUBLIC GETTERS ---
  @override
  Stream<AuthStatus> get status => _statusController.stream;

  @override
  Stream<UserEntity?> get user => _userController.stream;

  @override
  Future<void> checkInitialAuthStatus() async {
    _statusController.add(AuthStatus.unknown);
    _userController.add(null);

    final token = await _secureStorageService.readAccessToken();
    if (token == null || token.isEmpty) {
      _statusController.add(AuthStatus.unauthenticated);
      return;
    }
    await _fetchAndBroadcastUser();
  }

  @override
  void dispose() {
    _statusController.close();
    _userController.close();
  }

  @override
  Future<Either<Failure, Unit>> login({
    required String email,
    required String password,
  }) async {
    final requestDto = LoginRequestDto(
      email: email,
      password: password,
    );

    final result = await _remoteDatasource.login(requestDto);
    return result.fold(
      (failure) => left(failure),
      (authResponseDto) {
        return _handleSuccessfulAuth(
          authResponseDto.accessToken,
          authResponseDto.refreshToken,
        );
      },
    );
  }

  @override
  Future<void> logout() async {
    await _secureStorageService.deleteAllTokens();
    _statusController.add(AuthStatus.unauthenticated);
    _userController.add(null);
  }

  @override
  Future<Either<Failure, Unit>> register({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      final requestDto = RegisterRequestDto(
        username: username,
        email: email,
        password: password,
      );

      final result = await _remoteDatasource.register(requestDto);
      return result.fold(
        (failure) => left(failure),
        (authResponseDto) {
          return _handleSuccessfulAuth(
            authResponseDto.accessToken,
            authResponseDto.refreshToken,
          );
        },
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        return left(
          const EmailAlreadyInUseFailure(
            'Bu e-posta adresi zaten kullanılıyor.',
          ),
        );
      }
      return left(ServerFailure(e.message ?? 'Bilinmeyen bir sunucu hatası.'));
    } catch (e) {
      return left(UnexpectedFailure(e.toString()));
    }
  }

  // --- YARDIMCI METODLAR ---

  Future<Either<Failure, Unit>> _handleSuccessfulAuth(
    String accessToken,
    String refreshToken,
  ) async {
    await _secureStorageService.saveTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
    await _fetchAndBroadcastUser();
    return right(unit);
  }

  Future<void> _fetchAndBroadcastUser() async {
    final userResult = await _remoteDatasource.getCurrentUser();

    userResult.fold(
      (failure) {
        logout();
      },
      (userDto) {
        final userModel = userDto.toModel();
        final userEntity = userModel.toEntity();
        _statusController.add(AuthStatus.authenticated);
        _userController.add(userEntity);
      },
    );
  }
}
