import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../animations/app_motion.dart';
import '../../models/idea.dart';
import '../../repositories/app_settings_repository.dart';
import '../../repositories/idea_repository.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../widgets/creative_background.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/local_idea_image.dart';
import '../../widgets/pressable.dart';
import '../detail/idea_detail_screen.dart';

part 'search_widgets.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const Duration _searchDebounce = Duration(milliseconds: 220);

  final TextEditingController _queryController = TextEditingController();
  bool _isSearching = false;
  bool? _includeArchived;
  String _query = '';
  String _debouncedQuery = '';
  Timer? _searchTimer;
  String? _selectedCategory;
  String? _selectedCollectionId;
  bool _unassignedOnly = false;

  @override
  void dispose() {
    _searchTimer?.cancel();
    _queryController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    setState(() => _query = value);
    _searchTimer?.cancel();
    _searchTimer = Timer(_searchDebounce, () {
      if (!mounted) return;
      setState(() => _debouncedQuery = value);
    });
  }

  void _clearQuery() {
    _searchTimer?.cancel();
    _queryController.clear();
    setState(() {
      _query = '';
      _debouncedQuery = '';
    });
  }

  void _searchForTag(String tag) {
    _searchTimer?.cancel();
    _queryController.text = tag;
    setState(() {
      _query = tag;
      _debouncedQuery = tag;
      _isSearching = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final repository = context.watch<IdeaRepository>();
    final settings = context.watch<AppSettingsRepository>();
    final includeArchived =
        _includeArchived ?? settings.searchIncludeArchivedByDefault;
    final effectiveCollectionId =
        repository.findCollectionById(_selectedCollectionId)?.id;
    final hasFilters = _selectedCategory != null ||
        effectiveCollectionId != null ||
        _unassignedOnly ||
        includeArchived != settings.searchIncludeArchivedByDefault;
    final results = repository.searchFiltered(
      query: _debouncedQuery,
      includeArchived: includeArchived,
      category: _selectedCategory,
      collectionId: effectiveCollectionId,
      unassignedOnly: _unassignedOnly,
    );
    final showResults = _query.trim().isNotEmpty || hasFilters;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: CreativeBackground(
        enabled: settings.dynamicBackgroundEnabled,
        intensity: _query.trim().isEmpty ? 0.45 : 0.18,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Text(
                  '搜索',
                  style: AppTypography.displayMedium.copyWith(
                    fontSize: 32,
                    color: isDark ? Colors.white : AppColors.lightTextPrimary,
                  ),
                ),
              ),
              AnimatedContainer(
                duration: AppMotion.normal,
                curve: AppMotion.emphasized,
                height: 52,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceElevated
                      : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: _isSearching
                        ? AppColors.accent
                        : (isDark
                            ? Colors.white.withValues(alpha: 0.06)
                            : Colors.black.withValues(alpha: 0.04)),
                    width: 1.2,
                  ),
                  boxShadow: _isSearching
                      ? [
                          BoxShadow(
                            color: AppColors.accent.withValues(alpha: 0.14),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                ),
                child: TextField(
                  controller: _queryController,
                  onTap: () {
                    if (!_isSearching) {
                      setState(() => _isSearching = true);
                    }
                  },
                  onChanged: _onQueryChanged,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: '搜索标题、描述、分类、标签或灵感集...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.darkTextSecondary,
                      size: 22,
                    ),
                    suffixIcon: _query.isNotEmpty
                        ? GestureDetector(
                            onTap: _clearQuery,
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
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  children: [
                    _SearchFilterMenu(
                      label: _selectedCategory ?? '全部分类',
                      active: _selectedCategory != null,
                      items: [
                        const PopupMenuItem<String?>(
                          value: null,
                          child: Text('全部分类'),
                        ),
                        ...Idea.allCategories.map(
                          (category) => PopupMenuItem<String?>(
                            value: category,
                            child: Text(category),
                          ),
                        ),
                      ],
                      onSelected: (value) =>
                          setState(() => _selectedCategory = value),
                    ),
                    const SizedBox(width: 8),
                    _SearchFilterMenu(
                      label: _unassignedOnly
                          ? '未加入灵感集'
                          : repository
                                  .findCollectionById(effectiveCollectionId)
                                  ?.name ??
                              '全部灵感集',
                      active: effectiveCollectionId != null || _unassignedOnly,
                      items: [
                        const PopupMenuItem<String>(
                          value: '__all__',
                          child: Text('全部灵感集'),
                        ),
                        const PopupMenuItem<String>(
                          value: '__unassigned__',
                          child: Text('未加入灵感集'),
                        ),
                        ...repository.collections.map(
                          (collection) => PopupMenuItem<String>(
                            value: collection.id,
                            child: Text(collection.name),
                          ),
                        ),
                      ],
                      onSelected: (value) => setState(() {
                        _unassignedOnly = value == '__unassigned__';
                        _selectedCollectionId =
                            value.startsWith('__') ? null : value;
                      }),
                    ),
                    const SizedBox(width: 8),
                    _SearchFilterChip(
                      label: includeArchived ? '已包含归档' : '包含归档',
                      active: includeArchived,
                      onTap: () =>
                          setState(() => _includeArchived = !includeArchived),
                    ),
                    if (hasFilters) ...[
                      const SizedBox(width: 8),
                      _SearchFilterChip(
                        label: '清除筛选',
                        active: false,
                        onTap: () => setState(() {
                          _selectedCategory = null;
                          _selectedCollectionId = null;
                          _unassignedOnly = false;
                          _includeArchived = null;
                        }),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: AnimatedSwitcher(
                  duration: AppMotion.medium,
                  switchInCurve: AppMotion.emphasized,
                  child: showResults
                      ? _buildSearchResults(results, isDark, repository)
                      : _buildHotTags(repository, isDark),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHotTags(IdeaRepository repository, bool isDark) {
    final rng = math.Random(42);
    final tags = <String>{
      ...repository.ideas.expand((idea) => idea.tags),
      ...Idea.allCategories,
    }.where((tag) => tag.trim().isNotEmpty).toList();

    if (tags.isEmpty) {
      return const EmptyState(
        key: ValueKey('hot-tags-empty'),
        icon: Icons.sell_outlined,
        title: '还没有标签',
        message: '给灵感添加标签后，这里会出现热门标签。',
      );
    }

    return Column(
      key: const ValueKey('hot-tags'),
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
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Wrap(
                spacing: 10,
                runSpacing: 12,
                children: tags.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final tag = entry.value;
                  final fontSize = 12 + rng.nextDouble() * 8;
                  final opacity = 0.55 + rng.nextDouble() * 0.45;
                  final isHot = idx % 5 == 0;
                  final isFeatured = idx % 7 == 3;
                  final gradientColors = isFeatured
                      ? AppColors.gradientForCategory(
                          Idea.allCategories[idx % Idea.allCategories.length])
                      : [AppColors.accent, AppColors.accentLight];
                  return Pressable(
                    onTap: () => _searchForTag(tag),
                    child: AnimatedContainer(
                      duration: AppMotion.normal,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: gradientColors
                              .map((c) =>
                                  c.withValues(alpha: isHot ? 0.32 : 0.18))
                              .toList(),
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(
                          color: gradientColors.first
                              .withValues(alpha: isHot ? 0.55 : 0.32),
                          width: 1,
                        ),
                        boxShadow: isHot
                            ? [
                                BoxShadow(
                                  color: gradientColors.first
                                      .withValues(alpha: 0.18),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isHot) ...[
                            Icon(
                              Icons.local_fire_department_rounded,
                              size: fontSize - 1,
                              color: gradientColors.first
                                  .withValues(alpha: opacity),
                            ),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            '#$tag',
                            style: TextStyle(
                              fontSize: fontSize,
                              fontWeight: FontWeight.w600,
                              color: gradientColors.first
                                  .withValues(alpha: opacity),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchResults(
    List<Idea> results,
    bool isDark,
    IdeaRepository repository,
  ) {
    if (results.isEmpty) {
      return const EmptyState(
        key: ValueKey('search-empty'),
        icon: Icons.search_off_rounded,
        title: '没有找到相关灵感',
        message: '换个关键词或筛选条件试试。',
      );
    }

    return SingleChildScrollView(
      key: ValueKey('search-results-${results.length}-$_debouncedQuery'),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              '找到 ${results.length} 条结果',
              style: AppTypography.body
                  .copyWith(color: AppColors.darkTextSecondary),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildColumn(results, 0, isDark, repository)),
              const SizedBox(width: 10),
              Expanded(child: _buildColumn(results, 1, isDark, repository)),
              const SizedBox(width: 10),
              Expanded(child: _buildColumn(results, 2, isDark, repository)),
            ],
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildColumn(
    List<Idea> ideas,
    int startIndex,
    bool isDark,
    IdeaRepository repository,
  ) {
    return Column(
      children: List.generate(
        ((ideas.length - startIndex + 2) / 3).ceil(),
        (i) {
          final idx = startIndex + i * 3;
          if (idx >= ideas.length) return const SizedBox.shrink();
          final idea = ideas[idx];
          final height = 130.0 + (idx * 31 % 70);
          final coverGradient = AppColors.gradientForCategory(idea.category);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Pressable(
              onTap: () => Navigator.of(context).push(
                AppMotion.route(IdeaDetailScreen(ideaId: idea.id)),
              ),
              child: Container(
                height: height,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceElevated
                      : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    SizedBox(
                      height: height * 0.58,
                      child: LocalIdeaImage(
                        imagePath: idea.imagePath,
                        cacheWidth: 480,
                        fallback: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: coverGradient,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: height * 0.55,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.45),
                                Colors.black.withValues(alpha: 0.78),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: const [0.0, 0.55, 1.0],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (idea.isArchived)
                            const Icon(
                              Icons.inventory_2_outlined,
                              color: Colors.white,
                              size: 14,
                              shadows: [
                                Shadow(
                                  color: Colors.black54,
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          if (idea.isFavorited) ...[
                            if (idea.isArchived) const SizedBox(width: 4),
                            const Icon(
                              Icons.bookmark_rounded,
                              color: Colors.white,
                              size: 14,
                              shadows: [
                                Shadow(
                                  color: Colors.black54,
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    Positioned(
                      left: 10,
                      right: 10,
                      bottom: 12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            idea.title,
                            style: AppTypography.subtitle.copyWith(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              shadows: const [
                                Shadow(
                                  color: Colors.black54,
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Text(
                              idea.category,
                              style: AppTypography.caption.copyWith(
                                color: Colors.white.withValues(alpha: 0.92),
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            repository.collectionNameFor(idea),
                            style: AppTypography.caption.copyWith(
                              color: Colors.white.withValues(alpha: 0.65),
                              fontSize: 8,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
}
