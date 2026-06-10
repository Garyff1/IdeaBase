import 'package:flutter/material.dart';

/// 创意库动效工具集
class SpringCurves {
  static const Curve splashScale = Curves.easeOutBack;
  static const Curve elasticOut = ElasticOutCurve(0.8);
  static const Curve fastElastic = Curves.fastOutSlowIn;
}

/// 预置动画时长
class AppDurations {
  static const Duration splash = Duration(milliseconds: 600);
  static const Duration pageTransition = Duration(milliseconds: 350);
  static const Duration cardEntry = Duration(milliseconds: 400);
  static const Duration fabRotation = Duration(milliseconds: 300);
  static const Duration searchExpand = Duration(milliseconds: 400);
  static const Duration staggerDelay = Duration(milliseconds: 50);
  static const Duration stepTransition = Duration(milliseconds: 350);
  static const Duration heroTransition = Duration(milliseconds: 400);
}
