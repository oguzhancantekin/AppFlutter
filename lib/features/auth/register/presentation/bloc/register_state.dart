part of 'register_bloc.dart';

enum FormStatus { initial, loading, success, failure }

class RegisterState extends Equatable {
  const RegisterState({
    this.username = '',
    this.email = '',
    this.password = '',
    this.status = FormStatus.initial,
    this.errorMessage,
  });

  final String username;
  final String email;
  final String password;
  final FormStatus status;
  final String? errorMessage;

  bool get isUsernameValid => username.length > 3;
  bool get isEmailValid {
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    return emailRegex.hasMatch(email);
  }

  bool get isPasswordValid => password.length > 6;

  bool get isFormValid => isUsernameValid && isEmailValid && isPasswordValid;

  RegisterState copyWith({
    String? username,
    String? email,
    String? password,
    FormStatus? status,
    String? errorMessage,
  }) {
    return RegisterState(
      username: username ?? this.username,
      email: email ?? this.email,
      password: password ?? this.password,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [username, email, password, status, errorMessage];
}
