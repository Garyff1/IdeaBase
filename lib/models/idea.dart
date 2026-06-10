import 'package:flutter/material.dart';

/// 创意条目数据模型
class Idea {
  final String id;
  final String title;
  final String description;
  final String authorName;
  final String authorAvatar;
  final String? coverUrl;
  final String? videoUrl;
  final List<String> tags;
  final String category;
  final int likes;
  final int favorites;
  final int comments;
  final bool isLiked;
  final bool isFavorited;
  final DateTime createdAt;

  const Idea({
    required this.id,
    required this.title,
    required this.description,
    required this.authorName,
    this.authorAvatar = '',
    this.coverUrl,
    this.videoUrl,
    this.tags = const [],
    this.category = '设计',
    this.likes = 0,
    this.favorites = 0,
    this.comments = 0,
    this.isLiked = false,
    this.isFavorited = false,
    required this.createdAt,
  });

  static final List<String> allCategories = [
    '设计', '技术', '文字', '视觉', '商业',
    '艺术', '音乐', '教育', '生活', '科技',
  ];

  static final Map<String, Color> categoryColors = {
    '设计': const Color(0xFFFF5533),
    '技术': const Color(0xFF33A0FF),
    '文字': const Color(0xFFFFCC33),
    '视觉': const Color(0xFF9933FF),
    '商业': const Color(0xFF33CC66),
    '艺术': const Color(0xFFFF66AA),
    '音乐': const Color(0xFFFF8833),
    '教育': const Color(0xFF33BBCC),
    '生活': const Color(0xFF88CC44),
    '科技': const Color(0xFF4488FF),
  };

  static Color colorForCategory(String category) {
    return categoryColors[category] ?? const Color(0xFFFF5533);
  }

  /// 模拟数据
  static List<Idea> mockIdeas = [
    Idea(
      id: '1',
      title: 'AI 驱动的个人知识图谱构建器',
      description: '一个自动从你的笔记、书签和阅读记录中提取知识点，构建可视化知识图谱的工具。利用 LLM 进行实体识别和关系抽取，支持交互式探索。',
      authorName: '林小夕',
      category: '技术',
      tags: ['AI', '知识管理', '工具'],
      likes: 342,
      favorites: 128,
      comments: 56,
      coverUrl: null,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    Idea(
      id: '2',
      title: '城市流浪猫地图',
      description: '众包模式的流浪猫位置标记与服务地图，集成投喂点标记、医疗救助对接、领养信息发布。UI 采用温暖的手绘风格。',
      authorName: '猫猫队长',
      category: '社会',
      tags: ['公益', '动物', '地图'],
      likes: 891,
      favorites: 423,
      comments: 128,
      coverUrl: null,
      createdAt: DateTime.now().subtract(const Duration(hours: 8)),
    ),
    Idea(
      id: '3',
      title: '空·白 — 极简日记本',
      description: '每天只有一句话的日记。不是让你写很多，而是逼你提炼最重要的一件事。黑白界面，每天一个卡片，一年后组成你的时间画廊。',
      authorName: '白纸',
      category: '设计',
      tags: ['极简', '日记', '生活方式'],
      likes: 567,
      favorites: 234,
      comments: 89,
      coverUrl: null,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Idea(
      id: '4',
      title: '颜色声音转换器',
      description: '用手机摄像头取色，实时转化为相应的音符和和弦。让色盲也能「听」到颜色，或者用颜色来创作音乐。',
      authorName: 'Sonify',
      category: '艺术',
      tags: ['音乐', '色彩', '辅助功能'],
      likes: 234,
      favorites: 98,
      comments: 45,
      coverUrl: null,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    Idea(
      id: '5',
      title: '旧书店漂流网络',
      description: '连接全国独立旧书店的线上平台，书可以在不同城市的书店间「漂流」。你在北京放下一本书，它可能半年后在成都被人发现。',
      authorName: '纸间行者',
      category: '商业',
      tags: ['社交', '书籍', 'O2O'],
      likes: 445,
      favorites: 312,
      comments: 67,
      coverUrl: null,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    Idea(
      id: '6',
      title: '呼吸同步计时器',
      description: '用呼吸引导来管理时间的番茄钟。专注时屏幕慢慢变为暖色，休息时变为冷色，配合呼吸动画。不用看时间，感受时间。',
      authorName: '深呼吸实验室',
      category: '生活',
      tags: ['专注', '健康', 'UX'],
      likes: 723,
      favorites: 456,
      comments: 134,
      coverUrl: null,
      createdAt: DateTime.now().subtract(const Duration(days: 4)),
    ),
  ];
}
