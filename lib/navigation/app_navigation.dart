import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/home_screen.dart';
import 'screens/upload_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/search_screen.dart';
import 'theme/app_colors.dart';
import 'theme/app_typography.dart';
import 'widgets/pressable.dart';
import 'animations/spring_animation.dart';

/// 底部导航栏——磨砂玻璃 + 选中展开 pill + 弹簧按压
class AppNavigation extends StatefulWidget {
  const AppNavigation({super.key});

  @override
  State<AppNavigation> createState() => _AppNavigationState();
}

class _AppNavigationState extends State<AppNavigation>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  late final List<AnimationController> _bounceControllers;

  final List<Widget> _screens = const [
    HomeScreen(),
    SearchScreen(),
    UploadScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _bounceControllers = List.generate(
      4,
      (_) => AnimationController(
        vsync: this,
        duration: AppDurations.fabRotation,
      ),
    );
  }

  @override
  void dispose() {
    for (final c in _bounceControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (index == _currentIndex) return;
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = index);
    _bounceControllers[index]
        .forward()
        .then((_) => _bounceControllers[index].reverse());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      extendBody: true,
      bottomNavigationBar: ClipRRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.bgFor(isDark).withValues(alpha: 0.72),
              border: Border(
                top: BorderSide(
                  color: AppColors.dividerFor(isDark),
                  width: 0.5,
                ),
              ),
            ),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).padding.bottom + 6,
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(
                    4,
                    (i) => _NavBarItem(
                      icon: [
                        Icons.home_outlined,
                        Icons.explore_outlined,
                        Icons.add_circle_outline,
                        Icons.person_outline,
                      ][i],
                      selectedIcon: [
                        Icons.home_rounded,
                        Icons.explore_rounded,
                        Icons.add_circle_rounded,
                        Icons.person_rounded,
                      ][i],
                      label: ['首页', '探索', '上传', '我的'][i],
                      isSelected: i == _currentIndex,
                      bounceController: _bounceControllers[i],
                      onTap: () => _onTabTapped(i),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final IconData icon, selectedIcon;
  final String label;
  final bool isSelected;
  final AnimationController bounceController;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.isSelected,
    required this.bounceController,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bounceAnim = TweenSequence<double>([
      TweenSequenceItem(
          tween: Tween(begin: 1.0, end: 1.28), weight: 40),
      TweenSequenceItem(
          tween: Tween(begin: 1.28, end: 1.0), weight: 60),
    ]).animate(
      CurvedAnimation(
        parent: bounceController,
        curve: SpringCurves.pressRebound,
      ),
    );

    return Pressable(
      onTap: onTap,
      pressedScale: 0.92,
      child: AnimatedBuilder(
        animation: bounceAnim,
        builder: (context, _) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: SpringCurves.fastElastic,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.accent.withValues(alpha: 0.14)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(100),
            ),
            child: Transform.scale(
              scale: bounceAnim.value,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isSelected ? selectedIcon : icon,
                    size: isSelected ? 24 : 22,
                    color: isSelected
                        ? AppColors.accent
                        : AppColors.textSecondaryFor(isDark),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 220),
                    curve: SpringCurves.fastElastic,
                    child: isSelected
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(width: 6),
                              Text(
                                label,
                                style: AppTypography.label.copyWith(
                                  color: AppColors.accent,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
