import 'package:flutter/material.dart';

import '../animations/app_motion.dart';
import '../models/idea.dart';
import '../screens/detail/idea_detail_screen.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'pressable.dart';
import 'local_idea_image.dart';

/// 杂志式灵感卡片
/// - 大封面 + 分类彩色角标
/// - 清晰信息层级：分类 → 标题 → 描述 → 元数据
/// - 宽窄交替形成节奏感
class StaggeredIdeaCard extends StatelessWidget {
  final Idea idea;
  final int index;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool isSelected;
  final String? collectionName;

  const StaggeredIdeaCard({
    super.key,
    required this.idea,
    required this.index,
    this.onTap,
    this.onLongPress,
    this.isSelected = false,
    this.collectionName,
  });

  @override
  Widget build(BuildContext context) {
    final isNarrow = index.isOdd;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradient = AppColors.gradientForCategory(idea.category);

    return Align(
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: isNarrow ? 0.62 : 1.0,
        child: Pressable(
          onTap: onTap ??
              () {
                Navigator.of(context).push(
                  AppMotion.route(IdeaDetailScreen(ideaId: idea.id)),
                );
              },
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            margin: EdgeInsets.only(
              right: isNarrow ? 14 : 0,
              bottom: 18,
            ),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceElevated
                  : AppColors.lightSurfaceElevated,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isSelected
                    ? AppColors.accent
                    : (isDark
                        ? Colors.white.withValues(alpha: 0.04)
                        : Colors.black.withValues(alpha: 0.04)),
                width: isSelected ? 1.5 : 0.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.05),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCover(gradient, isDark),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (idea.tags.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Wrap(
                            spacing: 5,
                            runSpacing: 5,
                            children: idea.tags.take(2).map((tag) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: gradient[0].withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  tag,
                                  style: AppTypography.caption.copyWith(
                                    color: gradient[0],
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.3,
                                    fontSize: 10,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      Text(
                        idea.title,
                        style: AppTypography.headline.copyWith(
                          fontSize: isNarrow ? 18 : 20,
                          height: 1.25,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        idea.description,
                        style: AppTypography.body.copyWith(
                          color: AppColors.darkTextSecondary,
                          fontSize: 12.5,
                          height: 1.5,
                        ),
                        maxLines: isNarrow ? 2 : 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: gradient,
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                idea.authorName.isNotEmpty
                                    ? idea.authorName[0]
                                    : '?',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              idea.authorName,
                              style: AppTypography.body.copyWith(
                                color: AppColors.darkTextSecondary,
                                fontSize: 11.5,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (idea.isFavorited)
                            const Icon(
                              Icons.bookmark_rounded,
                              size: 15,
                              color: AppColors.accent,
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

  Widget _buildCover(List<Color> gradient, bool isDark) {
    return AspectRatio(
      aspectRatio: 16 / 10,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(21)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            LocalIdeaImage(
              imagePath: idea.imagePath,
              cacheWidth: 960,
              fallback: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: gradient,
                  ),
                ),
                child: _CoverPattern(color: gradient[0]),
              ),
            ),
            // 底部渐变遮罩，增强角标可读性
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.35),
                    ],
                    stops: const [0.55, 1],
                  ),
                ),
              ),
            ),
            // 分类角标
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.18),
                    width: 0.5,
                  ),
                ),
                child: Text(
                  idea.category,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
            // 收藏标记
            if (idea.isFavorited)
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.bookmark_rounded,
                    color: AppColors.accent,
                    size: 14,
                  ),
                ),
              ),
            if (isSelected)
              const Positioned(
                top: 12,
                right: 12,
                child: CircleAvatar(
                  radius: 14,
                  backgroundColor: AppColors.accent,
                  child:
                      Icon(Icons.check_rounded, color: Colors.white, size: 18),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 封面图案：在没有图片时提供视觉纹理
class _CoverPattern extends StatelessWidget {
  final Color color;

  const _CoverPattern({required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _PatternPainter(color: color),
    );
  }
}

class _PatternPainter extends CustomPainter {
  final Color color;

  _PatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;
    // 几何点缀
    final circles = [
      Offset(size.width * 0.78, size.height * 0.28),
      Offset(size.width * 0.22, size.height * 0.72),
      Offset(size.width * 0.5, size.height * 0.5),
    ];
    final radii = [size.width * 0.18, size.width * 0.14, size.width * 0.08];
    for (var i = 0; i < circles.length; i++) {
      canvas.drawCircle(circles[i], radii[i], paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PatternPainter oldDelegate) =>
      oldDelegate.color != color;
}
