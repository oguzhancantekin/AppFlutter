import 'package:equatable/equatable.dart';
import 'package:scan_me_app/features/auth/domain/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'register_event.dart';
part 'register_state.dart';

@injectable
class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  final IAuthRepository _authRepository;

  RegisterBloc(this._authRepository) : super(const RegisterState()) {
    on<UsernameChanged>(_onUsernameChanged);
    on<EmailChanged>(_onEmailChanged);
    on<PasswordChanged>(_onPasswordChanged);
    on<RegisterSubmitted>(_onRegisterSubmitted);
  }

  void _onUsernameChanged(UsernameChanged event, Emitter<RegisterState> emit) {
    emit(state.copyWith(username: event.username));
  }

  void _onEmailChanged(EmailChanged event, Emitter<RegisterState> emit) {
    emit(state.copyWith(email: event.email));
  }

  void _onPasswordChanged(PasswordChanged event, Emitter<RegisterState> emit) {
    emit(state.copyWith(password: event.password));
  }

  Future<void> _onRegisterSubmitted(
    RegisterSubmitted event,
    Emitter<RegisterState> emit,
  ) async {
    if (!state.isFormValid) return;

    emit(state.copyWith(status: FormStatus.loading));

    final result = await _authRepository.register(
      username: state.username,
      email: state.email,
      password: state.password,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: FormStatus.failure,
          errorMessage: failure.toString(), // veya failure.message
        ),
      ),
      (_) => emit(state.copyWith(status: FormStatus.success)),
    );
  }
}
