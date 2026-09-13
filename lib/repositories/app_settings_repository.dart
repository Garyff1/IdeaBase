import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import 'idea_repository.dart';

enum IdeaViewMode { waterfall, compact }

class AppSettingsRepository extends ChangeNotifier {
  static const String _fileName = 'idea_base_settings_v1.json';

  final File _storageFile;
  bool _isLoaded = false;
  bool _dynamicBackgroundEnabled = true;
  IdeaSortMode _defaultSortMode = IdeaSortMode.newestCreated;
  bool _searchIncludeArchivedByDefault = false;
  IdeaViewMode _defaultViewMode = IdeaViewMode.waterfall;
  ThemeMode _themeMode = ThemeMode.dark;

  AppSettingsRepository({File? storageFile})
      : _storageFile =
            storageFile ?? File('${Directory.systemTemp.path}/$_fileName');

  bool get isLoaded => _isLoaded;
  bool get dynamicBackgroundEnabled => _dynamicBackgroundEnabled;
  IdeaSortMode get defaultSortMode => _defaultSortMode;
  bool get searchIncludeArchivedByDefault => _searchIncludeArchivedByDefault;
  IdeaViewMode get defaultViewMode => _defaultViewMode;
  ThemeMode get themeMode => _themeMode;

  Future<void> load() async {
    try {
      if (await _storageFile.exists()) {
        final decoded = jsonDecode(await _storageFile.readAsString());
        if (decoded is Map) {
          _dynamicBackgroundEnabled =
              decoded['dynamicBackgroundEnabled'] != false;
          _defaultSortMode = _parseSortMode(decoded['defaultSortMode']);
          _searchIncludeArchivedByDefault =
              decoded['searchIncludeArchivedByDefault'] == true;
          _defaultViewMode = _parseViewMode(decoded['defaultViewMode']);
          _themeMode = _parseThemeMode(decoded['themeMode']);
        }
      } else {
        await _persist();
      }
    } catch (_) {
      await _persist();
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setDynamicBackgroundEnabled(bool value) async {
    _dynamicBackgroundEnabled = value;
    await _persist();
    notifyListeners();
  }

  Future<void> setDefaultSortMode(IdeaSortMode value) async {
    _defaultSortMode = value;
    await _persist();
    notifyListeners();
  }

  Future<void> setSearchIncludeArchivedByDefault(bool value) async {
    _searchIncludeArchivedByDefault = value;
    await _persist();
    notifyListeners();
  }

  Future<void> setDefaultViewMode(IdeaViewMode value) async {
    _defaultViewMode = value;
    await _persist();
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode value) async {
    _themeMode = value;
    await _persist();
    notifyListeners();
  }

  Map<String, dynamic> toJson() {
    return {
      'dynamicBackgroundEnabled': _dynamicBackgroundEnabled,
      'defaultSortMode': _defaultSortMode.name,
      'searchIncludeArchivedByDefault': _searchIncludeArchivedByDefault,
      'defaultViewMode': _defaultViewMode.name,
      'themeMode': _themeMode.name,
    };
  }

  Future<void> importJson(Map<String, dynamic> json) async {
    _dynamicBackgroundEnabled = json['dynamicBackgroundEnabled'] != false;
    _defaultSortMode = _parseSortMode(json['defaultSortMode']);
    _searchIncludeArchivedByDefault =
        json['searchIncludeArchivedByDefault'] == true;
    _defaultViewMode = _parseViewMode(json['defaultViewMode']);
    _themeMode = _parseThemeMode(json['themeMode']);
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    await _storageFile.parent.create(recursive: true);
    await _storageFile.writeAsString(jsonEncode(toJson()), flush: true);
  }

  static IdeaSortMode _parseSortMode(dynamic value) {
    final name = value?.toString();
    return IdeaSortMode.values.firstWhere(
      (mode) => mode.name == name,
      orElse: () => IdeaSortMode.newestCreated,
    );
  }

  static IdeaViewMode _parseViewMode(dynamic value) {
    final name = value?.toString();
    return IdeaViewMode.values.firstWhere(
      (mode) => mode.name == name,
      orElse: () => IdeaViewMode.waterfall,
    );
  }

  static ThemeMode _parseThemeMode(dynamic value) {
    final name = value?.toString();
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == name,
      orElse: () => ThemeMode.dark,
    );
  }
}
