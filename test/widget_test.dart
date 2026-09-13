import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idea_base/models/ai_suggestion.dart';
import 'package:idea_base/models/idea.dart';
import 'package:idea_base/models/idea_collection.dart';
import 'package:idea_base/repositories/app_settings_repository.dart';
import 'package:idea_base/repositories/idea_repository.dart';
import 'package:idea_base/services/ai_assistant_service.dart';
import 'package:idea_base/services/backup_service.dart';
import 'package:idea_base/services/image_storage_service.dart';
import 'package:idea_base/widgets/local_idea_image.dart';

void main() {
  test('AiAssistantService asks for more content when input is empty',
      () async {
    const service = AiAssistantService();

    expect(
      () => service.generateSuggestion(
        type: AiSuggestionType.title,
        title: '',
        description: '',
        category: '设计',
      ),
      throwsFormatException,
    );
  });

  test('AiAssistantService recommends education category and tags', () async {
    const service = AiAssistantService();

    final suggestion = await service.generateSuggestion(
      type: AiSuggestionType.tags,
      title: '音乐老师素材库',
      description: '收集课堂导入、音乐鉴赏、课堂活动和图片素材。',
      category: '设计',
      tags: const ['课堂素材'],
    );

    expect(suggestion.category, '教育');
    expect(suggestion.tags, containsAll(['课堂素材', '音乐教学', '课程设计']));
    expect(
      suggestion.tags.where((tag) => tag == '课堂素材'),
      hasLength(1),
    );
  });

  test('AiAssistantService recognizes product and research ideas', () async {
    const service = AiAssistantService();

    final product = await service.generateSuggestion(
      type: AiSuggestionType.category,
      title: 'AI App 工具',
      description: '一个帮助整理灵感的产品原型。',
      category: '设计',
    );
    final research = await service.generateSuggestion(
      type: AiSuggestionType.category,
      title: '美育论文资料',
      description: '整理文献、研究问题和学术写作素材。',
      category: '生活',
    );

    expect(product.suggestedText, '技术');
    expect(research.suggestedText, '文字');
  });

  test('AiAssistantService creates expansion text from local rules', () async {
    const service = AiAssistantService();

    final suggestion = await service.generateSuggestion(
      type: AiSuggestionType.expansion,
      title: '海报素材库',
      description: '整理视觉参考和图片素材。',
      category: '设计',
    );

    expect(suggestion.suggestedText, contains('海报素材库'));
    expect(suggestion.suggestedText, contains('继续拆成三个方向'));
    expect(suggestion.category, '设计');
  });

  test('AI suggestions applied through repository update updatedAt', () async {
    final file = File('${Directory.systemTemp.path}/idea_base_ai_apply.json');
    if (await file.exists()) await file.delete();
    final repository = IdeaRepository(storageFile: file);
    await repository.load();
    await repository.clearAll();
    final idea = await repository.addIdea(
      title: '旧标题',
      description: '一个 AI 产品工具想法',
      category: '设计',
      tags: const ['AI 产品'],
    );
    final before = repository.findById(idea.id)!.updatedAt;
    await Future<void>.delayed(const Duration(milliseconds: 2));

    final suggestion = await const AiAssistantService().generateSuggestion(
      type: AiSuggestionType.title,
      title: idea.title,
      description: idea.description,
      category: idea.category,
      tags: idea.tags,
    );
    await repository.updateIdea(
      repository.findById(idea.id)!.copyWith(title: suggestion.suggestedText),
    );

    final updated = repository.findById(idea.id)!;
    expect(updated.title, suggestion.suggestedText);
    expect(updated.updatedAt.isAfter(before), isTrue);
  });

  test('cleanTags removes blanks, splits separators, deduplicates, and clips',
      () {
    final tags = Idea.cleanTags([
      ' 设计参考,设计参考  文案灵感',
      'AI 产品，AI 产品、${'超长标签' * 5}',
      '',
      '   ',
    ]);

    expect(tags.take(3), ['设计参考', '文案灵感', 'AI']);
    expect(tags, contains('产品'));
    expect(tags.where((tag) => tag == '设计参考').length, 1);
    expect(tags.last.length, lessThanOrEqualTo(16));
  });

  test('IdeaRepository saves, searches, updates, and deletes local ideas',
      () async {
    final file =
        File('${Directory.systemTemp.path}/idea_base_repository_test.json');
    if (await file.exists()) {
      await file.delete();
    }

    final repository = IdeaRepository(storageFile: file);
    await repository.load();

    final idea = await repository.addIdea(
      title: 'Test local idea',
      description: 'A durable searchable description',
      category: 'Tech',
      tags: const ['local, json', 'json', ''],
    );

    expect(repository.search('durable'), contains(idea));
    expect(repository.search('json'), contains(idea));
    expect(repository.findById(idea.id)?.category, '技术');
    expect(repository.findById(idea.id)?.tags, ['local', 'json']);

    await repository.toggleFavorite(idea.id);
    expect(repository.findById(idea.id)?.isFavorited, isTrue);
    expect(repository.favoriteIdeas.map((item) => item.id), contains(idea.id));

    await repository.recordViewed(idea.id);
    expect(repository.findById(idea.id)?.lastViewedAt, isNotNull);
    expect(repository.recentlyViewedIdeas.map((item) => item.id),
        contains(idea.id));

    await repository.toggleArchive(idea.id);
    expect(repository.findById(idea.id)?.isArchived, isTrue);
    expect(repository.activeIdeas.map((item) => item.id),
        isNot(contains(idea.id)));
    expect(repository.archivedIdeas.map((item) => item.id), contains(idea.id));
    expect(repository.favoriteIdeas.map((item) => item.id), contains(idea.id));
    expect(repository.recentlyViewedIdeas.map((item) => item.id),
        contains(idea.id));
    expect(repository.search('durable'), isNot(contains(idea)));
    expect(
      repository
          .search('durable', includeArchived: true)
          .map((item) => item.id),
      contains(idea.id),
    );

    await repository.deleteIdea(idea.id);
    expect(repository.findById(idea.id), isNull);
    expect(repository.favoriteIdeas.map((item) => item.id),
        isNot(contains(idea.id)));
    expect(repository.archivedIdeas.map((item) => item.id),
        isNot(contains(idea.id)));
    expect(repository.recentlyViewedIdeas.map((item) => item.id),
        isNot(contains(idea.id)));
  });

  test('Idea model remains compatible with older local json', () {
    final idea = Idea.fromJson({
      'id': 'old-1',
      'title': 'Old idea',
      'description': 'Legacy data',
      'tags': 'legacy, local local',
      'createdAt': DateTime(2024).toIso8601String(),
      'updatedAt': 'not-a-date',
      'lastViewedAt': 'bad-date',
    });

    expect(idea.tags, ['legacy', 'local']);
    expect(idea.isArchived, isFalse);
    expect(idea.lastViewedAt, isNull);
    expect(idea.updatedAt, idea.createdAt);
    expect(idea.collectionId, isNull);
  });

  test('Repository sorting and filters stay consistent', () async {
    final file = File(
        '${Directory.systemTemp.path}/idea_base_repository_sort_test.json');
    if (await file.exists()) {
      await file.delete();
    }

    final repository = IdeaRepository(storageFile: file);
    await repository.load();
    for (final idea in repository.ideas.map((item) => item.id).toList()) {
      await repository.deleteIdea(idea);
    }

    final first = await repository.addIdea(
      title: 'First',
      description: 'Alpha',
      category: '设计',
      tags: const ['alpha'],
    );
    await Future<void>.delayed(const Duration(milliseconds: 2));
    final second = await repository.addIdea(
      title: 'Second',
      description: 'Beta',
      category: '技术',
      tags: const ['beta'],
    );

    await repository.toggleFavorite(first.id);
    await repository.recordViewed(first.id);
    await Future<void>.delayed(const Duration(milliseconds: 2));
    await repository.recordViewed(second.id);
    await repository.toggleArchive(second.id);

    expect(repository.filteredIdeas().map((item) => item.id), [first.id]);
    expect(
      repository.filteredIdeas(includeArchived: true).map((item) => item.id),
      containsAll([first.id, second.id]),
    );
    expect(
      repository
          .filteredIdeas(
              sortMode: IdeaSortMode.recentlyViewed, includeArchived: true)
          .first
          .id,
      second.id,
    );
    expect(
      repository
          .filteredIdeas(
              sortMode: IdeaSortMode.favoritesFirst, includeArchived: true)
          .first
          .id,
      first.id,
    );
    expect(repository.byCategory('技术'), isEmpty);
    expect(
        repository.byCategory('技术', includeArchived: true).first.id, second.id);
  });

  test('Settings persist default values and user changes', () async {
    final file =
        File('${Directory.systemTemp.path}/idea_base_settings_test.json');
    if (await file.exists()) {
      await file.delete();
    }

    final settings = AppSettingsRepository(storageFile: file);
    await settings.load();
    expect(settings.dynamicBackgroundEnabled, isTrue);
    expect(settings.defaultSortMode, IdeaSortMode.newestCreated);
    expect(settings.searchIncludeArchivedByDefault, isFalse);
    expect(settings.defaultViewMode, IdeaViewMode.waterfall);

    await settings.setDynamicBackgroundEnabled(false);
    await settings.setDefaultSortMode(IdeaSortMode.favoritesFirst);
    await settings.setSearchIncludeArchivedByDefault(true);
    await settings.setDefaultViewMode(IdeaViewMode.compact);

    final reloaded = AppSettingsRepository(storageFile: file);
    await reloaded.load();
    expect(reloaded.dynamicBackgroundEnabled, isFalse);
    expect(reloaded.defaultSortMode, IdeaSortMode.favoritesFirst);
    expect(reloaded.searchIncludeArchivedByDefault, isTrue);
    expect(reloaded.defaultViewMode, IdeaViewMode.compact);
  });

  test('Backup JSON exports and imports IdeaBase data safely', () async {
    final repoFile =
        File('${Directory.systemTemp.path}/idea_base_backup_repo_test.json');
    final settingsFile = File(
        '${Directory.systemTemp.path}/idea_base_backup_settings_test.json');
    for (final file in [repoFile, settingsFile]) {
      if (await file.exists()) {
        await file.delete();
      }
    }

    final repository = IdeaRepository(storageFile: repoFile);
    await repository.load();
    await repository.clearAll();
    final idea = await repository.addIdea(
      title: 'Backup idea',
      description: 'Export and import',
      category: '设计',
      tags: const ['备份'],
    );
    await repository.toggleFavorite(idea.id);

    final settings = AppSettingsRepository(storageFile: settingsFile);
    await settings.load();
    await settings.setSearchIncludeArchivedByDefault(true);

    final service = BackupService();
    final payload = service.createBackupPayload(
      repository,
      settings,
      exportedAt: DateTime(2026, 1, 2, 3, 4),
    );
    expect(payload['app'], 'IdeaBase');
    expect(payload['version'], '1.7');
    expect(payload['collections'], isA<List>());
    expect(payload['ideas'], isA<List>());
    expect((payload['ideas'] as List).length, 1);

    final imported =
        service.readIdeasFromString(const JsonEncoder().convert(payload));
    expect(imported.single.title, 'Backup idea');
    expect(imported.single.tags, ['备份']);
    expect(
      () => service.readIdeasFromString('{"bad": true}'),
      throwsFormatException,
    );
    expect(
      () => service.readIdeasFromString(''),
      throwsFormatException,
    );

    final legacyArray = const JsonEncoder().convert([
      {
        'id': 'legacy-1',
        'title': 'Legacy backup',
        'description': 'Old array format',
        'tags': null,
        'createdAt': 'bad-date',
      }
    ]);
    final legacyIdeas = service.readIdeasFromString(legacyArray);
    expect(legacyIdeas.single.title, 'Legacy backup');
    expect(legacyIdeas.single.tags, isEmpty);
  });

  test('Backup JSON supports empty exports', () async {
    final repoFile =
        File('${Directory.systemTemp.path}/idea_base_empty_backup_repo.json');
    final settingsFile = File(
        '${Directory.systemTemp.path}/idea_base_empty_backup_settings.json');
    for (final file in [repoFile, settingsFile]) {
      if (await file.exists()) {
        await file.delete();
      }
    }

    final repository = IdeaRepository(storageFile: repoFile);
    await repository.load();
    await repository.clearAll();
    final settings = AppSettingsRepository(storageFile: settingsFile);
    await settings.load();

    final payload = BackupService().createBackupPayload(repository, settings);
    expect(payload['ideas'], isA<List>());
    expect(payload['ideas'], isEmpty);
    expect(payload['settings'], isA<Map>());
  });

  test('Import handles id conflicts and clearAll removes every view', () async {
    final file = File(
        '${Directory.systemTemp.path}/idea_base_import_conflict_test.json');
    if (await file.exists()) {
      await file.delete();
    }

    final repository = IdeaRepository(storageFile: file);
    await repository.load();
    await repository.clearAll();
    final original = await repository.addIdea(
      title: 'Original',
      description: 'Before import',
      category: '设计',
      tags: const ['原始'],
    );
    await repository.toggleFavorite(original.id);
    await repository.recordViewed(original.id);

    final count = await repository.importIdeas([
      original.copyWith(title: 'Imported copy'),
    ]);

    expect(count, 1);
    expect(repository.ideas.length, 2);
    expect(repository.ideas.map((idea) => idea.id).toSet().length, 2);

    await repository.clearAll();
    expect(repository.ideas, isEmpty);
    expect(repository.favoriteIdeas, isEmpty);
    expect(repository.archivedIdeas, isEmpty);
    expect(repository.recentlyViewedIdeas, isEmpty);
  });

  test('Replace import removes old data and restores backup only', () async {
    final file =
        File('${Directory.systemTemp.path}/idea_base_replace_import_test.json');
    if (await file.exists()) {
      await file.delete();
    }

    final repository = IdeaRepository(storageFile: file);
    await repository.load();
    await repository.clearAll();
    final old = await repository.addIdea(
      title: 'Old',
      description: 'Will be replaced',
      category: '设计',
    );
    final backup = Idea(
      id: 'backup-only',
      title: 'Backup only',
      description: 'Restored',
      category: '技术',
      createdAt: DateTime(2026, 1, 1),
    );

    final count = await repository.importIdeas([backup], replace: true);
    expect(count, 1);
    expect(repository.findById(old.id), isNull);
    expect(repository.ideas.single.id, 'backup-only');
    expect(repository.ideas.single.title, 'Backup only');
  });

  test('Settings tolerate malformed local values', () async {
    final file =
        File('${Directory.systemTemp.path}/idea_base_bad_settings_test.json');
    if (await file.exists()) {
      await file.delete();
    }
    await file.writeAsString(const JsonEncoder().convert({
      'dynamicBackgroundEnabled': 'no',
      'defaultSortMode': 'not-real',
      'searchIncludeArchivedByDefault': 'yes',
    }));

    final settings = AppSettingsRepository(storageFile: file);
    await settings.load();
    expect(settings.dynamicBackgroundEnabled, isTrue);
    expect(settings.defaultSortMode, IdeaSortMode.newestCreated);
    expect(settings.searchIncludeArchivedByDefault, isFalse);
    expect(settings.defaultViewMode, IdeaViewMode.waterfall);
  });

  test('Collections support move, filter, and safe deletion', () async {
    final file =
        File('${Directory.systemTemp.path}/idea_base_collection_test.json');
    if (await file.exists()) await file.delete();
    final repository = IdeaRepository(storageFile: file);
    await repository.load();
    await repository.clearAll();

    final collection = await repository.addCollection(
      name: '论文素材',
      description: '研究资料',
    );
    final first = await repository.addIdea(
      title: 'Paper',
      description: 'Collection item',
      category: '教育',
      collectionId: collection.id,
    );
    final second = await repository.addIdea(
      title: 'Loose',
      description: 'Unassigned item',
      category: '生活',
    );

    expect(
      repository.filteredIdeas(collectionId: collection.id).single.id,
      first.id,
    );
    expect(repository.filteredIdeas(unassignedOnly: true).single.id, second.id);

    await repository.moveIdeasToCollection([second.id], collection.id);
    expect(repository.findById(second.id)?.collectionId, collection.id);
    expect(repository.collectionIdeaCount(collection.id), 2);

    await repository.updateCollection(
      collection.copyWith(name: '论文研究', description: '新描述'),
    );
    expect(repository.findCollectionById(collection.id)?.name, '论文研究');
    expect(repository.search('论文研究').length, 2);

    await repository.deleteCollection(collection.id);
    expect(repository.collections, isEmpty);
    expect(repository.findById(first.id)?.collectionId, isNull);
    expect(repository.findById(second.id)?.collectionId, isNull);
    expect(repository.ideas.length, 2);
  });

  test('Collection, category, and sort filters combine correctly', () async {
    final file = File(
        '${Directory.systemTemp.path}/idea_base_combined_filter_test.json');
    if (await file.exists()) await file.delete();
    final repository = IdeaRepository(storageFile: file);
    await repository.load();
    await repository.clearAll();
    final collection = await repository.addCollection(name: '设计参考');
    final favorite = await repository.addIdea(
      title: 'Favorite design',
      description: 'First',
      category: '设计',
      collectionId: collection.id,
    );
    await repository.addIdea(
      title: 'Technical note',
      description: 'Second',
      category: '技术',
      collectionId: collection.id,
    );
    await repository.addIdea(
      title: 'Loose design',
      description: 'Third',
      category: '设计',
    );
    await repository.toggleFavorite(favorite.id);

    final result = repository.filteredIdeas(
      category: '设计',
      collectionId: collection.id,
      sortMode: IdeaSortMode.favoritesFirst,
    );
    expect(result.map((idea) => idea.id), [favorite.id]);
  });

  test('Batch operations archive, favorite, move, and delete ideas', () async {
    final file = File('${Directory.systemTemp.path}/idea_base_batch_test.json');
    if (await file.exists()) await file.delete();
    final repository = IdeaRepository(storageFile: file);
    await repository.load();
    await repository.clearAll();
    final collection = await repository.addCollection(name: 'App 开发');
    final first = await repository.addIdea(
      title: 'One',
      description: 'First',
      category: '技术',
    );
    final second = await repository.addIdea(
      title: 'Two',
      description: 'Second',
      category: '技术',
    );
    final ids = [first.id, second.id];

    await repository.setArchivedForIdeas(ids, true);
    expect(repository.archivedIdeas.length, 2);
    await repository.setFavoriteForIdeas(ids, true);
    expect(repository.favoriteIdeas.length, 2);
    await repository.moveIdeasToCollection(ids, collection.id);
    expect(repository.collectionIdeaCount(collection.id), 2);
    await repository.deleteIdeas(ids);
    expect(repository.ideas, isEmpty);
  });

  test('V1.6 backup remaps conflicting collection ids', () async {
    final repoFile =
        File('${Directory.systemTemp.path}/idea_base_collection_import.json');
    final settingsFile =
        File('${Directory.systemTemp.path}/idea_base_collection_settings.json');
    for (final file in [repoFile, settingsFile]) {
      if (await file.exists()) await file.delete();
    }
    final repository = IdeaRepository(storageFile: repoFile);
    await repository.load();
    await repository.clearAll();
    final existing = await repository.addCollection(name: '现有集合');
    final importedCollection = IdeaCollection(
      id: existing.id,
      name: '导入集合',
      createdAt: DateTime(2026),
    );
    final importedIdea = Idea(
      id: 'imported-idea',
      title: 'Imported',
      description: 'With collection',
      category: '设计',
      collectionId: existing.id,
      createdAt: DateTime(2026),
    );

    final result = await repository.importLibrary(
      ideas: [importedIdea],
      collections: [importedCollection],
    );
    expect(result.ideas, 1);
    expect(repository.collections.length, 2);
    final restored = repository.findById('imported-idea')!;
    expect(restored.collectionId, isNot(existing.id));
    expect(repository.findCollectionById(restored.collectionId)?.name, '导入集合');

    final settings = AppSettingsRepository(storageFile: settingsFile);
    await settings.load();
    final payload = BackupService().createBackupPayload(repository, settings);
    expect((payload['collections'] as List).length, 2);
    final bundle = BackupService()
        .readBackupFromString(const JsonEncoder().convert(payload));
    expect(bundle.collections.length, 2);
    expect(bundle.ideas.single.collectionId, restored.collectionId);
  });

  test('Invalid collection links and malformed collection storage are safe',
      () async {
    final file =
        File('${Directory.systemTemp.path}/idea_base_bad_collections.json');
    if (await file.exists()) await file.delete();
    await file.writeAsString(const JsonEncoder().convert({
      'collections': 'invalid',
      'ideas': [
        {
          'id': 'orphan',
          'title': 'Orphan idea',
          'description': 'Missing collection',
          'category': '设计',
          'collectionId': 'missing',
          'createdAt': '2026-01-01T00:00:00.000',
        }
      ],
    }));

    final repository = IdeaRepository(storageFile: file);
    await repository.load();
    expect(repository.collections, isEmpty);
    expect(repository.findById('orphan')?.collectionId, isNull);
    expect(repository.filteredIdeas().single.title, 'Orphan idea');
  });

  test('Replace restore restores collections, ideas, and view settings',
      () async {
    final repoFile =
        File('${Directory.systemTemp.path}/idea_base_replace_library.json');
    final settingsFile =
        File('${Directory.systemTemp.path}/idea_base_replace_view.json');
    for (final file in [repoFile, settingsFile]) {
      if (await file.exists()) await file.delete();
    }
    final repository = IdeaRepository(storageFile: repoFile);
    await repository.load();
    await repository.clearAll();
    await repository.addCollection(name: 'Old collection');
    await repository.addIdea(
      title: 'Old idea',
      description: 'Replace me',
      category: '设计',
    );

    final restoredCollection = IdeaCollection(
      id: 'restored-collection',
      name: 'Restored collection',
      createdAt: DateTime(2026),
    );
    final restoredIdea = Idea(
      id: 'restored-idea',
      title: 'Restored idea',
      description: 'From backup',
      category: '技术',
      collectionId: restoredCollection.id,
      createdAt: DateTime(2026),
    );
    await repository.importLibrary(
      ideas: [restoredIdea],
      collections: [restoredCollection],
      replace: true,
    );
    expect(repository.collections.single.name, 'Restored collection');
    expect(repository.ideas.single.collectionId, restoredCollection.id);

    final settings = AppSettingsRepository(storageFile: settingsFile);
    await settings.load();
    await settings.importJson({
      'defaultViewMode': 'compact',
      'defaultSortMode': 'recentlyUpdated',
      'dynamicBackgroundEnabled': false,
      'searchIncludeArchivedByDefault': true,
    });
    expect(settings.defaultViewMode, IdeaViewMode.compact);
    expect(settings.defaultSortMode, IdeaSortMode.recentlyUpdated);
    expect(settings.dynamicBackgroundEnabled, isFalse);
    expect(settings.searchIncludeArchivedByDefault, isTrue);
  });

  test('Full backup exports and restores readable images', () async {
    final root =
        await Directory.systemTemp.createTemp('idea_base_full_backup_test_');
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });
    final image = File('${root.path}/sample image.png');
    final imageBytes = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAusB9Y9Zt9sAAAAASUVORK5CYII=',
    );
    await image.writeAsBytes(imageBytes);

    final repository =
        IdeaRepository(storageFile: File('${root.path}/ideas.json'));
    await repository.load();
    await repository.clearAll();
    final collection = await repository.addCollection(name: '图片集合');
    final idea = await repository.addIdea(
      title: 'Picture idea',
      description: 'Contains image',
      category: '视觉',
      collectionId: collection.id,
      imagePath: image.path,
    );
    final settings = AppSettingsRepository(
      storageFile: File('${root.path}/settings.json'),
    );
    await settings.load();

    final service = BackupService();
    final result = await service.exportFullBackup(
      repository,
      settings,
      outputDirectory: root,
    );
    expect(result.includedImages, 1);
    expect(result.missingImages, 0);

    final archive = ZipDecoder().decodeBytes(await result.file.readAsBytes());
    expect(archive.find('backup.json'), isNotNull);
    expect(
      archive.files.any((file) => file.name.startsWith('images/')),
      isTrue,
    );

    final restoredDir = Directory('${root.path}/restored');
    final restored = await service.readBackupFromFile(
      result.file,
      imageDirectory: restoredDir,
    );
    expect(restored.backupType, 'full');
    expect(restored.restoredImages, 1);
    expect(restored.missingImages, 0);
    final restoredIdea =
        restored.ideas.firstWhere((item) => item.id == idea.id);
    expect(restoredIdea.imagePath, startsWith(restoredDir.path));
    expect(await File(restoredIdea.imagePath!).readAsBytes(), imageBytes);
    expect(restored.collections.single.name, '图片集合');

    final target = IdeaRepository(
      storageFile: File('${root.path}/target_ideas.json'),
    );
    await target.load();
    await target.clearAll();
    await target.importIdeas([idea]);
    await target.importLibrary(
      ideas: restored.ideas,
      collections: restored.collections,
    );
    final importedCopy = target.ideas.firstWhere((item) => item.id != idea.id);
    expect(importedCopy.imagePath, startsWith(restoredDir.path));
    expect(await File(importedCopy.imagePath!).exists(), isTrue);
  });

  test('Full backup supports no images and missing image files', () async {
    final root =
        await Directory.systemTemp.createTemp('idea_base_full_missing_test_');
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });
    final repository =
        IdeaRepository(storageFile: File('${root.path}/ideas.json'));
    await repository.load();
    await repository.clearAll();
    await repository.addIdea(
      title: 'No image',
      description: 'Text only',
      category: '文字',
    );
    await repository.addIdea(
      title: 'Missing image',
      description: 'Broken path',
      category: '视觉',
      imagePath: '${root.path}/missing.png',
    );
    final settings = AppSettingsRepository(
      storageFile: File('${root.path}/settings.json'),
    );
    await settings.load();

    final result = await BackupService().exportFullBackup(
      repository,
      settings,
      outputDirectory: root,
    );
    expect(result.includedImages, 0);
    expect(result.missingImages, 1);
    final restored = await BackupService().readFullBackupFromFile(
      result.file,
      imageDirectory: Directory('${root.path}/restored'),
    );
    expect(restored.ideas.length, 2);
    expect(
      restored.ideas
          .firstWhere((idea) => idea.title == 'Missing image')
          .imagePath,
      isNull,
    );
  });

  test('Full backup rejects invalid zip and missing backup json', () async {
    final root =
        await Directory.systemTemp.createTemp('idea_base_bad_zip_test_');
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });
    final invalid = File('${root.path}/invalid.zip');
    await invalid.writeAsString('not a zip');
    expect(
      () => BackupService().readFullBackupFromFile(invalid),
      throwsFormatException,
    );

    final empty = File('${root.path}/empty.zip');
    final encoder = ZipFileEncoder()..create(empty.path);
    await encoder.close();
    expect(
      () => BackupService().readFullBackupFromFile(empty),
      throwsFormatException,
    );
  });

  test('Full backup blocks unsafe image archive paths', () async {
    final root =
        await Directory.systemTemp.createTemp('idea_base_zip_path_test_');
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });
    final backupJson = File('${root.path}/backup.json');
    await backupJson.writeAsString(const JsonEncoder().convert({
      'app': 'IdeaBase',
      'version': '1.7',
      'backupType': 'full',
      'settings': {},
      'collections': [],
      'ideas': [
        {
          'id': 'unsafe-idea',
          'title': 'Unsafe',
          'description': 'Path traversal',
          'category': '技术',
          'imagePath': '/old/image.png',
          'createdAt': '2026-01-01T00:00:00.000',
        }
      ],
      'imageFiles': [
        {
          'ideaId': 'unsafe-idea',
          'backupPath': '../outside.png',
          'fileName': 'outside.png',
          'exists': true,
        }
      ],
    }));
    final zip = File('${root.path}/unsafe.zip');
    final encoder = ZipFileEncoder()..create(zip.path);
    await encoder.addFile(backupJson, 'backup.json');
    await encoder.close();

    final restored = await BackupService().readFullBackupFromFile(
      zip,
      imageDirectory: Directory('${root.path}/restored'),
    );
    expect(restored.ideas.single.imagePath, isNull);
    expect(restored.missingImages, 1);
    expect(await File('${root.path}/outside.png').exists(), isFalse);
  });

  test('ImageStorageService copies supported images with unique safe names',
      () async {
    final root =
        await Directory.systemTemp.createTemp('idea_base_image_store_test_');
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });
    final source = File('${root.path}/用户 图片.JPEG');
    await source.writeAsBytes(base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAusB9Y9Zt9sAAAAASUVORK5CYII=',
    ));
    final documents = Directory('${root.path}/documents');
    final service = ImageStorageService();
    final first = await service.storeImage(
      source,
      documentsDirectory: documents,
    );
    final second = await service.storeImage(
      source,
      documentsDirectory: documents,
    );

    expect(
      first.replaceAll('\\', '/'),
      startsWith('${documents.path.replaceAll('\\', '/')}/idea_images'),
    );
    expect(first.toLowerCase(), endsWith('.jpeg'));
    expect(second, isNot(first));
    expect(await File(first).exists(), isTrue);
    expect(await File(second).exists(), isTrue);
    expect(ImageStorageService.safeImageExtension('photo.WEBP'), '.webp');
    expect(ImageStorageService.safeImageExtension('no-extension'), '');
  });

  test('ImageStorageService rejects missing and unsupported files', () async {
    final root =
        await Directory.systemTemp.createTemp('idea_base_bad_image_test_');
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });
    final service = ImageStorageService();
    expect(
      () => service.storeImage(
        File('${root.path}/missing.jpg'),
        documentsDirectory: root,
      ),
      throwsA(isA<FileSystemException>()),
    );
    final textFile = File('${root.path}/not-image.txt');
    await textFile.writeAsString('not an image');
    expect(
      () => service.storeImage(textFile, documentsDirectory: root),
      throwsFormatException,
    );
  });

  testWidgets('LocalIdeaImage falls back for missing image paths',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LocalIdeaImage(
          imagePath: 'Z:/missing/idea.png',
          fallback: Text('图片占位'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('图片占位'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('Search combines keyword, category, collection, and archive filters',
      () async {
    final file =
        File('${Directory.systemTemp.path}/idea_base_search_filter_test.json');
    if (await file.exists()) await file.delete();
    final repository = IdeaRepository(storageFile: file);
    await repository.load();
    await repository.clearAll();
    final design = await repository.addCollection(name: '海报项目');
    final first = await repository.addIdea(
      title: '红色海报',
      description: '春季活动视觉',
      category: '设计',
      tags: const ['活动'],
      collectionId: design.id,
    );
    final second = await repository.addIdea(
      title: '蓝色海报',
      description: '技术大会视觉',
      category: '技术',
      collectionId: design.id,
    );
    final loose = await repository.addIdea(
      title: '海报文案',
      description: '未加入集合',
      category: '文字',
    );
    await repository.toggleArchive(second.id);

    expect(
      repository
          .searchFiltered(
            query: '海报',
            category: '设计',
            collectionId: design.id,
          )
          .map((idea) => idea.id),
      [first.id],
    );
    expect(
      repository.searchFiltered(
        query: '海报',
        collectionId: design.id,
        includeArchived: true,
      ),
      hasLength(2),
    );
    expect(
      repository.searchFiltered(query: '海报', unassignedOnly: true).single.id,
      loose.id,
    );
    await repository.deleteCollection(design.id);
    expect(
      repository.searchFiltered(query: '海报', collectionId: design.id),
      isEmpty,
    );
    expect(repository.searchFiltered(query: '海报'), hasLength(2));
  });

  test('Profile section batch semantics keep data and update views', () async {
    final file =
        File('${Directory.systemTemp.path}/idea_base_profile_batch_test.json');
    if (await file.exists()) await file.delete();
    final repository = IdeaRepository(storageFile: file);
    await repository.load();
    await repository.clearAll();
    final first = await repository.addIdea(
      title: 'Favorite',
      description: 'Batch favorite',
      category: '设计',
    );
    final second = await repository.addIdea(
      title: 'Archived',
      description: 'Batch archive',
      category: '技术',
    );
    await repository.setFavoriteForIdeas([first.id], true);
    await repository.setArchivedForIdeas([second.id], true);

    await repository.setFavoriteForIdeas([first.id], false);
    expect(repository.favoriteIdeas, isEmpty);
    expect(repository.findById(first.id), isNotNull);

    await repository.setArchivedForIdeas([second.id], false);
    expect(repository.archivedIdeas, isEmpty);
    expect(repository.activeIdeas.map((idea) => idea.id), contains(second.id));

    await repository.deleteIdeas([first.id]);
    expect(repository.findById(first.id), isNull);
    expect(repository.findById(second.id), isNotNull);
  });

  test('Batch operations only change selected ideas and preserve view history',
      () async {
    final file = File(
        '${Directory.systemTemp.path}/idea_base_batch_isolation_test.json');
    if (await file.exists()) await file.delete();
    final repository = IdeaRepository(storageFile: file);
    await repository.load();
    await repository.clearAll();
    final collection = await repository.addCollection(name: '目标集合');
    final selected = await repository.addIdea(
      title: '选中灵感',
      description: '批量操作目标',
      category: '设计',
    );
    final untouched = await repository.addIdea(
      title: '未选中灵感',
      description: '不应受到影响',
      category: '技术',
    );
    await repository.recordViewed(selected.id);
    final viewedAt = repository.findById(selected.id)!.lastViewedAt;

    await repository.setFavoriteForIdeas([selected.id], true);
    await repository.setArchivedForIdeas([selected.id], true);
    await repository.moveIdeasToCollection([selected.id], collection.id);

    final changed = repository.findById(selected.id)!;
    expect(changed.isFavorited, isTrue);
    expect(changed.isArchived, isTrue);
    expect(changed.collectionId, collection.id);
    expect(changed.lastViewedAt, viewedAt);
    expect(repository.findById(untouched.id)!.isFavorited, isFalse);
    expect(repository.findById(untouched.id)!.isArchived, isFalse);
    expect(repository.findById(untouched.id)!.collectionId, isNull);
  });

  test('Release candidate accepts legacy backups with missing optional fields',
      () {
    final bundle = BackupService().readBackupFromString(
      const JsonEncoder().convert({
        'app': 'IdeaBase',
        'version': '1.4',
        'ideas': [
          {
            'id': 'legacy-rc',
            'title': '旧版灵感',
            'description': '缺少新字段',
            'category': 'Design',
            'tags': '设计, 参考',
            'createdAt': 'not-a-date',
            'updatedAt': null,
            'imagePath': '',
          }
        ],
      }),
    );

    expect(bundle.collections, isEmpty);
    expect(bundle.settings, isEmpty);
    expect(bundle.ideas.single.category, '设计');
    expect(bundle.ideas.single.tags, ['设计', '参考']);
    expect(bundle.ideas.single.isArchived, isFalse);
    expect(bundle.ideas.single.lastViewedAt, isNull);
    expect(bundle.ideas.single.collectionId, isNull);
    expect(bundle.ideas.single.imagePath, isNull);
  });

  test('Clear all data can be restored from a generated JSON backup', () async {
    final root =
        await Directory.systemTemp.createTemp('idea_base_rc_restore_test_');
    addTearDown(() => root.delete(recursive: true));
    final repository =
        IdeaRepository(storageFile: File('${root.path}/ideas.json'));
    final settings =
        AppSettingsRepository(storageFile: File('${root.path}/settings.json'));
    await repository.load();
    await repository.clearAll();
    await settings.load();
    final collection = await repository.addCollection(name: '恢复集合');
    await repository.addIdea(
      title: '恢复灵感',
      description: '清空后恢复',
      category: '技术',
      collectionId: collection.id,
    );
    final payload = BackupService().createBackupPayload(repository, settings);

    await repository.clearAll();
    expect(repository.ideas, isEmpty);
    final bundle = BackupService().readBackupFromString(jsonEncode(payload));
    await repository.importLibrary(
      ideas: bundle.ideas,
      collections: bundle.collections,
      replace: true,
    );

    expect(repository.ideas.single.title, '恢复灵感');
    expect(repository.collections.single.name, '恢复集合');
    expect(
      repository.ideas.single.collectionId,
      repository.collections.single.id,
    );
  });

  test('Full backup without imageFiles remains a valid data-only restore',
      () async {
    final root =
        await Directory.systemTemp.createTemp('idea_base_rc_zip_legacy_test_');
    addTearDown(() => root.delete(recursive: true));
    final backupJson = File('${root.path}/backup.json');
    await backupJson.writeAsString(jsonEncode({
      'app': 'IdeaBase',
      'version': '1.7',
      'backupType': 'full',
      'ideas': [
        {
          'id': 'zip-no-images',
          'title': '无映射完整备份',
          'description': '兼容旧 ZIP',
          'category': '文字',
          'createdAt': DateTime(2026, 1, 1).toIso8601String(),
        }
      ],
      'collections': [],
      'settings': {},
    }));
    final zip = File('${root.path}/legacy-full.zip');
    final encoder = ZipFileEncoder()..create(zip.path);
    await encoder.addFile(backupJson, 'backup.json');
    await encoder.close();

    final bundle = await BackupService().readFullBackupFromFile(
      zip,
      imageDirectory: Directory('${root.path}/restored'),
    );
    expect(bundle.backupType, 'full');
    expect(bundle.ideas.single.id, 'zip-no-images');
    expect(bundle.restoredImages, 0);
    expect(bundle.missingImages, 0);
  });

  test('Full backup records and skips images over the size limit', () async {
    final root =
        await Directory.systemTemp.createTemp('idea_base_rc_large_image_test_');
    addTearDown(() => root.delete(recursive: true));
    final repository =
        IdeaRepository(storageFile: File('${root.path}/ideas.json'));
    final settings =
        AppSettingsRepository(storageFile: File('${root.path}/settings.json'));
    await repository.load();
    await repository.clearAll();
    await settings.load();
    final oversized = File('${root.path}/oversized.jpg');
    await oversized.openWrite().close();
    await oversized.open(mode: FileMode.write).then((file) async {
      await file.truncate(50 * 1024 * 1024 + 1);
      await file.close();
    });
    await repository.addIdea(
      title: '超大图片',
      description: '应保留数据并跳过图片',
      category: '视觉',
      imagePath: oversized.path,
    );

    final result = await BackupService().exportFullBackup(
      repository,
      settings,
      outputDirectory: root,
    );
    expect(result.includedImages, 0);
    expect(result.missingImages, 1);
    final archive = ZipDecoder().decodeBytes(await result.file.readAsBytes());
    final backupJson = archive.find('backup.json')!.readBytes()!;
    final decoded = jsonDecode(utf8.decode(backupJson)) as Map;
    final mappings = decoded['imageFiles'] as List;
    expect(mappings.single['exists'], isFalse);
    expect(mappings.single['ideaId'], repository.ideas.single.id);
    expect(archive.files.where((entry) => entry.name.startsWith('images/')),
        isEmpty);
  });
}
