import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/idea.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../screens/idea_detail_screen.dart';

/// 搜索页
/// 搜索栏从顶部 clip-path 展开出现
/// 下方「热门标签」瀑布流（每个标签字号 12–20sp 随机）
/// 搜索结果用三列小卡片瀑布流展示
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _expandController;
  bool _isSearching = false;
  String _query = '';

  final List<String> _hotTags = [
    '#AI', '#设计工具', '#极简主义', '#开放数据', '#开源',
    '#知识管理', '#社交网络', '#数据可视化', '#移动端', '#UX',
    '#创意写作', '#艺术编程', '#社区', '#公益', '#生活方式',
    '#效率', '#教育', '#游戏化', '#AR/VR', '#可持续发展',
  ];

  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void dispose() {
    _expandController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── 搜索栏标题 ───
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Text(
                '探索',
                style: AppTypography.displayMedium.copyWith(
                  fontSize: 32,
                  color: isDark ? Colors.white : AppColors.lightTextPrimary,
                ),
              ),
            ),

            // ─── 搜索输入框（clip-path 展开效果用 AnimatedContainer 模拟） ───
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutCubic,
              height: _isSearching ? 52 : 52,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _isSearching ? AppColors.accent : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: TextField(
                onTap: () {
                  if (!_isSearching) {
                    setState(() => _isSearching = true);
                    _expandController.forward();
                  }
                },
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: '搜索创意、标签、作者...',
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: AppColors.darkTextSecondary,
                    size: 22,
                  ),
                  suffixIcon: _query.isNotEmpty
                      ? GestureDetector(
                          onTap: () => setState(() => _query = ''),
                          child: const Icon(
                            Icons.close_rounded,
                            color: AppColors.darkTextSecondary,
                            size: 20,
                          ),
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
                style: TextStyle(
                  color: isDark ? Colors.white : AppColors.lightTextPrimary,
                  fontSize: 15,
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ─── 内容区域 ───
            Expanded(
              child: _query.isNotEmpty ? _buildSearchResults(isDark) : _buildHotTags(isDark),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHotTags(bool isDark) {
    final rng = math.Random(42);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            '热门标签',
            style: AppTypography.title.copyWith(
              color: isDark ? Colors.white : AppColors.lightTextPrimary,
              fontSize: 16,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _hotTags.map((tag) {
                      final fontSize = 12 + rng.nextDouble() * 8;
                      final opacity = 0.5 + rng.nextDouble() * 0.5;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _query = tag.replaceAll('#', '');
                            _isSearching = true;
                            _expandController.forward();
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              fontSize: fontSize,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accent.withValues(alpha: opacity),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchResults(bool isDark) {
    final results = Idea.mockIdeas.where((i) =>
      i.title.contains(_query) ||
      i.tags.any((t) => t.contains(_query)) ||
      i.category.contains(_query)
    ).toList();

    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 48, color: AppColors.darkTextSecondary),
            const SizedBox(height: 12),
            Text('未找到 "$_query"', style: AppTypography.body.copyWith(
              color: AppColors.darkTextSecondary,
            )),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              '找到 ${results.length} 个结果',
              style: AppTypography.body.copyWith(color: AppColors.darkTextSecondary),
            ),
          ),
          // 三列瀑布流
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildColumn(results, 0, isDark)),
              const SizedBox(width: 10),
              Expanded(child: _buildColumn(results, 1, isDark)),
              const SizedBox(width: 10),
              Expanded(child: _buildColumn(results, 2, isDark)),
            ],
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildColumn(List<Idea> ideas, int startIndex, bool isDark) {
    return Column(
      children: List.generate(
        ((ideas.length - startIndex + 2) / 3).ceil(),
        (i) {
          final idx = startIndex + i * 3;
          if (idx >= ideas.length) return const SizedBox.shrink();
          final idea = ideas[idx];
          final height = 140.0 + (idx * 37 % 60);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => IdeaDetailScreen(idea: idea),
                ),
              ),
              child: Container(
                height: height,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Stack(
                  children: [
                    // 颜色块
                    Container(
                      height: height * 0.6,
                      decoration: BoxDecoration(
                        color: _coverColor(idea.id.hashCode),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(14),
                        ),
                      ),
                    ),
                    // 文字
                    Positioned(
                      left: 10, right: 10,
                      bottom: 12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            idea.title,
                            style: AppTypography.subtitle.copyWith(
                              color: isDark ? Colors.white : AppColors.lightTextPrimary,
                              fontSize: 11,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            idea.authorName,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.darkTextSecondary,
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Color _coverColor(int hash) {
    final colors = [const Color(0xFFFF5533), const Color(0xFF3366FF),
      const Color(0xFFFFCC33), const Color(0xFF33CC66),
      const Color(0xFF9933FF), const Color(0xFFFF66AA)];
    return colors[hash.abs() % colors.length];
  }
}
