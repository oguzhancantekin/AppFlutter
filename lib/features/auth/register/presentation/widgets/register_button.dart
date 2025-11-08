import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/register_bloc.dart';

class RegisterButton extends StatelessWidget {
  const RegisterButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RegisterBloc, RegisterState>(
      buildWhen: (previous, current) =>
          previous.isFormValid != current.isFormValid ||
          previous.status != current.status,
      builder: (context, state) {
        return state.status == FormStatus.loading
            ? const CircularProgressIndicator()
            : SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: state.isFormValid
                      ? () => context.read<RegisterBloc>().add(
                          RegisterSubmitted(),
                        )
                      : null,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('KAYIT OL'),
                ),
              );
      },
    );
  }
}
