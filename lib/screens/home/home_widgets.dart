part of 'home_screen.dart';

class _HomeHeader extends StatelessWidget {
  final bool isDark;
  final int ideaCount;
  final IdeaViewMode viewMode;
  final IdeaSortMode sortMode;
  final bool searchActive;
  final VoidCallback onToggleSearch;
  final VoidCallback onToggleView;
  final ValueChanged<IdeaSortMode> onSortSelected;

  const _HomeHeader({
    required this.isDark,
    required this.ideaCount,
    required this.viewMode,
    required this.sortMode,
    required this.searchActive,
    required this.onToggleSearch,
    required this.onToggleView,
    required this.onSortSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 16, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '创意库',
                  style: AppTypography.displayMedium.copyWith(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.2,
                    color: isDark ? Colors.white : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$ideaCount 条灵感 · 记录每一个想法',
                  style: AppTypography.body.copyWith(
                    color: AppColors.darkTextSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          _HeaderIcon(
            icon: Icons.search_rounded,
            active: searchActive,
            onTap: onToggleSearch,
          ),
          const SizedBox(width: 8),
          _HeaderIcon(
            icon: viewMode == IdeaViewMode.waterfall
                ? Icons.view_agenda_outlined
                : Icons.view_day_outlined,
            onTap: onToggleView,
          ),
          const SizedBox(width: 8),
          PopupMenuButton<IdeaSortMode>(
            tooltip: '排序',
            color: isDark
                ? AppColors.darkSurfaceElevated
                : AppColors.lightSurfaceElevated,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            initialValue: sortMode,
            onSelected: onSortSelected,
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: IdeaSortMode.newestCreated,
                child: Text('最新创建'),
              ),
              PopupMenuItem(
                value: IdeaSortMode.recentlyUpdated,
                child: Text('最近更新'),
              ),
              PopupMenuItem(
                value: IdeaSortMode.recentlyViewed,
                child: Text('最近浏览'),
              ),
              PopupMenuItem(
                value: IdeaSortMode.favoritesFirst,
                child: Text('收藏优先'),
              ),
            ],
            child: const _HeaderIcon(icon: Icons.tune_rounded),
          ),
        ],
      ),
    );
  }
}

class _QuickSearchField extends StatelessWidget {
  final bool isDark;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _QuickSearchField({
    required this.isDark,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: TextField(
          autofocus: true,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: '搜索灵感...',
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: AppColors.darkTextSecondary,
              size: 19,
            ),
            suffixIcon: query.isEmpty
                ? null
                : GestureDetector(
                    onTap: onClear,
                    child: const Icon(
                      Icons.close_rounded,
                      color: AppColors.darkTextSecondary,
                      size: 18,
                    ),
                  ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 11),
          ),
          style: TextStyle(
            color: isDark ? Colors.white : AppColors.lightTextPrimary,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isDark;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.isDark,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: AppMotion.pressScale,
      child: AnimatedContainer(
        duration: AppMotion.normal,
        curve: AppMotion.emphasized,
        padding: EdgeInsets.symmetric(
          horizontal: selected ? 16 : 13,
          vertical: selected ? 8 : 7,
        ),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
                  colors: [color, color.withValues(alpha: 0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: selected
              ? null
              : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: selected
                ? Colors.transparent
                : (isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.black.withValues(alpha: 0.04)),
          ),
        ),
        child: Text(
          label,
          style: AppTypography.subtitle.copyWith(
            color: selected
                ? Colors.white
                : (isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary),
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 12.5,
          ),
        ),
      ),
    );
  }
}

class _CollectionFilterRow extends StatelessWidget {
  final List<IdeaCollection> collections;
  final String? effectiveCollectionId;
  final bool unassignedOnly;
  final VoidCallback onAll;
  final VoidCallback onUnassigned;
  final ValueChanged<String> onCollection;

  const _CollectionFilterRow({
    required this.collections,
    required this.effectiveCollectionId,
    required this.unassignedOnly,
    required this.onAll,
    required this.onUnassigned,
    required this.onCollection,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: SizedBox(
        height: 32,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            _CollectionFilterChip(
              label: '全部',
              selected: effectiveCollectionId == null && !unassignedOnly,
              onTap: onAll,
            ),
            const SizedBox(width: 6),
            _CollectionFilterChip(
              label: '未归集',
              selected: unassignedOnly,
              onTap: onUnassigned,
            ),
            ...collections.map(
              (collection) => Padding(
                padding: const EdgeInsets.only(left: 6),
                child: _CollectionFilterChip(
                  label: collection.name,
                  selected: effectiveCollectionId == collection.id,
                  onTap: () => onCollection(collection.id),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CollectionFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CollectionFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.normal,
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.accent.withValues(alpha: 0.14)
              : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: selected
                ? AppColors.accent.withValues(alpha: 0.4)
                : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.label.copyWith(
            color: selected ? AppColors.accent : AppColors.darkTextSecondary,
            fontWeight: FontWeight.w700,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback? onTap;

  const _HeaderIcon({required this.icon, this.active = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: active
              ? AppColors.accent.withValues(alpha: 0.16)
              : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: active
                ? AppColors.accent.withValues(alpha: 0.4)
                : (isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.black.withValues(alpha: 0.04)),
          ),
        ),
        child: Icon(
          icon,
          color: active ? AppColors.accent : AppColors.darkTextSecondary,
          size: 20,
        ),
      ),
    );
  }
}

class _CompactIdeaTile extends StatelessWidget {
  final Idea idea;
  final String collectionName;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _CompactIdeaTile({
    required this.idea,
    required this.collectionName,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradient = AppColors.gradientForCategory(idea.category);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Pressable(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.accent.withValues(alpha: 0.1)
                : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? AppColors.accent
                  : (isDark
                      ? Colors.white.withValues(alpha: 0.04)
                      : Colors.black.withValues(alpha: 0.03)),
            ),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 54,
                  height: 54,
                  child: LocalIdeaImage(
                    imagePath: idea.imagePath,
                    cacheWidth: 162,
                    fallback: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: gradient,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Icon(
                        selected ? Icons.check_rounded : Icons.lightbulb,
                        color: Colors.white.withValues(alpha: 0.85),
                        size: 22,
                      ),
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.subtitle.copyWith(
                        color:
                            isDark ? Colors.white : AppColors.lightTextPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      idea.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body.copyWith(
                        color: AppColors.darkTextSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: gradient[0].withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            idea.category,
                            style: TextStyle(
                              color: gradient[0],
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '$collectionName · ${AppDateFormats.shortDate.format(idea.updatedAt)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.darkTextTertiary,
                              fontSize: 9.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                idea.isFavorited
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                size: 18,
                color: idea.isFavorited
                    ? AppColors.accent
                    : AppColors.darkTextTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
