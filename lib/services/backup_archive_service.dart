import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../data/app_repository.dart';
import 'local_media_service.dart';
import 'storage_bridge.dart';

class BackupArchiveService {
  BackupArchiveService._();

  static final BackupArchiveService instance = BackupArchiveService._();

  static const String _jsonFileName = 'tripwise-backup.json';
  static const int _maxArchiveBytes = 512 * 1024 * 1024;
  static const int _maxImageBytes = 100 * 1024 * 1024;

  final StorageBridge _storage = StorageBridge.instance;

  Future<String?> exportToFile(AppRepository repo) async {
    String? temporaryName;
    try {
      final String? filesDirectory = await _storage.getFilesDirectory();
      if (filesDirectory == null || filesDirectory.isEmpty) {
        return '当前平台无法访问应用本地文件目录';
      }

      final String json = repo.exportJson(pretty: false);
      final Set<String> imagePaths = _collectImagePaths(jsonDecode(json));
      final Uint8List jsonBytes = Uint8List.fromList(utf8.encode(json));
      final Archive archive = Archive()
        ..addFile(ArchiveFile(_jsonFileName, jsonBytes.length, jsonBytes));
      for (final String path in imagePaths) {
        final Uint8List? bytes = await LocalMediaService.instance.readImage(
          path,
        );
        if (bytes == null) return '图片无法读取，备份未导出：$path';
        archive.addFile(ArchiveFile(path, bytes.length, bytes));
      }

      final List<int>? bytes = ZipEncoder().encode(archive);
      if (bytes == null || bytes.isEmpty) return '无法生成 ZIP 备份';
      temporaryName =
          'tripwise_export_${DateTime.now().microsecondsSinceEpoch}.zip';
      final File temporaryFile = File(_join(filesDirectory, temporaryName));
      await temporaryFile.writeAsBytes(bytes, flush: true);
      if (!await _storage.exportArchiveFile(temporaryName)) {
        return '备份导出已取消或失败';
      }
      return null;
    } on FileSystemException {
      return '无法写入应用本地备份文件';
    } on FormatException {
      return '当前行程数据格式无效，无法导出';
    } catch (_) {
      return '生成 ZIP 备份失败';
    } finally {
      if (temporaryName != null) {
        final String? filesDirectory = await _storage.getFilesDirectory();
        if (filesDirectory != null && filesDirectory.isNotEmpty) {
          try {
            await File(_join(filesDirectory, temporaryName)).delete();
          } on FileSystemException {
            // Temporary files are cleaned up on the next export if deletion fails.
          }
        }
      }
    }
  }

  Future<String?> importFromFile(AppRepository repo) async {
    String? temporaryName;
    final Map<String, String?> replacedImages = <String, String?>{};
    String? filesDirectory;
    Directory? stagingDirectory;
    try {
      temporaryName = await _storage.importArchiveFile();
      if (temporaryName == null) return '未选择 ZIP 备份文件';
      filesDirectory = await _storage.getFilesDirectory();
      if (filesDirectory == null || filesDirectory.isEmpty) {
        return '当前平台无法访问应用本地文件目录';
      }

      final File archiveFile = File(_join(filesDirectory, temporaryName));
      final int archiveLength = await archiveFile.length();
      if (archiveLength <= 0 || archiveLength > _maxArchiveBytes) {
        return 'ZIP 文件为空或超过 512 MB';
      }
      final Archive archive = ZipDecoder().decodeBytes(
        await archiveFile.readAsBytes(),
      );
      final Map<String, ArchiveFile> entries = <String, ArchiveFile>{};
      for (final ArchiveFile entry in archive.files) {
        if (entry.isFile && !entry.isSymbolicLink) {
          if (entries.containsKey(entry.name)) {
            return 'ZIP 中存在重复文件：${entry.name}';
          }
          entries[entry.name] = entry;
        }
      }

      final ArchiveFile? jsonEntry = entries[_jsonFileName];
      if (jsonEntry == null || jsonEntry.size > 20 * 1024 * 1024) {
        return 'ZIP 中缺少有效的行程 JSON';
      }
      final String json = utf8.decode(jsonEntry.content as List<int>);
      final Set<String> imagePaths = _collectImagePaths(jsonDecode(json));
      final Map<String, Uint8List> imageBytes = <String, Uint8List>{};
      for (final String path in imagePaths) {
        final ArchiveFile? image = entries[path];
        if (image == null || image.size <= 0 || image.size > _maxImageBytes) {
          return 'ZIP 缺少图片或图片超过 100 MB：$path';
        }
        final dynamic content = image.content;
        if (content is! List<int> || content.length != image.size) {
          return 'ZIP 中的图片数据无效：$path';
        }
        imageBytes[path] = Uint8List.fromList(content);
      }

      stagingDirectory = Directory(
        _join(
          filesDirectory,
          'tripwise_restore_${DateTime.now().microsecondsSinceEpoch}',
        ),
      );
      for (final MapEntry<String, Uint8List> image in imageBytes.entries) {
        final File staged = File(_join(stagingDirectory.path, image.key));
        await staged.parent.create(recursive: true);
        await staged.writeAsBytes(image.value, flush: true);

        final File destination = File(_join(filesDirectory, image.key));
        if (await destination.exists()) {
          final String backupPath = _join(
            _join(stagingDirectory.path, 'previous'),
            image.key,
          );
          final File backup = File(backupPath);
          await backup.parent.create(recursive: true);
          await destination.copy(backupPath);
          replacedImages[image.key] = backupPath;
        } else {
          replacedImages[image.key] = null;
        }
      }

      for (final String path in imageBytes.keys) {
        final File staged = File(_join(stagingDirectory.path, path));
        final File destination = File(_join(filesDirectory, path));
        await destination.parent.create(recursive: true);
        await staged.rename(destination.path);
      }

      final String? error = await repo.importJson(json);
      if (error != null) {
        await _restoreReplacedImages(filesDirectory, replacedImages);
        replacedImages.clear();
        return error;
      }
      return null;
    } on FormatException {
      await _restoreReplacedImages(filesDirectory, replacedImages);
      replacedImages.clear();
      return 'ZIP 内容不是有效的备份文件';
    } on FileSystemException {
      await _restoreReplacedImages(filesDirectory, replacedImages);
      replacedImages.clear();
      return '无法读取备份或恢复图片文件';
    } catch (_) {
      await _restoreReplacedImages(filesDirectory, replacedImages);
      replacedImages.clear();
      return '导入 ZIP 备份失败';
    } finally {
      if (temporaryName != null && filesDirectory != null) {
        await _storage.deleteTemporaryFile(temporaryName);
      }
      if (stagingDirectory != null) {
        try {
          await stagingDirectory.delete(recursive: true);
        } on FileSystemException {
          // A leftover staging directory contains only private backup copies.
        }
      }
    }
  }

  Set<String> _collectImagePaths(dynamic value) {
    final Set<String> result = <String>{};
    void visit(dynamic current) {
      if (current is String && current.startsWith('images/')) {
        if (!_isValidImagePath(current)) {
          throw const FormatException('无效的本地图片路径');
        }
        result.add(current);
      } else if (current is List<dynamic>) {
        for (final dynamic item in current) {
          visit(item);
        }
      } else if (current is Map<String, dynamic>) {
        for (final dynamic item in current.values) {
          visit(item);
        }
      }
    }

    visit(value);
    return result;
  }

  bool _isValidImagePath(String path) => RegExp(
    r'^images/[A-Za-z0-9_-][A-Za-z0-9._-]*\.(?:jpg|jpeg|png|webp|heic|gif|bmp|img)$',
    caseSensitive: false,
  ).hasMatch(path);

  String _join(String root, String relativePath) =>
      '${root.replaceAll(RegExp(r'[/\\]+$'), '')}/$relativePath';

  Future<void> _restoreReplacedImages(
    String? filesDirectory,
    Map<String, String?> replacedImages,
  ) async {
    if (filesDirectory == null) return;
    for (final MapEntry<String, String?> image in replacedImages.entries) {
      final File file = File(_join(filesDirectory, image.key));
      try {
        final String? previousPath = image.value;
        if (previousPath == null) {
          if (await file.exists()) await file.delete();
        } else {
          final String rollbackPath = '${file.path}.rollback';
          await File(previousPath).copy(rollbackPath);
          await File(rollbackPath).rename(file.path);
        }
      } on FileSystemException {
        // Leave the repository import error as the primary failure.
      }
    }
  }
}
