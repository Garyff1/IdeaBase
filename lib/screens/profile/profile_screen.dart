import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../animations/app_motion.dart';
import '../../models/idea.dart';
import '../../repositories/app_settings_repository.dart';
import '../../repositories/idea_repository.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../widgets/batch_action_bar.dart';
import '../../widgets/collection_picker.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/creative_background.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/local_idea_image.dart';
import '../../widgets/pressable.dart';
import '../collections/collections_screen.dart';
import '../detail/idea_detail_screen.dart';
import '../settings/settings_screen.dart';

part 'profile_widgets.dart';

enum _ProfileSection {
  all,
  favorites,
  recent,
  archived,
}

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onCreateTap;
  final bool isActive;

  const ProfileScreen({
    super.key,
    this.onCreateTap,
    this.isActive = true,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  _ProfileSection _section = _ProfileSection.all;
  IdeaSortMode _sortMode = IdeaSortMode.newestCreated;
  final Set<String> _selectedIds = {};

  bool get _isSelecting => _selectedIds.isNotEmpty;

  @override
  void didUpdateWidget(ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive && !widget.isActive && _selectedIds.isNotEmpty) {
      setState(_selectedIds.clear);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final repository = context.watch<IdeaRepository>();
    final settings = context.watch<AppSettingsRepository>();
    _dropStaleSelection(repository);
    final isSelecting = _selectedIds.any(repository.containsIdea);
    final visibleIdeas = _sectionIdeas(repository);

    return PopScope(
      canPop: !isSelecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && isSelecting) setState(_selectedIds.clear);
      },
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
        body: SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _ProfileHeader(
                  isDark: isDark,
                  dynamicBackgroundEnabled: settings.dynamicBackgroundEnabled,
                  onSettingsTap: () => Navigator.of(context).push(
                    AppMotion.route(const SettingsScreen()),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 56, 20, 0),
                  child: Column(
                    children: [
                      Text(
                        '我的灵感库',
                        style: AppTypography.displayMedium.copyWith(
                          fontSize: 32,
                          color: isDark
                              ? Colors.white
                              : AppColors.lightTextPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '本机用户 · 本地灵感收藏',
                        style: AppTypography.body.copyWith(
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      ListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 4),
                        leading: const Icon(
                          Icons.collections_bookmark_outlined,
                          color: AppColors.accent,
                        ),
                        title: const Text('灵感集'),
                        subtitle: Text(
                          '${repository.collections.length} 个灵感集，按主题整理你的想法',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(
                          AppMotion.route(const CollectionsScreen()),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurfaceElevated
                              : AppColors.lightSurfaceElevated,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark
                                ? AppColors.darkDivider.withValues(alpha: 0.5)
                                : AppColors.lightDivider,
                            width: 0.5,
                          ),
                        ),
                        child: Text(
                          '当前版本暂未接入账号系统，本机保存的所有灵感都默认属于你。',
                          style: AppTypography.body.copyWith(
                            color: AppColors.darkTextSecondary,
                            height: 1.5,
                            fontSize: 13,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          _StatItem('灵感', '${repository.ideaCount}'),
                          _StatItem('收藏', '${repository.favoriteIdeaCount}'),
                          _StatItem('归档', '${repository.archivedIdeaCount}'),
                          _StatItem('浏览', '${repository.viewedIdeaCount}'),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _SectionTabs(
                        section: _section,
                        onChanged: (value) => setState(() {
                          _selectedIds.clear();
                          _section = value;
                        }),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            _sectionTitle(_section),
                            style: AppTypography.title.copyWith(
                              color: isDark
                                  ? Colors.white
                                  : AppColors.lightTextPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          const Spacer(),
                          if (_section == _ProfileSection.all)
                            DropdownButtonHideUnderline(
                              child: DropdownButton<IdeaSortMode>(
                                value: _sortMode,
                                dropdownColor: isDark
                                    ? AppColors.darkSurface
                                    : AppColors.lightSurface,
                                style: AppTypography.label.copyWith(
                                  color: isDark
                                      ? Colors.white
                                      : AppColors.lightTextPrimary,
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: IdeaSortMode.newestCreated,
                                    child: Text('最新创建'),
                                  ),
                                  DropdownMenuItem(
                                    value: IdeaSortMode.recentlyUpdated,
                                    child: Text('最近更新'),
                                  ),
                                ],
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() => _sortMode = value);
                                  }
                                },
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              if (visibleIdeas.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.collections_bookmark_outlined,
                    title: _emptyMessage(_section),
                    action: _section == _ProfileSection.all &&
                            widget.onCreateTap != null
                        ? TextButton(
                            onPressed: widget.onCreateTap,
                            child: const Text('记录灵感'),
                          )
                        : null,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.78,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _GridItem(
                        idea: visibleIdeas[index],
                        index: index,
                        isDark: isDark,
                        selected: _selectedIds.contains(visibleIdeas[index].id),
                        onTap: () => _handleIdeaTap(visibleIdeas[index]),
                        onLongPress: () =>
                            _toggleSelection(visibleIdeas[index].id),
                      ),
                      childCount: visibleIdeas.length,
                    ),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          ),
        ),
        bottomNavigationBar: isSelecting
            ? BatchActionBar(
                count: _selectedIds.length,
                removeFavorite: _section == _ProfileSection.favorites,
                unarchive: _section == _ProfileSection.archived,
                onCancel: () => setState(_selectedIds.clear),
                onFavorite: () => _favoriteSelected(repository),
                onArchive: () => _archiveSelected(repository),
                onMove: () => _moveSelected(repository),
                onDelete: () => _deleteSelected(repository),
              )
            : null,
      ),
    );
  }

  void _dropStaleSelection(IdeaRepository repository) {
    if (!_selectedIds.any((id) => !repository.containsIdea(id))) return;
    final staleIds = _selectedIds
        .where((id) => !repository.containsIdea(id))
        .toList(growable: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _selectedIds.removeAll(staleIds));
    });
  }

  void _toggleSelection(String id) {
    final wasSelecting = _isSelecting;
    setState(() {
      if (!_selectedIds.add(id)) _selectedIds.remove(id);
    });
    if (!wasSelecting && _isSelecting) {
      HapticFeedback.selectionClick();
    }
  }

  void _handleIdeaTap(Idea idea) {
    if (_isSelecting) {
      _toggleSelection(idea.id);
      return;
    }
    Navigator.of(context).push(
      AppMotion.route(IdeaDetailScreen(ideaId: idea.id)),
    );
  }

  Future<void> _favoriteSelected(IdeaRepository repository) async {
    final selectedIds = _validSelectedIds(repository);
    if (selectedIds.isEmpty) {
      if (mounted) setState(_selectedIds.clear);
      return;
    }
    final favorite = _section != _ProfileSection.favorites &&
        selectedIds.any((id) => repository.findById(id)?.isFavorited != true);
    await repository.setFavoriteForIdeas(selectedIds, favorite);
    if (mounted) setState(_selectedIds.clear);
  }

  Future<void> _archiveSelected(IdeaRepository repository) async {
    final selectedIds = _validSelectedIds(repository);
    if (selectedIds.isEmpty) {
      if (mounted) setState(_selectedIds.clear);
      return;
    }
    final archive = _section != _ProfileSection.archived;
    await repository.setArchivedForIdeas(selectedIds, archive);
    if (mounted) setState(_selectedIds.clear);
  }

  Future<void> _moveSelected(IdeaRepository repository) async {
    final selectedIds = _validSelectedIds(repository);
    if (selectedIds.isEmpty) {
      if (mounted) setState(_selectedIds.clear);
      return;
    }
    final target = await showCollectionPicker(
      context,
      collections: repository.collections,
    );
    if (target == null || !mounted) return;
    await repository.moveIdeasToCollection(
      selectedIds,
      target.isEmpty ? null : target,
    );
    if (mounted) setState(_selectedIds.clear);
  }

  Future<void> _deleteSelected(IdeaRepository repository) async {
    final selectedIds = _validSelectedIds(repository);
    if (selectedIds.isEmpty) {
      if (mounted) setState(_selectedIds.clear);
      return;
    }
    final confirmed = await showConfirmDialog(
      context,
      title: '删除选中的灵感？',
      message: '删除后无法恢复，确认要继续吗？',
      confirmText: '删除',
      destructive: true,
    );
    if (!confirmed) return;
    await repository.deleteIdeas(selectedIds);
    if (mounted) setState(_selectedIds.clear);
  }

  Set<String> _validSelectedIds(IdeaRepository repository) {
    return _selectedIds.where(repository.containsIdea).toSet();
  }

  List<Idea> _sectionIdeas(IdeaRepository repository) {
    switch (_section) {
      case _ProfileSection.all:
        return repository.filteredIdeas(sortMode: _sortMode);
      case _ProfileSection.favorites:
        return repository.filteredIdeas(
          favoritesOnly: true,
          includeArchived: true,
          sortMode: IdeaSortMode.recentlyUpdated,
        );
      case _ProfileSection.recent:
        return repository.filteredIdeas(
          viewedOnly: true,
          includeArchived: true,
          sortMode: IdeaSortMode.recentlyViewed,
        );
      case _ProfileSection.archived:
        return repository.filteredIdeas(
          archivedOnly: true,
          includeArchived: true,
          sortMode: IdeaSortMode.recentlyUpdated,
        );
    }
  }

  String _sectionTitle(_ProfileSection section) {
    switch (section) {
      case _ProfileSection.all:
        return '我的灵感';
      case _ProfileSection.favorites:
        return '我的收藏';
      case _ProfileSection.recent:
        return '最近浏览';
      case _ProfileSection.archived:
        return '已归档';
    }
  }

  String _emptyMessage(_ProfileSection section) {
    switch (section) {
      case _ProfileSection.all:
        return '还没有本地灵感';
      case _ProfileSection.favorites:
        return '暂无收藏灵感';
      case _ProfileSection.recent:
        return '暂无最近浏览';
      case _ProfileSection.archived:
        return '暂无归档灵感';
    }
  }
}
