import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tripwise/models/models.dart';
import 'package:tripwise/l10n/app_localizations.dart';
import 'package:tripwise/pages/daily_route_edit_page.dart';
import 'package:tripwise/pages/daily_route_preview_page.dart';
import 'package:tripwise/pages/trip_detail_page.dart';
import 'package:tripwise/widgets/app_scope.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('tripwise/storage'),
          (MethodCall call) async => null,
        );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('tripwise/storage'),
          null,
        );
  });

  testWidgets('trip detail renders local insight card', (
    WidgetTester tester,
  ) async {
    final AppRepository repo = AppRepository();
    await repo.load();
    final Trip trip = repo.createTrip(
      title: '检查页面',
      destination: '杭州',
      startDate: DateTime(2026, 12, 1),
      endDate: DateTime(2026, 12, 2),
    );
    repo.addActivity(trip.id, 0, '西湖', '10:00');
    repo.addActivity(trip.id, 0, '灵隐寺', '10:30');

    await tester.pumpWidget(
      AppScope(
        repository: repo,
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: TripDetailPage(tripId: trip.id),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('智能检查'), findsOneWidget);
    expect(find.textContaining('时间冲突'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.byType(TripDetailPage)),
    );
    for (final bool editing in <bool>[false, true]) {
      if (editing) {
        await tester.dragUntilVisible(
          find.text(l10n.tripDetailEdit),
          find.byType(ListView).first,
          const Offset(0, 150),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.tripDetailEdit));
        await tester.pumpAndSettle();
      }
      for (final String action in <String>['edit', 'preview']) {
        final Finder button = find.byKey(ValueKey<String>('day-$action-0'));
        await tester.dragUntilVisible(
          button,
          find.byType(ListView).first,
          const Offset(0, -150),
        );
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
        if (action == 'edit') {
          expect(find.byType(DailyRouteEditPage), findsOneWidget);
        } else {
          expect(find.byType(DailyRoutePreviewPage), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
        final Finder page = action == 'edit'
            ? find.byType(DailyRouteEditPage)
            : find.byType(DailyRoutePreviewPage);
        Navigator.of(tester.element(page)).pop();
        await tester.pumpAndSettle();
      }
    }
    expect(trip.activities.map((Activity a) => a.title), <String>['西湖', '灵隐寺']);
    expect(trip.activities.every((Activity a) => !a.done), isTrue);
  });

  for (final Locale locale in <Locale>[
    const Locale('zh'),
    const Locale('en'),
  ]) {
    testWidgets(
      'itinerary timeline fits a narrow ${locale.languageCode} screen with large text',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final AppRepository repo = AppRepository();
        final Trip trip = repo.createTrip(
          title: 'Trip with several shared stops',
          destination: 'City',
          startDate: DateTime(2026, 12, 1),
          endDate: DateTime(2026, 12, 2),
        );
        repo.addActivity(
          trip.id,
          0,
          'A long attraction name',
          '10:00',
          note: 'Meet at the entrance',
        );
        repo.addActivity(
          trip.id,
          0,
          'A long accommodation name',
          '18:00',
          type: ActivityType.hotel,
          address: 'A long address for the shared accommodation',
        );
        await tester.pumpWidget(
          AppScope(
            repository: repo,
            child: MaterialApp(
              locale: locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              builder: (BuildContext context, Widget? child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(2)),
                child: child!,
              ),
              home: TripDetailPage(tripId: trip.id),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final AppLocalizations l10n = AppLocalizations.of(
          tester.element(find.byType(TripDetailPage)),
        );
        final Finder schedule = find.byKey(
          ValueKey<String>('activity-time-${trip.activities.first.id}'),
        );
        await tester.dragUntilVisible(
          schedule,
          find.byType(ListView).first,
          const Offset(0, -150),
        );
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: schedule, matching: find.text('10:00')),
          findsOneWidget,
        );
        expect(find.text('Meet at the entrance'), findsOneWidget);
        expect(
          tester.getBottomLeft(schedule).dy,
          lessThanOrEqualTo(
            tester.getTopLeft(find.text('A long attraction name')).dy,
          ),
        );
        expect(
          find.byKey(const ValueKey<String>('day-edit-0')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('day-preview-0')),
          findsOneWidget,
        );
        await tester.dragUntilVisible(
          find.text(l10n.tripDetailEdit),
          find.byType(ListView).first,
          const Offset(0, 150),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.tripDetailEdit));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<SegmentedButton<bool>>(find.byType(SegmentedButton<bool>))
              .selected,
          <bool>{true},
        );
        await tester.dragUntilVisible(
          find.byKey(const ValueKey<String>('day-edit-0')),
          find.byType(ListView).first,
          const Offset(0, -150),
        );
        expect(
          find.byKey(const ValueKey<String>('day-edit-0')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('day-preview-0')),
          findsOneWidget,
        );
        await tester.dragUntilVisible(
          find.text('A long accommodation name'),
          find.byType(ListView).first,
          const Offset(0, -200),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  }
}
