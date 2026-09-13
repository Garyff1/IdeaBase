import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../animations/app_motion.dart';
import '../../models/ai_suggestion.dart';
import '../../models/idea.dart';
import '../../models/idea_collection.dart';
import '../../repositories/app_settings_repository.dart';
import '../../repositories/idea_repository.dart';
import '../../services/ai_assistant_service.dart';
import '../../services/image_storage_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../widgets/creative_background.dart';
import '../../widgets/local_idea_image.dart';
import '../../widgets/pressable.dart';

part 'upload_widgets.dart';

class UploadScreen extends StatefulWidget {
  final Idea? existingIdea;
  final VoidCallback? onSaved;

  const UploadScreen({
    super.key,
    this.existingIdea,
    this.onSaved,
  });

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  int _currentStep = 0;
  late final PageController _pageController;
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  final TextEditingController _tagController = TextEditingController();
  final ImageStorageService _imageStorageService = ImageStorageService();
  final AiAssistantService _aiAssistantService = const AiAssistantService();

  List<String> _tags = [];
  String _category = Idea.allCategories.first;
  String? _collectionId;
  String? _imagePath;
  bool _isSaving = false;
  bool _isPickingImage = false;

  bool get _isEditing => widget.existingIdea != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingIdea;
    _pageController = PageController();
    _titleController = TextEditingController(text: existing?.title ?? '');
    _descriptionController =
        TextEditingController(text: existing?.description ?? '');
    _tags = List<String>.from(existing?.tags ?? const []);
    _category = existing?.category ?? Idea.allCategories.first;
    _imagePath = existing?.imagePath;
    _collectionId = existing?.collectionId;
  }

  @override
  void dispose() {
    _pageController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 3) {
      _pageController.animateToPage(
        _currentStep + 1,
        duration: AppMotion.medium,
        curve: AppMotion.emphasized,
      );
      setState(() => _currentStep++);
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      _pageController.animateToPage(
        _currentStep - 1,
        duration: AppMotion.medium,
        curve: AppMotion.emphasized,
      );
      setState(() => _currentStep--);
    }
  }

  void _addTag(String tag) {
    final parts = tag
        .split(RegExp(r'[\s,，、]+'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty);
    final next = Idea.cleanTags([..._tags, ...parts]);
    if (next.length == _tags.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('标签不能为空，且不要重复。')),
      );
      return;
    }

    setState(() => _tags = next);
    _tagController.clear();
  }

  Future<void> _runFormAi(AiSuggestionType type) async {
    try {
      final suggestion = await _aiAssistantService.generateSuggestion(
        type: type,
        title: _titleController.text,
        description: _descriptionController.text,
        category: _category,
        tags: _tags,
      );
      if (!mounted) return;
      await _showFormAiPreview(suggestion);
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
    }
  }

  Future<void> _showFormAiPreview(AiSuggestion suggestion) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final applied = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color:
                          AppColors.darkTextSecondary.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'AI 建议',
                  style: AppTypography.title.copyWith(
                    color: isDark ? Colors.white : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '当前为本地模拟 AI，不会联网调用模型。应用后仍需点击保存才会写入灵感库。',
                  style: AppTypography.body.copyWith(
                    color: AppColors.darkTextSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkBg : AppColors.lightBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.accent.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Text(
                    suggestion.suggestedText,
                    style: AppTypography.body.copyWith(
                      color: isDark ? Colors.white : AppColors.lightTextPrimary,
                      height: 1.6,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('取消'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: Text(suggestion.applyLabel),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (applied != true || !mounted) return;
    setState(() {
      switch (suggestion.type) {
        case AiSuggestionType.title:
          _titleController.text = suggestion.suggestedText;
          break;
        case AiSuggestionType.summary:
          _descriptionController.text = _appendSection(
            _descriptionController.text,
            'AI 摘要',
            suggestion.suggestedText,
          );
          break;
        case AiSuggestionType.tags:
          _tags = Idea.cleanTags([..._tags, ...suggestion.tags]);
          break;
        case AiSuggestionType.category:
          _category = suggestion.category ?? _category;
          break;
        case AiSuggestionType.expansion:
          _descriptionController.text = _appendSection(
            _descriptionController.text,
            'AI 扩写',
            suggestion.suggestedText,
          );
          break;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已应用 AI 建议，保存后生效。')),
    );
  }

  String _appendSection(String original, String title, String content) {
    final trimmed = original.trimRight();
    return '$trimmed\n\n$title：$content'.trim();
  }

  Future<void> _pickImage() async {
    if (_isPickingImage) return;
    setState(() => _isPickingImage = true);
    try {
      final storedPath = await _imageStorageService.pickAndStoreImage();
      if (storedPath == null || !mounted) return;
      setState(() => _imagePath = storedPath);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('图片已保存到 IdeaBase。')),
      );
    } on FormatException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请选择 JPG、PNG 或 WebP 图片。')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('图片读取失败，请重新选择。')),
      );
    } finally {
      if (mounted) setState(() => _isPickingImage = false);
    }
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final category = _category.trim();

    if (title.isEmpty || description.isEmpty || category.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('标题、描述和分类不能为空。')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final repository = context.read<IdeaRepository>();
      if (_isEditing) {
        final existing = widget.existingIdea!;
        await repository.updateIdea(
          existing.copyWith(
            title: title,
            description: description,
            category: category,
            imagePath: _imagePath,
            clearImagePath: _imagePath == null,
            tags: _tags,
            collectionId: _collectionId,
            clearCollectionId: _collectionId == null,
          ),
        );
      } else {
        await repository.addIdea(
          title: title,
          description: description,
          category: category,
          imagePath: _imagePath,
          tags: _tags,
          collectionId: _collectionId,
        );
        _resetForm();
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_isEditing ? '灵感已更新。' : '灵感已保存。')),
      );
      if (_isEditing) {
        Navigator.of(context).pop();
      } else {
        widget.onSaved?.call();
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('保存失败，请重试。')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _resetForm() {
    _titleController.clear();
    _descriptionController.clear();
    _tagController.clear();
    _tags = [];
    _category = Idea.allCategories.first;
    _imagePath = null;
    _collectionId = null;
    _currentStep = 0;
    _pageController.jumpToPage(0);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = context.watch<AppSettingsRepository>();
    final repository = context.watch<IdeaRepository>();

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: CreativeBackground(
        enabled: settings.dynamicBackgroundEnabled,
        intensity: 0.35,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    Text(
                      _isEditing ? '编辑灵感' : '新增灵感',
                      style: AppTypography.displayMedium.copyWith(
                        fontSize: 28,
                        color:
                            isDark ? Colors.white : AppColors.lightTextPrimary,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: _isEditing
                          ? () => Navigator.of(context).pop()
                          : _resetForm,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurface
                              : AppColors.lightSurface,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _isEditing ? '关闭' : '重置',
                          style: AppTypography.body.copyWith(
                            color: AppColors.darkTextSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _StepIndicator(currentStep: _currentStep, isDark: isDark),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _StepMedia(
                      imagePath: _imagePath,
                      isPicking: _isPickingImage,
                      onChooseImage: _pickImage,
                      onClearImage: () => setState(() => _imagePath = null),
                    ),
                    _StepDetails(
                      titleController: _titleController,
                      descriptionController: _descriptionController,
                      category: _category,
                      onCategoryChanged: (value) =>
                          setState(() => _category = value),
                      collectionId: _collectionId,
                      collections: repository.collections,
                      onCollectionChanged: (value) =>
                          setState(() => _collectionId = value),
                      onGenerateTitle: () => _runFormAi(AiSuggestionType.title),
                      onOptimizeDescription: () =>
                          _runFormAi(AiSuggestionType.expansion),
                    ),
                    _StepTags(
                      tags: _tags,
                      tagController: _tagController,
                      onAddTag: _addTag,
                      onRemoveTag: (tag) => setState(
                        () =>
                            _tags = _tags.where((item) => item != tag).toList(),
                      ),
                      onSuggestTags: () => _runFormAi(AiSuggestionType.tags),
                    ),
                    _StepPreview(
                      titleController: _titleController,
                      descriptionController: _descriptionController,
                      tags: _tags,
                      category: _category,
                      imagePath: _imagePath,
                      collectionName:
                          repository.findCollectionById(_collectionId)?.name,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  MediaQuery.of(context).padding.bottom + 16,
                ),
                child: Row(
                  children: [
                    if (_currentStep > 0)
                      Expanded(
                        child: _FooterButton(
                          label: '上一步',
                          onTap: _isSaving ? null : _prevStep,
                          isPrimary: false,
                        ),
                      ),
                    if (_currentStep > 0) const SizedBox(width: 12),
                    Expanded(
                      child: _FooterButton(
                        label: _currentStep == 3
                            ? (_isSaving
                                ? '保存中...'
                                : (_isEditing ? '保存修改' : '保存'))
                            : '下一步',
                        onTap: _isSaving
                            ? null
                            : (_currentStep == 3 ? _save : _nextStep),
                        isPrimary: true,
                      ),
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
}
