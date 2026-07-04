import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:provider/provider.dart';
import '../animations/app_motion.dart';
import '../animations/spring_animation.dart';
import '../models/idea.dart';
import '../repositories/idea_repository.dart';
import '../screens/idea_detail_screen.dart';
import '../screens/search_screen.dart';
import '../screens/upload_screen.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/animated_fab.dart';
import '../widgets/creative_background.dart';
import '../widgets/pressable.dart';
import '../widgets/staggered_idea_card.dart';

/// 首页 Home
/// 极光氛围背景 + 巨型标题 + 情绪色分类胶囊 + 双列瀑布流 + 浮动 FAB
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  String _selectedCategory = '推荐';
  late final AnimationController _staggerController;

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _staggerController.forward();
  }

  @override
  void dispose() {
    _staggerController.dispose();
    super.dispose();
  }

  void _selectCategory(String cat) {
    if (cat == _selectedCategory) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedCategory = cat);
    _staggerController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final repo = context.watch<IdeaRepository>();
    final ideas = repo.byCategory(_selectedCategory);

    return Scaffold(
      backgroundColor: AppColors.bgFor(isDark),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // 极光背景
          CreativeBackground(
            isDark: isDark,
            blobColors: const [
              AppColors.accent,
              AppColors.violet,
              AppColors.mint,
            ],
          ),
          // 主内容
          SafeArea(
            top: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Header(isDark: isDark),
                _CategoryBar(
                  selected: _selectedCategory,
                  onSelect: _selectCategory,
                  isDark: isDark,
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ideas.isEmpty
                      ? _EmptyState(isDark: isDark)
                      : MasonryGridView.count(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                          crossAxisCount: 2,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 12,
                          physics: const BouncingScrollPhysics(),
                          itemCount: ideas.length,
                          itemBuilder: (context, i) {
                            return StaggeredIdeaCard(
                              idea: ideas[i],
                              index: i,
                              parent: _staggerController,
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(right: 12, bottom: 12),
        child: AnimatedFab(
          onUpload: () => Navigator.of(context).push(
            AppMotion.fadeScaleRoute(builder: (_) => const UploadScreen()),
          ),
          onRandom: () {
            final all = repo.ideas;
            if (all.isEmpty) return;
            final random = all[DateTime.now().millisecondsSinceEpoch % all.length];
            Navigator.of(context).push(
              AppMotion.fadeScaleRoute(
                builder: (_) => IdeaDetailScreen(idea: random),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final bool isDark;
  const _Header({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<IdeaRepository>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 上标
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'TODAY · ${repo.ideas.length} IDEAS',
                    style: AppTypography.label.copyWith(
                      color: AppColors.accent,
                      fontSize: 9,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '创意库',
                  style: AppTypography.displayMedium.copyWith(
                    fontSize: 42,
                    color: AppColors.textPrimaryFor(isDark),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '发现 · 收藏 · 创造',
                  style: AppTypography.body.copyWith(
                    color: AppColors.textSecondaryFor(isDark),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              _IconBtn(
                icon: Icons.search_rounded,
                isDark: isDark,
                onTap: () => Navigator.of(context).push(
                  AppMotion.fadeScaleRoute(builder: (_) => const SearchScreen()),
                ),
              ),
              const SizedBox(width: 8),
              _IconBtn(
                icon: Icons.bolt_rounded,
                isDark: isDark,
                color: AppColors.amber,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final bool isDark;
  final Color? color;
  final VoidCallback? onTap;

  const _IconBtn({
    required this.icon,
    required this.isDark,
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textSecondaryFor(isDark);
    return Pressable(
      onTap: onTap,
      pressedScale: 0.9,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.surfaceFor(isDark).withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.dividerFor(isDark).withValues(alpha: 0.6),
            width: 0.5,
          ),
        ),
        child: Icon(icon, color: c, size: 20),
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  final String selected;
  final void Function(String) onSelect;
  final bool isDark;

  const _CategoryBar({
    required this.selected,
    required this.onSelect,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final cats = Idea.allCategories;
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: cats.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final cat = cats[i];
          final isSel = cat == selected;
          final mood = Idea.moodForCategory(cat);
          return _CategoryChip(
            label: cat,
            isSelected: isSel,
            mood: mood,
            isDark: isDark,
            onTap: () => onSelect(cat),
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final IdeaMood mood;
  final bool isDark;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.mood,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      pressedScale: 0.94,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: SpringCurves.fastElastic,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: mood.gradient,
                )
              : null,
          color: isSelected
              ? null
              : AppColors.surfaceFor(isDark).withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : AppColors.dividerFor(isDark).withValues(alpha: 0.6),
            width: 0.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSelected)
              Container(
                width: 5,
                height: 5,
                margin: const EdgeInsets.only(right: 6),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            Text(
              label,
              style: AppTypography.subtitle.copyWith(
                fontSize: 13,
                color: isSelected
                    ? Colors.white
                    : AppColors.textSecondaryFor(isDark),
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool isDark;
  const _EmptyState({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.lightbulb_outline_rounded,
            size: 56,
            color: AppColors.textTertiaryFor(isDark),
          ),
          const SizedBox(height: 12),
          Text(
            '这个分类还没有灵感',
            style: AppTypography.subtitle.copyWith(
              color: AppColors.textSecondaryFor(isDark),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '成为第一个分享的人',
            style: AppTypography.caption.copyWith(
              color: AppColors.textTertiaryFor(isDark),
            ),
          ),
        ],
      ),
    );
  }
}
