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
  final IdeaMood mood;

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
    this.mood = IdeaMood.coral,
  });

  static List<String> allCategories = [
    '推荐', '设计', '技术', '文字', '视觉', '商业',
    '艺术', '音乐', '教育', '生活', '科学',
  ];

  /// 分类对应的视觉关键词（用于驱动卡片渲染）
  static const Map<String, IdeaMood> categoryMoods = {
    '设计': IdeaMood.coral,
    '技术': IdeaMood.electric,
    '文字': IdeaMood.amber,
    '视觉': IdeaMood.violet,
    '商业': IdeaMood.mint,
    '艺术': IdeaMood.rose,
    '音乐': IdeaMood.sunset,
    '教育': IdeaMood.cyan,
    '生活': IdeaMood.lime,
    '科学': IdeaMood.cosmos,
  };

  static IdeaMood moodForCategory(String category) =>
      categoryMoods[category] ?? IdeaMood.coral;

  Idea copyWith({
    bool? isLiked,
    bool? isFavorited,
    int? likes,
    int? favorites,
    int? comments,
  }) {
    return Idea(
      id: id,
      title: title,
      description: description,
      authorName: authorName,
      authorAvatar: authorAvatar,
      coverUrl: coverUrl,
      videoUrl: videoUrl,
      tags: tags,
      category: category,
      likes: likes ?? this.likes,
      favorites: favorites ?? this.favorites,
      comments: comments ?? this.comments,
      isLiked: isLiked ?? this.isLiked,
      isFavorited: isFavorited ?? this.isFavorited,
      createdAt: createdAt,
      mood: mood,
    );
  }

  /// 12 条精选示例灵感，覆盖全部 10 个分类
  static List<Idea> mockIdeas = [
    Idea(
      id: '1',
      title: 'AI 驱动的个人知识图谱构建器',
      description:
          '一个自动从你的笔记、书签和阅读记录中提取知识点，构建可视化知识图谱的工具。利用 LLM 进行实体识别和关系抽取，支持交互式探索。每个节点都能展开成一篇短文，知识在指尖流动。',
      authorName: '林小夕',
      category: '技术',
      mood: IdeaMood.electric,
      tags: ['AI', '知识管理', '工具'],
      likes: 342,
      favorites: 128,
      comments: 56,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    Idea(
      id: '2',
      title: '城市流浪猫地图',
      description:
          '众包模式的流浪猫位置标记与服务地图，集成投喂点标记、医疗救助对接、领养信息发布。UI 采用温暖的手绘风格，每只猫都有自己的小档案。',
      authorName: '猫猫队长',
      category: '生活',
      mood: IdeaMood.lime,
      tags: ['公益', '动物', '地图'],
      likes: 891,
      favorites: 423,
      comments: 128,
      createdAt: DateTime.now().subtract(const Duration(hours: 8)),
    ),
    Idea(
      id: '3',
      title: '空·白 — 极简日记本',
      description:
          '每天只有一句话的日记。不是让你写很多，而是逼你提炼最重要的一件事。黑白界面，每天一个卡片，一年后组成你的时间画廊。',
      authorName: '白纸',
      category: '设计',
      mood: IdeaMood.coral,
      tags: ['极简', '日记', '生活方式'],
      likes: 567,
      favorites: 234,
      comments: 89,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Idea(
      id: '4',
      title: '颜色声音转换器',
      description:
          '用手机摄像头取色，实时转化为相应的音符和和弦。让色盲也能「听」到颜色，或者用颜色来创作音乐。一种全新的通感体验。',
      authorName: 'Sonify',
      category: '艺术',
      mood: IdeaMood.rose,
      tags: ['音乐', '色彩', '辅助功能'],
      likes: 234,
      favorites: 98,
      comments: 45,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    Idea(
      id: '5',
      title: '旧书店漂流网络',
      description:
          '连接全国独立旧书店的线上平台，书可以在不同城市的书店间「漂流」。你在北京放下一本书，它可能半年后在成都被人发现。每本书都附带一段旅行日志。',
      authorName: '纸间行者',
      category: '商业',
      mood: IdeaMood.mint,
      tags: ['社交', '书籍', 'O2O'],
      likes: 445,
      favorites: 312,
      comments: 67,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    Idea(
      id: '6',
      title: '呼吸同步计时器',
      description:
          '用呼吸引导来管理时间的番茄钟。专注时屏幕慢慢变为暖色，休息时变为冷色，配合呼吸动画。不用看时间，感受时间。',
      authorName: '深呼吸实验室',
      category: '生活',
      mood: IdeaMood.lime,
      tags: ['专注', '健康', 'UX'],
      likes: 723,
      favorites: 456,
      comments: 134,
      createdAt: DateTime.now().subtract(const Duration(days: 4)),
    ),
    Idea(
      id: '7',
      title: '城市苔藓地图',
      description:
          '邀请城市里的人记录墙角、砖缝、树皮上的苔藓。把这种「被忽视的绿」做成一张活地图，每周更新一次微缩生态影像。',
      authorName: '青苔记',
      category: '科学',
      mood: IdeaMood.cosmos,
      tags: ['自然', '城市', '观察'],
      likes: 612,
      favorites: 287,
      comments: 73,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    Idea(
      id: '8',
      title: '匿名职业反馈平台',
      description:
          '让同事之间匿名互评。每周一个问题：「这周 ta 让你最舒服 / 最不舒服的瞬间」。算法聚合成趋势图，避免人身攻击。',
      authorName: 'Mirror',
      category: '商业',
      mood: IdeaMood.mint,
      tags: ['职场', '反馈', '匿名'],
      likes: 356,
      favorites: 198,
      comments: 92,
      createdAt: DateTime.now().subtract(const Duration(days: 6)),
    ),
    Idea(
      id: '9',
      title: '五感调色盘',
      description:
          '一个能让你「调」出今天心情的小工具。温度、湿度、亮度、声音、气味各是一个滑块，最后生成一张属于今天的颜色卡。',
      authorName: '感官工作室',
      category: '视觉',
      mood: IdeaMood.violet,
      tags: ['感官', '情绪', '生成艺术'],
      likes: 1024,
      favorites: 612,
      comments: 187,
      createdAt: DateTime.now().subtract(const Duration(days: 8)),
    ),
    Idea(
      id: '10',
      title: '情绪化学实验',
      description:
          '把情绪当作化学元素来组合。愤怒 + 期待 = ？忧郁 + 好奇 = ？反应方程式会输出一段配乐和一张抽象画。',
      authorName: '炼心术士',
      category: '艺术',
      mood: IdeaMood.rose,
      tags: ['情绪', '生成艺术', '音乐'],
      likes: 879,
      favorites: 503,
      comments: 145,
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
    Idea(
      id: '11',
      title: '慢阅读社交',
      description:
          '每天只推一段 300 字的短文，所有人同时阅读 5 分钟后才能评论。让阅读重新变成一件慢下来的事。',
      authorName: '蜗牛读书会',
      category: '教育',
      mood: IdeaMood.cyan,
      tags: ['阅读', '社交', '慢生活'],
      likes: 491,
      favorites: 278,
      comments: 102,
      createdAt: DateTime.now().subtract(const Duration(days: 12)),
    ),
    Idea(
      id: '12',
      title: '月亮邮局',
      description:
          '写给未来的信。选择一个日期，那天的月相会变成你的邮票。信件在月圆之夜才会被「投递」到收件人的收件箱。',
      authorName: '夜航船',
      category: '文字',
      mood: IdeaMood.amber,
      tags: ['浪漫', '写信', '仪式感'],
      likes: 1338,
      favorites: 891,
      comments: 213,
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
    ),
  ];
}

/// 创意的"情绪色"——驱动卡片的渐变与光晕
enum IdeaMood {
  coral(Color(0xFFFF5533), Color(0xFFFF8866), '珊瑚'),
  electric(Color(0xFF33A0FF), Color(0xFF7C5CFF), '电光'),
  amber(Color(0xFFFFB627), Color(0xFFFF5533), '琥珀'),
  violet(Color(0xFF7C5CFF), Color(0xFFFF66AA), '紫罗兰'),
  mint(Color(0xFF00E5A8), Color(0xFF33A0FF), '薄荷'),
  rose(Color(0xFFFF66AA), Color(0xFFFF5533), '玫瑰'),
  sunset(Color(0xFFFF8833), Color(0xFFFFCC33), '日落'),
  cyan(Color(0xFF33BBCC), Color(0xFF00E5A8), '青空'),
  lime(Color(0xFF88CC44), Color(0xFF00E5A8), '青柠'),
  cosmos(Color(0xFF7C5CFF), Color(0xFF33A0FF), '宇宙');

  final Color start;
  final Color end;
  final String label;
  const IdeaMood(this.start, this.end, this.label);

  List<Color> get gradient => [start, end];
}
