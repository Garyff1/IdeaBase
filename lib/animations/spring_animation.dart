import 'package:flutter/animation.dart';

/// 创意库动效曲线集
/// 用 spring physics 替代死板的 ease 曲线，让交互有"回弹"感
class SpringCurves {
  static const Curve splashScale = Curves.easeOutBack;
  static const Curve elasticOut = ElasticOutCurve(0.7);
  static const Curve fastElastic = Curves.fastOutSlowIn;

  /// 卡片入场——略带过冲
  static const Curve cardEntry = Curves.easeOutCubic;

  /// 按压回弹
  static const Curve pressRebound = Curves.easeOutBack;

  /// 页面转场
  static const Curve pageTransition = Curves.easeOutCubic;
}

/// 预置动画时长
class AppDurations {
  static const Duration splash = Duration(milliseconds: 900);
  static const Duration pageTransition = Duration(milliseconds: 380);
  static const Duration cardEntry = Duration(milliseconds: 480);
  static const Duration fabRotation = Duration(milliseconds: 280);
  static const Duration searchExpand = Duration(milliseconds: 320);
  static const Duration staggerDelay = Duration(milliseconds: 45);
  static const Duration stepTransition = Duration(milliseconds: 320);
  static const Duration heroTransition = Duration(milliseconds: 420);
  static const Duration press = Duration(milliseconds: 110);
}

/// 通用 stagger 间隔构建器
class Stagger {
  /// 返回 [0, 1] 区间内的 Interval，用于交错动画
  /// [index] 从 0 开始，[total] 是项目总数，[span] 是每个项目的动画占比
  static Interval interval(int index, int total, {double span = 0.6}) {
    final step = (1 - span) / (total - 1).clamp(1, total);
    final begin = (index * step).clamp(0.0, 1.0);
    return Interval(begin, (begin + span).clamp(0.0, 1.0),
        curve: SpringCurves.cardEntry);
  }
}
