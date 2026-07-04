import 'package:flutter/material.dart';
import 'spring_animation.dart';

/// 高阶动画工具集——把常用的"转场 + 互动"封装成可复用组件
class AppMotion {
  AppMotion._();

  /// 标准页面转场：fade + scale + slight slide-up
  static PageRouteBuilder<T> fadeScaleRoute<T>({
    required WidgetBuilder builder,
    Duration duration = AppDurations.pageTransition,
  }) {
    return PageRouteBuilder<T>(
      pageBuilder: (_, __, ___) => builder(_),
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      transitionsBuilder: (_, anim, __, child) {
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: anim,
            curve: SpringCurves.pageTransition,
          ),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(
              CurvedAnimation(
                parent: anim,
                curve: SpringCurves.pageTransition,
              ),
            ),
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(
                  parent: anim,
                  curve: SpringCurves.pageTransition,
                ),
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }

  /// 卡片入场的 fade + slide-up 组合
  static Widget staggeredEntry({
    required Animation<double> parent,
    required Widget child,
    Offset beginOffset = const Offset(0, 0.08),
    Interval? interval,
  }) {
    final i = interval ?? const Interval(0, 1);
    return FadeTransition(
      opacity: CurvedAnimation(parent: parent, curve: i),
      child: SlideTransition(
        position: Tween<Offset>(begin: beginOffset, end: Offset.zero)
            .animate(CurvedAnimation(parent: parent, curve: i)),
        child: child,
      ),
    );
  }
}
