import 'package:dartz/dartz.dart';

import 'package:scan_me_app/core/error/failue.dart';
import 'package:scan_me_app/features/auth/auth_bloc/auth_bloc.dart';
import 'package:scan_me_app/features/auth/domain/entities/user_entity.dart';

abstract class IAuthRepository {
  /// **EN KRİTİK KISIM 1: STATUS STREAM'İ**
  /// Bu stream, kimlik doğrulama durumundaki (`authenticated`, `unauthenticated`)
  /// anlık değişiklikleri yayınlar.
  ///
  /// `AuthBloc`, bu stream'i dinleyerek tüm uygulamanın UI'ını
  /// (örn: LoginPage -> HomePage geçişi) reaktif olarak günceller.
  Stream<AuthStatus> get status;
  Stream<UserEntity?> get user;

  /// Kullanıcıyı sisteme kaydeder.
  Future<Either<Failure, Unit>> register({
    required String username,
    required String email,
    required String password,
  });

  /// Kullanıcının sisteme giriş yapmasını sağlar.
  Future<Either<Failure, Unit>> login({
    required String email,
    required String password,
  });

  /// Kullanıcının oturumunu sonlandırır.
  Future<void> logout();

  Future<void> checkInitialAuthStatus();

  /// Kaynakları temizler (örn: StreamController).
  void dispose();
}
