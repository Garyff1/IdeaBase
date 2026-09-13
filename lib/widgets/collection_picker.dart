import 'package:flutter/material.dart';

import '../models/idea_collection.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// 灵感集选择器。
///
/// 返回选中的灵感集 id；返回空字符串表示"未加入灵感集"；用户取消时返回 null。
Future<String?> showCollectionPicker(
  BuildContext context, {
  required List<IdeaCollection> collections,
  String? currentId,
  String title = '移动到灵感集',
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return showModalBottomSheet<String?>(
    context: context,
    backgroundColor:
        isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceElevated,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(title, style: AppTypography.title),
          ),
          ListTile(
            leading: Icon(
              currentId == null
                  ? Icons.radio_button_checked_rounded
                  : Icons.folder_off_outlined,
              color: AppColors.accent,
            ),
            title: const Text('未加入灵感集'),
            onTap: () => Navigator.pop(context, ''),
          ),
          ...collections.map(
            (collection) => ListTile(
              leading: Icon(
                currentId == collection.id
                    ? Icons.radio_button_checked_rounded
                    : Icons.folder_outlined,
                color: AppColors.accent,
              ),
              title: Text(collection.name),
              onTap: () => Navigator.pop(context, collection.id),
            ),
          ),
        ],
      ),
    ),
  );
}
