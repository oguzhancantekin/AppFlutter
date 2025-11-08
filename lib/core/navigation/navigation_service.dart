import 'package:flutter/material.dart';

class NavigationService {
  static final _navigatorKey = GlobalKey<NavigatorState>();

  static GlobalKey<NavigatorState> get navigatorKey => _navigatorKey;
  static NavigatorState? get navigator => _navigatorKey.currentState;
  static BuildContext? get context => _navigatorKey.currentContext;

  // Utility metodlar
  static void goTo(String path) {
    navigator?.pushNamed(path);
  }

  static void goBack() {
    if (navigator?.canPop() == true) {
      navigator?.pop();
    }
  }

  static void goToAndClearStack(String path) {
    navigator?.pushNamedAndRemoveUntil(path, (route) => false);
  }

  static void showSnackBar(String message) {
    if (context != null) {
      ScaffoldMessenger.of(
        context!,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }
}
