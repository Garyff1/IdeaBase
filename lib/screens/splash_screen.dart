import 'package:flutter/material.dart';
import '../animations/app_motion.dart';
import '../navigation/app_navigation.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/creative_background.dart';

/// Splash / 启动页
/// 极光背景 +「创意库」overshoot 缩放 + 字符逐个上浮 + 角标标签
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _bgAnim;
  late final Animation<double> _titleScale;
  late final Animation<double> _titleOpacity;
  late final Animation<double> _subtitleOpacity;
  late final Animation<double> _exitOpacity;
  late final Animation<Offset> _exitOffset;

  static const _title = '创意库';
  static const _subtitle = 'IDEA · BASE';

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _bgAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.5, curve: Curves.easeOut),
      ),
    );
    _titleScale = Tween<double>(begin: 0.6, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.1, 0.5, curve: Curves.easeOutBack),
      ),
    );
    _titleOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.1, 0.4, curve: Curves.easeOut),
      ),
    );
    _subtitleOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.45, 0.7, curve: Curves.easeOut),
      ),
    );
    _exitOpacity = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.78, 1.0, curve: Curves.easeInCubic),
      ),
    );
    _exitOffset = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, -0.08),
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.78, 1.0, curve: Curves.easeInCubic),
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Navigator.of(context).pushReplacement(
          AppMotion.fadeScaleRoute(
            builder: (_) => const AppNavigation(),
            duration: const Duration(milliseconds: 500),
          ),
        );
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppColors.bgFor(isDark),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Stack(
            children: [
              // 极光背景
              Opacity(
                opacity: _bgAnim.value,
                child: CreativeBackground(
                  isDark: isDark,
                  blobColors: const [
                    AppColors.accent,
                    AppColors.violet,
                    AppColors.mint,
                  ],
                ),
              ),

              // 顶部品牌标签
              Positioned(
                top: MediaQuery.of(context).padding.top + 24,
                left: 0,
                right: 0,
                child: Center(
                  child: Opacity(
                    opacity: _subtitleOpacity.value * _exitOpacity.value,
                    child: SlideTransition(
                      position: _exitOffset,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: AppColors.accent.withValues(alpha: 0.5),
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          'CREATIVE · COMMUNITY',
                          style: AppTypography.label.copyWith(
                            color: AppColors.accent,
                            fontSize: 9,
                            letterSpacing: 2.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // 主标题
              Center(
                child: Opacity(
                  opacity: _titleOpacity.value * _exitOpacity.value,
                  child: SlideTransition(
                    position: _exitOffset,
                    child: Transform.scale(
                      scale: _titleScale.value,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // 逐字上浮的主标题
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(_title.length, (i) {
                              final charAnim = Tween<double>(
                                begin: 0,
                                end: 1,
                              ).animate(
                                CurvedAnimation(
                                  parent: _controller,
                                  curve: Interval(
                                    0.15 + i * 0.06,
                                    0.55 + i * 0.06,
                                    curve: Curves.easeOutBack,
                                  ),
                                ),
                              );
                              return AnimatedBuilder(
                                animation: charAnim,
                                builder: (context, _) {
                                  return Transform.translate(
                                    offset: Offset(
                                        0, (1 - charAnim.value) * 40),
                                    child: Opacity(
                                      opacity: charAnim.value.clamp(0.0, 1.0),
                                      child: Text(
                                        _title[i],
                                        style: AppTypography.displayHero
                                            .copyWith(
                                          fontSize: 96,
                                          color: AppColors.textPrimaryFor(
                                              isDark),
                                          letterSpacing: -4,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              );
                            }),
                          ),
                          const SizedBox(height: 18),
                          // 副标题——等宽字符 + 分隔点
                          Opacity(
                            opacity: _subtitleOpacity.value,
                            child: RichText(
                              text: TextSpan(
                                children: [
                                  for (final c in _subtitle.split(''))
                                    TextSpan(
                                      text: c,
                                      style: AppTypography.label.copyWith(
                                        color: AppColors.textSecondaryFor(
                                            isDark),
                                        fontSize: 13,
                                        letterSpacing: 6,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // 底部进度条
              Positioned(
                bottom: MediaQuery.of(context).padding.bottom + 48,
                left: 80,
                right: 80,
                child: Opacity(
                  opacity: _subtitleOpacity.value * _exitOpacity.value,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: LinearProgressIndicator(
                      value: _controller.value,
                      minHeight: 2,
                      backgroundColor:
                          AppColors.textSecondaryFor(isDark).withValues(
                        alpha: 0.2,
                      ),
                      valueColor:
                          const AlwaysStoppedAnimation(AppColors.accent),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
