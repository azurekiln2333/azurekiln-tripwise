import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Keeps the HarmonyOS splash visible while local state and the first UI load.
class NativeStartup {
  static const MethodChannel _channel = MethodChannel('tripwise/platform');

  static void load({
    required Future<void> Function() loadTrips,
    required Future<void> Function() loadAccount,
  }) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.ohos) {
      unawaited(loadTrips());
      unawaited(loadAccount());
      return;
    }

    final WidgetsBinding binding = WidgetsBinding.instance;
    binding.deferFirstFrame();
    binding.addPostFrameCallback((_) {
      unawaited(_loadBeforeFirstFrame(binding, [loadTrips, loadAccount]));
    });
  }

  static Future<void> _loadBeforeFirstFrame(
    WidgetsBinding binding,
    List<Future<void> Function()> loaders,
  ) async {
    int completed = 0;
    unawaited(_reportProgress(0.1));
    try {
      await Future.wait(
        loaders.map((Future<void> Function() load) async {
          try {
            // A stalled platform reply must not hold the first frame forever.
            await load().timeout(const Duration(seconds: 10));
          } catch (error, stack) {
            FlutterError.reportError(
              FlutterErrorDetails(
                exception: error,
                stack: stack,
                library: 'tripwise startup',
                context: ErrorDescription('while loading local startup data'),
              ),
            );
          } finally {
            completed++;
            unawaited(_reportProgress(0.1 + 0.8 * completed / loaders.length));
          }
        }),
      );
      // Let repository notifications rebuild/layout the home before releasing it.
      await binding.endOfFrame;
      unawaited(_reportProgress(1));
    } finally {
      binding.allowFirstFrame();
    }
  }

  static Future<void> _reportProgress(double progress) async {
    try {
      await _channel
          .invokeMethod<void>('startupProgress', {'progress': progress})
          .timeout(const Duration(seconds: 1));
    } on MissingPluginException {
      // Other entry shells can omit the optional progress bridge.
    } on PlatformException {
      // Progress delivery must not prevent the first Flutter frame.
    } on TimeoutException {
      // The native splash still follows the renderer's first-frame callback.
    }
  }
}
