import 'dart:convert';
import 'dart:io';
import 'package:archive/archive_io.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/idea.dart';
import '../models/idea_collection.dart';
import '../repositories/app_settings_repository.dart';
import '../repositories/idea_repository.dart';

class BackupService {
  static const String appName = 'IdeaBase';
  static const String backupVersion = '1.7';
  static const MethodChannel _channel = MethodChannel('ideabase/files');
  static const int _maxBackupJsonBytes = 5 * 1024 * 1024;
  static const int _maxImageBytes = 50 * 1024 * 1024;

  Future<File> exportBackup(
    IdeaRepository ideas,
    AppSettingsRepository settings, {
    Directory? outputDirectory,
  }) async {
    final dir = outputDirectory ?? await getApplicationDocumentsDirectory();
    final now = DateTime.now();
    final file = File('${dir.path}/IdeaBase_backup_${_stamp(now)}.json');
    final payload = createBackupPayload(ideas, settings, exportedAt: now);
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(payload),
      flush: true,
    );
    return file;
  }

  Future<FullBackupExportResult> exportFullBackup(
    IdeaRepository ideas,
    AppSettingsRepository settings, {
    Directory? outputDirectory,
  }) async {
    final dir = outputDirectory ?? await getApplicationDocumentsDirectory();
    await dir.create(recursive: true);
    final now = DateTime.now();
    final file = File('${dir.path}/IdeaBase_full_backup_${_stamp(now)}.zip');
    final staging = await Directory.systemTemp.createTemp('ideabase_full_');
    final imageFiles = <Map<String, dynamic>>[];
    final filesToArchive = <({File file, String backupPath})>[];
    var includedImages = 0;
    var missingImages = 0;

    try {
      for (var index = 0; index < ideas.ideas.length; index++) {
        final idea = ideas.ideas[index];
        final originalPath = idea.imagePath;
        if (originalPath == null || originalPath.trim().isEmpty) continue;
        final source = File(originalPath);
        final exists = await source.exists();
        final extension = _safeExtension(source.path);
        final backupPath =
            'images/${_safeName(idea.id)}_${index + 1}$extension';
        imageFiles.add({
          'ideaId': idea.id,
          'originalPath': originalPath,
          'backupPath': backupPath,
          'fileName': _fileName(source.path),
          'exists': exists,
        });
        if (!exists) {
          missingImages++;
          continue;
        }
        try {
          if (await source.length() > _maxImageBytes) {
            imageFiles.last['exists'] = false;
            missingImages++;
            continue;
          }
          await source.openRead(0, 1).drain<void>();
          filesToArchive.add((file: source, backupPath: backupPath));
          includedImages++;
        } catch (_) {
          imageFiles.last['exists'] = false;
          missingImages++;
        }
      }

      final payload = createBackupPayload(
        ideas,
        settings,
        exportedAt: now,
        backupType: 'full',
        imageFiles: imageFiles,
      );
      final jsonFile = File('${staging.path}/backup.json');
      await jsonFile.writeAsString(
        const JsonEncoder.withIndent('  ').convert(payload),
        flush: true,
      );

      final encoder = ZipFileEncoder();
      encoder.create(file.path);
      await encoder.addFile(jsonFile, 'backup.json');
      for (final entry in filesToArchive) {
        await encoder.addFile(entry.file, entry.backupPath);
      }
      await encoder.close();
      return FullBackupExportResult(
        file: file,
        includedImages: includedImages,
        missingImages: missingImages,
      );
    } finally {
      if (await staging.exists()) {
        await staging.delete(recursive: true);
      }
    }
  }

  Map<String, dynamic> createBackupPayload(
    IdeaRepository ideas,
    AppSettingsRepository settings, {
    DateTime? exportedAt,
    String backupType = 'json',
    List<Map<String, dynamic>> imageFiles = const [],
  }) {
    return {
      'app': appName,
      'version': backupVersion,
      'backupType': backupType,
      'exportedAt': (exportedAt ?? DateTime.now()).toIso8601String(),
      'note': backupType == 'full'
          ? '完整备份包包含灵感数据和可读取的图片文件。'
          : '普通 JSON 备份不包含图片文件本体。',
      'settings': settings.toJson(),
      'collections':
          ideas.collections.map((collection) => collection.toJson()).toList(),
      'ideas': ideas.ideas.map((idea) => idea.toJson()).toList(),
      if (backupType == 'full') 'imageFiles': imageFiles,
    };
  }

  Future<void> shareBackup(File file) async {
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'IdeaBase 备份文件',
      subject: 'IdeaBase 备份',
    );
  }

  Future<BackupBundle?> pickAndReadBackup({
    Directory? imageDirectory,
  }) async {
    final path = await _channel.invokeMethod<String>('pickBackupFile');
    if (path == null) return null;
    return readBackupFromFile(
      File(path),
      imageDirectory: imageDirectory,
    );
  }

  Future<BackupBundle> readBackupFromFile(
    File file, {
    Directory? imageDirectory,
  }) async {
    final header = await file.openRead(0, 4).fold<List<int>>(
      <int>[],
      (bytes, chunk) => bytes..addAll(chunk),
    );
    final isZip = header.length >= 2 && header[0] == 0x50 && header[1] == 0x4b;
    if (isZip || file.path.toLowerCase().endsWith('.zip')) {
      return readFullBackupFromFile(
        file,
        imageDirectory: imageDirectory,
      );
    }
    return readBackupFromString(await file.readAsString());
  }

  Future<BackupBundle> readFullBackupFromFile(
    File file, {
    Directory? imageDirectory,
  }) async {
    Archive archive;
    try {
      final input = InputFileStream(file.path);
      try {
        archive = ZipDecoder().decodeStream(input, verify: true);
      } finally {
        await input.close();
      }
    } catch (_) {
      throw const FormatException('Invalid IdeaBase zip backup');
    }

    try {
      return await _restoreArchive(
        archive,
        imageDirectory: imageDirectory,
      );
    } finally {
      await archive.clear();
    }
  }

  Future<BackupBundle> _restoreArchive(
    Archive archive, {
    Directory? imageDirectory,
  }) async {
    final jsonEntry = archive.find('backup.json');
    if (jsonEntry != null && jsonEntry.size > _maxBackupJsonBytes) {
      throw const FormatException('backup.json is too large');
    }
    final jsonBytes = jsonEntry?.readBytes();
    if (jsonEntry == null || jsonEntry.isDirectory || jsonBytes == null) {
      throw const FormatException('Missing backup.json');
    }
    final decoded = jsonDecode(utf8.decode(jsonBytes));
    if (decoded is! Map ||
        decoded['app'] != appName ||
        decoded['backupType'] != 'full') {
      throw const FormatException('Invalid IdeaBase full backup');
    }

    final bundle = _readDecodedBackup(decoded);
    final mappings = decoded['imageFiles'];
    if (mappings is! List) return bundle;

    final targetDir = imageDirectory ??
        Directory(
          '${(await getApplicationDocumentsDirectory()).path}/idea_images',
        );
    await targetDir.create(recursive: true);
    final restoredPaths = <String, String?>{};
    var restoredImages = 0;
    var missingImages = 0;

    for (var index = 0; index < mappings.length; index++) {
      final raw = mappings[index];
      if (raw is! Map) continue;
      final map = Map<String, dynamic>.from(raw);
      final ideaId = map['ideaId']?.toString();
      if (ideaId == null || ideaId.isEmpty) continue;
      if (map['exists'] != true) {
        restoredPaths[ideaId] = null;
        missingImages++;
        continue;
      }
      final backupPath = map['backupPath']?.toString() ?? '';
      if (!_isSafeImageEntry(backupPath)) {
        restoredPaths[ideaId] = null;
        missingImages++;
        continue;
      }
      final entry = archive.find(backupPath);
      if (entry != null && entry.size > _maxImageBytes) {
        restoredPaths[ideaId] = null;
        missingImages++;
        continue;
      }
      final bytes = entry?.readBytes();
      if (entry == null || entry.isDirectory || bytes == null) {
        restoredPaths[ideaId] = null;
        missingImages++;
        continue;
      }
      final extension = _safeExtension(map['fileName']?.toString() ?? '');
      final restored = File(
        '${targetDir.path}/restored_${DateTime.now().microsecondsSinceEpoch}_${index + 1}$extension',
      );
      await restored.writeAsBytes(bytes, flush: true);
      restoredPaths[ideaId] = restored.path;
      restoredImages++;
    }

    final restoredIdeas = bundle.ideas.map((idea) {
      if (!restoredPaths.containsKey(idea.id)) return idea;
      final path = restoredPaths[idea.id];
      return idea.copyWith(
        imagePath: path,
        clearImagePath: path == null,
      );
    }).toList();

    return BackupBundle(
      ideas: restoredIdeas,
      collections: bundle.collections,
      settings: bundle.settings,
      backupType: 'full',
      restoredImages: restoredImages,
      missingImages: missingImages,
    );
  }

  BackupBundle readBackupFromString(String raw) {
    return _readDecodedBackup(jsonDecode(raw));
  }

  BackupBundle _readDecodedBackup(dynamic decoded) {
    final ideasRaw = decoded is Map ? decoded['ideas'] : decoded;
    if (ideasRaw is! List) {
      throw const FormatException('Invalid IdeaBase backup');
    }
    final ideas = ideasRaw
        .whereType<Map>()
        .map((item) => Idea.fromJson(Map<String, dynamic>.from(item)))
        .where((idea) => idea.title.trim().isNotEmpty)
        .toList();
    final collectionsRaw = decoded is Map ? decoded['collections'] : null;
    final collections = collectionsRaw is List
        ? collectionsRaw
            .whereType<Map>()
            .map((item) =>
                IdeaCollection.fromJson(Map<String, dynamic>.from(item)))
            .where((collection) => collection.name.isNotEmpty)
            .toList()
        : <IdeaCollection>[];
    final settings = decoded is Map && decoded['settings'] is Map
        ? Map<String, dynamic>.from(decoded['settings'] as Map)
        : <String, dynamic>{};
    return BackupBundle(
      ideas: ideas,
      collections: collections,
      settings: settings,
      backupType:
          decoded is Map ? decoded['backupType']?.toString() ?? 'json' : 'json',
    );
  }

  List<Idea> readIdeasFromString(String raw) {
    return readBackupFromString(raw).ideas;
  }

  Future<List<Idea>> readIdeasFromFile(File file) async {
    return (await readBackupFromFile(file)).ideas;
  }

  static bool _isSafeImageEntry(String value) {
    if (!value.startsWith('images/') ||
        value.contains('..') ||
        value.contains('\\') ||
        value.startsWith('/') ||
        value.contains(':')) {
      return false;
    }
    final remainder = value.substring('images/'.length);
    return remainder.isNotEmpty && !remainder.contains('/');
  }

  static String _safeName(String value) {
    final cleaned = value.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    return cleaned.isEmpty
        ? 'image'
        : cleaned.substring(0, cleaned.length.clamp(0, 48));
  }

  static String _safeExtension(String value) {
    final name = _fileName(value);
    final dot = name.lastIndexOf('.');
    if (dot <= 0 || dot == name.length - 1) return '.bin';
    final extension = name.substring(dot).toLowerCase();
    return RegExp(r'^\.[a-z0-9]{1,8}$').hasMatch(extension)
        ? extension
        : '.bin';
  }

  static String _fileName(String value) {
    return value.replaceAll('\\', '/').split('/').last;
  }

  static String _stamp(DateTime now) {
    return '${now.year}-${_two(now.month)}-${_two(now.day)}_'
        '${_two(now.hour)}${_two(now.minute)}';
  }

  static String _two(int value) => value.toString().padLeft(2, '0');
}

class FullBackupExportResult {
  final File file;
  final int includedImages;
  final int missingImages;

  const FullBackupExportResult({
    required this.file,
    required this.includedImages,
    required this.missingImages,
  });
}

class BackupBundle {
  final List<Idea> ideas;
  final List<IdeaCollection> collections;
  final Map<String, dynamic> settings;
  final String backupType;
  final int restoredImages;
  final int missingImages;

  const BackupBundle({
    required this.ideas,
    required this.collections,
    required this.settings,
    this.backupType = 'json',
    this.restoredImages = 0,
    this.missingImages = 0,
  });
}
