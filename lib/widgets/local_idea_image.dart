import 'dart:io';

import 'package:flutter/material.dart';

class LocalIdeaImage extends StatefulWidget {
  final String? imagePath;
  final Widget fallback;
  final BoxFit fit;
  final int? cacheWidth;
  final int? cacheHeight;

  const LocalIdeaImage({
    super.key,
    required this.imagePath,
    required this.fallback,
    this.fit = BoxFit.cover,
    this.cacheWidth,
    this.cacheHeight,
  });

  @override
  State<LocalIdeaImage> createState() => _LocalIdeaImageState();
}

class _LocalIdeaImageState extends State<LocalIdeaImage> {
  static const int _maxCacheEntries = 256;
  static final Map<String, Future<bool>> _existenceCache = {};

  Future<bool>? _exists;

  @override
  void initState() {
    super.initState();
    _syncPath();
  }

  @override
  void didUpdateWidget(LocalIdeaImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imagePath != widget.imagePath) _syncPath();
  }

  void _syncPath() {
    final path = widget.imagePath?.trim();
    if (path == null || path.isEmpty) {
      _exists = null;
      return;
    }
    if (_existenceCache.length >= _maxCacheEntries) {
      _existenceCache.clear();
    }
    _exists = _existenceCache.putIfAbsent(path, () => File(path).exists());
  }

  @override
  Widget build(BuildContext context) {
    final path = widget.imagePath?.trim();
    if (path == null || path.isEmpty || _exists == null) {
      return widget.fallback;
    }
    return FutureBuilder<bool>(
      future: _exists,
      builder: (context, snapshot) {
        if (snapshot.data != true) return widget.fallback;
        return Image.file(
          File(path),
          fit: widget.fit,
          width: double.infinity,
          height: double.infinity,
          cacheWidth: widget.cacheWidth,
          cacheHeight: widget.cacheHeight,
          errorBuilder: (_, __, ___) => widget.fallback,
        );
      },
    );
  }
}
