enum AiSuggestionType {
  title,
  summary,
  tags,
  category,
  expansion,
}

class AiSuggestion {
  final AiSuggestionType type;
  final String originalText;
  final String suggestedText;
  final List<String> tags;
  final String? category;
  final DateTime createdAt;

  const AiSuggestion({
    required this.type,
    required this.originalText,
    required this.suggestedText,
    this.tags = const [],
    this.category,
    required this.createdAt,
  });

  String get title {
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

  String get applyLabel {
    switch (type) {
      case AiSuggestionType.title:
        return '替换标题';
      case AiSuggestionType.summary:
        return '追加到描述';
      case AiSuggestionType.tags:
        return '合并标签';
      case AiSuggestionType.category:
        return '替换分类';
      case AiSuggestionType.expansion:
        return '追加扩写';
    }
  }
}
