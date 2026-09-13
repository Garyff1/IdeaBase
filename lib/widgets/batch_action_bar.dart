import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// 批量操作底栏，首页与个人主页共用。
class BatchActionBar extends StatelessWidget {
  final int count;
  final VoidCallback onCancel;
  final VoidCallback onFavorite;
  final VoidCallback onArchive;
  final VoidCallback onMove;
  final VoidCallback onDelete;
  final bool removeFavorite;
  final bool unarchive;

  const BatchActionBar({
    super.key,
    required this.count,
    required this.onCancel,
    required this.onFavorite,
    required this.onArchive,
    required this.onMove,
    required this.onDelete,
    this.removeFavorite = false,
    this.unarchive = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      child: Material(
        color: isDark
            ? AppColors.darkSurfaceElevated
            : AppColors.lightSurfaceElevated,
        child: Container(
          height: 68,
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
                width: 0.5,
              ),
            ),
          ),
          child: Row(
            children: [
              IconButton(
                tooltip: '取消选择',
                onPressed: onCancel,
                icon: const Icon(Icons.close_rounded),
              ),
              Text(
                '已选择 $count 条',
                style: AppTypography.subtitle.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: removeFavorite ? '取消收藏' : '批量收藏',
                onPressed: onFavorite,
                icon: Icon(
                  removeFavorite
                      ? Icons.bookmark_remove_outlined
                      : Icons.bookmark_add_outlined,
                ),
              ),
              IconButton(
                tooltip: unarchive ? '移出归档' : '批量归档',
                onPressed: onArchive,
                icon: Icon(
                  unarchive
                      ? Icons.unarchive_outlined
                      : Icons.inventory_2_outlined,
                ),
              ),
              IconButton(
                tooltip: '移动到灵感集',
                onPressed: onMove,
                icon: const Icon(Icons.drive_file_move_outline),
              ),
              IconButton(
                tooltip: '批量删除',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
