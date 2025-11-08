import 'package:scan_me_app/core/injection/injection.dart';
import 'package:scan_me_app/core/navigation/go_router.dart';
import 'package:scan_me_app/features/auth/auth_bloc/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

void main() {
  configureDependencies();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<AuthBloc>(),
      child: const AppView(),
    );
  }
}

class AppView extends StatefulWidget {
  const AppView({super.key});

  @override
  State<AppView> createState() => _AppViewState();
}

class _AppViewState extends State<AppView> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createRouter(context.read<AuthBloc>());
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'BLoC & Injectable Demo',
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      routerConfig: _router,
    );
  }
}

/* class AppView2 extends StatefulWidget {
  const AppView2({super.key});

  @override
  State<AppView2> createState() => _AppViewState2();
}

class _AppViewState2 extends State<AppView2> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BLoC & Injectable Demo',
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      home: Scaffold(body: Column(children: [Text("data")])),
    );
  }
} */
