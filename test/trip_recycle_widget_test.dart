import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripwise/l10n/app_localizations.dart';
import 'package:tripwise/pages/profile_page.dart';
import 'package:tripwise/pages/trips_page.dart';
import 'package:tripwise/widgets/app_scope.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('tripwise/storage'),
          (_) async => null,
        );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('tripwise/storage'),
          null,
        );
  });

  testWidgets('trip card moves a trip to Profile recycle bin and restores it', (
    WidgetTester tester,
  ) async {
    final AppRepository repo = AppRepository();
    final trip = repo.createTrip(
      title: 'Weekend',
      destination: 'Hangzhou',
      startDate: DateTime(2027, 10, 1),
      endDate: DateTime(2027, 10, 3),
    );
    await tester.pumpWidget(_app(repo, const TripsPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除行程').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('移入回收站'), findsOneWidget);
    await tester.tap(find.text('删除').last);
    await tester.pumpAndSettle();
    expect(repo.tripById(trip.id), isNull);
    expect(repo.recycledTrips.single.trip.id, trip.id);

    await tester.pumpWidget(_app(repo, const ProfilePage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('回收站'));
    await tester.pumpAndSettle();
    expect(find.text('Weekend'), findsOneWidget);
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('恢复行程'));
    await tester.pumpAndSettle();
    expect(repo.tripById(trip.id), isNotNull);
    expect(repo.recycledTrips, isEmpty);
  });
}

Widget _app(AppRepository repo, Widget page) => AppScope(
  repository: repo,
  child: MaterialApp(
    locale: const Locale('zh'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: page,
  ),
);
