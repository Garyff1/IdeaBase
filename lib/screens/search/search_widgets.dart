part of 'search_screen.dart';

class _SearchFilterMenu<T> extends StatelessWidget {
  final String label;
  final bool active;
  final List<PopupMenuEntry<T>> items;
  final ValueChanged<T> onSelected;

  const _SearchFilterMenu({
    required this.label,
    required this.active,
    required this.items,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      onSelected: onSelected,
      itemBuilder: (_) => items,
      child: _FilterSurface(
        label: label,
        active: active,
        trailing: Icons.expand_more_rounded,
      ),
    );
  }
}

class _SearchFilterChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SearchFilterChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: _FilterSurface(label: label, active: active),
    );
  }
}

class _FilterSurface extends StatelessWidget {
  final String label;
  final bool active;
  final IconData? trailing;

  const _FilterSurface({
    required this.label,
    required this.active,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedContainer(
      duration: AppMotion.normal,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
      decoration: BoxDecoration(
        color: active
            ? AppColors.accent.withValues(alpha: 0.18)
            : (isDark
                ? AppColors.darkSurfaceElevated
                : AppColors.lightSurfaceElevated),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(
          color: active
              ? AppColors.accent.withValues(alpha: 0.45)
              : (isDark
                  ? Colors.white.withValues(alpha: 0.06)
                  : Colors.black.withValues(alpha: 0.04)),
        ),
        boxShadow: active
            ? [
                BoxShadow(
                  color: AppColors.accent.withValues(alpha: 0.18),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTypography.label.copyWith(
              color: active ? AppColors.accent : AppColors.darkTextSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 3),
            Icon(
              trailing,
              size: 16,
              color: active ? AppColors.accent : AppColors.darkTextSecondary,
            ),
          ],
        ],
      ),
    );
  }
}
