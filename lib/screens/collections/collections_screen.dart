import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/idea_collection.dart';
import '../../repositories/idea_repository.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../utils/app_date_formats.dart';
import '../../widgets/confirm_dialog.dart';

class CollectionsScreen extends StatelessWidget {
  const CollectionsScreen({super.key});

  Future<void> _edit(
    BuildContext context, {
    IdeaCollection? collection,
  }) async {
    final name = TextEditingController(text: collection?.name ?? '');
    final description =
        TextEditingController(text: collection?.description ?? '');
    try {
      final result = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(collection == null ? '新建灵感集' : '编辑灵感集'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                autofocus: true,
                maxLength: 24,
                decoration: const InputDecoration(labelText: '名称'),
              ),
              TextField(
                controller: description,
                maxLength: 80,
                maxLines: 3,
                decoration: const InputDecoration(labelText: '描述（可选）'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('保存'),
            ),
          ],
        ),
      );
      if (result != true || !context.mounted) return;
      if (name.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('灵感集名称不能为空。')),
        );
        return;
      }
      final repository = context.read<IdeaRepository>();
      if (collection == null) {
        await repository.addCollection(
          name: name.text,
          description: description.text,
        );
      } else {
        await repository.updateCollection(
          collection.copyWith(
            name: name.text,
            description: description.text,
          ),
        );
      }
    } finally {
      name.dispose();
      description.dispose();
    }
  }

  Future<void> _delete(
    BuildContext context,
    IdeaCollection collection,
  ) async {
    final confirmed = await showConfirmDialog(
      context,
      title: '删除这个灵感集？',
      message: '删除灵感集不会删除其中的灵感，相关灵感将变为未加入灵感集。',
      confirmText: '删除',
      destructive: true,
    );
    if (confirmed && context.mounted) {
      await context.read<IdeaRepository>().deleteCollection(collection.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final repository = context.watch<IdeaRepository>();
    final collections = repository.collections;
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      appBar: AppBar(
        title: const Text('灵感集'),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: '新建灵感集',
            onPressed: () => _edit(context),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: collections.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.collections_bookmark_outlined,
                    size: 52,
                    color: AppColors.darkTextSecondary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '还没有灵感集',
                    style: AppTypography.title.copyWith(
                      color: AppColors.darkTextSecondary,
                    ),
                  ),
                  TextButton(
                    onPressed: () => _edit(context),
                    child: const Text('新建灵感集'),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              itemCount: collections.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final collection = collections[index];
                final count = repository.collectionIdeaCount(collection.id);
                return Container(
                  decoration: BoxDecoration(
                    color:
                        isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          _color(collection.colorKey).withValues(alpha: 0.18),
                      child: Icon(
                        Icons.folder_outlined,
                        color: _color(collection.colorKey),
                      ),
                    ),
                    title: Text(collection.name),
                    subtitle: Text(
                      '${collection.description.isEmpty ? '暂无描述' : collection.description}\n'
                      '$count 条灵感 · 更新于 ${AppDateFormats.shortDateTime.format(collection.updatedAt)}',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    isThreeLine: true,
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          _edit(context, collection: collection);
                        } else {
                          _delete(context, collection);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('编辑')),
                        PopupMenuItem(value: 'delete', child: Text('删除')),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _edit(context),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Color _color(int key) {
    const colors = [
      AppColors.accent,
      Color(0xFF3366FF),
      Color(0xFF33CC66),
      Color(0xFFFFCC33),
      Color(0xFF9933FF),
      Color(0xFFFF66AA),
    ];
    return colors[key.abs() % colors.length];
  }
}
