import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../repositories/app_settings_repository.dart';
import '../../repositories/idea_repository.dart';
import '../../services/backup_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/creative_background.dart';
import '../../widgets/pressable.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final BackupService _backupService = BackupService();
  bool _busy = false;
  File? _lastBackupFile;

  Future<void> _exportBackup() async {
    setState(() => _busy = true);
    try {
      final file = await _backupService.exportBackup(
        context.read<IdeaRepository>(),
        context.read<AppSettingsRepository>(),
      );
      _lastBackupFile = file;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已导出备份：${file.path}')),
      );
      await _backupService.shareBackup(file);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('导出失败，请稍后重试。')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportFullBackup() async {
    setState(() => _busy = true);
    try {
      final result = await _backupService.exportFullBackup(
        context.read<IdeaRepository>(),
        context.read<AppSettingsRepository>(),
      );
      _lastBackupFile = result.file;
      if (!mounted) return;
      final message = result.missingImages > 0
          ? '完整备份包已生成，包含 ${result.includedImages} 张图片；'
              '${result.missingImages} 张图片未找到，已跳过。'
          : '完整备份包已生成，包含 ${result.includedImages} 张图片。';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      await _backupService.shareBackup(result.file);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('完整备份包导出失败，请稍后重试。')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importBackup({required bool replace}) async {
    final repository = context.read<IdeaRepository>();
    final confirmed = await showConfirmDialog(
      context,
      title: replace ? '覆盖恢复备份？' : '从备份恢复？',
      message: replace
          ? '当前本地灵感会被清空，然后用备份文件恢复。建议先导出备份。'
          : '备份中的灵感会追加到当前本地数据中，遇到重复 id 会自动生成新 id。',
      confirmText: replace ? '覆盖恢复' : '追加导入',
      destructive: replace,
    );
    if (!confirmed) return;

    setState(() => _busy = true);
    try {
      final backup = await _backupService.pickAndReadBackup();
      if (backup == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('没有选择备份文件。')),
        );
        return;
      }
      final result = await repository.importLibrary(
        ideas: backup.ideas,
        collections: backup.collections,
        replace: replace,
      );
      if (replace && backup.settings.isNotEmpty && mounted) {
        await context.read<AppSettingsRepository>().importJson(backup.settings);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '已恢复 ${result.ideas} 条灵感、${result.collections} 个灵感集'
            '${backup.backupType == 'full' ? '、${backup.restoredImages} 张图片' : ''}。'
            '${backup.missingImages > 0 ? ' ${backup.missingImages} 张图片缺失，已使用占位状态。' : ''}',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('导入失败，请检查备份文件。')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _clearAll() async {
    final repository = context.read<IdeaRepository>();
    final confirmed = await showConfirmDialog(
      context,
      title: '清空全部数据？',
      message: '清空后无法恢复，建议先导出备份。确认要继续吗？',
      confirmText: '清空全部数据',
      destructive: true,
    );
    if (!confirmed) return;

    setState(() => _busy = true);
    try {
      await repository.clearAll();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已清空全部数据。')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('清空失败，请稍后重试。')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = context.watch<AppSettingsRepository>();
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: CreativeBackground(
        enabled: settings.dynamicBackgroundEnabled,
        intensity: 0.35,
        child: SafeArea(
          child: Column(
            children: [
              if (_busy)
                const LinearProgressIndicator(minHeight: 2)
              else
                const SizedBox(height: 2),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  children: [
                    Row(
                      children: [
                        Pressable(
                          onTap: () => Navigator.of(context).pop(),
                          child: Icon(
                            Icons.arrow_back_rounded,
                            color: isDark
                                ? Colors.white
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '设置',
                          style: AppTypography.displayMedium.copyWith(
                            fontSize: 30,
                            color: isDark
                                ? Colors.white
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _Section(
                      title: '数据管理',
                      children: [
                        _ActionTile(
                          icon: Icons.upload_file_rounded,
                          title: '导出 JSON 备份',
                          subtitle: '快速导出文字、灵感集和设置，不包含图片文件',
                          onTap: _busy ? null : _exportBackup,
                        ),
                        _ActionTile(
                          icon: Icons.folder_zip_outlined,
                          title: '导出完整备份包',
                          subtitle: '生成 ZIP，包含数据和所有可读取的本地图片',
                          onTap: _busy ? null : _exportFullBackup,
                        ),
                        _ActionTile(
                          icon: Icons.restore_rounded,
                          title: '从备份追加恢复',
                          subtitle: '自动识别 JSON 或完整 ZIP，不覆盖当前数据',
                          onTap: _busy
                              ? null
                              : () => _importBackup(replace: false),
                        ),
                        _ActionTile(
                          icon: Icons.settings_backup_restore_rounded,
                          title: '从备份覆盖恢复',
                          subtitle: '替换当前灵感数据，操作前会再次确认',
                          onTap:
                              _busy ? null : () => _importBackup(replace: true),
                        ),
                        if (_lastBackupFile != null)
                          _ActionTile(
                            icon: Icons.ios_share_rounded,
                            title: '再次分享最近备份',
                            subtitle: _lastBackupFile!.path,
                            onTap: _busy
                                ? null
                                : () => _backupService
                                    .shareBackup(_lastBackupFile!),
                          ),
                      ],
                    ),
                    const _Section(
                      title: '备份说明',
                      children: [
                        _InfoText(
                          '普通 JSON 备份体积较小，适合快速保存文字数据，但不包含图片文件。完整备份包会把可读取的图片一起放进 ZIP，更适合换机和长期保存，文件体积也可能更大；如果部分原图片已经丢失，对应文字数据仍会正常备份，恢复后使用占位样式。',
                        ),
                      ],
                    ),
                    _Section(
                      title: '显示与体验',
                      children: [
                        ListTile(
                          title: const Text('外观模式'),
                          subtitle: Text(_themeLabel(settings.themeMode)),
                          trailing: DropdownButton<ThemeMode>(
                            value: settings.themeMode,
                            onChanged: (value) {
                              if (value != null) settings.setThemeMode(value);
                            },
                            items: const [
                              DropdownMenuItem(
                                value: ThemeMode.system,
                                child: Text('跟随系统'),
                              ),
                              DropdownMenuItem(
                                value: ThemeMode.light,
                                child: Text('浅色'),
                              ),
                              DropdownMenuItem(
                                value: ThemeMode.dark,
                                child: Text('深色'),
                              ),
                            ],
                          ),
                        ),
                        SwitchListTile(
                          value: settings.dynamicBackgroundEnabled,
                          onChanged: settings.setDynamicBackgroundEnabled,
                          title: const Text('动态背景'),
                          subtitle: const Text('关闭后页面背景会更安静，也更省资源'),
                        ),
                        ListTile(
                          title: const Text('默认排序'),
                          subtitle: Text(_sortLabel(settings.defaultSortMode)),
                          trailing: DropdownButton<IdeaSortMode>(
                            value: settings.defaultSortMode,
                            onChanged: (value) {
                              if (value != null) {
                                settings.setDefaultSortMode(value);
                              }
                            },
                            items: const [
                              DropdownMenuItem(
                                value: IdeaSortMode.newestCreated,
                                child: Text('最新创建'),
                              ),
                              DropdownMenuItem(
                                value: IdeaSortMode.recentlyUpdated,
                                child: Text('最近更新'),
                              ),
                              DropdownMenuItem(
                                value: IdeaSortMode.recentlyViewed,
                                child: Text('最近浏览'),
                              ),
                              DropdownMenuItem(
                                value: IdeaSortMode.favoritesFirst,
                                child: Text('收藏优先'),
                              ),
                            ],
                          ),
                        ),
                        ListTile(
                          title: const Text('默认视图模式'),
                          subtitle: Text(
                            settings.defaultViewMode == IdeaViewMode.waterfall
                                ? '瀑布流视图'
                                : '紧凑列表视图',
                          ),
                          trailing: DropdownButton<IdeaViewMode>(
                            value: settings.defaultViewMode,
                            onChanged: (value) {
                              if (value != null) {
                                settings.setDefaultViewMode(value);
                              }
                            },
                            items: const [
                              DropdownMenuItem(
                                value: IdeaViewMode.waterfall,
                                child: Text('瀑布流'),
                              ),
                              DropdownMenuItem(
                                value: IdeaViewMode.compact,
                                child: Text('紧凑列表'),
                              ),
                            ],
                          ),
                        ),
                        SwitchListTile(
                          value: settings.searchIncludeArchivedByDefault,
                          onChanged: settings.setSearchIncludeArchivedByDefault,
                          title: const Text('搜索包含归档'),
                          subtitle: const Text('开启后搜索页默认包含已归档灵感'),
                        ),
                      ],
                    ),
                    const _Section(
                      title: 'AI 灵感助手',
                      children: [
                        _InfoText(
                          '当前版本的 AI 功能是原型体验，使用本地模拟结果，不会联网调用模型，也不需要 API Key。它可以在详情页和编辑页辅助生成标题、总结摘要、推荐标签、推荐分类和扩写灵感；后续版本可以在保持交互结构不变的基础上接入真实 AI 服务。',
                        ),
                      ],
                    ),
                    const _Section(
                      title: '关于 IdeaBase',
                      children: [
                        _InfoText(
                          'IdeaBase V2.1 是一个完全离线的本地个人灵感与创意资料库。本版本完成了个人内容管理、组合搜索、图片存储与完整备份能力，并优化了启动与列表性能、精简了安装包体积，新增深色/浅色主题切换。',
                        ),
                      ],
                    ),
                    _Section(
                      title: '危险操作',
                      children: [
                        _ActionTile(
                          icon: Icons.delete_forever_rounded,
                          title: '清空全部数据',
                          subtitle: '清空后无法恢复，建议先导出备份',
                          danger: true,
                          onTap: _busy ? null : _clearAll,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return '跟随系统';
      case ThemeMode.light:
        return '浅色模式';
      case ThemeMode.dark:
        return '深色模式';
    }
  }

  String _sortLabel(IdeaSortMode mode) {
    switch (mode) {
      case IdeaSortMode.newestCreated:
        return '最新创建';
      case IdeaSortMode.recentlyUpdated:
        return '最近更新';
      case IdeaSortMode.recentlyViewed:
        return '最近浏览';
      case IdeaSortMode.favoritesFirst:
        return '收藏优先';
    }
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              title,
              style: AppTypography.title.copyWith(
                color: isDark ? Colors.white : AppColors.lightTextPrimary,
                fontSize: 16,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool danger;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = danger ? Colors.redAccent : AppColors.accent;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: TextStyle(color: danger ? Colors.redAccent : null),
      ),
      subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}

class _InfoText extends StatelessWidget {
  final String text;

  const _InfoText(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        text,
        style: AppTypography.body.copyWith(
          color: AppColors.darkTextSecondary,
          height: 1.6,
        ),
      ),
    );
  }
}
