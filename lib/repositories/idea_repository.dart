import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/idea.dart';
import '../models/idea_collection.dart';

enum IdeaSortMode {
  newestCreated,
  recentlyUpdated,
  recentlyViewed,
  favoritesFirst,
}

class IdeaRepository extends ChangeNotifier {
  static const String _fileName = 'idea_base_ideas_v1.json';

  final File _storageFile;
  List<Idea> _ideas = [];
  List<IdeaCollection> _collections = [];
  bool _isLoaded = false;

  final Map<String, Idea> _ideaIndex = {};
  final Map<String, IdeaCollection> _collectionIndex = {};
  final Map<String, String> _searchBlobs = {};

  IdeaRepository({File? storageFile})
      : _storageFile =
            storageFile ?? File('${Directory.systemTemp.path}/$_fileName');

  List<Idea> get ideas => List.unmodifiable(_ideas);
  List<IdeaCollection> get collections => List.unmodifiable(_collections);
  List<Idea> get activeIdeas => _sorted(
      _ideas.where((idea) => !idea.isArchived), IdeaSortMode.newestCreated);
  List<Idea> get archivedIdeas => _sorted(
      _ideas.where((idea) => idea.isArchived), IdeaSortMode.recentlyUpdated);
  List<Idea> get favoriteIdeas => _sorted(
        _ideas.where((idea) => idea.isFavorited),
        IdeaSortMode.recentlyUpdated,
      );
  List<Idea> get recentlyViewedIdeas => _sorted(
        _ideas.where((idea) => idea.lastViewedAt != null),
        IdeaSortMode.recentlyViewed,
      );
  bool get isLoaded => _isLoaded;
  int get ideaCount => _ideas.length;
  int get activeIdeaCount => _countWhere((idea) => !idea.isArchived);
  int get favoriteIdeaCount => _countWhere((idea) => idea.isFavorited);
  int get archivedIdeaCount => _countWhere((idea) => idea.isArchived);
  int get viewedIdeaCount => _countWhere((idea) => idea.lastViewedAt != null);

  Future<void> load() async {
    try {
      if (!await _storageFile.exists()) {
        _ideas = List<Idea>.from(Idea.mockIdeas);
        await _persist();
      } else {
        final raw = await _storageFile.readAsString();
        final decoded = jsonDecode(raw);
        final ideasRaw = decoded is Map ? decoded['ideas'] : decoded;
        final collectionsRaw = decoded is Map ? decoded['collections'] : null;
        if (ideasRaw is List) {
          _ideas = ideasRaw
              .whereType<Map>()
              .map((item) => Idea.fromJson(Map<String, dynamic>.from(item)))
              .where((idea) => idea.title.trim().isNotEmpty)
              .toList();
        }
        if (collectionsRaw is List) {
          _collections = collectionsRaw
              .whereType<Map>()
              .map((item) =>
                  IdeaCollection.fromJson(Map<String, dynamic>.from(item)))
              .where((collection) => collection.name.isNotEmpty)
              .toList();
        }
      }
    } catch (_) {
      _ideas = List<Idea>.from(Idea.mockIdeas);
      await _persist();
    }

    _ideas = _sorted(_ideas, IdeaSortMode.newestCreated);
    _repairCollectionLinks();
    _sortCollections();
    _invalidateCaches();
    _isLoaded = true;
    notifyListeners();
  }

  Idea? findById(String id) => _ideaIndex[id];

  IdeaCollection? findCollectionById(String? id) {
    if (id == null) return null;
    return _collectionIndex[id];
  }

  bool containsIdea(String id) => _ideaIndex.containsKey(id);

  String collectionNameFor(Idea idea) {
    return findCollectionById(idea.collectionId)?.name ?? '未加入灵感集';
  }

  int collectionIdeaCount(String collectionId) {
    return _countWhere((idea) => idea.collectionId == collectionId);
  }

  List<Idea> byCategory(
    String category, {
    IdeaSortMode sortMode = IdeaSortMode.newestCreated,
    bool includeArchived = false,
  }) {
    return filteredIdeas(
      category: category == '推荐' ? null : category,
      sortMode: sortMode,
      includeArchived: includeArchived,
    );
  }

  List<Idea> filteredIdeas({
    String? category,
    IdeaSortMode sortMode = IdeaSortMode.newestCreated,
    bool includeArchived = false,
    bool favoritesOnly = false,
    bool archivedOnly = false,
    bool viewedOnly = false,
    String? collectionId,
    bool unassignedOnly = false,
    String? query,
  }) {
    Iterable<Idea> result = _ideas;
    if (archivedOnly) {
      result = result.where((idea) => idea.isArchived);
    } else if (!includeArchived) {
      result = result.where((idea) => !idea.isArchived);
    }
    if (favoritesOnly) {
      result = result.where((idea) => idea.isFavorited);
    }
    if (viewedOnly) {
      result = result.where((idea) => idea.lastViewedAt != null);
    }
    if (category != null && category.trim().isNotEmpty) {
      result = result.where((idea) => idea.category == category);
    }
    if (unassignedOnly) {
      result = result.where((idea) => idea.collectionId == null);
    } else if (collectionId != null) {
      result = result.where((idea) => idea.collectionId == collectionId);
    }
    final normalized = query?.trim().toLowerCase() ?? '';
    if (normalized.isNotEmpty) {
      result =
          result.where((idea) => _searchBlobFor(idea).contains(normalized));
    }
    return _sorted(result, sortMode);
  }

  List<Idea> search(String query, {bool includeArchived = false}) {
    return searchFiltered(
      query: query,
      includeArchived: includeArchived,
    );
  }

  List<Idea> searchFiltered({
    String query = '',
    bool includeArchived = false,
    String? category,
    String? collectionId,
    bool unassignedOnly = false,
  }) {
    final normalized = query.trim().toLowerCase();
    final result = _ideas.where((idea) {
      if (!includeArchived && idea.isArchived) return false;
      if (category != null &&
          category.trim().isNotEmpty &&
          idea.category != category) {
        return false;
      }
      if (unassignedOnly && idea.collectionId != null) return false;
      if (!unassignedOnly &&
          collectionId != null &&
          idea.collectionId != collectionId) {
        return false;
      }
      if (normalized.isEmpty) return true;
      return _searchBlobFor(idea).contains(normalized);
    });
    return _sorted(result, IdeaSortMode.recentlyUpdated);
  }

  String _searchBlobFor(Idea idea) {
    return _searchBlobs.putIfAbsent(idea.id, () {
      return [
        idea.title,
        idea.description,
        idea.category,
        collectionNameFor(idea),
        ...idea.tags,
      ].join(' ').toLowerCase();
    });
  }

  Future<Idea> addIdea({
    required String title,
    required String description,
    required String category,
    String? imagePath,
    List<String> tags = const [],
    String? collectionId,
  }) async {
    final now = DateTime.now();
    final idea = Idea(
      id: _uniqueIdeaId(now.microsecondsSinceEpoch.toString()),
      title: title.trim(),
      description: description.trim(),
      category: Idea.normalizeCategory(category.trim()),
      imagePath: _emptyToNull(imagePath),
      tags: Idea.cleanTags(tags),
      collectionId:
          findCollectionById(collectionId) == null ? null : collectionId,
      createdAt: now,
      updatedAt: now,
    );

    _ideas = [idea, ..._ideas];
    _touchCollections([idea.collectionId]);
    _invalidateCaches();
    await _persist();
    notifyListeners();
    return idea;
  }

  Future<void> updateIdea(Idea updated, {bool touchUpdatedAt = true}) async {
    final index = _ideas.indexWhere((idea) => idea.id == updated.id);
    if (index == -1) {
      throw StateError('Idea not found');
    }

    final previous = _ideas[index];
    final previousCollectionId = previous.collectionId;
    final next = List<Idea>.from(_ideas);
    next[index] = updated.copyWith(
      tags: Idea.cleanTags(updated.tags),
      category: Idea.normalizeCategory(updated.category),
      collectionId: findCollectionById(updated.collectionId) == null
          ? null
          : updated.collectionId,
      updatedAt: touchUpdatedAt ? DateTime.now() : updated.updatedAt,
    );
    _ideas = next[index].createdAt == previous.createdAt
        ? next
        : _sorted(next, IdeaSortMode.newestCreated);
    _touchCollections([previousCollectionId, next[index].collectionId]);
    _invalidateCaches();
    await _persist();
    notifyListeners();
  }

  Future<void> deleteIdea(String id) async {
    final next = _ideas.where((idea) => idea.id != id).toList();
    if (next.length == _ideas.length) {
      throw StateError('Idea not found');
    }

    _ideas = next;
    _invalidateCaches();
    await _persist();
    notifyListeners();
  }

  Future<void> clearAll() async {
    _ideas = [];
    _collections = [];
    _invalidateCaches();
    await _persist();
    notifyListeners();
  }

  Future<int> importIdeas(List<Idea> imported, {bool replace = false}) async {
    final existingIds = _ideas.map((idea) => idea.id).toSet();
    final now = DateTime.now();
    var added = 0;
    final next = replace ? <Idea>[] : List<Idea>.from(_ideas);
    final ids = replace ? <String>{} : existingIds;

    for (final idea in imported) {
      if (idea.title.trim().isEmpty) continue;
      var id = idea.id.trim().isEmpty
          ? now.microsecondsSinceEpoch.toString()
          : idea.id;
      if (ids.contains(id)) {
        id = '${DateTime.now().microsecondsSinceEpoch}-$added';
      }
      ids.add(id);
      next.add(
        idea.copyWith(
          id: id,
          category: Idea.normalizeCategory(idea.category),
          tags: Idea.cleanTags(idea.tags),
        ),
      );
      added++;
    }

    _ideas = _sorted(next, IdeaSortMode.newestCreated);
    _invalidateCaches();
    await _persist();
    notifyListeners();
    return added;
  }

  Future<IdeaCollection> addCollection({
    required String name,
    String description = '',
    int? colorKey,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) throw ArgumentError('Collection name is required');
    final now = DateTime.now();
    final collection = IdeaCollection(
      id: 'collection-${now.microsecondsSinceEpoch}',
      name: cleanName,
      description: description.trim(),
      colorKey: colorKey ?? _collections.length % 6,
      createdAt: now,
      updatedAt: now,
      sortOrder: _collections.length,
    );
    _collections = [..._collections, collection];
    _sortCollections();
    _invalidateCaches();
    await _persist();
    notifyListeners();
    return collection;
  }

  Future<void> updateCollection(IdeaCollection updated) async {
    final index =
        _collections.indexWhere((collection) => collection.id == updated.id);
    if (index == -1) throw StateError('Collection not found');
    if (updated.name.trim().isEmpty) {
      throw ArgumentError('Collection name is required');
    }
    final next = List<IdeaCollection>.from(_collections);
    next[index] = updated.copyWith(
      name: updated.name.trim(),
      description: updated.description.trim(),
      updatedAt: DateTime.now(),
    );
    _collections = next;
    _sortCollections();
    _invalidateCaches();
    await _persist();
    notifyListeners();
  }

  Future<void> deleteCollection(String id) async {
    if (findCollectionById(id) == null) {
      throw StateError('Collection not found');
    }
    _collections =
        _collections.where((collection) => collection.id != id).toList();
    _ideas = _ideas
        .map((idea) => idea.collectionId == id
            ? idea.copyWith(clearCollectionId: true, updatedAt: DateTime.now())
            : idea)
        .toList();
    _invalidateCaches();
    await _persist();
    notifyListeners();
  }

  Future<void> moveIdeasToCollection(
    Iterable<String> ids,
    String? collectionId,
  ) async {
    final target =
        findCollectionById(collectionId) == null ? null : collectionId;
    final selected = ids.toSet();
    final now = DateTime.now();
    _ideas = _ideas.map((idea) {
      if (!selected.contains(idea.id)) return idea;
      return idea.copyWith(
        collectionId: target,
        clearCollectionId: target == null,
        updatedAt: now,
      );
    }).toList();
    _touchCollections([target]);
    _invalidateCaches();
    await _persist();
    notifyListeners();
  }

  Future<void> setArchivedForIdeas(
    Iterable<String> ids,
    bool archived,
  ) async {
    final selected = ids.toSet();
    final now = DateTime.now();
    _ideas = _ideas
        .map((idea) => selected.contains(idea.id)
            ? idea.copyWith(isArchived: archived, updatedAt: now)
            : idea)
        .toList();
    _invalidateCaches();
    await _persist();
    notifyListeners();
  }

  Future<void> setFavoriteForIdeas(
    Iterable<String> ids,
    bool favorite,
  ) async {
    final selected = ids.toSet();
    final now = DateTime.now();
    _ideas = _ideas.map((idea) {
      if (!selected.contains(idea.id)) return idea;
      return idea.copyWith(
        isFavorited: favorite,
        favorites: favorite
            ? (idea.isFavorited ? idea.favorites : idea.favorites + 1)
            : (idea.isFavorited
                ? (idea.favorites - 1).clamp(0, 1 << 31)
                : idea.favorites),
        updatedAt: now,
      );
    }).toList();
    _invalidateCaches();
    await _persist();
    notifyListeners();
  }

  Future<void> deleteIdeas(Iterable<String> ids) async {
    final selected = ids.toSet();
    _ideas = _ideas.where((idea) => !selected.contains(idea.id)).toList();
    _invalidateCaches();
    await _persist();
    notifyListeners();
  }

  Future<({int ideas, int collections})> importLibrary({
    required List<Idea> ideas,
    required List<IdeaCollection> collections,
    bool replace = false,
  }) async {
    final collectionIds = replace
        ? <String>{}
        : _collections.map((collection) => collection.id).toSet();
    final collectionMap = <String, String?>{};
    final nextCollections =
        replace ? <IdeaCollection>[] : List<IdeaCollection>.from(_collections);

    var importedCollections = 0;
    for (var index = 0; index < collections.length; index++) {
      final collection = collections[index];
      if (collection.name.trim().isEmpty) continue;
      var id = collection.id;
      if (id.trim().isEmpty || collectionIds.contains(id)) {
        id = 'collection-${DateTime.now().microsecondsSinceEpoch}-$index';
      }
      collectionIds.add(id);
      collectionMap[collection.id] = id;
      nextCollections.add(collection.copyWith(id: id));
      importedCollections++;
    }

    _collections = nextCollections;
    final remappedIdeas = ideas.map((idea) {
      final mapped = collectionMap[idea.collectionId];
      final target = mapped ?? idea.collectionId;
      return idea.copyWith(
        collectionId: target,
        clearCollectionId: target == null || !collectionIds.contains(target),
      );
    }).toList();
    final importedIdeas = await importIdeas(remappedIdeas, replace: replace);
    _sortCollections();
    _invalidateCaches();
    await _persist();
    notifyListeners();
    return (ideas: importedIdeas, collections: importedCollections);
  }

  Future<void> toggleFavorite(String id) async {
    final idea = findById(id);
    if (idea == null) {
      throw StateError('Idea not found');
    }

    await updateIdea(
      idea.copyWith(
        isFavorited: !idea.isFavorited,
        favorites: idea.isFavorited
            ? (idea.favorites - 1).clamp(0, 1 << 31)
            : idea.favorites + 1,
      ),
    );
  }

  Future<void> toggleArchive(String id) async {
    final idea = findById(id);
    if (idea == null) {
      throw StateError('Idea not found');
    }

    await updateIdea(idea.copyWith(isArchived: !idea.isArchived));
  }

  Future<void> recordViewed(String id) async {
    final idea = findById(id);
    if (idea == null) return;

    final previous = idea.lastViewedAt;
    final now = DateTime.now();
    if (previous != null &&
        now.difference(previous) < const Duration(minutes: 10)) {
      return;
    }

    await updateIdea(
      idea.copyWith(lastViewedAt: now),
      touchUpdatedAt: false,
    );
  }

  List<Idea> _sorted(Iterable<Idea> source, IdeaSortMode sortMode) {
    final result = source.toList();
    result.sort((a, b) {
      switch (sortMode) {
        case IdeaSortMode.newestCreated:
          return b.createdAt.compareTo(a.createdAt);
        case IdeaSortMode.recentlyUpdated:
          return b.updatedAt.compareTo(a.updatedAt);
        case IdeaSortMode.recentlyViewed:
          final aViewed = a.lastViewedAt;
          final bViewed = b.lastViewedAt;
          if (aViewed == null && bViewed == null) {
            return b.updatedAt.compareTo(a.updatedAt);
          }
          if (aViewed == null) return 1;
          if (bViewed == null) return -1;
          return bViewed.compareTo(aViewed);
        case IdeaSortMode.favoritesFirst:
          if (a.isFavorited != b.isFavorited) {
            return a.isFavorited ? -1 : 1;
          }
          return b.updatedAt.compareTo(a.updatedAt);
      }
    });
    return result;
  }

  int _countWhere(bool Function(Idea idea) test) {
    var count = 0;
    for (final idea in _ideas) {
      if (test(idea)) count++;
    }
    return count;
  }

  Future<void> _persist() async {
    await _storageFile.parent.create(recursive: true);
    final encoded = jsonEncode({
      'version': 2,
      'collections':
          _collections.map((collection) => collection.toJson()).toList(),
      'ideas': _ideas.map((idea) => idea.toJson()).toList(),
    });
    await _storageFile.writeAsString(encoded, flush: true);
  }

  void _invalidateCaches() {
    _ideaIndex
      ..clear()
      ..addEntries(_ideas.map((idea) => MapEntry(idea.id, idea)));
    _collectionIndex
      ..clear()
      ..addEntries(_collections
          .map((collection) => MapEntry(collection.id, collection)));
    _searchBlobs.clear();
  }

  void _repairCollectionLinks() {
    final ids = _collections.map((collection) => collection.id).toSet();
    _ideas = _ideas
        .map((idea) =>
            idea.collectionId != null && !ids.contains(idea.collectionId)
                ? idea.copyWith(clearCollectionId: true)
                : idea)
        .toList();
  }

  void _sortCollections() {
    _collections.sort((a, b) {
      final order = a.sortOrder.compareTo(b.sortOrder);
      return order != 0 ? order : b.updatedAt.compareTo(a.updatedAt);
    });
  }

  void _touchCollections(Iterable<String?> ids) {
    final targets = ids.whereType<String>().toSet();
    if (targets.isEmpty) return;
    final now = DateTime.now();
    _collections = _collections
        .map((collection) => targets.contains(collection.id)
            ? collection.copyWith(updatedAt: now)
            : collection)
        .toList();
    _sortCollections();
  }

  static String? _emptyToNull(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }

  String _uniqueIdeaId(String base) {
    final existing = _ideas.map((idea) => idea.id).toSet();
    if (!existing.contains(base)) return base;
    var index = 1;
    var candidate = '$base-$index';
    while (existing.contains(candidate)) {
      index++;
      candidate = '$base-$index';
    }
    return candidate;
  }
}
