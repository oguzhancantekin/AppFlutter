import 'package:scan_me_app/core/injection/injection.dart';
import 'package:scan_me_app/features/auth/login/presentation/bloc/login_bloc.dart';
import 'package:scan_me_app/features/auth/login/presentation/widgets/login_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:scan_me_app/features/scan_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isNavigating = false;

  void _navigateToRegister(BuildContext context) {
    if (_isNavigating) return;

    setState(() => _isNavigating = true);
    context.pop();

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
      appBar: AppBar(title: const Text('Giriş Yap')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: BlocProvider(
          create: (context) => getIt<LoginBloc>(),
          child: BlocListener<LoginBloc, LoginState>(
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
                    const SnackBar(content: Text('Giriş başarılı!')),
                  );
              }
            },
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 48),
                  const _EmailInput(),
                  const SizedBox(height: 16),
                  const _PasswordInput(),
                  const SizedBox(height: 32),
                  //const LoginButton(),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48), // Genişlesin
                      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () {
                      // Tıklandığında direkt ScanPage'e git
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ScanPage()),
                      );
                    },
                    child: const Text('Giriş Yap (Test -> Scan Page)'),
                  ),    
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Hesabın yok mu?'),
                      TextButton(
                        onPressed: _isNavigating ? null : () => _navigateToRegister(context),
                        child: const Text('Kayıt Ol'),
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

class _EmailInput extends StatelessWidget {
  const _EmailInput();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginBloc, LoginState>(
      buildWhen: (previous, current) => previous.email != current.email,
      builder: (context, state) {
        return TextField(
          onChanged: (value) =>
              context.read<LoginBloc>().add(EmailChanged(value)),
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
    return BlocBuilder<LoginBloc, LoginState>(
      buildWhen: (previous, current) => previous.password != current.password,
      builder: (context, state) {
        return TextField(
          onChanged: (value) =>
              context.read<LoginBloc>().add(PasswordChanged(value)),
          obscureText: _obscureText,
          decoration: InputDecoration(
            labelText: 'Şifre',
            helperText: 'En az 6 karakter olmalı',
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
