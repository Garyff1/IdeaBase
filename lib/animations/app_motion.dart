import 'package:flutter/material.dart';

class AppMotion {
  static const Duration fast = Duration(milliseconds: 105);
  static const Duration normal = Duration(milliseconds: 165);
  static const Duration medium = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 320);

  static const Curve standard = Curves.easeOut;
  static const Curve emphasized = Curves.fastOutSlowIn;
  static const Curve soft = Curves.easeInOut;

  static const double pressScale = 0.965;
  static const double navSelectedScale = 1.04;

  static PageRoute<T> route<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: medium,
      reverseTransitionDuration: normal,
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: emphasized,
          reverseCurve: Curves.easeIn,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.025, 0.012),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}
