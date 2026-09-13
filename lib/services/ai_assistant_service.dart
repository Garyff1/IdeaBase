import '../models/ai_suggestion.dart';
import '../models/idea.dart';

class AiAssistantService {
  const AiAssistantService();

  Future<AiSuggestion> generateForIdea(
    Idea idea,
    AiSuggestionType type,
  ) {
    return generateSuggestion(
      type: type,
      title: idea.title,
      description: idea.description,
      category: idea.category,
      tags: idea.tags,
    );
  }

  Future<AiSuggestion> generateSuggestion({
    required AiSuggestionType type,
    required String title,
    required String description,
    required String category,
    List<String> tags = const [],
  }) async {
    final text = _normalize('$title $description ${tags.join(' ')}');
    if (text.trim().length < 4) {
      throw const FormatException('先写一点灵感内容，我再帮你整理');
    }

    await Future<void>.delayed(const Duration(milliseconds: 220));
    final profile = _profileFor(text);
    final now = DateTime.now();

    switch (type) {
      case AiSuggestionType.title:
        return AiSuggestion(
          type: type,
          originalText: title,
          suggestedText: _titleFor(profile, title, description),
          category: profile.category,
          createdAt: now,
        );
      case AiSuggestionType.summary:
        return AiSuggestion(
          type: type,
          originalText: description,
          suggestedText: _summaryFor(profile, title, description),
          category: profile.category,
          createdAt: now,
        );
      case AiSuggestionType.tags:
        return AiSuggestion(
          type: type,
          originalText: tags.join('、'),
          suggestedText: profile.tags.join('、'),
          tags: Idea.cleanTags([...tags, ...profile.tags]),
          category: profile.category,
          createdAt: now,
        );
      case AiSuggestionType.category:
        return AiSuggestion(
          type: type,
          originalText: category,
          suggestedText: profile.category,
          category: profile.category,
          tags: profile.tags,
          createdAt: now,
        );
      case AiSuggestionType.expansion:
        return AiSuggestion(
          type: type,
          originalText: description,
          suggestedText: _expansionFor(profile, title, description),
          category: profile.category,
          tags: profile.tags,
          createdAt: now,
        );
    }
  }

  String _titleFor(_AiProfile profile, String title, String description) {
    final source = title.trim().isNotEmpty ? title.trim() : description.trim();
    final keyword = _firstUsefulPhrase(source);
    if (keyword.isEmpty) return profile.defaultTitle;
    if (keyword.length <= 12) return '$keyword${profile.titleSuffix}';
    return '${keyword.substring(0, 12)}${profile.titleSuffix}';
  }

  String _summaryFor(_AiProfile profile, String title, String description) {
    final focus = title.trim().isEmpty ? '这个想法' : '“${title.trim()}”';
    return '$focus可以整理为${profile.summarySubject}，重点围绕${profile.focus}沉淀素材、拆分任务，并保留后续继续扩展的空间。';
  }

  String _expansionFor(_AiProfile profile, String title, String description) {
    final subject = title.trim().isEmpty ? '这个灵感' : '“${title.trim()}”';
    return '$subject后续可以继续拆成三个方向：先收集${profile.material}，再形成可复用的结构模板，最后按场景整理成清单，方便搜索、归档和二次创作。';
  }

  _AiProfile _profileFor(String text) {
    if (_containsAny(text, const ['音乐', '课堂', '教学', '教师', '课程'])) {
      return const _AiProfile(
        category: '教育',
        tags: ['音乐教学', '课堂素材', '课程设计'],
        defaultTitle: '音乐课堂素材库构想',
        titleSuffix: '教学整理',
        summarySubject: '面向教学场景的素材管理方案',
        focus: '课堂导入、活动设计和案例复用',
        material: '课堂素材、作品案例和教学环节',
      );
    }
    if (_containsAny(text, const ['AI', '产品', '工具', 'App', '应用'])) {
      return const _AiProfile(
        category: '技术',
        tags: ['AI 产品', '工具设计', '产品想法'],
        defaultTitle: 'AI 工具产品构想',
        titleSuffix: '产品方案',
        summarySubject: '一个可验证的工具型产品想法',
        focus: '用户场景、核心功能和验证路径',
        material: '用户需求、功能模块和交互参考',
      );
    }
    if (_containsAny(text, const ['论文', '文献', '研究', '美育', '学术'])) {
      return const _AiProfile(
        category: '文字',
        tags: ['论文素材', '研究思路', '学术写作'],
        defaultTitle: '研究素材整理方向',
        titleSuffix: '研究笔记',
        summarySubject: '一个可继续展开的研究记录',
        focus: '问题意识、文献线索和论证结构',
        material: '文献摘要、观点卡片和案例证据',
      );
    }
    if (_containsAny(text, const ['海报', '视觉', '图片', '设计', '素材'])) {
      return const _AiProfile(
        category: '设计',
        tags: ['视觉参考', '海报设计', '素材灵感'],
        defaultTitle: '视觉素材整理计划',
        titleSuffix: '视觉方向',
        summarySubject: '一组可继续延展的视觉参考',
        focus: '色彩、构图和可复用素材',
        material: '图片参考、版式样例和风格关键词',
      );
    }
    if (_containsAny(text, const ['生活', '记录', '日常', '习惯'])) {
      return const _AiProfile(
        category: '生活',
        tags: ['生活想法', '个人记录', '待整理'],
        defaultTitle: '生活灵感记录',
        titleSuffix: '记录',
        summarySubject: '一条值得保留的个人观察',
        focus: '触发场景、真实感受和下一步行动',
        material: '生活片段、情绪线索和行动清单',
      );
    }
    return const _AiProfile(
      category: '设计',
      tags: ['灵感', '待整理', '创意想法'],
      defaultTitle: '创意灵感整理',
      titleSuffix: '灵感整理',
      summarySubject: '一条可以继续发展的创意素材',
      focus: '核心想法、关联素材和下一步行动',
      material: '关键词、参考案例和可执行步骤',
    );
  }

  bool _containsAny(String text, List<String> keywords) {
    final lower = text.toLowerCase();
    return keywords.any((keyword) => lower.contains(keyword.toLowerCase()));
  }

  String _firstUsefulPhrase(String value) {
    final cleaned = value
        .replaceAll(RegExp(r'[\r\n，。！？、,.!?]+'), ' ')
        .split(RegExp(r'\s+'))
        .where((part) => part.trim().length >= 2)
        .join('');
    return cleaned.trim();
  }

  String _normalize(String value) {
    return value.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}

class _AiProfile {
  final String category;
  final List<String> tags;
  final String defaultTitle;
  final String titleSuffix;
  final String summarySubject;
  final String focus;
  final String material;

  const _AiProfile({
    required this.category,
    required this.tags,
    required this.defaultTitle,
    required this.titleSuffix,
    required this.summarySubject,
    required this.focus,
    required this.material,
  });
}
