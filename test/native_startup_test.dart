import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripwise/main.dart';
import 'package:tripwise/models/models.dart';
import 'package:tripwise/services/auth_service.dart';
import 'package:tripwise/services/native_startup.dart';

void main() {
  final TestWidgetsFlutterBinding binding =
      TestWidgetsFlutterBinding.ensureInitialized();
  final List<double> progress = [];
  const MethodChannel platform = MethodChannel('tripwise/platform');
  const MethodChannel storage = MethodChannel('tripwise/storage');

  setUp(() {
    progress.clear();
    AuthService.instance.reset();
    binding.defaultBinaryMessenger.setMockMethodCallHandler(platform, (
      MethodCall call,
    ) async {
      if (call.method == 'startupProgress') {
        progress.add((call.arguments as Map)['progress'] as double);
      }
      return null;
    });
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      storage,
      (MethodCall call) async => null,
    );
  });
  tearDown(() {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(platform, null);
    binding.defaultBinaryMessenger.setMockMethodCallHandler(storage, null);
  });

  testWidgets(
    'HarmonyOS holds the first frame until saved trips and account are loaded',
    (WidgetTester tester) async {
      final Completer<String?> trips = Completer<String?>();
      final Completer<String?> account = Completer<String?>();
      final List<String> reads = [];
      binding.defaultBinaryMessenger.setMockMethodCallHandler(storage, (
        MethodCall call,
      ) async {
        if (call.method != 'read') return null;
        final String name = (call.arguments as Map)['name'] as String;
        reads.add(name);
        if (name == 'tripwise_state.json') return trips.future;
        if (name == 'tripwise_users.json') return account.future;
        return null;
      });

      await tester.pumpWidget(const TripwiseApp());
      expect(binding.sendFramesToEngine, isFalse);
      expect(
        reads,
        containsAll(['tripwise_state.json', 'tripwise_users.json']),
      );
      expect(progress, [0.1]);

      account.complete(null);
      await tester.pump();
      expect(binding.sendFramesToEngine, isFalse);
      expect(progress, [0.1, 0.5]);
      final DateTime now = DateTime.now();
      trips.complete(
        jsonEncode({
          'trips': [
            Trip(
              id: 'saved',
              title: 'Saved journey',
              destination: 'City',
              startDate: DateTime(now.year, now.month, now.day + 1),
              endDate: DateTime(now.year, now.month, now.day + 2),
            ).toJson(),
          ],
        }),
      );
      await tester.pumpAndSettle();
      expect(binding.sendFramesToEngine, isTrue);
      expect(find.text('Saved journey'), findsWidgets);
      expect(progress, [0.1, 0.5, 0.9, 1.0]);
      expect(tester.takeException(), isNull);

      final Color surface = Theme.of(
        tester.element(find.byType(NavigationBar)),
      ).colorScheme.surface;
      final Map<String, dynamic> colors =
          jsonDecode(
                File(
                  'ohos/entry/src/main/resources/base/element/color.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>;
      final Map<String, dynamic> background = (colors['color'] as List)
          .cast<Map<String, dynamic>>()
          .singleWhere((entry) => entry['name'] == 'start_window_background');
      expect(
        background['value'],
        '#${surface.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.ohos),
  );

  for (final String behavior in ['missing', 'error', 'unresponsive']) {
    testWidgets(
      '$behavior progress bridge does not delay or block first-frame release',
      (WidgetTester tester) async {
        final Completer<void> reply = Completer<void>();
        binding.defaultBinaryMessenger.setMockMethodCallHandler(
          platform,
          behavior == 'missing'
              ? null
              : (MethodCall call) async {
                  if (behavior == 'error') {
                    throw PlatformException(code: 'UNAVAILABLE');
                  }
                  return reply.future;
                },
        );
        NativeStartup.load(loadTrips: () async {}, loadAccount: () async {});
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
        expect(binding.sendFramesToEngine, isTrue);
        // Progress timeouts run after the frame is already allowed through.
        await tester.pump(const Duration(seconds: 1));
        reply.complete();
        await tester.pump();
        expect(tester.takeException(), isNull);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.ohos),
    );
  }

  testWidgets(
    'a failed loader still waits for the other loader then releases the frame',
    (WidgetTester tester) async {
      final Completer<void> account = Completer<void>();
      NativeStartup.load(
        loadTrips: () async => throw StateError('Cannot load trips'),
        loadAccount: () => account.future,
      );
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isA<StateError>());
      expect(binding.sendFramesToEngine, isFalse);
      account.complete();
      await tester.pumpAndSettle();
      expect(binding.sendFramesToEngine, isTrue);
      expect(progress.last, 1.0);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.ohos),
  );

  testWidgets(
    'an unresponsive loader cannot permanently retain the native splash',
    (WidgetTester tester) async {
      final Completer<void> trips = Completer<void>();
      NativeStartup.load(
        loadTrips: () => trips.future,
        loadAccount: () async {},
      );
      await tester.pumpWidget(const SizedBox());
      expect(binding.sendFramesToEngine, isFalse);
      await tester.pump(const Duration(seconds: 10));
      expect(tester.takeException(), isA<TimeoutException>());
      await tester.pumpAndSettle();
      expect(binding.sendFramesToEngine, isTrue);
      final List<double> finalProgress = List.of(progress);
      trips.complete();
      await tester.pump();
      expect(progress, finalProgress);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.ohos),
  );

  testWidgets(
    'other platforms render without a native gate while loaders run',
    (WidgetTester tester) async {
      final Completer<void> data = Completer<void>();
      NativeStartup.load(
        loadTrips: () => data.future,
        loadAccount: () => data.future,
      );
      await tester.pumpWidget(const SizedBox());
      expect(binding.sendFramesToEngine, isTrue);
      expect(progress, isEmpty);
      data.complete();
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}
