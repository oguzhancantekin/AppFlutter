// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:connectivity_plus/connectivity_plus.dart' as _i895;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:scan_me_app/core/injection/modules/register_module.dart'
    as _i140;
import 'package:scan_me_app/core/network/api_client.dart' as _i112;
import 'package:scan_me_app/core/storage/secure_storage_service.dart' as _i602;
import 'package:scan_me_app/features/auth/auth_bloc/auth_bloc.dart' as _i997;
import 'package:scan_me_app/features/auth/data/datasources/auth_remote_datasource.dart'
    as _i129;
import 'package:scan_me_app/features/auth/data/repositories/auth_repositories.dart'
    as _i798;
import 'package:scan_me_app/features/auth/domain/repositories/repositories.dart'
    as _i446;
import 'package:scan_me_app/features/auth/login/presentation/bloc/login_bloc.dart'
    as _i16;
import 'package:scan_me_app/features/auth/register/presentation/bloc/register_bloc.dart'
    as _i734;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.lazySingleton<_i895.Connectivity>(() => registerModule.connectivity);
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => registerModule.secureStorage,
    );
    gh.lazySingleton<_i112.ApiClient>(
      () => _i112.ApiClient(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i602.SecureStorageService>(
      () => _i602.SecureStorageService(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i129.IAuthRemoteDatasource>(
      () => _i129.AuthRemoteDatasourceImpl(gh<_i112.ApiClient>()),
    );
    gh.lazySingleton<_i446.IAuthRepository>(
      () => _i798.AuthRepositoryImpl(
        gh<_i129.IAuthRemoteDatasource>(),
        gh<_i602.SecureStorageService>(),
      ),
    );
    gh.factory<_i997.AuthBloc>(
      () => _i997.AuthBloc(gh<_i446.IAuthRepository>()),
    );
    gh.factory<_i734.RegisterBloc>(
      () => _i734.RegisterBloc(gh<_i446.IAuthRepository>()),
    );
    gh.factory<_i16.LoginBloc>(
      () => _i16.LoginBloc(gh<_i446.IAuthRepository>()),
    );
    return this;
  }
}

class _$RegisterModule extends _i140.RegisterModule {}
