import 'package:flutter/material.dart';

class Idea {
  final String id;
  final String title;
  final String description;
  final String authorName;
  final String authorAvatar;
  final String? imagePath;
  final String? coverUrl;
  final String? videoUrl;
  final List<String> tags;
  final String category;
  final int likes;
  final int favorites;
  final int comments;
  final bool isLiked;
  final bool isFavorited;
  final bool isArchived;
  final String? collectionId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastViewedAt;

  const Idea({
    required this.id,
    required this.title,
    required this.description,
    this.authorName = '我',
    this.authorAvatar = '',
    this.imagePath,
    this.coverUrl,
    this.videoUrl,
    this.tags = const [],
    this.category = '设计',
    this.likes = 0,
    this.favorites = 0,
    this.comments = 0,
    this.isLiked = false,
    this.isFavorited = false,
    this.isArchived = false,
    this.collectionId,
    required this.createdAt,
    DateTime? updatedAt,
    this.lastViewedAt,
  }) : updatedAt = updatedAt ?? createdAt;

  bool get isFavorite => isFavorited;

  Idea copyWith({
    String? id,
    String? title,
    String? description,
    String? authorName,
    String? authorAvatar,
    String? imagePath,
    bool clearImagePath = false,
    String? coverUrl,
    String? videoUrl,
    List<String>? tags,
    String? category,
    int? likes,
    int? favorites,
    int? comments,
    bool? isLiked,
    bool? isFavorited,
    bool? isArchived,
    String? collectionId,
    bool clearCollectionId = false,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastViewedAt,
    bool clearLastViewedAt = false,
  }) {
    return Idea(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      authorName: authorName ?? this.authorName,
      authorAvatar: authorAvatar ?? this.authorAvatar,
      imagePath: clearImagePath ? null : imagePath ?? this.imagePath,
      coverUrl: coverUrl ?? this.coverUrl,
      videoUrl: videoUrl ?? this.videoUrl,
      tags: tags ?? this.tags,
      category: category ?? this.category,
      likes: likes ?? this.likes,
      favorites: favorites ?? this.favorites,
      comments: comments ?? this.comments,
      isLiked: isLiked ?? this.isLiked,
      isFavorited: isFavorited ?? this.isFavorited,
      isArchived: isArchived ?? this.isArchived,
      collectionId:
          clearCollectionId ? null : collectionId ?? this.collectionId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastViewedAt:
          clearLastViewedAt ? null : lastViewedAt ?? this.lastViewedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'authorName': authorName,
      'authorAvatar': authorAvatar,
      'imagePath': imagePath,
      'coverUrl': coverUrl,
      'videoUrl': videoUrl,
      'tags': tags,
      'category': category,
      'likes': likes,
      'favorites': favorites,
      'comments': comments,
      'isLiked': isLiked,
      'isFavorited': isFavorited,
      'isArchived': isArchived,
      'collectionId': collectionId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'lastViewedAt': lastViewedAt?.toIso8601String(),
    };
  }

  factory Idea.fromJson(Map<String, dynamic> json) {
    final createdAt = _parseDate(json['createdAt']) ?? DateTime.now();
    return Idea(
      id: (json['id'] ?? DateTime.now().microsecondsSinceEpoch.toString())
          .toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      authorName: (json['authorName'] ?? '我').toString(),
      authorAvatar: (json['authorAvatar'] ?? '').toString(),
      imagePath: _nullableString(json['imagePath']),
      coverUrl: _nullableString(json['coverUrl']),
      videoUrl: _nullableString(json['videoUrl']),
      tags: _parseStringList(json['tags']),
      category: normalizeCategory((json['category'] ?? '设计').toString()),
      likes: _parseInt(json['likes']),
      favorites: _parseInt(json['favorites']),
      comments: _parseInt(json['comments']),
      isLiked: json['isLiked'] == true,
      isFavorited: json['isFavorited'] == true || json['isFavorite'] == true,
      isArchived: json['isArchived'] == true,
      collectionId: _nullableString(json['collectionId']),
      createdAt: createdAt,
      updatedAt: _parseDate(json['updatedAt']) ?? createdAt,
      lastViewedAt: _parseDate(json['lastViewedAt']),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String? _nullableString(dynamic value) {
    final text = value?.toString();
    if (text == null || text.trim().isEmpty) return null;
    return text;
  }

  static List<String> _parseStringList(dynamic value) {
    if (value is List) {
      return cleanTags(value.map((item) => item.toString()));
    }
    if (value is String) {
      return cleanTags([value]);
    }
    return const [];
  }

  static List<String> cleanTags(Iterable<String> values) {
    final seen = <String>{};
    final result = <String>[];
    for (final raw in values) {
      final parts = raw.split(RegExp(r'[\s,，、]+'));
      for (final part in parts) {
        final tag = part.trim();
        if (tag.isEmpty) continue;
        final clipped = tag.length > 16 ? tag.substring(0, 16) : tag;
        final key = clipped.toLowerCase();
        if (seen.add(key)) {
          result.add(clipped);
        }
      }
    }
    return result;
  }

  static const List<String> allCategories = [
    '设计',
    '技术',
    '文字',
    '视觉',
    '商业',
    '艺术',
    '音乐',
    '教育',
    '生活',
    '科学',
  ];

  static const List<String> defaultTags = [
    '设计参考',
    '文案灵感',
    '音乐教学',
    '论文素材',
    'AI 产品',
    '生活想法',
    '课堂案例',
    '视觉素材',
  ];

  static const Map<String, Color> categoryColors = {
    '设计': Color(0xFFFF5533),
    '技术': Color(0xFF33A0FF),
    '文字': Color(0xFFFFCC33),
    '视觉': Color(0xFF9933FF),
    '商业': Color(0xFF33CC66),
    '艺术': Color(0xFFFF66AA),
    '音乐': Color(0xFFFF8833),
    '教育': Color(0xFF33BBCC),
    '生活': Color(0xFF88CC44),
    '科学': Color(0xFF4488FF),
  };

  static String normalizeCategory(String category) {
    const legacy = {
      'Design': '设计',
      'Tech': '技术',
      'Writing': '文字',
      'Visual': '视觉',
      'Business': '商业',
      'Art': '艺术',
      'Music': '音乐',
      'Education': '教育',
      'Life': '生活',
      'Science': '科学',
    };
    return legacy[category] ?? category;
  }

  static Color colorForCategory(String category) {
    return categoryColors[category] ?? const Color(0xFFFF5533);
  }

  static final List<Idea> mockIdeas = [
    Idea(
      id: 'seed-1',
      title: 'AI 个人知识图谱构建器',
      description: '从笔记、书签和阅读记录中提取想法，再生成可以交互探索的个人知识图谱。',
      authorName: '我',
      category: '技术',
      tags: const ['AI', '知识管理', '工具'],
      likes: 342,
      favorites: 128,
      comments: 56,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    Idea(
      id: 'seed-2',
      title: '每天一句话日记',
      description: '一个每天只能写一句话的极简日记。限制字数能帮助用户留下当天最重要的记忆。',
      authorName: '我',
      category: '设计',
      tags: const ['极简', '日记', '生活'],
      likes: 567,
      favorites: 234,
      comments: 89,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Idea(
      id: 'seed-3',
      title: '颜色转声音实验',
      description: '用手机采集颜色，并把颜色转换成音符与和弦，作为音乐创作和感官辅助的实验工具。',
      authorName: '我',
      category: '艺术',
      tags: const ['音乐', '颜色', '辅助功能'],
      likes: 234,
      favorites: 98,
      comments: 45,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];
}
