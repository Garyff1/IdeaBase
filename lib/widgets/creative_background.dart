import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// 极光创意背景
/// 在画布上漂浮 3 个柔和的彩色光斑，跟随时间缓慢漂移
/// 用于 splash / profile / 详情页等需要氛围感的页面
class CreativeBackground extends StatefulWidget {
  final bool isDark;
  final List<Color>? blobColors;
  final Widget? child;

  const CreativeBackground({
    super.key,
    required this.isDark,
    this.blobColors,
    this.child,
  });

  @override
  State<CreativeBackground> createState() => _CreativeBackgroundState();
}

class _CreativeBackgroundState extends State<CreativeBackground>
    with TickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.blobColors ??
        [
          AppColors.accent,
          AppColors.violet,
          AppColors.mint,
        ];

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        return Stack(
          children: [
            // 基底
            Container(color: AppColors.bgFor(widget.isDark)),
            // 噪声纹理（用细密点阵模拟）
            if (widget.isDark)
              const IgnorePointer(child: _NoiseTexture(opacity: 0.04)),
            // 三个漂浮光斑
            ...List.generate(3, (i) {
              final phase = i * 2.1;
              final angle = t * 2 * math.pi + phase;
              final dx = math.cos(angle) * 0.18;
              final dy = math.sin(angle * 0.7 + phase) * 0.12;
              final cx = 0.5 + dx + (i - 1) * 0.22;
              final cy = 0.32 + dy + i * 0.18;
              return _Blob(
                center: Offset(cx, cy),
                radius: 0.55 + i * 0.08 + math.sin(t * math.pi + i) * 0.04,
                color: colors[i % colors.length],
                opacity: widget.isDark ? 0.28 : 0.18,
              );
            }),
            if (widget.child != null) widget.child!,
          ],
        );
      },
    );
  }
}

/// 单个柔和光斑——使用 RadialGradient + Container 模拟，避免额外依赖
class _Blob extends StatelessWidget {
  final Offset center; // 归一化坐标 0..1
  final double radius; // 归一化半径
  final Color color;
  final double opacity;

  const _Blob({
    required this.center,
    required this.radius,
    required this.color,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final r = radius * math.max(w, h);
        return Positioned(
          left: center.dx * w - r,
          top: center.dy * h - r,
          child: Container(
            width: r * 2,
            height: r * 2,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  color.withValues(alpha: opacity),
                  color.withValues(alpha: opacity * 0.4),
                  color.withValues(alpha: 0),
                ],
                stops: const [0, 0.5, 1],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 极简噪声纹理——用 1x1 像素 Canvas 重复绘制点阵
class _NoiseTexture extends StatelessWidget {
  final double opacity;
  const _NoiseTexture({required this.opacity});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _NoisePainter(opacity: opacity),
      child: const SizedBox.expand(),
    );
  }
}

class _NoisePainter extends CustomPainter {
  final double opacity;
  _NoisePainter({required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(42);
    final paint = Paint()..style = PaintingStyle.fill;
    // 用稀疏点阵模拟 grain，避免逐像素绘制性能问题
    const step = 6.0;
    for (double x = 0; x < size.width; x += step) {
      for (double y = 0; y < size.height; y += step) {
        final v = rng.nextDouble();
        if (v > 0.85) {
          paint.color = Colors.white.withValues(alpha: opacity * v);
          canvas.drawCircle(Offset(x, y), 0.6, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _NoisePainter oldDelegate) =>
      opacity != oldDelegate.opacity;
}
