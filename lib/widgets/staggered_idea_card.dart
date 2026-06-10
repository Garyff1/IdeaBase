import 'package:flutter/material.dart';
import '../models/idea.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../screens/idea_detail_screen.dart';

/// 交错式创意卡片
/// 奇数宽度 65%，偶数宽度 100%，营造阅读节奏
/// 封面图 4:3，标题 20sp 粗体，进入视口时从下方淡入
class StaggeredIdeaCard extends StatefulWidget {
  final Idea idea;
  final int index;
  final bool isVisible;

  const StaggeredIdeaCard({
    super.key,
    required this.idea,
    required this.index,
    this.isVisible = true,
  });

  @override
  State<StaggeredIdeaCard> createState() => _StaggeredIdeaCardState();
}

class _StaggeredIdeaCardState extends State<StaggeredIdeaCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnim;
  late final Animation<double> _opacityAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    final delay = widget.index * 0.08;
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Interval(delay, delay + 0.2, curve: Curves.easeOutCubic),
    ));

    _opacityAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(delay, delay + 0.15, curve: Curves.easeOut),
      ),
    );

    if (widget.isVisible) _controller.forward();
  }

  @override
  void didUpdateWidget(StaggeredIdeaCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible && !_controller.isCompleted) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isNarrow = widget.index.isOdd;

    return Align(
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: isNarrow ? 0.65 : 1.0,
        child: FadeTransition(
          opacity: _opacityAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  PageRouteBuilder(
                    pageBuilder: (_, __, ___) => IdeaDetailScreen(idea: widget.idea),
                    transitionDuration: const Duration(milliseconds: 400),
                    reverseTransitionDuration: const Duration(milliseconds: 350),
                    transitionsBuilder: (_, anim, __, child) {
                      return FadeTransition(
                        opacity: anim,
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.95, end: 1.0).animate(
                            CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
                          ),
                          child: child,
                        ),
                      );
                    },
                  ),
                );
              },
              child: Container(
                margin: EdgeInsets.only(
                  right: isNarrow ? 16 : 0,
                  bottom: 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 封面图（4:3）
                    _buildCover(),
                    const SizedBox(height: 14),
                    // 标签
                    if (widget.idea.tags.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: widget.idea.tags.take(2).map((tag) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.accent.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  tag,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.accent,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    // 标题
                    Text(
                      widget.idea.title,
                      style: AppTypography.headline.copyWith(
                        fontSize: isNarrow ? 20 : 22,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    // 作者信息
                    Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: const BoxDecoration(
                            color: AppColors.darkDivider,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              widget.idea.authorName.isNotEmpty
                                  ? widget.idea.authorName[0]
                                  : '?',
                              style: const TextStyle(
                                color: AppColors.darkTextSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          widget.idea.authorName,
                          style: AppTypography.body.copyWith(
                            color: AppColors.darkTextSecondary,
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.favorite_border_rounded,
                          size: 14,
                          color: AppColors.darkTextSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatCount(widget.idea.likes),
                          style: AppTypography.caption.copyWith(
                            color: AppColors.darkTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCover() {
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: AppColors.darkSurface,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 封面占位渐变 (模拟图片)
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    _coverColor(),
                    _coverColor().withValues(alpha: 0.6),
                  ],
                ),
              ),
            ),
            // 类别标签水印
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.darkBg.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  widget.idea.category,
                  style: AppTypography.caption.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _coverColor() {
    final colors = [
      const Color(0xFFFF5533),
      const Color(0xFF3366FF),
      const Color(0xFFFFCC33),
      const Color(0xFF33CC66),
      const Color(0xFF9933FF),
      const Color(0xFFFF66AA),
    ];
    return colors[widget.idea.id.hashCode.abs() % colors.length];
  }

  String _formatCount(int count) {
    if (count >= 10000) return '${(count / 1000).toStringAsFixed(1)}k';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}k';
    return count.toString();
  }
}
