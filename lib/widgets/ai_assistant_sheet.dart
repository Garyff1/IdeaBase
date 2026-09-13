import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/ai_suggestion.dart';
import '../models/idea.dart';
import '../repositories/idea_repository.dart';
import '../services/ai_assistant_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'pressable.dart';

Future<void> showAiAssistantSheet(BuildContext context, Idea idea) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ChangeNotifierProvider<IdeaRepository>.value(
      value: context.read<IdeaRepository>(),
      child: AiAssistantSheet(ideaId: idea.id),
    ),
  );
}

class AiAssistantSheet extends StatefulWidget {
  final String ideaId;

  const AiAssistantSheet({super.key, required this.ideaId});

  @override
  State<AiAssistantSheet> createState() => _AiAssistantSheetState();
}

class _AiAssistantSheetState extends State<AiAssistantSheet> {
  final AiAssistantService _service = const AiAssistantService();
  AiSuggestionType? _loadingType;
  AiSuggestion? _suggestion;

  Future<void> _generate(Idea idea, AiSuggestionType type) async {
    setState(() {
      _loadingType = type;
      _suggestion = null;
    });
    try {
      final suggestion = await _service.generateForIdea(idea, type);
      if (!mounted) return;
      setState(() => _suggestion = suggestion);
    } on FormatException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('AI 整理失败，请稍后再试。')),
      );
    } finally {
      if (mounted) setState(() => _loadingType = null);
    }
  }

  Future<void> _apply(Idea idea, AiSuggestion suggestion) async {
    final repository = context.read<IdeaRepository>();
    Idea updated = idea;
    switch (suggestion.type) {
      case AiSuggestionType.title:
        updated = idea.copyWith(title: suggestion.suggestedText);
        break;
      case AiSuggestionType.summary:
        updated = idea.copyWith(
          description: _appendSection(
            idea.description,
            'AI 摘要',
            suggestion.suggestedText,
          ),
        );
        break;
      case AiSuggestionType.tags:
        updated = idea.copyWith(
          tags: Idea.cleanTags([...idea.tags, ...suggestion.tags]),
        );
        break;
      case AiSuggestionType.category:
        updated = idea.copyWith(category: suggestion.category);
        break;
      case AiSuggestionType.expansion:
        updated = idea.copyWith(
          description: _appendSection(
            idea.description,
            'AI 扩写',
            suggestion.suggestedText,
          ),
        );
        break;
    }

    try {
      await repository.updateIdea(updated);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已应用 AI 建议。')),
      );
      setState(() => _suggestion = null);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('应用 AI 建议失败，请稍后再试。')),
      );
    }
  }

  Future<void> _copy(AiSuggestion suggestion) async {
    await Clipboard.setData(ClipboardData(text: suggestion.suggestedText));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('AI 建议已复制。')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final repository = context.watch<IdeaRepository>();
    final idea = repository.findById(widget.ideaId);
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottom),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.86,
          ),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: idea == null
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('这条灵感可能已经不存在。'),
                )
              : SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.darkTextSecondary
                                .withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          const Icon(
                            Icons.auto_awesome_rounded,
                            color: AppColors.accent,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'AI 灵感助手',
                              style: AppTypography.title.copyWith(
                                color: isDark
                                    ? Colors.white
                                    : AppColors.lightTextPrimary,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '当前为本地模拟 AI，不会联网调用模型。建议会先预览，再由你确认应用。',
                        style: AppTypography.body.copyWith(
                          color: AppColors.darkTextSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: AiSuggestionType.values.map((type) {
                          final loading = _loadingType == type;
                          return _AiActionChip(
                            label: _labelFor(type),
                            icon: _iconFor(type),
                            loading: loading,
                            onTap: _loadingType == null
                                ? () => _generate(idea, type)
                                : null,
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: _suggestion == null
                            ? _EmptyPreview(isDark: isDark)
                            : _SuggestionPreview(
                                key: ValueKey(_suggestion!.createdAt),
                                suggestion: _suggestion!,
                                isDark: isDark,
                                onApply: () => _apply(idea, _suggestion!),
                                onCopy: () => _copy(_suggestion!),
                                onCancel: () =>
                                    setState(() => _suggestion = null),
                              ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  String _appendSection(String original, String title, String content) {
    final trimmed = original.trimRight();
    return '$trimmed\n\n$title：$content'.trim();
  }

  String _labelFor(AiSuggestionType type) {
    switch (type) {
      case AiSuggestionType.title:
        return '生成标题';
      case AiSuggestionType.summary:
        return '总结摘要';
      case AiSuggestionType.tags:
        return '推荐标签';
      case AiSuggestionType.category:
        return '推荐分类';
      case AiSuggestionType.expansion:
        return '扩写灵感';
    }
  }

  IconData _iconFor(AiSuggestionType type) {
    switch (type) {
      case AiSuggestionType.title:
        return Icons.title_rounded;
      case AiSuggestionType.summary:
        return Icons.notes_rounded;
      case AiSuggestionType.tags:
        return Icons.sell_outlined;
      case AiSuggestionType.category:
        return Icons.category_outlined;
      case AiSuggestionType.expansion:
        return Icons.unfold_more_rounded;
    }
  }
}

class _AiActionChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool loading;
  final VoidCallback? onTap;

  const _AiActionChip({
    required this.label,
    required this.icon,
    required this.loading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.accent.withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (loading)
              const SizedBox(
                width: 15,
                height: 15,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Icon(icon, size: 16, color: AppColors.accent),
            const SizedBox(width: 6),
            Text(
              loading ? '正在整理...' : label,
              style: AppTypography.label.copyWith(
                color: AppColors.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyPreview extends StatelessWidget {
  final bool isDark;

  const _EmptyPreview({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('empty-ai-preview'),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBg : AppColors.lightBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        '选择一个整理动作，AI 建议会在这里预览。',
        style: AppTypography.body.copyWith(
          color: AppColors.darkTextSecondary,
        ),
      ),
    );
  }
}

class _SuggestionPreview extends StatelessWidget {
  final AiSuggestion suggestion;
  final bool isDark;
  final VoidCallback onApply;
  final VoidCallback onCopy;
  final VoidCallback onCancel;

  const _SuggestionPreview({
    super.key,
    required this.suggestion,
    required this.isDark,
    required this.onApply,
    required this.onCopy,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBg : AppColors.lightBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            suggestion.title,
            style: AppTypography.subtitle.copyWith(
              color: AppColors.accent,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          if (suggestion.originalText.trim().isNotEmpty) ...[
            Text(
              '原内容',
              style: AppTypography.label.copyWith(
                color: AppColors.darkTextSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              suggestion.originalText,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body.copyWith(
                color: AppColors.darkTextSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
          ],
          Text(
            'AI 建议',
            style: AppTypography.label.copyWith(
              color: AppColors.darkTextSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            suggestion.suggestedText,
            style: AppTypography.body.copyWith(
              color: isDark ? Colors.white : AppColors.lightTextPrimary,
              height: 1.6,
            ),
          ),
          if (suggestion.tags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: suggestion.tags
                  .map(
                    (tag) => Chip(
                      label: Text(tag),
                      backgroundColor: AppColors.accent.withValues(alpha: 0.1),
                      labelStyle: const TextStyle(color: AppColors.accent),
                      side: BorderSide.none,
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onCancel,
                  child: const Text('取消'),
                ),
              ),
              const SizedBox(width: 10),
              IconButton.outlined(
                tooltip: '复制建议',
                onPressed: onCopy,
                icon: const Icon(Icons.copy_rounded),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: onApply,
                  child: Text(suggestion.applyLabel),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
