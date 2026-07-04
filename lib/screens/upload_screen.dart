import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../animations/spring_animation.dart';
import '../models/idea.dart';
import '../repositories/idea_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/creative_background.dart';
import '../widgets/pressable.dart';

/// 上传页 UploadScreen
/// 4 步引导流程：分类 → 标题/描述 → 标签 → 预览发布
/// 每步带步骤指示器、校验、底部主按钮，发布后真正写入 repository
class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadState {
  String category = '设计';
  String title = '';
  String description = '';
  List<String> tags = [];
  String authorName = '我';
  IdeaMood mood = IdeaMood.coral;
}

class _UploadScreenState extends State<UploadScreen>
    with SingleTickerProviderStateMixin {
  final int _totalSteps = 4;
  int _currentStep = 0;
  final _UploadState _state = _UploadState();
  late final AnimationController _stepController;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _tagController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _stepController = AnimationController(
      vsync: this,
      duration: AppDurations.stepTransition,
    );
    _stepController.forward();
  }

  @override
  void dispose() {
    _stepController.dispose();
    _titleController.dispose();
    _descController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  bool get _canProceed {
    switch (_currentStep) {
      case 0:
        return _state.category.isNotEmpty;
      case 1:
        return _state.title.trim().isNotEmpty &&
            _state.description.trim().isNotEmpty;
      case 2:
        return true; // 标签可选
      case 3:
        return true;
      default:
        return false;
    }
  }

  void _nextStep() {
    if (!_canProceed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_stepHint()),
          duration: const Duration(milliseconds: 1200),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.accent,
        ),
      );
      return;
    }
    if (_currentStep < _totalSteps - 1) {
      HapticFeedback.selectionClick();
      setState(() => _currentStep++);
      _stepController.forward(from: 0);
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      HapticFeedback.selectionClick();
      setState(() => _currentStep--);
      _stepController.forward(from: 0);
    } else {
      Navigator.of(context).pop();
    }
  }

  String _stepHint() {
    switch (_currentStep) {
      case 1:
        return '请填写标题和描述';
      default:
        return '请完成当前步骤';
    }
  }

  void _publish() {
    final repo = context.read<IdeaRepository>();
    final idea = Idea(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _state.title.trim(),
      description: _state.description.trim(),
      authorName: _state.authorName,
      category: _state.category,
      mood: Idea.moodForCategory(_state.category),
      tags: _state.tags,
      likes: 0,
      favorites: 0,
      comments: 0,
      createdAt: DateTime.now(),
    );
    repo.addIdea(idea);
    HapticFeedback.heavyImpact();
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('创意已发布！'),
        duration: const Duration(milliseconds: 1500),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.mint,
      ),
    );
  }

  void _addTag() {
    final t = _tagController.text.trim();
    if (t.isEmpty) return;
    if (_state.tags.contains(t)) {
      _tagController.clear();
      return;
    }
    setState(() {
      _state.tags.add(t);
      _tagController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppColors.bgFor(isDark),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          CreativeBackground(
            isDark: isDark,
            blobColors: const [
              AppColors.mint,
              AppColors.accent,
              AppColors.amber,
            ],
          ),
          SafeArea(
            child: Column(
              children: [
                _TopBar(
                  isDark: isDark,
                  onBack: _prevStep,
                  currentStep: _currentStep,
                  totalSteps: _totalSteps,
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: AppDurations.stepTransition,
                    switchInCurve: SpringCurves.cardEntry,
                    switchOutCurve: Curves.easeIn,
                    child: _buildStep(isDark),
                  ),
                ),
                _BottomBar(
                  isDark: isDark,
                  canProceed: _canProceed,
                  isLastStep: _currentStep == _totalSteps - 1,
                  onBack: _prevStep,
                  onNext: _nextStep,
                  onPublish: _publish,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep(bool isDark) {
    switch (_currentStep) {
      case 0:
        return _StepCategory(
          isDark: isDark,
          state: _state,
          onSelect: (cat) {
            setState(() {
              _state.category = cat;
              _state.mood = Idea.moodForCategory(cat);
            });
          },
        );
      case 1:
        return _StepContent(
          isDark: isDark,
          titleController: _titleController,
          descController: _descController,
          state: _state,
          onTitleChanged: (v) => setState(() => _state.title = v),
          onDescChanged: (v) => setState(() => _state.description = v),
        );
      case 2:
        return _StepTags(
          isDark: isDark,
          tagController: _tagController,
          state: _state,
          onAdd: _addTag,
          onRemove: (t) => setState(() => _state.tags.remove(t)),
        );
      case 3:
        return _StepPreview(
          isDark: isDark,
          state: _state,
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

class _TopBar extends StatelessWidget {
  final bool isDark;
  final VoidCallback onBack;
  final int currentStep;
  final int totalSteps;

  const _TopBar({
    required this.isDark,
    required this.onBack,
    required this.currentStep,
    required this.totalSteps,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 20, 8),
      child: Row(
        children: [
          Pressable(
            onTap: onBack,
            pressedScale: 0.9,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.surfaceFor(isDark).withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.dividerFor(isDark).withValues(alpha: 0.6),
                  width: 0.5,
                ),
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                color: AppColors.textPrimaryFor(isDark),
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '发布创意',
                  style: AppTypography.headline.copyWith(
                    fontSize: 18,
                    color: AppColors.textPrimaryFor(isDark),
                  ),
                ),
                const SizedBox(height: 4),
                // 步骤指示器
                Row(
                  children: List.generate(totalSteps, (i) {
                    final active = i <= currentStep;
                    return Expanded(
                      child: Container(
                        height: 3,
                        margin: EdgeInsets.only(right: i == totalSteps - 1 ? 0 : 4),
                        decoration: BoxDecoration(
                          color: active
                              ? AppColors.accent
                              : AppColors.dividerFor(isDark),
                          borderRadius: BorderRadius.circular(100),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${currentStep + 1}/$totalSteps',
            style: AppTypography.label.copyWith(
              color: AppColors.textSecondaryFor(isDark),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final bool isDark;
  final bool canProceed;
  final bool isLastStep;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onPublish;

  const _BottomBar({
    required this.isDark,
    required this.canProceed,
    required this.isLastStep,
    required this.onBack,
    required this.onNext,
    required this.onPublish,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20,
          MediaQuery.of(context).padding.bottom + 16),
      child: Row(
        children: [
          Pressable(
            onTap: onBack,
            pressedScale: 0.96,
            child: Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: AppColors.surfaceFor(isDark),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.dividerFor(isDark).withValues(alpha: 0.6),
                  width: 0.5,
                ),
              ),
              child: Center(
                child: Text(
                  '上一步',
                  style: AppTypography.subtitle.copyWith(
                    color: AppColors.textSecondaryFor(isDark),
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Pressable(
              onTap: isLastStep ? onPublish : onNext,
              pressedScale: 0.97,
              child: Opacity(
                opacity: canProceed ? 1.0 : 0.5,
                child: Container(
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.accent, AppColors.accentDark],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accent.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isLastStep
                              ? Icons.rocket_launch_rounded
                              : Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isLastStep ? '发布创意' : '继续',
                          style: AppTypography.title.copyWith(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── 步骤 1：选择分类 ───
class _StepCategory extends StatelessWidget {
  final bool isDark;
  final _UploadState state;
  final void Function(String) onSelect;

  const _StepCategory({
    required this.isDark,
    required this.state,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final cats = Idea.allCategories.where((c) => c != '推荐').toList();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepTitle(
            isDark: isDark,
            index: '01',
            title: '选择分类',
            subtitle: '你的创意属于哪个领域？',
          ),
          const SizedBox(height: 24),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cats.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.6,
            ),
            itemBuilder: (context, i) {
              final cat = cats[i];
              final mood = Idea.moodForCategory(cat);
              final isSel = state.category == cat;
              return Pressable(
                onTap: () => onSelect(cat),
                pressedScale: 0.96,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: SpringCurves.fastElastic,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSel
                        ? mood.start.withValues(alpha: 0.14)
                        : AppColors.surfaceFor(isDark),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSel
                          ? mood.start
                          : AppColors.dividerFor(isDark).withValues(alpha: 0.6),
                      width: isSel ? 1.5 : 0.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: mood.gradient,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: isSel
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 16,
                              )
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              cat,
                              style: AppTypography.title.copyWith(
                                fontSize: 14,
                                color: AppColors.textPrimaryFor(isDark),
                              ),
                            ),
                            Text(
                              mood.label,
                              style: AppTypography.caption.copyWith(
                                fontSize: 9,
                                color: AppColors.textTertiaryFor(isDark),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ─── 步骤 2：标题与描述 ───
class _StepContent extends StatelessWidget {
  final bool isDark;
  final TextEditingController titleController;
  final TextEditingController descController;
  final _UploadState state;
  final ValueChanged<String> onTitleChanged;
  final ValueChanged<String> onDescChanged;

  const _StepContent({
    required this.isDark,
    required this.titleController,
    required this.descController,
    required this.state,
    required this.onTitleChanged,
    required this.onDescChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepTitle(
            isDark: isDark,
            index: '02',
            title: '描述你的创意',
            subtitle: '一句话讲清楚核心，长一点也行',
          ),
          const SizedBox(height: 24),
          // 标题
          _FieldLabel(isDark: isDark, label: '标题', hint: '15 字以内最佳'),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceFor(isDark),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: state.title.isNotEmpty
                    ? AppColors.accent.withValues(alpha: 0.6)
                    : AppColors.dividerFor(isDark).withValues(alpha: 0.5),
                width: 1,
              ),
            ),
            child: TextField(
              controller: titleController,
              onChanged: onTitleChanged,
              maxLength: 30,
              style: AppTypography.title.copyWith(
                fontSize: 16,
                color: AppColors.textPrimaryFor(isDark),
              ),
              decoration: InputDecoration(
                hintText: '比如「空·白 — 极简日记本」',
                hintStyle: AppTypography.body.copyWith(
                  color: AppColors.textTertiaryFor(isDark),
                  fontSize: 14,
                ),
                counterStyle: AppTypography.caption.copyWith(
                  color: AppColors.textTertiaryFor(isDark),
                  fontSize: 9,
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 20),
          // 描述
          _FieldLabel(isDark: isDark, label: '描述', hint: '详细说明'),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceFor(isDark),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: state.description.isNotEmpty
                    ? AppColors.accent.withValues(alpha: 0.6)
                    : AppColors.dividerFor(isDark).withValues(alpha: 0.5),
                width: 1,
              ),
            ),
            child: TextField(
              controller: descController,
              onChanged: onDescChanged,
              maxLines: 6,
              minLines: 4,
              maxLength: 200,
              style: AppTypography.body.copyWith(
                fontSize: 14,
                height: 1.6,
                color: AppColors.textPrimaryFor(isDark),
              ),
              decoration: InputDecoration(
                hintText: '它是怎么工作的？解决什么问题？为什么有趣？',
                hintStyle: AppTypography.body.copyWith(
                  color: AppColors.textTertiaryFor(isDark),
                  fontSize: 13,
                ),
                counterStyle: AppTypography.caption.copyWith(
                  color: AppColors.textTertiaryFor(isDark),
                  fontSize: 9,
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── 步骤 3：标签 ───
class _StepTags extends StatelessWidget {
  final bool isDark;
  final TextEditingController tagController;
  final _UploadState state;
  final VoidCallback onAdd;
  final void Function(String) onRemove;

  const _StepTags({
    required this.isDark,
    required this.tagController,
    required this.state,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final suggestions = ['AI', '工具', '生活方式', 'UX', '极简', '社交', '健康', '艺术'];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepTitle(
            isDark: isDark,
            index: '03',
            title: '添加标签',
            subtitle: '最多 5 个，让别人更容易找到你',
          ),
          const SizedBox(height: 24),
          // 输入框
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceFor(isDark),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.dividerFor(isDark).withValues(alpha: 0.5),
                      width: 1,
                    ),
                  ),
                  child: TextField(
                    controller: tagController,
                    onSubmitted: (_) => onAdd(),
                    style: AppTypography.body.copyWith(
                      fontSize: 14,
                      color: AppColors.textPrimaryFor(isDark),
                    ),
                    decoration: InputDecoration(
                      hintText: '输入标签后回车',
                      hintStyle: AppTypography.body.copyWith(
                        color: AppColors.textTertiaryFor(isDark),
                        fontSize: 13,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Pressable(
                onTap: onAdd,
                pressedScale: 0.94,
                child: Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // 已选标签
          if (state.tags.isNotEmpty) ...[
            Text(
              '已选 (${state.tags.length})',
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondaryFor(isDark),
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: state.tags.map((t) {
                return _RemovableTag(
                  label: t,
                  isDark: isDark,
                  onRemove: () => onRemove(t),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
          ],
          // 推荐标签
          Text(
            '推荐',
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondaryFor(isDark),
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: suggestions.where((s) => !state.tags.contains(s)).map((t) {
              return Pressable(
                onTap: () {
                  tagController.text = t;
                  onAdd();
                },
                pressedScale: 0.94,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceFor(isDark),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: AppColors.dividerFor(isDark).withValues(alpha: 0.6),
                      width: 0.5,
                    ),
                  ),
                  child: Text(
                    '+ $t',
                    style: AppTypography.label.copyWith(
                      color: AppColors.textSecondaryFor(isDark),
                      fontSize: 10,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _RemovableTag extends StatelessWidget {
  final String label;
  final bool isDark;
  final VoidCallback onRemove;
  const _RemovableTag({
    required this.label,
    required this.isDark,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.3),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '#$label',
            style: AppTypography.label.copyWith(
              color: AppColors.accent,
              fontSize: 10,
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(
              Icons.close_rounded,
              size: 12,
              color: AppColors.accent,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── 步骤 4：预览 ───
class _StepPreview extends StatelessWidget {
  final bool isDark;
  final _UploadState state;

  const _StepPreview({required this.isDark, required this.state});

  @override
  Widget build(BuildContext context) {
    final mood = Idea.moodForCategory(state.category);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepTitle(
            isDark: isDark,
            index: '04',
            title: '预览',
            subtitle: '这就是你的创意在卡片里的样子',
          ),
          const SizedBox(height: 24),
          // 预览卡片
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: mood.gradient,
              ),
              boxShadow: [
                BoxShadow(
                  color: mood.start.withValues(alpha: 0.3),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -10,
                  bottom: -20,
                  child: Text(
                    state.title.isNotEmpty ? state.title[0] : '·',
                    style: AppTypography.displayHero.copyWith(
                      fontSize: 140,
                      color: Colors.white.withValues(alpha: 0.16),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          state.category,
                          style: AppTypography.label.copyWith(
                            color: Colors.white,
                            fontSize: 9,
                          ),
                        ),
                      ),
                      const SizedBox(height: 60),
                      Text(
                        state.title.isEmpty ? '（未填写标题）' : state.title,
                        style: AppTypography.displaySmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        state.description.isEmpty
                            ? '（未填写描述）'
                            : state.description,
                        style: AppTypography.body.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 13,
                          height: 1.6,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              color: Colors.white30,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                state.authorName.isNotEmpty
                                    ? state.authorName[0]
                                    : '?',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            state.authorName,
                            style: AppTypography.caption.copyWith(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // 标签总结
          if (state.tags.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: state.tags.map((t) {
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceFor(isDark),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '#$t',
                    style: AppTypography.label.copyWith(
                      color: AppColors.textSecondaryFor(isDark),
                      fontSize: 10,
                    ),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

// ─── 通用组件 ───
class _StepTitle extends StatelessWidget {
  final bool isDark;
  final String index;
  final String title;
  final String subtitle;

  const _StepTitle({
    required this.isDark,
    required this.index,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          index,
          style: AppTypography.numberLarge.copyWith(
            fontSize: 32,
            color: AppColors.accent,
            fontWeight: FontWeight.w900,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: AppTypography.displaySmall.copyWith(
            fontSize: 22,
            color: AppColors.textPrimaryFor(isDark),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: AppTypography.body.copyWith(
            color: AppColors.textSecondaryFor(isDark),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final bool isDark;
  final String label;
  final String hint;

  const _FieldLabel({
    required this.isDark,
    required this.label,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: AppTypography.label.copyWith(
            color: AppColors.textPrimaryFor(isDark),
            fontSize: 11,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          hint,
          style: AppTypography.caption.copyWith(
            color: AppColors.textTertiaryFor(isDark),
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}
