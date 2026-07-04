import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../animations/app_motion.dart';
import '../animations/spring_animation.dart';
import '../models/idea.dart';
import '../repositories/idea_repository.dart';
import '../screens/idea_detail_screen.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/creative_background.dart';
import '../widgets/pressable.dart';

/// 搜索页
/// 极光背景 + 巨型标题 + 热门标签云（情绪色 + 字号渐变）+ 三列瀑布结果
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _focusController;
  late final AnimationController _staggerController;
  String _query = '';
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  final List<_HotTag> _hotTags = [
    _HotTag('#AI', AppColors.violet, 1.0),
    _HotTag('#设计工具', AppColors.accent, 0.92),
    _HotTag('#极简主义', AppColors.mint, 0.78),
    _HotTag('#开放数据', AppColors.sky, 0.7),
    _HotTag('#开源', AppColors.amber, 0.85),
    _HotTag('#知识管理', AppColors.violet, 0.66),
    _HotTag('#社交网络', AppColors.rose, 0.6),
    _HotTag('#数据可视化', AppColors.sky, 0.74),
    _HotTag('#移动端', AppColors.accent, 0.55),
    _HotTag('#UX', AppColors.mint, 0.82),
    _HotTag('#创意写作', AppColors.amber, 0.68),
    _HotTag('#艺术编程', AppColors.violet, 0.72),
    _HotTag('#社区', AppColors.rose, 0.58),
    _HotTag('#公益', AppColors.mint, 0.64),
    _HotTag('#生活方式', AppColors.accent, 0.76),
    _HotTag('#效率', AppColors.amber, 0.62),
    _HotTag('#教育', AppColors.sky, 0.56),
    _HotTag('#游戏化', AppColors.rose, 0.7),
    _HotTag('#AR/VR', AppColors.violet, 0.54),
    _HotTag('#可持续发展', AppColors.mint, 0.6),
  ];

  @override
  void initState() {
    super.initState();
    _focusController = AnimationController(
      vsync: this,
      duration: AppDurations.searchExpand,
    );
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _staggerController.forward();
    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        _focusController.forward();
      } else {
        _focusController.reverse();
      }
    });
  }

  @override
  void dispose() {
    _focusController.dispose();
    _staggerController.dispose();
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _setQuery(String q) {
    setState(() => _query = q);
    _textController.text = q;
    _textController.selection =
        TextSelection.collapsed(offset: q.length);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppColors.bgFor(isDark),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          CreativeBackground(
            isDark: isDark,
            blobColors: const [
              AppColors.violet,
              AppColors.accent,
              AppColors.sky,
            ],
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 顶部标题
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.violet.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'EXPLORE',
                          style: AppTypography.label.copyWith(
                            color: AppColors.violet,
                            fontSize: 9,
                            letterSpacing: 1.8,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '探索',
                        style: AppTypography.displayMedium.copyWith(
                          fontSize: 38,
                          color: AppColors.textPrimaryFor(isDark),
                        ),
                      ),
                    ],
                  ),
                ),

                // 搜索框
                _SearchField(
                  controller: _textController,
                  focusNode: _focusNode,
                  query: _query,
                  isDark: isDark,
                  onChanged: (v) => setState(() => _query = v),
                  onClear: () {
                    setState(() => _query = '');
                    _textController.clear();
                  },
                ),

                const SizedBox(height: 16),

                // 内容
                Expanded(
                  child: _query.isNotEmpty
                      ? _buildResults(isDark)
                      : _buildHotTags(isDark),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHotTags(bool isDark) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_fire_department_rounded,
                  size: 14, color: AppColors.accent),
              const SizedBox(width: 6),
              Text(
                '热门标签',
                style: AppTypography.title.copyWith(
                  fontSize: 15,
                  color: AppColors.textPrimaryFor(isDark),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 10,
            children: _hotTags.asMap().entries.map((e) {
              final i = e.key;
              final tag = e.value;
              final interval = Stagger.interval(i, _hotTags.length, span: 0.4);
              return AppMotion.staggeredEntry(
                parent: _staggerController,
                interval: interval,
                beginOffset: const Offset(0, 0.2),
                child: _HotTagChip(
                  tag: tag,
                  isDark: isDark,
                  onTap: () => _setQuery(tag.label.replaceAll('#', '')),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),
          // 推荐创意——3 列横滑预览
          Text(
            '最近发布',
            style: AppTypography.title.copyWith(
              fontSize: 15,
              color: AppColors.textPrimaryFor(isDark),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 160,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(right: 20),
              itemCount: context.read<IdeaRepository>().ideas.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final idea = context.read<IdeaRepository>().ideas[i];
                return _HorizontalIdeaCard(
                  idea: idea,
                  isDark: isDark,
                  onTap: () => Navigator.of(context).push(
                    AppMotion.fadeScaleRoute(
                      builder: (_) => IdeaDetailScreen(idea: idea),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(bool isDark) {
    final results = context.read<IdeaRepository>().search(_query);
    if (results.isEmpty) {
      return _EmptyResult(query: _query, isDark: isDark);
    }
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '找到 ${results.length} 个结果',
            style: AppTypography.label.copyWith(
              color: AppColors.textSecondaryFor(isDark),
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 16),
          // 单列结果列表——比 3 列更可读
          Column(
            children: results.asMap().entries.map((e) {
              final i = e.key;
              final idea = e.value;
              final interval = Stagger.interval(i, results.length, span: 0.4);
              return AppMotion.staggeredEntry(
                parent: _staggerController,
                interval: interval,
                beginOffset: const Offset(0.06, 0),
                child: _ResultRow(
                  idea: idea,
                  isDark: isDark,
                  onTap: () => Navigator.of(context).push(
                    AppMotion.fadeScaleRoute(
                      builder: (_) => IdeaDetailScreen(idea: idea),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _HotTag {
  final String label;
  final Color color;
  final double weight;
  const _HotTag(this.label, this.color, this.weight);
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String query;
  final bool isDark;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.query,
    required this.isDark,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: AppColors.surfaceFor(isDark).withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: query.isNotEmpty
                ? AppColors.accent.withValues(alpha: 0.6)
                : AppColors.dividerFor(isDark).withValues(alpha: 0.5),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            const SizedBox(width: 16),
            Icon(
              Icons.search_rounded,
              color: query.isNotEmpty
                  ? AppColors.accent
                  : AppColors.textTertiaryFor(isDark),
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                onChanged: onChanged,
                style: AppTypography.body.copyWith(
                  fontSize: 15,
                  color: AppColors.textPrimaryFor(isDark),
                ),
                decoration: InputDecoration(
                  hintText: '搜索创意、标签、作者...',
                  hintStyle: AppTypography.body.copyWith(
                    color: AppColors.textTertiaryFor(isDark),
                    fontSize: 14,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
            ),
            if (query.isNotEmpty)
              Pressable(
                onTap: onClear,
                pressedScale: 0.85,
                child: Container(
                  margin: const EdgeInsets.only(right: 12),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: AppColors.dividerFor(isDark),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                    size: 14,
                  ),
                ),
              )
            else
              const SizedBox(width: 16),
          ],
        ),
      ),
    );
  }
}

class _HotTagChip extends StatelessWidget {
  final _HotTag tag;
  final bool isDark;
  final VoidCallback onTap;

  const _HotTagChip({
    required this.tag,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fontSize = 12 + tag.weight * 9;
    return Pressable(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      pressedScale: 0.92,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: tag.color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: tag.color.withValues(alpha: 0.3),
            width: 0.5,
          ),
        ),
        child: Text(
          tag.label,
          style: AppTypography.subtitle.copyWith(
            fontSize: fontSize,
            color: tag.color,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
      ),
    );
  }
}

class _HorizontalIdeaCard extends StatelessWidget {
  final Idea idea;
  final bool isDark;
  final VoidCallback onTap;

  const _HorizontalIdeaCard({
    required this.idea,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      pressedScale: 0.96,
      child: Container(
        width: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: idea.mood.gradient,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -10,
              bottom: -20,
              child: Text(
                idea.title.isNotEmpty ? idea.title[0] : '·',
                style: AppTypography.displayHero.copyWith(
                  fontSize: 100,
                  color: Colors.white.withValues(alpha: 0.16),
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                      const SizedBox(height: 4),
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

class _ResultRow extends StatelessWidget {
  final Idea idea;
  final bool isDark;
  final VoidCallback onTap;

  const _ResultRow({
    required this.idea,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceFor(isDark),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.dividerFor(isDark).withValues(alpha: 0.5),
            width: 0.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: idea.mood.gradient,
                ),
              ),
              child: Center(
                child: Text(
                  idea.title.isNotEmpty ? idea.title[0] : '·',
                  style: AppTypography.displaySmall.copyWith(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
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
                    idea.title,
                    style: AppTypography.title.copyWith(
                      fontSize: 14,
                      color: AppColors.textPrimaryFor(isDark),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    idea.description,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondaryFor(isDark),
                      fontSize: 10,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: idea.mood.start.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                idea.category,
                style: AppTypography.label.copyWith(
                  color: idea.mood.start,
                  fontSize: 9,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyResult extends StatelessWidget {
  final String query;
  final bool isDark;
  const _EmptyResult({required this.query, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Center(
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
              Icons.search_off_rounded,
              size: 28,
              color: AppColors.textTertiaryFor(isDark),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '未找到 "$query"',
            style: AppTypography.subtitle.copyWith(
              color: AppColors.textSecondaryFor(isDark),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '试试别的关键词',
            style: AppTypography.caption.copyWith(
              color: AppColors.textTertiaryFor(isDark),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
