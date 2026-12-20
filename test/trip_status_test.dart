import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tripwise/l10n/app_localizations.dart';
import 'package:tripwise/models/models.dart';
import 'package:tripwise/pages/home_page.dart';
import 'package:tripwise/pages/trips_page.dart';
import 'package:tripwise/widgets/app_scope.dart';
import 'package:tripwise/widgets/common.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting());
  setUp(() {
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

  test('status uses inclusive dates at both midnight boundaries', () {
    final Trip trip = Trip(
      id: 'boundary',
      title: 'Journey',
      destination: 'City',
      startDate: DateTime(2026, 9, 30, 18),
      endDate: DateTime(2026, 10, 2),
    );
    expect(trip.statusOn(DateTime(2026, 9, 29, 23, 59)), TripStatus.upcoming);
    expect(trip.statusOn(DateTime(2026, 9, 30)), TripStatus.ongoing);
    expect(trip.statusOn(DateTime(2026, 10, 1, 12)), TripStatus.ongoing);
    expect(
      trip.statusOn(DateTime(2026, 10, 2, 23, 59, 59)),
      TripStatus.ongoing,
    );
    expect(trip.statusOn(DateTime(2026, 10, 3)), TripStatus.ended);

    trip.startDate = DateTime(2026, 12, 31, 18);
    trip.endDate = DateTime(2026, 12, 31, 20);
    expect(trip.statusOn(DateTime(2026, 12, 30, 23, 59)), TripStatus.upcoming);
    expect(trip.statusOn(DateTime(2026, 12, 31)), TripStatus.ongoing);
    expect(trip.statusOn(DateTime(2026, 12, 31, 23, 59)), TripStatus.ongoing);
    expect(trip.statusOn(DateTime(2027, 1, 1)), TripStatus.ended);
  });

  for (final String language in ['zh', 'en']) {
    final String ongoing = language == 'zh' ? '进行中' : 'In progress';
    testWidgets('$language future countdown and ended history stay distinct', (
      WidgetTester tester,
    ) async {
      final AppRepository repo = AppRepository();
      final DateTime now = DateTime.now();
      final Trip future = repo.createTrip(
        title: 'Future journey',
        destination: 'City',
        startDate: DateTime(now.year, now.month, now.day + 3),
        endDate: DateTime(now.year, now.month, now.day + 5),
      );
      final Trip ended = repo.createTrip(
        title: 'Past journey',
        destination: 'City',
        startDate: DateTime(now.year, now.month, now.day - 3),
        endDate: DateTime(now.year, now.month, now.day - 1),
      );
      final AppLocalizations l10n = await AppLocalizations.delegate.load(
        Locale(language),
      );
      expect(countdownLabel(future, l10n), l10n.commonTripLeavesInDays(3));
      expect(countdownLabel(ended, l10n), l10n.commonTripEnded);
      expect(repo.upcomingTrips, [future]);
      expect(repo.pastTrips, [ended]);
      expect(repo.nextUpcomingTrip, same(future));
      await tester.pumpWidget(
        _app(
          repo,
          language,
          Scaffold(
            body: HomePage(
              onOpenDiscover: () {},
              onOpenTrips: () {},
              onAction: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(l10n.homeDepartureCountdown(future.title, 3)),
        findsOneWidget,
      );
      expect(find.text(ongoing), findsNothing);
      await tester.scrollUntilVisible(
        find.text(l10n.homeTodayOverview),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text(l10n.homeDaysUntilDeparture(3)), findsOneWidget);
      expect(find.text(l10n.homeUntilNextDeparture), findsOneWidget);
      expect(tester.takeException(), isNull);

      future.startDate = DateTime(now.year, now.month, now.day + 1);
      expect(countdownLabel(future, l10n), l10n.commonTripLeavesTomorrow);
      future.startDate = DateTime(now.year, now.month, now.day - 2);
      future.endDate = DateTime(now.year, now.month, now.day - 1);
      expect(repo.nextUpcomingTrip, isNull);
    });

    for (final (String, int, int) scenario in [
      ('middle day', -1, 1),
      ('first day', 0, 1),
      ('last day', -1, 0),
      ('single day', 0, 0),
    ]) {
      testWidgets('$language ${scenario.$1} stays ongoing on home and list', (
        WidgetTester tester,
      ) async {
        final AppRepository repo = AppRepository();
        final DateTime now = DateTime.now();
        final Trip trip = repo.createTrip(
          title: 'Journey',
          destination: 'City',
          startDate: DateTime(now.year, now.month, now.day + scenario.$2),
          endDate: DateTime(now.year, now.month, now.day + scenario.$3),
        );
        final AppLocalizations l10n = await AppLocalizations.delegate.load(
          Locale(language),
        );
        expect(countdownLabel(trip, l10n), ongoing);
        expect(repo.upcomingTrips, contains(trip));
        expect(repo.pastTrips, isEmpty);
        expect(repo.nextUpcomingTrip, same(trip));

        await tester.pumpWidget(
          _app(
            repo,
            language,
            Scaffold(
              body: HomePage(
                onOpenDiscover: () {},
                onOpenTrips: () {},
                onAction: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text(
            language == 'zh' ? '「Journey」进行中' : 'Journey is in progress',
          ),
          findsOneWidget,
        );
        expect(find.text(ongoing), findsWidgets);
        expect(find.text(l10n.commonTripEnded), findsNothing);
        expect(find.textContaining(RegExp(r'-\d+\s*(天|days?)')), findsNothing);
        await tester.scrollUntilVisible(
          find.text(l10n.homeTodayOverview),
          180,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text(ongoing), findsWidgets);
        expect(find.text(l10n.homeUntilNextDeparture), findsNothing);
        expect(find.textContaining(RegExp(r'-\d+\s*(天|days?)')), findsNothing);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(_app(repo, language, const TripsPage()));
        await tester.pumpAndSettle();
        expect(find.text(ongoing), findsOneWidget);
        expect(find.text(l10n.commonTripEnded), findsNothing);
        final Finder card = find.ancestor(
          of: find.text('Journey'),
          matching: find.byType(Card),
        );
        expect(
          tester.widget<Card>(card).color,
          Theme.of(tester.element(card)).colorScheme.primaryContainer,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}

Widget _app(AppRepository repo, String language, Widget home) => AppScope(
  repository: repo,
  child: MaterialApp(
    locale: Locale(language),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: home,
  ),
);
