part of 'upload_screen.dart';

class _StepIndicator extends StatelessWidget {
  final int currentStep;
  final bool isDark;

  const _StepIndicator({required this.currentStep, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: List.generate(4, (i) {
          final isActive = i <= currentStep;
          return Expanded(
            child: AnimatedContainer(
              duration: AppMotion.normal,
              height: 3,
              margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.accent
                    : (isDark ? AppColors.darkDivider : AppColors.lightDivider),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _StepMedia extends StatelessWidget {
  final String? imagePath;
  final bool isPicking;
  final VoidCallback onChooseImage;
  final VoidCallback onClearImage;

  const _StepMedia({
    required this.imagePath,
    required this.isPicking,
    required this.onChooseImage,
    required this.onClearImage,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepHeader(
            step: '步骤 1',
            title: '封面图片',
            subtitle: '可选。选择后会复制到 IdeaBase 内部目录，便于完整备份和迁移。',
            isDark: isDark,
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Pressable(
              onTap: isPicking ? null : onChooseImage,
              scale: 0.99,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: imagePath == null
                        ? AppColors.darkDivider
                        : AppColors.accent,
                    width: imagePath == null ? 1.5 : 2,
                  ),
                  color: imagePath == null
                      ? Colors.transparent
                      : AppColors.accent.withValues(alpha: 0.05),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    LocalIdeaImage(
                      imagePath: imagePath,
                      cacheWidth: 1200,
                      fallback: _ImagePlaceholder(isPicking: isPicking),
                    ),
                    if (imagePath != null)
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: 16,
                        child: Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: isPicking ? null : onChooseImage,
                                icon: const Icon(Icons.swap_horiz_rounded),
                                label: Text(isPicking ? '读取中...' : '更换图片'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            IconButton.filledTonal(
                              tooltip: '移除图片',
                              onPressed: onClearImage,
                              icon: const Icon(Icons.delete_outline_rounded),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            imagePath == null ? '支持 JPG、JPEG、PNG、WebP' : '图片已复制到 IdeaBase 内部目录',
            style: AppTypography.caption.copyWith(
              color: AppColors.darkTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  final bool isPicking;

  const _ImagePlaceholder({required this.isPicking});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.add_photo_alternate_outlined,
              color: AppColors.accent,
              size: 32,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isPicking ? '正在读取图片...' : '点击选择图片',
            style: AppTypography.title.copyWith(
              color: AppColors.darkTextSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '也可以不添加封面',
            style: AppTypography.body.copyWith(
              color: AppColors.darkTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepDetails extends StatelessWidget {
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final String category;
  final ValueChanged<String> onCategoryChanged;
  final String? collectionId;
  final List<IdeaCollection> collections;
  final ValueChanged<String?> onCollectionChanged;
  final VoidCallback onGenerateTitle;
  final VoidCallback onOptimizeDescription;

  const _StepDetails({
    required this.titleController,
    required this.descriptionController,
    required this.category,
    required this.onCategoryChanged,
    required this.collectionId,
    required this.collections,
    required this.onCollectionChanged,
    required this.onGenerateTitle,
    required this.onOptimizeDescription,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepHeader(
            step: '步骤 2',
            title: '标题与描述',
            subtitle: '给灵感一个清晰标题，并补充必要背景。',
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: onGenerateTitle,
                icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                label: const Text('AI 生成标题'),
              ),
              OutlinedButton.icon(
                onPressed: onOptimizeDescription,
                icon: const Icon(Icons.notes_rounded, size: 16),
                label: const Text('AI 优化描述'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            controller: titleController,
            textInputAction: TextInputAction.next,
            decoration: _inputDecoration('灵感标题', isDark),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : AppColors.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: Idea.allCategories.contains(category)
                ? category
                : Idea.allCategories.first,
            items: Idea.allCategories
                .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                .toList(),
            onChanged: (value) {
              if (value != null) onCategoryChanged(value);
            },
            decoration: _inputDecoration('分类', isDark),
            dropdownColor:
                isDark ? AppColors.darkSurface : AppColors.lightSurface,
            style: TextStyle(
                color: isDark ? Colors.white : AppColors.lightTextPrimary),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String?>(
            initialValue: collections.any((item) => item.id == collectionId)
                ? collectionId
                : null,
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('未加入灵感集'),
              ),
              ...collections.map(
                (item) => DropdownMenuItem<String?>(
                  value: item.id,
                  child: Text(item.name),
                ),
              ),
            ],
            onChanged: onCollectionChanged,
            decoration: _inputDecoration('所属灵感集', isDark),
            dropdownColor:
                isDark ? AppColors.darkSurface : AppColors.lightSurface,
            style: TextStyle(
                color: isDark ? Colors.white : AppColors.lightTextPrimary),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: TextField(
              controller: descriptionController,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              decoration: _inputDecoration('详细描述这个灵感...', isDark).copyWith(
                contentPadding: const EdgeInsets.all(16),
              ),
              style: TextStyle(
                fontSize: 14,
                height: 1.6,
                color: isDark ? Colors.white : AppColors.lightTextPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepTags extends StatelessWidget {
  final List<String> tags;
  final TextEditingController tagController;
  final ValueChanged<String> onAddTag;
  final ValueChanged<String> onRemoveTag;
  final VoidCallback onSuggestTags;

  const _StepTags({
    required this.tags,
    required this.tagController,
    required this.onAddTag,
    required this.onRemoveTag,
    required this.onSuggestTags,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepHeader(
            step: '步骤 3',
            title: '标签',
            subtitle: '可选。关键词能让灵感更容易被搜索到。',
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onSuggestTags,
            icon: const Icon(Icons.auto_awesome_rounded, size: 16),
            label: const Text('AI 推荐标签'),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: tagController,
            onSubmitted: onAddTag,
            onChanged: (value) {
              if (RegExp(r'[,，、\s]$').hasMatch(value)) {
                onAddTag(value);
              }
            },
            decoration: _inputDecoration('输入标签后按回车', isDark),
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.white : AppColors.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: Idea.defaultTags
                .where((tag) => !tags.contains(tag))
                .map(
                  (tag) => Pressable(
                    onTap: () => onAddTag(tag),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurface
                            : AppColors.lightSurface,
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(
                          color: AppColors.darkDivider.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Text(
                        tag,
                        style: AppTypography.label.copyWith(
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: tags.map((tag) {
                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(
                          color: AppColors.accent.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          tag,
                          style: AppTypography.subtitle.copyWith(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () => onRemoveTag(tag),
                          child: const Icon(
                            Icons.close_rounded,
                            color: AppColors.accent,
                            size: 16,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepPreview extends StatelessWidget {
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final List<String> tags;
  final String category;
  final String? imagePath;
  final String? collectionName;

  const _StepPreview({
    required this.titleController,
    required this.descriptionController,
    required this.tags,
    required this.category,
    required this.imagePath,
    required this.collectionName,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepHeader(
            step: '步骤 4',
            title: '预览',
            subtitle: '保存前确认一下内容。',
            isDark: isDark,
          ),
          const SizedBox(height: 20),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color:
                      isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 180,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: LocalIdeaImage(
                          imagePath: imagePath,
                          cacheWidth: 480,
                          fallback: Container(
                            color: AppColors.accent.withValues(alpha: 0.15),
                            child: const Center(
                              child: Icon(
                                Icons.add_photo_alternate_outlined,
                                color: AppColors.accent,
                                size: 40,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      category,
                      style: AppTypography.label.copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      collectionName ?? '未加入灵感集',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.darkTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      titleController.text.trim().isEmpty
                          ? '（还没有标题）'
                          : titleController.text.trim(),
                      style: AppTypography.displaySmall.copyWith(
                        fontSize: 24,
                        color:
                            isDark ? Colors.white : AppColors.lightTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      descriptionController.text.trim().isEmpty
                          ? '（还没有描述）'
                          : descriptionController.text.trim(),
                      style: AppTypography.body.copyWith(
                        color: isDark
                            ? const Color(0xFFCCCCCC)
                            : AppColors.lightTextPrimary,
                        height: 1.6,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: tags.map((tag) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            tag,
                            style: const TextStyle(
                              color: AppColors.accent,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepHeader extends StatelessWidget {
  final String step;
  final String title;
  final String subtitle;
  final bool isDark;

  const _StepHeader({
    required this.step,
    required this.title,
    required this.subtitle,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          step,
          style: AppTypography.label.copyWith(
            color: AppColors.accent,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: AppTypography.title.copyWith(
            color: isDark ? Colors.white : AppColors.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style:
              AppTypography.body.copyWith(color: AppColors.darkTextSecondary),
        ),
      ],
    );
  }
}

class _FooterButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool isPrimary;

  const _FooterButton({
    required this.label,
    required this.onTap,
    required this.isPrimary,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Pressable(
      onTap: onTap,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: isPrimary
              ? AppColors.accent
              : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: Text(
            label,
            style: AppTypography.subtitle.copyWith(
              color: isPrimary ? Colors.white : AppColors.darkTextSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

InputDecoration _inputDecoration(String hint, bool isDark) {
  return InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(
        color: AppColors.darkDivider.withValues(alpha: 0.4),
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(
        color: AppColors.accent,
        width: 1.4,
      ),
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
  );
}
