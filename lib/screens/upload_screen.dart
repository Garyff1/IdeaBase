import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// 上传/发布页
/// 分步骤卡片式表单（Step 1 媒体 → Step 2 标题与描述 → Step 3 标签 → Step 4 发布）
/// 步骤切换用 slide + fade 横向过渡
/// 媒体上传区虚线描边，点击脉冲动画
/// 标签 chip 输入模式，添加时 chip 从输入框飞出
class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen>
    with TickerProviderStateMixin {
  int _currentStep = 0;
  late final PageController _pageController;
  late final AnimationController _pulseController;

  // Form data
  String _title = '';
  String _description = '';
  final List<String> _tags = [];
  final TextEditingController _tagController = TextEditingController();
  bool _hasMedia = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _pulseController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 3) {
      _pageController.animateToPage(
        _currentStep + 1,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
      setState(() => _currentStep++);
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      _pageController.animateToPage(
        _currentStep - 1,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
      setState(() => _currentStep--);
    }
  }

  void _addTag(String tag) {
    final t = tag.trim();
    if (t.isNotEmpty && !_tags.contains(t)) {
      setState(() => _tags.add(t));
      _tagController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── 顶栏 ───
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  Text(
                    '发布创意',
                    style: AppTypography.displayMedium.copyWith(
                      fontSize: 28,
                      color: isDark ? Colors.white : AppColors.lightTextPrimary,
                    ),
                  ),
                  const Spacer(),
                  // 取消
                  GestureDetector(
                    onTap: () {
                      // 清空表单回到第一步
                      setState(() {
                        _currentStep = 0;
                        _title = '';
                        _description = '';
                        _tags.clear();
                        _hasMedia = false;
                      });
                      _pageController.jumpToPage(0);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '取消',
                        style: AppTypography.body.copyWith(
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ─── 进度指示器 ───
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: List.generate(4, (i) {
                  final isActive = i <= _currentStep;
                  return Expanded(
                    child: Container(
                      height: 3,
                      margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
                      decoration: BoxDecoration(
                        color: isActive ? AppColors.accent : (isDark ? AppColors.darkDivider : AppColors.lightDivider),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  );
                }),
              ),
            ),

            // ─── 步骤表单主体 ───
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _StepMedia(pulseController: _pulseController, hasMedia: _hasMedia, onMediaAdded: () => setState(() => _hasMedia = true)),
                  _StepDetails(title: _title, description: _description, onTitleChanged: (v) => _title = v, onDescChanged: (v) => _description = v),
                  _StepTags(tags: _tags, tagController: _tagController, onAddTag: _addTag, onRemoveTag: (t) => setState(() => _tags.remove(t))),
                  _StepPreview(title: _title, description: _description, tags: _tags, hasMedia: _hasMedia),
                ],
              ),
            ),

            // ─── 底部按钮 ───
            Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(context).padding.bottom + 16),
              child: Row(
                children: [
                  if (_currentStep > 0)
                    Expanded(
                      child: GestureDetector(
                        onTap: _prevStep,
                        child: Container(
                          height: 50,
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Center(
                            child: Text('上一步', style: AppTypography.subtitle.copyWith(
                              color: AppColors.darkTextSecondary,
                            )),
                          ),
                        ),
                      ),
                    ),
                  if (_currentStep > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: _currentStep == 0 ? 1 : 1,
                    child: GestureDetector(
                      onTap: _currentStep == 3 ? () {} : _nextStep,
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Text(
                            _currentStep == 3 ? '发布' : '下一步',
                            style: AppTypography.subtitle.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Step 1: 媒体上传 ───
class _StepMedia extends StatelessWidget {
  final AnimationController pulseController;
  final bool hasMedia;
  final VoidCallback onMediaAdded;

  const _StepMedia({
    required this.pulseController,
    required this.hasMedia,
    required this.onMediaAdded,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Step 1', style: AppTypography.label.copyWith(
            color: AppColors.accent, fontWeight: FontWeight.w700, letterSpacing: 2,
          )),
          const SizedBox(height: 8),
          Text('上传封面', style: AppTypography.title.copyWith(
            color: isDark ? Colors.white : AppColors.lightTextPrimary,
          )),
          const SizedBox(height: 6),
          Text('支持 JPG / PNG / GIF / MP4', style: AppTypography.body.copyWith(
            color: AppColors.darkTextSecondary,
          )),
          const SizedBox(height: 20),

          // ─── 媒体上传区 ───
          Expanded(
            child: AnimatedBuilder(
              animation: pulseController,
              builder: (context, _) {
                return GestureDetector(
                  onTap: onMediaAdded,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: hasMedia ? AppColors.accent : AppColors.darkDivider,
                        width: hasMedia ? 2 : 1.5,
                        strokeAlign: BorderSide.strokeAlignInside,
                      ),
                      color: hasMedia
                          ? AppColors.accent.withValues(alpha: 0.05)
                          : Colors.transparent,
                    ),
                    child: hasMedia
                        ? Stack(
                            children: [
                              // 模拟封面预览
                              Container(
                                decoration: BoxDecoration(
                                  color: AppColors.accent.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    color: AppColors.accent,
                                    size: 48,
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 12, right: 12,
                                child: GestureDetector(
                                  onTap: () {},
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: AppColors.darkBg.withValues(alpha: 0.6),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close_rounded, color: Colors.white, size: 16),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Transform.scale(
                                  scale: 1 + pulseController.value * 0.05,
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: AppColors.accent.withValues(alpha: 0.08),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.cloud_upload_outlined,
                                      color: AppColors.accent,
                                      size: 32,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text('点击或拖拽上传', style: AppTypography.title.copyWith(
                                  color: AppColors.darkTextSecondary,
                                )),
                                const SizedBox(height: 4),
                                Text('最大 50MB', style: AppTypography.body.copyWith(
                                  color: AppColors.darkTextSecondary.withValues(alpha: 0.6),
                                )),
                              ],
                            ),
                          ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Step 2: 标题与描述 ───
class _StepDetails extends StatelessWidget {
  final String title, description;
  final ValueChanged<String> onTitleChanged, onDescChanged;

  const _StepDetails({
    required this.title, required this.description,
    required this.onTitleChanged, required this.onDescChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Step 2', style: AppTypography.label.copyWith(
            color: AppColors.accent, fontWeight: FontWeight.w700, letterSpacing: 2,
          )),
          const SizedBox(height: 8),
          Text('标题与描述', style: AppTypography.title.copyWith(
            color: isDark ? Colors.white : AppColors.lightTextPrimary,
          )),
          const SizedBox(height: 6),
          Text('用文字让你的创意更清晰', style: AppTypography.body.copyWith(
            color: AppColors.darkTextSecondary,
          )),
          const SizedBox(height: 24),
          TextField(
            onChanged: onTitleChanged,
            decoration: InputDecoration(
              hintText: '创意标题',
              filled: true,
              fillColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : AppColors.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: TextField(
              onChanged: onDescChanged,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              decoration: InputDecoration(
                hintText: '详细描述你的创意...',
                filled: true,
                fillColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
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

// ─── Step 3: 标签 ───
class _StepTags extends StatelessWidget {
  final List<String> tags;
  final TextEditingController tagController;
  final ValueChanged<String> onAddTag;
  final ValueChanged<String> onRemoveTag;

  const _StepTags({
    required this.tags, required this.tagController,
    required this.onAddTag, required this.onRemoveTag,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Step 3', style: AppTypography.label.copyWith(
            color: AppColors.accent, fontWeight: FontWeight.w700, letterSpacing: 2,
          )),
          const SizedBox(height: 8),
          Text('添加标签', style: AppTypography.title.copyWith(
            color: isDark ? Colors.white : AppColors.lightTextPrimary,
          )),
          const SizedBox(height: 6),
          Text('让更多人发现你的创意', style: AppTypography.body.copyWith(
            color: AppColors.darkTextSecondary,
          )),
          const SizedBox(height: 20),

          // ─── 标签输入框 + chip 飞出动画 ───
          TextField(
            controller: tagController,
            onSubmitted: onAddTag,
            decoration: InputDecoration(
              hintText: '输入标签按回车添加',
              filled: true,
              fillColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.white : AppColors.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 16),

          // ─── 标签列表 ───
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: tags.map((tag) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutBack,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(
                          color: AppColors.accent.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(tag, style: AppTypography.subtitle.copyWith(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          )),
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () => onRemoveTag(tag),
                            child: const Icon(Icons.close_rounded, color: AppColors.accent, size: 16),
                          ),
                        ],
                      ),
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

// ─── Step 4: 预览 ───
class _StepPreview extends StatelessWidget {
  final String title, description;
  final List<String> tags;
  final bool hasMedia;

  const _StepPreview({
    required this.title, required this.description,
    required this.tags, required this.hasMedia,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Step 4', style: AppTypography.label.copyWith(
            color: AppColors.accent, fontWeight: FontWeight.w700, letterSpacing: 2,
          )),
          const SizedBox(height: 8),
          Text('预览发布', style: AppTypography.title.copyWith(
            color: isDark ? Colors.white : AppColors.lightTextPrimary,
          )),
          const SizedBox(height: 6),
          Text('确认一下所有信息', style: AppTypography.body.copyWith(
            color: AppColors.darkTextSecondary,
          )),
          const SizedBox(height: 20),

          // ─── 预览卡片 ───
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 封面占位
                    Container(
                      height: 180,
                      decoration: BoxDecoration(
                        color: hasMedia ? AppColors.accent.withValues(alpha: 0.15) : AppColors.darkDivider,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Icon(
                          hasMedia ? Icons.image_rounded : Icons.add_photo_alternate_outlined,
                          color: hasMedia ? AppColors.accent : AppColors.darkTextSecondary,
                          size: 40,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // 标题
                    Text(
                      title.isEmpty ? '（未填写标题）' : title,
                      style: AppTypography.displaySmall.copyWith(
                        fontSize: 24,
                        color: title.isEmpty ? AppColors.darkTextSecondary : (isDark ? Colors.white : AppColors.lightTextPrimary),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // 描述
                    Text(
                      description.isEmpty ? '（未填写描述）' : description,
                      style: AppTypography.body.copyWith(
                        color: description.isEmpty ? AppColors.darkTextSecondary : const Color(0xFFCCCCCC),
                        height: 1.6,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // 标签
                    Wrap(
                      spacing: 8,
                      children: tags.map((t) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(t, style: const TextStyle(
                          color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.w600,
                        )),
                      )).toList(),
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
