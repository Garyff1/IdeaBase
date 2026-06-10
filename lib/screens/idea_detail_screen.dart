import 'package:flutter/material.dart';
import '../models/idea.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// 创意详情页
/// Hero 动画——从列表卡片展开到全屏
/// 顶部全屏封面图，滑动时视差收缩，标题浮到导航栏
/// 底部固定操作栏：点赞、收藏、分享、评论
class IdeaDetailScreen extends StatefulWidget {
  final Idea idea;

  const IdeaDetailScreen({super.key, required this.idea});

  @override
  State<IdeaDetailScreen> createState() => _IdeaDetailScreenState();
}

class _IdeaDetailScreenState extends State<IdeaDetailScreen> {
  late ScrollController _scrollController;
  double _imageHeight = 320;
  double _headerOpacity = 0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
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
      _imageHeight = (320 - offset * 0.5).clamp(100, 320);
      _headerOpacity = (offset / 200).clamp(0, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: Stack(
        children: [
          // ─── 滚动内容 ───
          CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: _imageHeight,
                pinned: true,
                backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
                leading: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.darkBg.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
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
                    child: Stack(
                      children: [
                        // 类别标签
                        Positioned(
                          top: 80,
                          left: 20,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.darkBg.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              widget.idea.category,
                              style: AppTypography.label.copyWith(
                                color: Colors.white, fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ─── 正文内容 ───
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 标题
                      Text(
                        widget.idea.title,
                        style: AppTypography.displaySmall.copyWith(
                          fontSize: 28,
                          color: isDark ? Colors.white : AppColors.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // 作者信息
                      Row(
                        children: [
                          Container(
                            width: 36, height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.darkDivider,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                widget.idea.authorName[0],
                                style: const TextStyle(
                                  color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.idea.authorName,
                                style: AppTypography.title.copyWith(
                                  color: isDark ? Colors.white : AppColors.lightTextPrimary,
                                ),
                              ),
                              Text(
                                '${_timeAgo(widget.idea.createdAt)} · ${widget.idea.comments} 评论',
                                style: AppTypography.body.copyWith(
                                  color: AppColors.darkTextSecondary,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.more_horiz_rounded,
                            color: AppColors.darkTextSecondary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // 标签区
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: widget.idea.tags.map((tag) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              tag,
                              style: AppTypography.label.copyWith(
                                color: AppColors.accent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 28),

                      // 描述正文
                      Text(
                        widget.idea.description,
                        style: AppTypography.body.copyWith(
                          fontSize: 15,
                          height: 1.8,
                          color: isDark ? const Color(0xFFCCCCCC) : const Color(0xFF333333),
                        ),
                      ),
                      const SizedBox(height: 40),

                      // 分割线
                      Container(height: 1, color: isDark ? AppColors.darkDivider : AppColors.lightDivider),
                      const SizedBox(height: 24),

                      // 相关讨论
                      Text(
                        '讨论 (${widget.idea.comments})',
                        style: AppTypography.title.copyWith(
                          color: isDark ? Colors.white : AppColors.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildCommentPlaceholder(isDark),
                      _buildCommentPlaceholder(isDark),
                      const SizedBox(height: 16),
                      // 评论区输入
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: AppColors.darkTextSecondary,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '发表你的想法...',
                              style: AppTypography.body.copyWith(
                                color: AppColors.darkTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // ─── 顶部浮动标题（滚动后出现） ───
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 80,
            right: 20,
            child: Opacity(
              opacity: _headerOpacity,
              child: Text(
                widget.idea.title,
                style: AppTypography.title.copyWith(
                  color: isDark ? Colors.white : AppColors.lightTextPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),

          // ─── 底部固定操作栏 ───
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.only(
                left: 20, right: 20, top: 12,
                bottom: MediaQuery.of(context).padding.bottom + 12,
              ),
              decoration: BoxDecoration(
                color: (isDark ? AppColors.darkBg : AppColors.lightBg).withValues(alpha: 0.95),
                border: Border(
                  top: BorderSide(
                    color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
                    width: 0.3,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _ActionButton(Icons.favorite_outline_rounded, '${_formatCount(widget.idea.likes)}', AppColors.accent),
                  _ActionButton(Icons.bookmark_outline_rounded, '${_formatCount(widget.idea.favorites)}', AppColors.darkTextSecondary),
                  _ActionButton(Icons.send_outlined, '分享', AppColors.darkTextSecondary),
                  _ActionButton(Icons.chat_bubble_outline_rounded, '${widget.idea.comments}', AppColors.darkTextSecondary),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentPlaceholder(bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28, height: 28,
            decoration: const BoxDecoration(
              color: AppColors.darkDivider,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('用户${(DateTime.now().millisecondsSinceEpoch % 1000).toString().padLeft(3, '0')}',
                  style: AppTypography.subtitle.copyWith(
                    color: AppColors.darkTextSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  height: 12,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  height: 12,
                  width: 200,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _coverColor() {
    final colors = [
      const Color(0xFFFF5533), const Color(0xFF3366FF),
      const Color(0xFFFFCC33), const Color(0xFF33CC66),
      const Color(0xFF9933FF), const Color(0xFFFF66AA),
    ];
    return colors[widget.idea.id.hashCode.abs() % colors.length];
  }

  String _formatCount(int c) {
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
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _ActionButton(this.icon, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(label, style: AppTypography.caption.copyWith(color: color)),
        ],
      ),
    );
  }
}
