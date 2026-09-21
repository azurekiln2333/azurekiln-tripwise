import 'package:flutter/services.dart';

class HuaweiAuthBridge {
  HuaweiAuthBridge._();

  static final HuaweiAuthBridge instance = HuaweiAuthBridge._();

  static const MethodChannel _channel = MethodChannel(
    'tripwise/huawei_account',
  );

  Future<String?> login() async {
    return _channel.invokeMethod<String>('login');
  }
}
