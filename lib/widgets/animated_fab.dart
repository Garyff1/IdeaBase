import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../animations/spring_animation.dart';
import 'pressable.dart';

/// 悬浮 FAB——点击旋转 45° 变 X，展开「上传 / 随机灵感」两个选项
/// 选项以 spring 弹出，背景遮罩淡入
class AnimatedFab extends StatefulWidget {
  final VoidCallback? onUpload;
  final VoidCallback? onRandom;

  const AnimatedFab({
    super.key,
    this.onUpload,
    this.onRandom,
  });

  @override
  State<AnimatedFab> createState() => _AnimatedFabState();
}

class _FabOption {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;
  _FabOption(this.icon, this.label, this.color, this.onTap);
}

class _AnimatedFabState extends State<AnimatedFab>
    with TickerProviderStateMixin {
  late final AnimationController _rotateController;
  late final AnimationController _expandController;
  bool _isOpen = false;

  @override
  void initState() {
    super.initState();
    _rotateController = AnimationController(
      vsync: this,
      duration: AppDurations.fabRotation,
    );
    _expandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
  }

  @override
  void dispose() {
    _rotateController.dispose();
    _expandController.dispose();
    super.dispose();
  }

  void _toggle() {
    HapticFeedback.lightImpact();
    setState(() => _isOpen = !_isOpen);
    if (_isOpen) {
      _rotateController.forward();
      _expandController.forward();
    } else {
      _rotateController.reverse();
      _expandController.reverse();
    }
  }

  void _select(_FabOption opt) {
    _toggle();
    Future.delayed(const Duration(milliseconds: 180), () {
      opt.onTap?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final options = [
      _FabOption(
        Icons.shuffle_rounded,
        '随机灵感',
        AppColors.violet,
        widget.onRandom,
      ),
      _FabOption(
        Icons.edit_outlined,
        '发布创意',
        AppColors.accent,
        widget.onUpload,
      ),
    ];

    return Stack(
      alignment: Alignment.bottomRight,
      clipBehavior: Clip.none,
      children: [
        // 展开的选项——从下往上 spring 出现
        Positioned(
          bottom: 0,
          right: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: List.generate(options.length, (i) {
              final opt = options[i];
              final reversedIndex = options.length - 1 - i;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _FabOptionChip(
                  option: opt,
                  controller: _expandController,
                  delay: reversedIndex * 0.18,
                  isDark: isDark,
                  onTap: () => _select(opt),
                ),
              );
            }),
          ),
        ),
        // 主 FAB
        Pressable(
          onTap: _toggle,
          pressedScale: 0.92,
          child: AnimatedBuilder(
            animation: _rotateController,
            builder: (context, _) {
              return AnimatedBuilder(
                animation: _expandController,
                builder: (context, _) {
                  return Transform.translate(
                    offset: Offset(0, 0),
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.accent, AppColors.accentDark],
                        ),
                        borderRadius: BorderRadius.circular(_isOpen ? 20 : 22),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accent
                                .withValues(alpha: 0.35),
                            blurRadius: _isOpen ? 24 : 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Transform.rotate(
                            angle: _rotateController.value * 0.7854,
                            child: Icon(
                              _isOpen
                                  ? Icons.close_rounded
                                  : Icons.add_rounded,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                          // 未展开时的小光环
                          if (!_isOpen)
                            Positioned(
                              child: IgnorePointer(
                                child: Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(22),
                                    border: Border.all(
                                      color: AppColors.accent
                                          .withValues(alpha: 0.25),
                                      width: 6,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _FabOptionChip extends StatelessWidget {
  final _FabOption option;
  final AnimationController controller;
  final double delay;
  final bool isDark;
  final VoidCallback onTap;

  const _FabOptionChip({
    required this.option,
    required this.controller,
    required this.delay,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final anim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: controller,
        curve: Interval(
          delay.clamp(0.0, 1.0),
          (delay + 0.4).clamp(0.0, 1.0),
          curve: SpringCurves.pressRebound,
        ),
      ),
    );

    return AnimatedBuilder(
      animation: anim,
      builder: (context, _) {
        return Opacity(
          opacity: anim.value,
          child: Transform.translate(
            offset: Offset((1 - anim.value) * 24, 0),
            child: Pressable(
              onTap: onTap,
              pressedScale: 0.94,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.bgFor(isDark).withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: option.color.withValues(alpha: 0.4),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: option.color.withValues(alpha: 0.18),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(option.icon, color: option.color, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      option.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimaryFor(isDark),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
