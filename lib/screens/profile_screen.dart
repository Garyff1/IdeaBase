import 'package:flutter/material.dart';
import '../models/idea.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../screens/idea_detail_screen.dart';

/// 个人主页
/// 顶部大图背景 + 头像居中叠加（半遮挡）
/// 32sp 超大用户名 + 粉丝/关注/创意数
/// 创意以 2 列网格展示，stagger 延迟动画
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _staggerController;

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _staggerController.forward();
  }

  @override
  void dispose() {
    _staggerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ideas = Idea.mockIdeas;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ─── 顶部封面 + 头像 ───
            SliverToBoxAdapter(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // 封面图
                  Container(
                    height: 180,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.accent,
                          AppColors.accent.withValues(alpha: 0.6),
                          const Color(0xFF0A0A0A),
                        ],
                      ),
                    ),
                    child: Stack(
                      children: [
                        // 装饰图形
                        Positioned(
                          top: -30, right: -30,
                          child: Container(
                            width: 120, height: 120,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.05),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: -20, left: -20,
                          child: Container(
                            width: 80, height: 80,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.03),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ─── 头像（居中偏下，半遮挡封面） ───
                  Positioned(
                    bottom: -48,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark ? AppColors.darkBg : AppColors.lightBg,
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: CircleAvatar(
                          backgroundColor: AppColors.darkSurface,
                          child: Text(
                            '林',
                            style: AppTypography.displaySmall.copyWith(
                              color: Colors.white,
                              fontSize: 32,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 设置按钮
                  Positioned(
                    top: 12, right: 16,
                    child: GestureDetector(
                      child: Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.darkBg.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.settings_outlined, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ─── 用户信息 ───
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 56, 20, 0),
                child: Column(
                  children: [
                    // 用户名 32sp
                    Text(
                      '林小夕',
                      style: AppTypography.displayMedium.copyWith(
                        fontSize: 32,
                        color: isDark ? Colors.white : AppColors.lightTextPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '@linxx · 产品设计师',
                      style: AppTypography.body.copyWith(
                        color: AppColors.darkTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 个人简介
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '喜欢把天马行空的想法变成可触摸的设计。\n目前在研究 AI 与创意工具的结合。',
                        style: AppTypography.body.copyWith(
                          color: AppColors.darkTextSecondary,
                          height: 1.5,
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ─── 数据栏 ───
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: isDark ? AppColors.darkDivider : AppColors.lightDivider, width: 0.3),
                          bottom: BorderSide(color: isDark ? AppColors.darkDivider : AppColors.lightDivider, width: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          _StatItem('创意', '${ideas.length}'),
                          _StatItem('关注', '128'),
                          _StatItem('粉丝', '3.2k'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ─── 我的创意标题 ───
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '我的创意',
                        style: AppTypography.title.copyWith(
                          color: isDark ? Colors.white : AppColors.lightTextPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),

            // ─── 2 列网格（stagger 动画） ───
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.78,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final idea = ideas[index];
                    return _buildGridItem(idea, index, isDark);
                  },
                  childCount: ideas.length,
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        ),
      ),
    );
  }

  Widget _buildGridItem(Idea idea, int index, bool isDark) {
    final delay = index * 0.05;
    final anim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _staggerController,
        curve: Interval(delay, delay + 0.15, curve: Curves.easeOutCubic),
      ),
    );
    final offsetAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _staggerController,
        curve: Interval(delay, delay + 0.15, curve: Curves.easeOutCubic),
      ),
    );

    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: offsetAnim,
        child: GestureDetector(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => IdeaDetailScreen(idea: idea),
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 封面色块
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: _coverColor(index),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 8, left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.darkBg.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              idea.category,
                              style: AppTypography.caption.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 8,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // 文字
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        idea.title,
                        style: AppTypography.subtitle.copyWith(
                          color: isDark ? Colors.white : AppColors.lightTextPrimary,
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.favorite_border_rounded, size: 10, color: AppColors.darkTextSecondary),
                          const SizedBox(width: 4),
                          Text('${idea.likes}', style: AppTypography.caption.copyWith(
                            color: AppColors.darkTextSecondary, fontSize: 9,
                          )),
                          const Spacer(),
                          const Icon(Icons.chat_bubble_outline_rounded, size: 10, color: AppColors.darkTextSecondary),
                          const SizedBox(width: 4),
                          Text('${idea.comments}', style: AppTypography.caption.copyWith(
                            color: AppColors.darkTextSecondary, fontSize: 9,
                          )),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _coverColor(int index) {
    final colors = [
      AppColors.accent, const Color(0xFF3366FF),
      const Color(0xFFFFCC33), const Color(0xFF33CC66),
      const Color(0xFF9933FF),
    ];
    return colors[index % colors.length];
  }
}

class _StatItem extends StatelessWidget {
  final String label, value;

  const _StatItem(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: AppTypography.title.copyWith(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white : AppColors.lightTextPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          )),
          const SizedBox(height: 4),
          Text(label, style: AppTypography.body.copyWith(
            color: AppColors.darkTextSecondary,
            fontSize: 12,
          )),
        ],
      ),
    );
  }
}
