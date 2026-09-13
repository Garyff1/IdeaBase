part of 'profile_screen.dart';

class _ProfileHeader extends StatelessWidget {
  final bool isDark;
  final bool dynamicBackgroundEnabled;
  final VoidCallback onSettingsTap;

  const _ProfileHeader({
    required this.isDark,
    required this.dynamicBackgroundEnabled,
    required this.onSettingsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 180,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              stops: [0.0, 0.45, 1.0],
              colors: [
                AppColors.accent,
                AppColors.accentWarm,
                AppColors.darkBg,
              ],
            ),
          ),
          child: CreativeBackground(
            enabled: dynamicBackgroundEnabled,
            intensity: 0.42,
            child: const SizedBox.expand(),
          ),
        ),
        Positioned(
          bottom: -48,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.accentLight,
                    AppColors.accent,
                  ],
                ),
                border: Border.all(
                  color: isDark ? AppColors.darkBg : AppColors.lightBg,
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  '我',
                  style: AppTypography.displaySmall.copyWith(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 12,
          right: 16,
          child: Pressable(
            onTap: onSettingsTap,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.3),
                  width: 0.8,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.settings_outlined,
                color: Colors.white,
                size: 19,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTabs extends StatelessWidget {
  final _ProfileSection section;
  final ValueChanged<_ProfileSection> onChanged;

  const _SectionTabs({
    required this.section,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const items = [
      (_ProfileSection.all, '我的灵感'),
      (_ProfileSection.favorites, '我的收藏'),
      (_ProfileSection.recent, '最近浏览'),
      (_ProfileSection.archived, '已归档'),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: items.map((item) {
          final selected = section == item.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Pressable(
              onTap: () => onChanged(item.$1),
              child: AnimatedContainer(
                duration: AppMotion.normal,
                curve: AppMotion.emphasized,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  gradient: selected
                      ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.accent,
                            AppColors.accentWarm,
                          ],
                        )
                      : null,
                  color: selected
                      ? null
                      : (isDark
                          ? AppColors.darkSurface
                          : AppColors.lightSurface),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: selected
                        ? Colors.transparent
                        : AppColors.darkDivider.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  item.$2,
                  style: AppTypography.label.copyWith(
                    color:
                        selected ? Colors.white : AppColors.darkTextSecondary,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _GridItem extends StatelessWidget {
  final Idea idea;
  final int index;
  final bool isDark;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _GridItem({
    required this.idea,
    required this.index,
    required this.isDark,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        decoration: BoxDecoration(
          color: selected
              ? AppColors.accent.withValues(alpha: 0.14)
              : (isDark
                  ? AppColors.darkSurfaceElevated
                  : AppColors.lightSurfaceElevated),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.accent : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.3)
                  : Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  LocalIdeaImage(
                    imagePath: idea.imagePath,
                    cacheWidth: 480,
                    fallback: _GridCover(category: idea.category),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.4),
                          width: 0.5,
                        ),
                      ),
                      child: Text(
                        idea.category,
                        style: AppTypography.caption.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 8,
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
                          ),
                        if (idea.isFavorited) ...[
                          if (idea.isArchived) const SizedBox(width: 4),
                          const Icon(
                            Icons.bookmark_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (selected)
                    const Center(
                      child: CircleAvatar(
                        backgroundColor: AppColors.accent,
                        child: Icon(Icons.check_rounded, color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    idea.title,
                    style: AppTypography.subtitle.copyWith(
                      color: isDark ? Colors.white : AppColors.lightTextPrimary,
                      fontSize: 12,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        idea.isFavorited
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        size: 12,
                        color: idea.isFavorited
                            ? AppColors.accent
                            : AppColors.darkTextSecondary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          idea.tags.take(2).join('、'),
                          style: AppTypography.caption.copyWith(
                            color: AppColors.darkTextSecondary,
                            fontSize: 9,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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

class _GridCover extends StatelessWidget {
  final String category;

  const _GridCover({required this.category});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.gradientForCategory(category);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkSurfaceElevated
                : AppColors.lightSurfaceElevated,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark
                  ? AppColors.darkDivider.withValues(alpha: 0.5)
                  : AppColors.lightDivider,
              width: 0.5,
            ),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Column(
            children: [
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.accent,
                    AppColors.accentWarm,
                  ],
                ).createShader(bounds),
                child: Text(
                  value,
                  style: AppTypography.title.copyWith(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppTypography.body.copyWith(
                  color: AppColors.darkTextSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
