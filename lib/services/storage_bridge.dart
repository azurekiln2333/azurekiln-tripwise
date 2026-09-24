import 'dart:async';

import 'package:flutter/services.dart';

/// ohos 侧文件存储桥:数据写入应用沙箱 filesDir,跨启动持久化。
/// 非 ohos 平台(MissingPluginException)或测试环境(通道无响应)会退化为
/// 内存模式,调用方拿到的返回值是 null/false。
class StorageBridge {
  StorageBridge._();

  static final StorageBridge instance = StorageBridge._();

  static const MethodChannel _channel = MethodChannel('tripwise/storage');
  static const Duration _timeout = Duration(seconds: 3);

  Future<String?> readText(String name) async {
    try {
      return await _channel
          .invokeMethod<String>('read', {'name': name})
          .timeout(_timeout);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    } on TimeoutException {
      return null;
    }
  }

  Future<bool> writeText(String name, String content) async {
    try {
      return await _channel
              .invokeMethod<bool>('write', {'name': name, 'content': content})
              .timeout(_timeout) ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    } on TimeoutException {
      return false;
    }
  }

  Future<String?> getFilesDirectory() async {
    try {
      return await _channel
          .invokeMethod<String>('filesDirectory')
          .timeout(_timeout);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    } on TimeoutException {
      return null;
    }
  }

  Future<List<String>?> pickImages({int maxCount = 10}) async {
    try {
      final List<dynamic>? paths = await _channel.invokeListMethod<dynamic>(
        'pickImages',
        <String, Object>{'maxCount': maxCount},
      );
      final List<String>? selected = paths?.whereType<String>().toList();
      return selected == null || selected.isEmpty ? null : selected;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  Future<Uint8List?> readImage(String relativePath) async {
    if (!_isValidImagePath(relativePath)) return null;
    try {
      return await _channel
          .invokeMethod<Uint8List>('readImage', <String, Object>{
            'path': relativePath,
          })
          .timeout(_timeout);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    } on TimeoutException {
      return null;
    }
  }

  Future<bool> deleteImages(List<String> relativePaths) async {
    if (relativePaths.any((String path) => !_isValidImagePath(path))) {
      return false;
    }
    try {
      return await _channel.invokeMethod<bool>('deleteImages', <String, Object>{
            'paths': relativePaths,
          }) ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<bool> cleanupUnusedImages(List<String> referencedPaths) async {
    if (referencedPaths.any((String path) => !_isValidImagePath(path))) {
      return false;
    }
    try {
      return await _channel.invokeMethod<bool>(
            'cleanupUnusedImages',
            <String, Object>{'referencedPaths': referencedPaths},
          ) ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<String?> importArchiveFile() async {
    try {
      return await _channel.invokeMethod<String>('importArchiveFile');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  Future<bool> exportArchiveFile(String sourceName) async {
    if (!_isValidStorageName(sourceName)) return false;
    try {
      return await _channel.invokeMethod<bool>(
            'exportArchiveFile',
            <String, Object>{
              'sourceName': sourceName,
              'suggestedName': 'tripwise-backup.zip',
            },
          ) ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<void> deleteTemporaryFile(String name) async {
    if (!_isValidStorageName(name)) return;
    try {
      await _channel
          .invokeMethod<void>('deleteTemporaryFile', <String, Object>{
            'name': name,
          })
          .timeout(_timeout);
    } on MissingPluginException {
      // Non-OHOS targets do not have this bridge.
    } on PlatformException {
      // A leftover temp file is harmless and will be overwritten next time.
    } on TimeoutException {
      // A leftover temp file is harmless and will be overwritten next time.
    }
  }

  bool _isValidImagePath(String path) => RegExp(
    r'^images/[A-Za-z0-9_-][A-Za-z0-9._-]*\.(?:jpg|jpeg|png|webp|heic|gif|bmp|img)$',
    caseSensitive: false,
  ).hasMatch(path);

  bool _isValidStorageName(String name) =>
      name.isNotEmpty &&
      RegExp(r'^[A-Za-z0-9._-]+$').hasMatch(name) &&
      !name.startsWith('.');
}
