import 'package:flutter/material.dart';
import '../models/idea.dart';

/// 创意数据仓库 + 应用状态
/// 用 ChangeNotifier + Provider 管理全部状态：列表、点赞、收藏、主题、最近浏览
class IdeaRepository extends ChangeNotifier {
  List<Idea> _ideas = List.from(Idea.mockIdeas);
  final Set<String> _favoriteIds = {};
  final List<Idea> _recentViews = [];

  List<Idea> get ideas => List.unmodifiable(_ideas);
  List<Idea> get favorites =>
      _ideas.where((i) => _favoriteIds.contains(i.id)).toList();
  List<Idea> get recentViews => List.unmodifiable(_recentViews);

  /// 按分类筛选
  List<Idea> byCategory(String category) {
    if (category == '推荐') return _ideas;
    return _ideas.where((i) => i.category == category).toList();
  }

  /// 全文搜索
  List<Idea> search(String query) {
    final q = query.trim();
    if (q.isEmpty) return [];
    return _ideas.where((i) {
      return i.title.contains(q) ||
          i.description.contains(q) ||
          i.category.contains(q) ||
          i.tags.any((t) => t.contains(q)) ||
          i.authorName.contains(q);
    }).toList();
  }

  Idea? findById(String id) {
    try {
      return _ideas.firstWhere((i) => i.id == id);
    } catch (_) {
      return null;
    }
  }

  /// 切换点赞状态
  void toggleLike(String id) {
    _ideas = _ideas.map((i) {
      if (i.id != id) return i;
      final liked = !i.isLiked;
      return i.copyWith(
        isLiked: liked,
        likes: i.likes + (liked ? 1 : -1),
      );
    }).toList();
    notifyListeners();
  }

  /// 切换收藏状态
  void toggleFavorite(String id) {
    _ideas = _ideas.map((i) {
      if (i.id != id) return i;
      final fav = !i.isFavorited;
      return i.copyWith(
        isFavorited: fav,
        favorites: i.favorites + (fav ? 1 : -1),
      );
    }).toList();
    if (_favoriteIds.contains(id)) {
      _favoriteIds.remove(id);
    } else {
      _favoriteIds.add(id);
    }
    notifyListeners();
  }

  /// 记录浏览
  void recordView(Idea idea) {
    _recentViews.removeWhere((i) => i.id == idea.id);
    _recentViews.insert(0, idea);
    if (_recentViews.length > 20) {
      _recentViews.removeLast();
    }
    notifyListeners();
  }

  /// 添加新创意
  void addIdea(Idea idea) {
    _ideas.insert(0, idea);
    notifyListeners();
  }

  /// 删除创意
  void removeIdea(String id) {
    _ideas.removeWhere((i) => i.id == id);
    _favoriteIds.remove(id);
    _recentViews.removeWhere((i) => i.id == id);
    notifyListeners();
  }
}

/// 主题状态
class ThemeNotifier extends ChangeNotifier {
  bool _isDark;

  ThemeNotifier() : _isDark = true;

  bool get isDark => _isDark;
  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  void toggle() {
    _isDark = !_isDark;
    notifyListeners();
  }

  void setDark(bool value) {
    if (_isDark == value) return;
    _isDark = value;
    notifyListeners();
  }
}
