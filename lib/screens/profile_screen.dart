import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../animations/app_motion.dart';
import '../animations/spring_animation.dart';
import '../models/idea.dart';
import '../repositories/idea_repository.dart';
import '../screens/idea_detail_screen.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/creative_background.dart';
import '../widgets/pressable.dart';

/// 个人主页 Profile
/// 顶部 hero（极光背景 + 大头像 + 主题切换）+ 数据统计条 + tab（我的/收藏/最近）
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final AnimationController _staggerController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _staggerController.forward();
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        _staggerController.forward(from: 0);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _staggerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final repo = context.watch<IdeaRepository>();

    return Scaffold(
      backgroundColor: AppColors.bgFor(isDark),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // 极光背景
          CreativeBackground(
            isDark: isDark,
            blobColors: const [
              AppColors.violet,
              AppColors.mint,
              AppColors.sky,
            ],
          ),
          // 内容
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _Hero(isDark: isDark),
              ),
              SliverToBoxAdapter(
                child: _StatsBar(
                  isDark: isDark,
                  published: repo.ideas.length,
                  favorites: repo.favorites.length,
                  views: repo.recentViews.length,
                ),
              ),
              SliverToBoxAdapter(
                child: _TabBar(
                  controller: _tabController,
                  isDark: isDark,
                ),
              ),
              // 列表
              SliverFillRemaining(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _MyIdeasTab(
                      isDark: isDark,
                      staggerController: _staggerController,
                    ),
                    _FavoritesTab(
                      isDark: isDark,
                      staggerController: _staggerController,
                    ),
                    _RecentTab(
                      isDark: isDark,
                      staggerController: _staggerController,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  final bool isDark;
  const _Hero({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final themeNotifier = context.watch<ThemeNotifier>();
    return Padding(
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 12, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 顶栏
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.violet.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'PROFILE',
                  style: AppTypography.label.copyWith(
                    color: AppColors.violet,
                    fontSize: 9,
                    letterSpacing: 1.8,
                  ),
                ),
              ),
              const Spacer(),
              _ThemeToggle(
                isDark: isDark,
                isOn: themeNotifier.isDark,
                onToggle: () {
                  HapticFeedback.lightImpact();
                  themeNotifier.toggle();
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          // 头像 + 信息
          Row(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.accent, AppColors.violet],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.35),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    '创',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '创意探索者',
                      style: AppTypography.displaySmall.copyWith(
                        fontSize: 22,
                        color: AppColors.textPrimaryFor(isDark),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '@idea_explorer',
                      style: AppTypography.label.copyWith(
                        color: AppColors.textSecondaryFor(isDark),
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '收集好点子，把它们变成现实',
                      style: AppTypography.body.copyWith(
                        color: AppColors.textSecondaryFor(isDark),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThemeToggle extends StatelessWidget {
  final bool isDark;
  final bool isOn;
  final VoidCallback onToggle;

  const _ThemeToggle({
    required this.isDark,
    required this.isOn,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onToggle,
      pressedScale: 0.92,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        width: 56,
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: isOn
              ? AppColors.violet.withValues(alpha: 0.3)
              : AppColors.amber.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: isOn ? AppColors.violet : AppColors.amber,
            width: 0.5,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedAlign(
              duration: const Duration(milliseconds: 240),
              curve: SpringCurves.fastElastic,
              alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: isOn ? AppColors.violet : AppColors.amber,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isOn ? Icons.nightlight_round : Icons.wb_sunny_rounded,
                  color: Colors.white,
                  size: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsBar extends StatelessWidget {
  final bool isDark;
  final int published;
  final int favorites;
  final int views;

  const _StatsBar({
    required this.isDark,
    required this.published,
    required this.favorites,
    required this.views,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surfaceFor(isDark).withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.dividerFor(isDark).withValues(alpha: 0.5),
            width: 0.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _StatItem(
              label: '发布',
              value: published,
              color: AppColors.accent,
              isDark: isDark,
            ),
            _StatDivider(isDark: isDark),
            _StatItem(
              label: '收藏',
              value: favorites,
              color: AppColors.amber,
              isDark: isDark,
            ),
            _StatDivider(isDark: isDark),
            _StatItem(
              label: '浏览',
              value: views,
              color: AppColors.mint,
              isDark: isDark,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final bool isDark;
  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: AppTypography.numberLarge.copyWith(
            fontSize: 22,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: AppColors.textSecondaryFor(isDark),
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  final bool isDark;
  const _StatDivider({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 28,
      color: AppColors.dividerFor(isDark).withValues(alpha: 0.7),
    );
  }
}

class _TabBar extends StatelessWidget {
  final TabController controller;
  final bool isDark;

  const _TabBar({required this.controller, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final labels = ['我的创意', '收藏', '最近浏览'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Container(
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.surfaceFor(isDark).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(100),
        ),
        child: TabBar(
          controller: controller,
          indicator: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.accent, AppColors.violet],
            ),
          ),
          dividerColor: Colors.transparent,
          labelColor: Colors.white,
          unselectedLabelColor: AppColors.textSecondaryFor(isDark),
          labelStyle: AppTypography.label.copyWith(fontSize: 11),
          unselectedLabelStyle: AppTypography.label.copyWith(fontSize: 11),
          tabs: labels.map((l) => Tab(text: l)).toList(),
        ),
      ),
    );
  }
}

class _MyIdeasTab extends StatelessWidget {
  final bool isDark;
  final AnimationController staggerController;

  const _MyIdeasTab({
    required this.isDark,
    required this.staggerController,
  });

  @override
  Widget build(BuildContext context) {
    final ideas = context.watch<IdeaRepository>().ideas;
    if (ideas.isEmpty) {
      return _EmptyTab(
        isDark: isDark,
        icon: Icons.lightbulb_outline_rounded,
        title: '还没有发布过创意',
        hint: '点击右下角 + 开始你的第一次创作',
      );
    }
    return _IdeaGrid(
      ideas: ideas,
      isDark: isDark,
      staggerController: staggerController,
    );
  }
}

class _FavoritesTab extends StatelessWidget {
  final bool isDark;
  final AnimationController staggerController;

  const _FavoritesTab({
    required this.isDark,
    required this.staggerController,
  });

  @override
  Widget build(BuildContext context) {
    final ideas = context.watch<IdeaRepository>().favorites;
    if (ideas.isEmpty) {
      return _EmptyTab(
        isDark: isDark,
        icon: Icons.bookmark_border_rounded,
        title: '还没有收藏',
        hint: '在详情页点击收藏按钮，灵感就会出现在这里',
      );
    }
    return _IdeaGrid(
      ideas: ideas,
      isDark: isDark,
      staggerController: staggerController,
    );
  }
}

class _RecentTab extends StatelessWidget {
  final bool isDark;
  final AnimationController staggerController;

  const _RecentTab({
    required this.isDark,
    required this.staggerController,
  });

  @override
  Widget build(BuildContext context) {
    final ideas = context.watch<IdeaRepository>().recentViews;
    if (ideas.isEmpty) {
      return _EmptyTab(
        isDark: isDark,
        icon: Icons.history_rounded,
        title: '还没有浏览记录',
        hint: '看过的创意会出现在这里',
      );
    }
    return _IdeaGrid(
      ideas: ideas,
      isDark: isDark,
      staggerController: staggerController,
    );
  }
}

class _IdeaGrid extends StatelessWidget {
  final List<Idea> ideas;
  final bool isDark;
  final AnimationController staggerController;

  const _IdeaGrid({
    required this.ideas,
    required this.isDark,
    required this.staggerController,
  });

  @override
  Widget build(BuildContext context) {
    return MasonryGridView.count(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 10,
      physics: const BouncingScrollPhysics(),
      itemCount: ideas.length,
      itemBuilder: (context, i) {
        final idea = ideas[i];
        final interval = Stagger.interval(i % 8, 8, span: 0.5);
        return AppMotion.staggeredEntry(
          parent: staggerController,
          interval: interval,
          beginOffset: const Offset(0, 0.12),
          child: _MiniIdeaCard(
            idea: idea,
            isDark: isDark,
            onTap: () => Navigator.of(context).push(
              AppMotion.fadeScaleRoute(
                builder: (_) => IdeaDetailScreen(idea: idea),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MiniIdeaCard extends StatelessWidget {
  final Idea idea;
  final bool isDark;
  final VoidCallback onTap;

  const _MiniIdeaCard({
    required this.idea,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final mood = idea.mood;
    return Pressable(
      onTap: onTap,
      pressedScale: 0.97,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: mood.gradient,
          ),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: mood.start.withValues(alpha: 0.18),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -8,
              bottom: -16,
              child: Text(
                idea.title.isNotEmpty ? idea.title[0] : '·',
                style: AppTypography.displayHero.copyWith(
                  fontSize: 110,
                  color: Colors.white.withValues(alpha: 0.16),
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      idea.category,
                      style: AppTypography.label.copyWith(
                        color: Colors.white,
                        fontSize: 9,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    idea.title,
                    style: AppTypography.subtitle.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        idea.isLiked
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: Colors.white.withValues(alpha: 0.85),
                        size: 12,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        idea.likes.toString(),
                        style: AppTypography.caption.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 10,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        idea.authorName,
                        style: AppTypography.caption.copyWith(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyTab extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final String title;
  final String hint;

  const _EmptyTab({
    required this.isDark,
    required this.icon,
    required this.title,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.surfaceFor(isDark),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 28,
                color: AppColors.textTertiaryFor(isDark),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: AppTypography.subtitle.copyWith(
                color: AppColors.textSecondaryFor(isDark),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              hint,
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(
                color: AppColors.textTertiaryFor(isDark),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
