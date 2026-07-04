import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../animations/spring_animation.dart';
import '../models/idea.dart';
import '../repositories/idea_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/creative_background.dart';
import '../widgets/pressable.dart';

/// 创意详情页
/// 沉浸式封面（视差收缩）+ 滚动顶部浮现标题 + 底部互动操作栏（真实点赞/收藏/分享）
class IdeaDetailScreen extends StatefulWidget {
  final Idea idea;

  const IdeaDetailScreen({super.key, required this.idea});

  @override
  State<IdeaDetailScreen> createState() => _IdeaDetailScreenState();
}

class _IdeaDetailScreenState extends State<IdeaDetailScreen> {
  late ScrollController _scrollController;
  double _imageHeight = 360;
  double _headerOpacity = 0;
  bool _recorded = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_recorded) {
      _recorded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<IdeaRepository>().recordView(widget.idea);
        }
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final offset = _scrollController.offset;
    setState(() {
      _imageHeight = (360 - offset * 0.45).clamp(120, 360);
      _headerOpacity = ((offset - 100) / 180).clamp(0.0, 1.0);
    });
  }

  String _formatCount(int c) {
    if (c >= 10000) return '${(c / 10000).toStringAsFixed(1)}w';
    if (c >= 1000) return '${(c / 1000).toStringAsFixed(1)}k';
    return c.toString();
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes} 分钟前';
    if (diff.inHours < 24) return '${diff.inHours} 小时前';
    if (diff.inDays < 7) return '${diff.inDays} 天前';
    return '${diff.inDays ~/ 7} 周前';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // 实时取最新状态——点赞/收藏后立即刷新
    final idea = context.select<IdeaRepository, Idea>(
      (r) => r.findById(widget.idea.id) ?? widget.idea,
    );
    final mood = idea.mood;

    return Scaffold(
      backgroundColor: AppColors.bgFor(isDark),
      body: Stack(
        children: [
          // 滚动内容
          CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: _imageHeight,
                pinned: true,
                backgroundColor: mood.start,
                leading: _BackButton(isDark: isDark),
                actions: [
                  _MoreButton(isDark: isDark),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: _ImmersiveCover(idea: idea, mood: mood),
                ),
              ),
              SliverToBoxAdapter(
                child: _Body(
                  idea: idea,
                  mood: mood,
                  isDark: isDark,
                  formatCount: _formatCount,
                  timeAgo: _timeAgo,
                ),
              ),
            ],
          ),

          // 顶部浮动标题
          Positioned(
            top: MediaQuery.of(context).padding.top + 14,
            left: 56,
            right: 56,
            child: Opacity(
              opacity: _headerOpacity,
              child: Text(
                idea.title,
                style: AppTypography.title.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),

          // 底部互动操作栏
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _ActionBar(
              idea: idea,
              isDark: isDark,
              formatCount: _formatCount,
            ),
          ),
        ],
      ),
    );
  }
}

class _ImmersiveCover extends StatelessWidget {
  final Idea idea;
  final IdeaMood mood;
  const _ImmersiveCover({required this.idea, required this.mood});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // 主渐变
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: mood.gradient,
            ),
          ),
        ),
        // 暗角
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.15),
                Colors.black.withValues(alpha: 0.65),
              ],
            ),
          ),
        ),
        // 极光光斑
        const IgnorePointer(
          child: CreativeBackground(
            isDark: true,
            blobColors: [Colors.white, Colors.white, Colors.white],
          ),
        ),
        // 巨大水印首字
        Positioned(
          right: -20,
          top: 40,
          child: Text(
            idea.title.isNotEmpty ? idea.title[0] : '·',
            style: AppTypography.displayHero.copyWith(
              fontSize: 220,
              color: Colors.white.withValues(alpha: 0.14),
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
        ),
        // 底部信息——标题浮在封面下半部
        Positioned(
          left: 20,
          right: 20,
          bottom: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 分类 + 情绪标签
              Row(
                children: [
                  _CoverChip(label: idea.category),
                  const SizedBox(width: 8),
                  _CoverChip(label: mood.label, outline: true),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                idea.title,
                style: AppTypography.displaySmall.copyWith(
                  fontSize: 26,
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CoverChip extends StatelessWidget {
  final String label;
  final bool outline;
  const _CoverChip({required this.label, this.outline = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: outline ? Colors.transparent : Colors.white.withValues(alpha: 0.2),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.4),
          width: 0.5,
        ),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        label,
        style: AppTypography.label.copyWith(
          color: Colors.white,
          fontSize: 9,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  final bool isDark;
  const _BackButton({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Pressable(
        onTap: () => Navigator.of(context).pop(),
        pressedScale: 0.9,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.32),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.2),
              width: 0.5,
            ),
          ),
          child: const Icon(
            Icons.arrow_back_rounded,
            color: Colors.white,
            size: 20,
          ),
        ),
      ),
    );
  }
}

class _MoreButton extends StatelessWidget {
  final bool isDark;
  const _MoreButton({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Pressable(
        pressedScale: 0.9,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.32),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.2),
              width: 0.5,
            ),
          ),
          child: const Icon(
            Icons.more_horiz_rounded,
            color: Colors.white,
            size: 20,
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final Idea idea;
  final IdeaMood mood;
  final bool isDark;
  final String Function(int) formatCount;
  final String Function(DateTime) timeAgo;

  const _Body({
    required this.idea,
    required this.mood,
    required this.isDark,
    required this.formatCount,
    required this.timeAgo,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 作者
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: mood.gradient,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    idea.authorName.isNotEmpty ? idea.authorName[0] : '?',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      idea.authorName,
                      style: AppTypography.title.copyWith(
                        color: AppColors.textPrimaryFor(isDark),
                      ),
                    ),
                    Text(
                      '${timeAgo(idea.createdAt)} · ${idea.comments} 条讨论',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondaryFor(isDark),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              _FollowButton(mood: mood),
            ],
          ),
          const SizedBox(height: 24),

          // 标签
          if (idea.tags.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: idea.tags.map((t) {
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: mood.start.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '#$t',
                    style: AppTypography.label.copyWith(
                      color: mood.start,
                      fontSize: 10,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
          ],

          // 正文
          Text(
            idea.description,
            style: AppTypography.body.copyWith(
              fontSize: 15,
              height: 1.85,
              color: AppColors.textPrimaryFor(isDark).withValues(alpha: 0.92),
            ),
          ),
          const SizedBox(height: 32),

          // 数据统计条
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.surfaceFor(isDark),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.dividerFor(isDark).withValues(alpha: 0.5),
                width: 0.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _Stat(
                  label: '点赞',
                  value: formatCount(idea.likes),
                  color: AppColors.accent,
                  isDark: isDark,
                ),
                _Divider(isDark: isDark),
                _Stat(
                  label: '收藏',
                  value: formatCount(idea.favorites),
                  color: AppColors.amber,
                  isDark: isDark,
                ),
                _Divider(isDark: isDark),
                _Stat(
                  label: '讨论',
                  value: formatCount(idea.comments),
                  color: AppColors.mint,
                  isDark: isDark,
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // 讨论区
          Row(
            children: [
              Text(
                '讨论',
                style: AppTypography.headline.copyWith(
                  fontSize: 18,
                  color: AppColors.textPrimaryFor(isDark),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${idea.comments}',
                style: AppTypography.label.copyWith(
                  color: AppColors.textTertiaryFor(isDark),
                  fontSize: 10,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _CommentPlaceholder(isDark: isDark),
          const SizedBox(height: 12),
          _CommentPlaceholder(isDark: isDark),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool isDark;
  const _Stat({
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
          value,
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

class _Divider extends StatelessWidget {
  final bool isDark;
  const _Divider({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 28,
      color: AppColors.dividerFor(isDark).withValues(alpha: 0.7),
    );
  }
}

class _FollowButton extends StatelessWidget {
  final IdeaMood mood;
  const _FollowButton({required this.mood});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Pressable(
      pressedScale: 0.94,
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('已关注作者'),
            duration: const Duration(milliseconds: 800),
            behavior: SnackBarBehavior.floating,
            backgroundColor: mood.start,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: mood.gradient,
          ),
          borderRadius: BorderRadius.circular(100),
        ),
        child: Text(
          '关注',
          style: AppTypography.label.copyWith(
            color: Colors.white,
            fontSize: 10,
          ),
        ),
      ),
    );
  }
}

class _CommentPlaceholder extends StatelessWidget {
  final bool isDark;
  const _CommentPlaceholder({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final rng = DateTime.now().millisecondsSinceEpoch;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceFor(isDark),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.dividerFor(isDark).withValues(alpha: 0.5),
          width: 0.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                'U${rng % 99}',
                style: AppTypography.label.copyWith(
                  color: AppColors.accent,
                  fontSize: 9,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '用户${(rng % 9999).toString().padLeft(4, '0')}',
                      style: AppTypography.subtitle.copyWith(
                        color: AppColors.textPrimaryFor(isDark),
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${(rng % 12) + 1}h',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textTertiaryFor(isDark),
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  height: 8,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.dividerFor(isDark),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 8,
                  width: 180,
                  decoration: BoxDecoration(
                    color: AppColors.dividerFor(isDark),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  final Idea idea;
  final bool isDark;
  final String Function(int) formatCount;

  const _ActionBar({
    required this.idea,
    required this.isDark,
    required this.formatCount,
  });

  @override
  Widget build(BuildContext context) {
    final mood = idea.mood;
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgFor(isDark).withValues(alpha: 0.92),
        border: Border(
          top: BorderSide(
            color: AppColors.dividerFor(isDark),
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          // 评论输入
          Expanded(
            child: GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('评论功能开发中'),
                    duration: const Duration(milliseconds: 800),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: mood.start,
                  ),
                );
              },
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceFor(isDark),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.edit_outlined,
                      size: 16,
                      color: AppColors.textTertiaryFor(isDark),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '说说你的想法...',
                      style: AppTypography.body.copyWith(
                        color: AppColors.textTertiaryFor(isDark),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          _ActionIcon(
            icon: idea.isLiked
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            count: formatCount(idea.likes),
            color: idea.isLiked ? AppColors.accent : AppColors.textSecondaryFor(isDark),
            isDark: isDark,
            onTap: () {
              HapticFeedback.lightImpact();
              context.read<IdeaRepository>().toggleLike(idea.id);
            },
          ),
          _ActionIcon(
            icon: idea.isFavorited
                ? Icons.bookmark_rounded
                : Icons.bookmark_border_rounded,
            count: formatCount(idea.favorites),
            color: idea.isFavorited
                ? AppColors.amber
                : AppColors.textSecondaryFor(isDark),
            isDark: isDark,
            onTap: () {
              HapticFeedback.lightImpact();
              context.read<IdeaRepository>().toggleFavorite(idea.id);
            },
          ),
          _ActionIcon(
            icon: Icons.ios_share_rounded,
            count: '分享',
            color: AppColors.textSecondaryFor(isDark),
            isDark: isDark,
            onTap: () {
              Share.share(
                '${idea.title}\n\n${idea.description}\n\n—— 来自 创意库 IdeaBase',
                subject: idea.title,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  final IconData icon;
  final String count;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  const _ActionIcon({
    required this.icon,
    required this.count,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      pressedScale: 0.85,
      child: Container(
        width: 44,
        height: 44,
        margin: const EdgeInsets.only(left: 4),
        decoration: BoxDecoration(
          color: AppColors.surfaceFor(isDark),
          shape: BoxShape.circle,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 1),
            Text(
              count,
              style: AppTypography.caption.copyWith(
                color: color,
                fontSize: 8,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
