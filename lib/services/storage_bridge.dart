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
}
