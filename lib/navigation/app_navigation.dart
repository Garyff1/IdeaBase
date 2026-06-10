import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../screens/home_screen.dart';
import '../screens/upload_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/search_screen.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// 底部导航栏 4 个 tab + 磨砂半透明效果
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
    _bounceControllers = List.generate(4, (_) => AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    ));
  }

  @override
  void dispose() {
    for (final c in _bounceControllers) { c.dispose(); }
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
    _bounceControllers[index].forward().then((_) => _bounceControllers[index].reverse());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkBg : AppColors.lightBg;

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: ClipRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              color: bgColor.withValues(alpha: 0.75),
              border: Border(
                top: BorderSide(
                  color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
                  width: 0.3,
                ),
              ),
            ),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).padding.bottom + 4,
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(4, (i) => _NavBarItem(
                    icon: [Icons.home_outlined, Icons.search_outlined, Icons.add_circle_outline, Icons.person_outline][i],
                    selectedIcon: [Icons.home_rounded, Icons.search_rounded, Icons.add_circle_rounded, Icons.person_rounded][i],
                    label: ['首页', '探索', '上传', '我的'][i],
                    isSelected: i == _currentIndex,
                    bounceController: _bounceControllers[i],
                    onTap: () => _onTabTapped(i),
                  )),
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
    required this.icon, required this.selectedIcon, required this.label,
    required this.isSelected, required this.bounceController, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bounceAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 60),
    ]).animate(CurvedAnimation(
      parent: bounceController,
      curve: Curves.easeOutBack,
    ));

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: bounceAnim,
        builder: (context, _) {
          return Transform.scale(
            scale: bounceAnim.value,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.accent.withValues(alpha: 0.12) : Colors.transparent,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isSelected ? selectedIcon : icon,
                    size: isSelected ? 24 : 22,
                    color: isSelected ? AppColors.accent : AppColors.darkTextSecondary,
                  ),
                  if (isSelected) ...[
                    const SizedBox(width: 6),
                    Text(label, style: AppTypography.label.copyWith(
                      color: AppColors.accent, fontWeight: FontWeight.w700,
                    )),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
