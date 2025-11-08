import 'package:scan_me_app/core/navigation/go_router_refresh_stream.dart';
import 'package:scan_me_app/core/navigation/navigation_service.dart';
import 'package:scan_me_app/features/auth/auth_bloc/auth_bloc.dart';
import 'package:scan_me_app/features/auth/login/presentation/pages/login_page.dart';
import 'package:scan_me_app/features/auth/register/presentation/pages/register_page.dart';
import 'package:scan_me_app/features/home/home_page.dart';
import 'package:scan_me_app/features/splash/splash_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

GoRouter createRouter(AuthBloc authBloc) {
  return GoRouter(
    navigatorKey: NavigationService.navigatorKey,
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(
      authBloc
          .stream, // asBroadcastStream() emin değilim çoklu olacaksa eklenmeli
    ), // bunu dinler değişim olunca redirecet çağırılır.
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomePage(),
      ),
    ],
    redirect: (BuildContext context, GoRouterState state) {
      final status = authBloc.state.status;

      final onSplash = state.matchedLocation == '/splash';
      final onLogin = state.matchedLocation == '/login';
      final onRegister = state.matchedLocation == '/register';
      final onAuthRoutes = onLogin || onRegister;

      // 1. Bilinmeyen Durum: Splash'te kal
      if (status == AuthStatus.unknown) {
        return onSplash ? null : '/splash';
      }

      // 2. Giriş Yapılmış: Auth sayfalarındaysa veya splash'teyse -> home'a git
      if (status == AuthStatus.authenticated) {
        if (onSplash || onAuthRoutes) return '/home';
        return null; // Diğer sayfalarda kalmasına izin ver
      }

      // 3. Giriş Yapılmamış: Auth gerektiren bir sayfadaysa -> login'e git
      if (!onAuthRoutes) return '/register';

      // Diğer durumlarda (örn: login'de ve giriş yapılmamış) bir şey yapma
      return null;
    },
  );
}
