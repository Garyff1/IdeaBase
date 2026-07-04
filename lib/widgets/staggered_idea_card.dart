import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/idea.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../animations/spring_animation.dart';
import '../animations/app_motion.dart';
import '../screens/idea_detail_screen.dart';
import 'pressable.dart';

/// 创意卡片——瀑布流单元
/// 顶部情绪色渐变封面 + 漂浮分类徽章 + 标题 + 作者 + 互动条
/// 入场：fade + slide-up + slight scale，按下：scale 0.97
class StaggeredIdeaCard extends StatefulWidget {
  final Idea idea;
  final int index;
  final Animation<double> parent;
  final bool showActions;

  const StaggeredIdeaCard({
    super.key,
    required this.idea,
    required this.index,
    required this.parent,
    this.showActions = true,
  });

  @override
  State<StaggeredIdeaCard> createState() => _StaggeredIdeaCardState();
}

class _StaggeredIdeaCardState extends State<StaggeredIdeaCard> {
  String _formatCount(int c) {
    if (c >= 10000) return '${(c / 10000).toStringAsFixed(1)}w';
    if (c >= 1000) return '${(c / 1000).toStringAsFixed(1)}k';
    return c.toString();
  }

  void _open() {
    HapticFeedback.selectionClick();
    Navigator.of(context).push(
      AppMotion.fadeScaleRoute(
        builder: (_) => IdeaDetailScreen(idea: widget.idea),
        duration: AppDurations.heroTransition,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final idea = widget.idea;
    final mood = idea.mood;

    final interval = Stagger.interval(
      widget.index % 8,
      8,
      span: 0.55,
    );

    return AppMotion.staggeredEntry(
      parent: widget.parent,
      interval: interval,
      beginOffset: const Offset(0, 0.12),
      child: Pressable(
        onTap: _open,
        pressedScale: 0.97,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceFor(isDark),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: AppColors.dividerFor(isDark).withValues(alpha: 0.5),
              width: 0.5,
            ),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: mood.start.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Cover(idea: idea, mood: mood, isDark: isDark),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 标签行
                      if (idea.tags.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: idea.tags.take(2).map((t) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: mood.start.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '#$t',
                                  style: AppTypography.caption.copyWith(
                                    color: mood.start,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 9,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      // 标题
                      Text(
                        idea.title,
                        style: AppTypography.headline.copyWith(
                          fontSize: 17,
                          color: AppColors.textPrimaryFor(isDark),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      // 描述（一行）
                      Text(
                        idea.description,
                        style: AppTypography.body.copyWith(
                          fontSize: 12,
                          color: AppColors.textSecondaryFor(isDark),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                      // 作者 + 互动
                      Row(
                        children: [
                          _Avatar(name: idea.authorName, mood: mood),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              idea.authorName,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondaryFor(isDark),
                                fontSize: 11,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(
                            idea.isLiked
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 14,
                            color: idea.isLiked
                                ? AppColors.accent
                                : AppColors.textTertiaryFor(isDark),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatCount(idea.likes),
                            style: AppTypography.number.copyWith(
                              fontSize: 11,
                              color: AppColors.textSecondaryFor(isDark),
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
        ),
      ),
    );
  }
}

/// 卡片封面——情绪色径向渐变 + 装饰几何 + 分类徽章
class _Cover extends StatelessWidget {
  final Idea idea;
  final IdeaMood mood;
  final bool isDark;

  const _Cover({required this.idea, required this.mood, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final ratio = (idea.id.hashCode.abs() % 3) == 0 ? 1.0 : 0.78;
    return AspectRatio(
      aspectRatio: ratio,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 主渐变
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  mood.start,
                  mood.end,
                ],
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
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.35),
                ],
              ),
            ),
          ),
          // 装饰几何——基于 id hash 生成稳定的随机图案
          _GeometricPattern(seed: idea.id.hashCode, color: Colors.white),
          // 分类徽章
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.35),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.25),
                  width: 0.5,
                ),
                borderRadius: BorderRadius.circular(100),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    idea.category,
                    style: AppTypography.label.copyWith(
                      color: Colors.white,
                      fontSize: 9,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // 大首字母——巨大的水印字符
          Positioned(
            right: -8,
            bottom: -16,
            child: Text(
              idea.title.isNotEmpty ? idea.title[0] : '·',
              style: AppTypography.displayHero.copyWith(
                fontSize: 120,
                color: Colors.white.withValues(alpha: 0.18),
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 基于种子的稳定几何图案——圆 / 线 / 点
class _GeometricPattern extends StatelessWidget {
  final int seed;
  final Color color;
  const _GeometricPattern({required this.seed, required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GeometricPainter(seed: seed, color: color),
      child: const SizedBox.expand(),
    );
  }
}

class _GeometricPainter extends CustomPainter {
  final int seed;
  final Color color;
  _GeometricPainter({required this.seed, required this.color});

  double _rand(int i) {
    final v = (seed * 9301 + i * 49297) % 233280;
    return v / 233280;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = color.withValues(alpha: 0.18);

    // 几个圆环
    for (var i = 0; i < 3; i++) {
      final cx = size.width * (0.3 + _rand(i + 1) * 0.5);
      final cy = size.height * (0.2 + _rand(i + 7) * 0.6);
      final r = size.width * (0.1 + _rand(i + 13) * 0.18);
      canvas.drawCircle(Offset(cx, cy), r, paint);
    }
    // 几条斜线
    for (var i = 0; i < 2; i++) {
      final x1 = size.width * _rand(i + 21);
      final y1 = size.height * _rand(i + 27);
      final x2 = size.width * _rand(i + 33);
      final y2 = size.height * _rand(i + 39);
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GeometricPainter oldDelegate) =>
      seed != oldDelegate.seed;
}

/// 作者首字母头像——情绪色边框
class _Avatar extends StatelessWidget {
  final String name;
  final IdeaMood mood;
  const _Avatar({required this.name, required this.mood});

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0] : '?';
    return Container(
      width: 22,
      height: 22,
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
          initial,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
