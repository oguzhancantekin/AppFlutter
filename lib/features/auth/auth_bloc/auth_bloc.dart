import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:scan_me_app/features/auth/domain/entities/user_entity.dart';
import 'package:scan_me_app/features/auth/domain/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'auth_event.dart';

part 'auth_state.dart';

@injectable
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final IAuthRepository _authRepository;
  late StreamSubscription<AuthStatus> _authStatusSubscription;
  // IAuthRepository deki Stream<AuthStatus> Ü DİNLER.

  AuthBloc(this._authRepository) : super(const AuthState.unauthenticated()) {
    on<AuthStatusChanged>(_onAuthStatusChanged);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);

    // Repository'deki stream'i dinlemeye başla
    _authStatusSubscription = _authRepository.status.listen(
      (status) => add(AuthStatusChanged(status)), //fonksiyon eklendi
    );
  }

  void _onAuthStatusChanged(AuthStatusChanged event, Emitter<AuthState> emit) {
    // AuthStatus değişmesi go router GoRouterRefreshStream i tetikler o da redirect i tetikler

    switch (event.status) {
      case AuthStatus.unknown:
        emit(const AuthState.unknown());
        break;
      case AuthStatus.unauthenticated:
        emit(const AuthState.unauthenticated());
        break;
      case AuthStatus.authenticated:
        emit(const AuthState.authenticated());
        // 'unknown' durumunda state'i değiştirmeyebiliriz,
        // çünkü @preResolve sayesinde bu durum UI'a hiç ulaşmayacak.
        break;
    }
  }

  void _onAuthLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) {
    _authRepository.logout();
  }

  @override
  Future<void> close() {
    _authStatusSubscription.cancel();
    return super.close();
  }
}
