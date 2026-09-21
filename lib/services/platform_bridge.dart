import 'package:flutter/services.dart';

class PlatformBridge {
  PlatformBridge._();

  static const MethodChannel _channel = MethodChannel('tripwise/platform');

  static Future<void> shareText({required String title, required String text}) {
    return _channel.invokeMethod<void>('shareText', {
      'title': title,
      'text': text,
    });
  }
}
