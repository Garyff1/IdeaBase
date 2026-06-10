import 'package:flutter/material.dart';
import '../models/idea.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/staggered_idea_card.dart';
import '../widgets/animated_fab.dart';

/// 首页 Home
/// - 顶部横向滚动分类 chip 栏
/// - 交错式卡片列表（奇数 65% / 偶数 100% 宽度）
/// - 卡片进入视口动画
/// - 右下角 AnimatedFab
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = '推荐';
  final ScrollController _scrollController = ScrollController();
  bool _showSearch = false;

  final List<String> _categories = [
    '推荐', ...Idea.allCategories,
  ];

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<Idea> get _filteredIdeas {
    if (_selectedCategory == '推荐') return Idea.mockIdeas;
    return Idea.mockIdeas.where((i) => i.category == _selectedCategory).toList();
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
            // ─── 顶栏 ───
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '创意库',
                        style: AppTypography.displayMedium.copyWith(
                          fontSize: 32,
                          color: isDark ? Colors.white : AppColors.lightTextPrimary,
                        ),
                      ),
                      Text(
                        '发现灵感 · 分享创意',
                        style: AppTypography.body.copyWith(
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // 搜索按钮
                  GestureDetector(
                    onTap: () => setState(() => _showSearch = !_showSearch),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.search_rounded,
                        color: AppColors.darkTextSecondary,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // 设置/更多
                  GestureDetector(
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.tune_rounded,
                        color: AppColors.darkTextSecondary,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ─── 搜索栏（展开动画） ───
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: TextField(
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: '搜索创意...',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: AppColors.darkTextSecondary,
                        size: 20,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    style: TextStyle(
                      color: isDark ? Colors.white : AppColors.lightTextPrimary,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              crossFadeState: _showSearch
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 300),
            ),

            // ─── 分类 Chip 横向滚动 ───
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = cat == _selectedCategory;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutBack,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.accent
                            : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        cat,
                        style: AppTypography.subtitle.copyWith(
                          color: isSelected
                              ? Colors.white
                              : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 8),

            // ─── 创意卡片列表（BouncingScrollPhysics） ───
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _filteredIdeas.length + 1, // +1 for bottom padding
                itemBuilder: (context, index) {
                  if (index == _filteredIdeas.length) {
                    return const SizedBox(height: 80);
                  }
                  final idea = _filteredIdeas[index];
                  return StaggeredIdeaCard(
                    idea: idea,
                    index: index,
                    isVisible: true,
                  );
                },
              ),
            ),
          ],
        ),
      ),
      // ─── FAB ───
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 16, right: 8),
        child: AnimatedFab(onTap: () {
          // 展开更多选项
        }),
      ),
    );
  }
}
