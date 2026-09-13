import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../animations/app_motion.dart';
import '../theme/app_colors.dart';

class CreativeBackground extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final bool animated;
  final double intensity;

  const CreativeBackground({
    super.key,
    required this.child,
    this.enabled = true,
    this.animated = true,
    this.intensity = 1,
  });

  @override
  State<CreativeBackground> createState() => _CreativeBackgroundState();
}

class _CreativeBackgroundState extends State<CreativeBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );
    if (widget.enabled && widget.animated) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(CreativeBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  void _syncAnimation() {
    final shouldAnimate = widget.enabled &&
        widget.animated &&
        TickerMode.valuesOf(context).enabled;
    if (shouldAnimate && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!shouldAnimate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return widget.child;
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return CustomPaint(
                painter: _CreativeBackgroundPainter(
                  progress: _controller.value,
                  intensity: widget.intensity,
                ),
              );
            },
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _CreativeBackgroundPainter extends CustomPainter {
  final double progress;
  final double intensity;

  _CreativeBackgroundPainter({
    required this.progress,
    required this.intensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final drift = math.sin(progress * math.pi * 2) * 8 * intensity;
    final points = [
      Offset(size.width * 0.12, size.height * 0.18 + drift),
      Offset(size.width * 0.82, size.height * 0.14 - drift * 0.6),
      Offset(size.width * 0.72, size.height * 0.62 + drift * 0.4),
      Offset(size.width * 0.22, size.height * 0.78 - drift * 0.3),
    ];
    final radii = [46.0, 30.0, 38.0, 24.0];
    final colors = [
      AppColors.accent.withValues(alpha: 0.06 * intensity),
      const Color(0xFF33A0FF).withValues(alpha: 0.045 * intensity),
      const Color(0xFFFFCC33).withValues(alpha: 0.038 * intensity),
      const Color(0xFF33CC66).withValues(alpha: 0.032 * intensity),
    ];

    for (var i = 0; i < points.length; i++) {
      paint.color = colors[i];
      canvas.drawCircle(points[i], radii[i], paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CreativeBackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.intensity != intensity;
  }
}

class SoftEntrance extends StatelessWidget {
  final Widget child;
  final Offset begin;

  const SoftEntrance({
    super.key,
    required this.child,
    this.begin = const Offset(0, 0.03),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.medium,
      curve: AppMotion.emphasized,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(
                begin.dx * (1 - value) * 100, begin.dy * (1 - value) * 100),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
