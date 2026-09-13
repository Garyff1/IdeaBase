import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../animations/app_motion.dart';
import '../../models/idea.dart';
import '../../models/idea_collection.dart';
import '../../repositories/app_settings_repository.dart';
import '../../repositories/idea_repository.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../utils/app_date_formats.dart';
import '../../widgets/animated_fab.dart';
import '../../widgets/batch_action_bar.dart';
import '../../widgets/collection_picker.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/creative_background.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/local_idea_image.dart';
import '../../widgets/pressable.dart';
import '../../widgets/staggered_idea_card.dart';
import '../detail/idea_detail_screen.dart';

part 'home_widgets.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onCreateTap;
  final bool isActive;

  const HomeScreen({
    super.key,
    this.onCreateTap,
    this.isActive = true,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const String _recommended = '推荐';
  static const Duration _searchDebounce = Duration(milliseconds: 220);

  String _selectedCategory = _recommended;
  final ScrollController _scrollController = ScrollController();
  bool _showSearch = false;
  String _quickQuery = '';
  String _debouncedQuery = '';
  Timer? _searchTimer;
  String? _selectedCollectionId;
  bool _unassignedOnly = false;
  final Set<String> _selectedIds = {};

  bool get _isSelecting => _selectedIds.isNotEmpty;

  @override
  void didUpdateWidget(HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive && !widget.isActive && _selectedIds.isNotEmpty) {
      setState(_selectedIds.clear);
    }
  }

  final List<String> _categories = const [
    _recommended,
    ...Idea.allCategories,
  ];

  @override
  void dispose() {
    _searchTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _onQuickQueryChanged(String value) {
    setState(() => _quickQuery = value);
    _searchTimer?.cancel();
    _searchTimer = Timer(_searchDebounce, () {
      if (!mounted) return;
      setState(() => _debouncedQuery = value);
    });
  }

  void _clearQuickQuery() {
    _searchTimer?.cancel();
    setState(() {
      _quickQuery = '';
      _debouncedQuery = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final repository = context.watch<IdeaRepository>();
    final settings = context.watch<AppSettingsRepository>();
    final effectiveCollectionId =
        repository.findCollectionById(_selectedCollectionId)?.id;
    final ideas = _filteredIdeas(
      repository,
      settings.defaultSortMode,
      effectiveCollectionId,
    );

    return PopScope(
      canPop: !_isSelecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _isSelecting) {
          setState(_selectedIds.clear);
        }
      },
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
        body: CreativeBackground(
          enabled: settings.dynamicBackgroundEnabled,
          intensity: 0.5,
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HomeHeader(
                  isDark: isDark,
                  ideaCount: repository.activeIdeaCount,
                  viewMode: settings.defaultViewMode,
                  sortMode: settings.defaultSortMode,
                  searchActive: _showSearch,
                  onToggleSearch: () =>
                      setState(() => _showSearch = !_showSearch),
                  onToggleView: () {
                    setState(_selectedIds.clear);
                    settings.setDefaultViewMode(
                      settings.defaultViewMode == IdeaViewMode.waterfall
                          ? IdeaViewMode.compact
                          : IdeaViewMode.waterfall,
                    );
                  },
                  onSortSelected: (value) {
                    setState(_selectedIds.clear);
                    settings.setDefaultSortMode(value);
                  },
                ),
                AnimatedSize(
                  duration: AppMotion.medium,
                  curve: AppMotion.emphasized,
                  child: _showSearch
                      ? _QuickSearchField(
                          isDark: isDark,
                          query: _quickQuery,
                          onChanged: _onQuickQueryChanged,
                          onClear: _clearQuickQuery,
                        )
                      : const SizedBox(width: double.infinity),
                ),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 7),
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      return _CategoryChip(
                        label: category,
                        isDark: isDark,
                        selected: category == _selectedCategory,
                        color: category == _recommended
                            ? AppColors.accent
                            : Idea.colorForCategory(category),
                        onTap: () => setState(() {
                          _selectedIds.clear;
                          _selectedCategory = category;
                        }),
                      );
                    },
                  ),
                ),
                if (repository.collections.isNotEmpty ||
                    effectiveCollectionId != null ||
                    _unassignedOnly)
                  _CollectionFilterRow(
                    collections: repository.collections,
                    effectiveCollectionId: effectiveCollectionId,
                    unassignedOnly: _unassignedOnly,
                    onAll: () => setState(() {
                      _selectedIds.clear();
                      _selectedCollectionId = null;
                      _unassignedOnly = false;
                    }),
                    onUnassigned: () => setState(() {
                      _selectedIds.clear();
                      _selectedCollectionId = null;
                      _unassignedOnly = true;
                    }),
                    onCollection: (id) => setState(() {
                      _selectedIds.clear();
                      _selectedCollectionId = id;
                      _unassignedOnly = false;
                    }),
                  ),
                const SizedBox(height: 4),
                Expanded(
                  child: repository.isLoaded && ideas.isEmpty
                      ? EmptyState(
                          icon: Icons.auto_awesome_outlined,
                          title: _emptyTitle,
                          message: _emptyMessage,
                          action: _emptyAction,
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: ideas.length + 1,
                          itemBuilder: (context, index) {
                            if (index == ideas.length) {
                              return const SizedBox(height: 100);
                            }
                            final idea = ideas[index];
                            final selected = _selectedIds.contains(idea.id);
                            if (settings.defaultViewMode ==
                                IdeaViewMode.compact) {
                              return _CompactIdeaTile(
                                idea: idea,
                                collectionName:
                                    repository.collectionNameFor(idea),
                                selected: selected,
                                onTap: () => _handleIdeaTap(idea),
                                onLongPress: () => _toggleSelection(idea.id),
                              );
                            }
                            return StaggeredIdeaCard(
                              idea: idea,
                              index: index,
                              collectionName:
                                  repository.collectionNameFor(idea),
                              isSelected: selected,
                              onTap: () => _handleIdeaTap(idea),
                              onLongPress: () => _toggleSelection(idea.id),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
        floatingActionButton: Padding(
          padding: const EdgeInsets.only(bottom: 16, right: 8),
          child: AnimatedFab(
            onTap: widget.onCreateTap ?? () {},
          ),
        ),
        bottomNavigationBar: _isSelecting
            ? BatchActionBar(
                count: _selectedIds.length,
                onCancel: () => setState(_selectedIds.clear),
                onArchive: () => _archiveSelected(repository),
                onFavorite: () => _favoriteSelected(repository),
                onMove: () => _moveSelected(repository),
                onDelete: () => _deleteSelected(repository),
              )
            : null,
      ),
    );
  }

  String get _emptyTitle {
    if (_debouncedQuery.trim().isNotEmpty) return '没有匹配的灵感';
    if (_selectedCategory != _recommended) return '这个分类还是空的';
    if (_unassignedOnly || _selectedCollectionId != null) return '这里还没有灵感';
    return '还没有灵感';
  }

  String get _emptyMessage {
    if (_debouncedQuery.trim().isNotEmpty) {
      return '换个关键词试试，或者清空搜索条件。';
    }
    return '点击右下角按钮，记录你的第一个想法';
  }

  Widget? get _emptyAction {
    if (_debouncedQuery.trim().isNotEmpty ||
        _selectedCategory != _recommended ||
        _unassignedOnly ||
        _selectedCollectionId != null) {
      return null;
    }
    return FilledButton.icon(
      onPressed: widget.onCreateTap,
      icon: const Icon(Icons.add_rounded, size: 18),
      label: const Text('记录灵感'),
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      ),
    );
  }

  List<Idea> _filteredIdeas(
    IdeaRepository repository,
    IdeaSortMode sortMode,
    String? effectiveCollectionId,
  ) {
    return repository.filteredIdeas(
      category: _selectedCategory == _recommended ? null : _selectedCategory,
      sortMode: sortMode,
      collectionId: effectiveCollectionId,
      unassignedOnly: _unassignedOnly,
      query: _showSearch ? _debouncedQuery : null,
    );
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
    } else {
      Navigator.of(context).push(
        AppMotion.route(IdeaDetailScreen(ideaId: idea.id)),
      );
    }
  }

  Future<void> _archiveSelected(IdeaRepository repository) async {
    final selected = repository.ideas
        .where((idea) => _selectedIds.contains(idea.id))
        .toList();
    final archive = selected.any((idea) => !idea.isArchived);
    await repository.setArchivedForIdeas(_selectedIds, archive);
    if (mounted) setState(_selectedIds.clear);
  }

  Future<void> _favoriteSelected(IdeaRepository repository) async {
    final selected = repository.ideas
        .where((idea) => _selectedIds.contains(idea.id))
        .toList();
    final favorite = selected.any((idea) => !idea.isFavorited);
    await repository.setFavoriteForIdeas(_selectedIds, favorite);
    if (mounted) setState(_selectedIds.clear);
  }

  Future<void> _moveSelected(IdeaRepository repository) async {
    final target = await showCollectionPicker(
      context,
      collections: repository.collections,
    );
    if (target == null || !mounted) return;
    await repository.moveIdeasToCollection(
      _selectedIds,
      target.isEmpty ? null : target,
    );
    if (mounted) setState(_selectedIds.clear);
  }

  Future<void> _deleteSelected(IdeaRepository repository) async {
    final confirmed = await showConfirmDialog(
      context,
      title: '删除选中的灵感？',
      message: '删除后无法恢复，确认要继续吗？',
      confirmText: '删除',
      destructive: true,
    );
    if (!confirmed) return;
    await repository.deleteIdeas(_selectedIds);
    if (mounted) setState(_selectedIds.clear);
  }
}
