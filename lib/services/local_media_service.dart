import 'dart:typed_data';

import 'storage_bridge.dart';

class LocalMediaService {
  LocalMediaService._();

  static final LocalMediaService instance = LocalMediaService._();

  Future<List<String>?> pickImages({int maxCount = 10}) =>
      StorageBridge.instance.pickImages(maxCount: maxCount);

  Future<Uint8List?> readImage(String relativePath) =>
      StorageBridge.instance.readImage(relativePath);
}
