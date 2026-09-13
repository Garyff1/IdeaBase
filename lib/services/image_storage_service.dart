import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

class ImageStorageService {
  static const MethodChannel _channel = MethodChannel('ideabase/files');
  static const Set<String> supportedExtensions = {
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
  };

  Future<String?> pickAndStoreImage({Directory? documentsDirectory}) async {
    final selectedPath = await _channel.invokeMethod<String>('pickImageFile');
    if (selectedPath == null) return null;
    return storeImage(
      File(selectedPath),
      documentsDirectory: documentsDirectory,
    );
  }

  Future<String> storeImage(
    File source, {
    Directory? documentsDirectory,
  }) async {
    if (!await source.exists()) {
      throw const FileSystemException('图片文件不存在');
    }
    final extension = safeImageExtension(source.path);
    if (!supportedExtensions.contains(extension)) {
      throw const FormatException('不支持的图片格式');
    }
    final documents =
        documentsDirectory ?? await getApplicationDocumentsDirectory();
    final imageDirectory = Directory('${documents.path}/idea_images');
    await imageDirectory.create(recursive: true);
    final random = Random.secure().nextInt(1 << 32).toRadixString(16);
    final target = File(
      '${imageDirectory.path}/idea_${DateTime.now().microsecondsSinceEpoch}_$random$extension',
    );
    await source.openRead(0, 1).drain<void>();
    await source.copy(target.path);
    return target.path;
  }

  static String safeImageExtension(String path) {
    final name = path.replaceAll('\\', '/').split('/').last;
    final dot = name.lastIndexOf('.');
    if (dot <= 0 || dot == name.length - 1) return '';
    final extension = name.substring(dot).toLowerCase();
    if (!RegExp(r'^\.[a-z0-9]{1,8}$').hasMatch(extension)) return '';
    return extension;
  }
}
