import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../animations/app_motion.dart';
import '../../models/idea.dart';
import '../../repositories/idea_repository.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../utils/app_date_formats.dart';
import '../../widgets/ai_assistant_sheet.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/creative_background.dart';
import '../../widgets/local_idea_image.dart';
import '../../widgets/pressable.dart';
import '../upload/upload_screen.dart';

part 'detail_widgets.dart';

class IdeaDetailScreen extends StatefulWidget {
  final String ideaId;

  const IdeaDetailScreen({super.key, required this.ideaId});

  @override
  State<IdeaDetailScreen> createState() => _IdeaDetailScreenState();
}

class _IdeaDetailScreenState extends State<IdeaDetailScreen> {
  bool _viewRecorded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _viewRecorded) return;
      _viewRecorded = true;
      context.read<IdeaRepository>().recordViewed(widget.ideaId);
    });
  }

  Future<void> _deleteIdea(Idea idea) async {
    final confirmed = await showConfirmDialog(
      context,
      title: '删除这条灵感？',
      message: '删除后无法恢复，确认要继续吗？',
      confirmText: '删除',
      destructive: true,
    );

    if (!confirmed || !mounted) return;

    try {
      await context.read<IdeaRepository>().deleteIdea(idea.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已删除灵感。')),
      );
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('删除失败，请重试。')),
      );
    }
  }

  Future<void> _toggleFavorite(Idea idea) async {
    try {
      await context.read<IdeaRepository>().toggleFavorite(idea.id);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('收藏状态更新失败。')),
      );
    }
  }

  Future<void> _toggleArchive(Idea idea) async {
    try {
      await context.read<IdeaRepository>().toggleArchive(idea.id);
      if (!mounted) return;
      final archived = !idea.isArchived;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(archived ? '已收进归档。' : '已移出归档。')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('归档状态更新失败。')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final repository = context.watch<IdeaRepository>();
    final idea = repository.findById(widget.ideaId);

    if (idea == null) {
      return Scaffold(
        backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
        appBar: AppBar(
          backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
          title: const Text('未找到灵感'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              '这条灵感可能已经被删除。',
              style: AppTypography.body
                  .copyWith(color: AppColors.darkTextSecondary),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final categoryGradient = AppColors.gradientForCategory(idea.category);
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
                leading: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.15),
                              width: 0.8,
                            ),
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                actions: [
                  _TopAction(
                    icon: Icons.auto_awesome_rounded,
                    onTap: () => showAiAssistantSheet(context, idea),
                  ),
                  _TopAction(
                    icon: Icons.edit_outlined,
                    onTap: () => Navigator.of(context).push(
                      AppMotion.route(UploadScreen(existingIdea: idea)),
                    ),
                  ),
                  _TopAction(
                    icon: idea.isArchived
                        ? Icons.unarchive_outlined
                        : Icons.inventory_2_outlined,
                    onTap: () => _toggleArchive(idea),
                  ),
                  _TopAction(
                    icon: Icons.delete_outline_rounded,
                    onTap: () => _deleteIdea(idea),
                  ),
                  const SizedBox(width: 8),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: _HeroCover(idea: idea),
                ),
              ),
              SliverToBoxAdapter(
                child: SoftEntrance(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          idea.title,
                          style: AppTypography.displaySmall.copyWith(
                            fontSize: 28,
                            color: isDark
                                ? Colors.white
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: categoryGradient,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  idea.authorName.isNotEmpty
                                      ? idea.authorName[0]
                                      : '?',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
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
                                    idea.authorName,
                                    style: AppTypography.title.copyWith(
                                      color: isDark
                                          ? Colors.white
                                          : AppColors.lightTextPrimary,
                                    ),
                                  ),
                                  Text(
                                    '创建于 ${AppDateFormats.fullDateTime.format(idea.createdAt)}',
                                    style: AppTypography.body.copyWith(
                                      color: AppColors.darkTextSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => _toggleFavorite(idea),
                              icon: Icon(
                                idea.isFavorited
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                color: idea.isFavorited
                                    ? AppColors.accent
                                    : AppColors.darkTextSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _MetaChip(
                              label: idea.category,
                              baseColor: categoryGradient.first,
                            ),
                            _MetaChip(
                              label: repository.collectionNameFor(idea),
                              baseColor: categoryGradient.first,
                            ),
                            if (idea.isArchived)
                              _MetaChip(
                                label: '已归档',
                                baseColor: categoryGradient.first,
                              ),
                            ...idea.tags.map(
                              (tag) => _MetaChip(
                                label: tag,
                                baseColor: categoryGradient.first,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Text(
                          idea.description,
                          style: AppTypography.body.copyWith(
                            fontSize: 15.5,
                            height: 1.75,
                            letterSpacing: 0.2,
                            color: isDark
                                ? const Color(0xFFD4D4D8)
                                : const Color(0xFF333333),
                          ),
                        ),
                        const SizedBox(height: 32),
                        Container(
                          height: 1,
                          color: isDark
                              ? AppColors.darkDivider
                              : AppColors.lightDivider,
                        ),
                        const SizedBox(height: 18),
                        Text(
                          '更新于 ${AppDateFormats.fullDateTime.format(idea.updatedAt)}',
                          style: AppTypography.body.copyWith(
                            color: AppColors.darkTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 12,
                bottom: MediaQuery.of(context).padding.bottom + 12,
              ),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurfaceElevated
                    : AppColors.lightSurfaceElevated,
                border: Border(
                  top: BorderSide(
                    color:
                        isDark ? AppColors.darkDivider : AppColors.lightDivider,
                    width: 0.5,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _ActionButton(
                    Icons.auto_awesome_rounded,
                    'AI 整理',
                    AppColors.accent,
                    () => showAiAssistantSheet(context, idea),
                    useGradient: true,
                  ),
                  _ActionButton(
                    idea.isFavorited
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    idea.isFavorited ? '已收藏' : '收藏',
                    idea.isFavorited
                        ? AppColors.accent
                        : AppColors.darkTextSecondary,
                    () => _toggleFavorite(idea),
                    useGradient: idea.isFavorited,
                  ),
                  _ActionButton(
                    Icons.edit_outlined,
                    '编辑',
                    AppColors.darkTextSecondary,
                    () => Navigator.of(context).push(
                      AppMotion.route(UploadScreen(existingIdea: idea)),
                    ),
                  ),
                  _ActionButton(
                    idea.isArchived
                        ? Icons.unarchive_outlined
                        : Icons.inventory_2_outlined,
                    idea.isArchived ? '移出归档' : '归档',
                    idea.isArchived
                        ? AppColors.accent
                        : AppColors.darkTextSecondary,
                    () => _toggleArchive(idea),
                  ),
                  _ActionButton(
                    Icons.delete_outline_rounded,
                    '删除',
                    AppColors.darkTextSecondary,
                    () => _deleteIdea(idea),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
