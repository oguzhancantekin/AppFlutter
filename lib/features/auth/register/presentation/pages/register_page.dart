import 'package:scan_me_app/core/injection/injection.dart';
import 'package:scan_me_app/features/auth/register/presentation/bloc/register_bloc.dart';
import 'package:scan_me_app/features/auth/register/presentation/widgets/register_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  bool _isNavigating = false;

  void _navigateToLogin(BuildContext context) {
    if (_isNavigating) return;

    setState(() => _isNavigating = true);
    context.push('/login');

    // Reset flag after navigation completes
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() => _isNavigating = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kayıt Ol')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: BlocProvider(
          create: (context) => getIt<RegisterBloc>(),
          child: BlocListener<RegisterBloc, RegisterState>(
            listener: (context, state) {
              if (state.status == FormStatus.failure) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(state.errorMessage ?? 'Bir hata oluştu'),
                    ),
                  );
              } else if (state.status == FormStatus.success) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(content: Text('Kayıt başarılı!')),
                  );
              }
            },
            /* listenWhen: (previous, current) {
      return  previous.status != current.status;
      }, */
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const _UsernameInput(),
                  const SizedBox(height: 16),
                  const _EmailInput(),
                  const SizedBox(height: 16),
                  const _PasswordInput(),
                  const SizedBox(height: 32),
                  const RegisterButton(),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Hesabın var mı?'),
                      TextButton(
                        onPressed: _isNavigating
                            ? null
                            : () => _navigateToLogin(context),
                        child: const Text('Giriş Yap'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _UsernameInput extends StatelessWidget {
  const _UsernameInput();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RegisterBloc, RegisterState>(
      buildWhen: (previous, current) => previous.username != current.username,
      builder: (context, state) {
        return TextField(
          onChanged: (value) =>
              context.read<RegisterBloc>().add(UsernameChanged(value)),
          decoration: InputDecoration(
            labelText: 'Kullanıcı Adı',
            helperText: 'En az 4 karakter olmalı',
            errorText: state.username.isNotEmpty && !state.isUsernameValid
                ? 'Kullanıcı adı çok kısa'
                : null,
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.person),
          ),
        );
      },
    );
  }
}

class _EmailInput extends StatelessWidget {
  const _EmailInput();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RegisterBloc, RegisterState>(
      buildWhen: (previous, current) => previous.email != current.email,
      builder: (context, state) {
        return TextField(
          onChanged: (value) =>
              context.read<RegisterBloc>().add(EmailChanged(value)),
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: 'E-posta',
            helperText: 'Geçerli bir e-posta adresi',
            errorText: state.email.isNotEmpty && !state.isEmailValid
                ? 'Geçersiz e-posta adresi'
                : null,
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.email),
          ),
        );
      },
    );
  }
}

class _PasswordInput extends StatefulWidget {
  const _PasswordInput();

  @override
  State<_PasswordInput> createState() => _PasswordInputState();
}

class _PasswordInputState extends State<_PasswordInput> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RegisterBloc, RegisterState>(
      buildWhen: (previous, current) => previous.password != current.password,
      builder: (context, state) {
        return TextField(
          onChanged: (value) =>
              context.read<RegisterBloc>().add(PasswordChanged(value)),
          obscureText: _obscureText,
          decoration: InputDecoration(
            labelText: 'Şifre',
            helperText: 'En az 7 karakter olmalı',
            errorText: state.password.isNotEmpty && !state.isPasswordValid
                ? 'Şifre çok kısa'
                : null,
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.lock),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureText ? Icons.visibility : Icons.visibility_off,
              ),
              onPressed: () => setState(() => _obscureText = !_obscureText),
            ),
          ),
        );
      },
    );
  }
}
