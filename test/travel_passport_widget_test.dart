import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripwise/l10n/app_localizations.dart';
import 'package:tripwise/models/models.dart';
import 'package:tripwise/models/travel_growth.dart';
import 'package:tripwise/pages/home_page.dart';
import 'package:tripwise/pages/profile_page.dart';
import 'package:tripwise/pages/travel_kit_editor_page.dart';
import 'package:tripwise/pages/travel_passport_page.dart';
import 'package:tripwise/pages/trip_detail_page.dart';
import 'package:tripwise/services/auth_service.dart';
import 'package:tripwise/widgets/app_scope.dart';
import 'package:tripwise/widgets/passport_card.dart';

Future<void> mount(
  WidgetTester tester,
  AppRepository repo,
  Widget page, {
  double textScale = 1,
  Locale locale = const Locale('en'),
}) async {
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
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: page,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    180,
    scrollable: find.byType(Scrollable).first,
    maxScrolls: 60,
  );
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> selectSection(WidgetTester tester, String section) async {
  // A section's content may leave the selector above the visible viewport.
  final ScrollableState state = tester.state(find.byType(Scrollable).first);
  state.position.jumpTo(0);
  await tester.pumpAndSettle();
  await tapVisible(tester, find.byKey(ValueKey<String>('passport-$section')));
}

TravelChallenge offer(
  AppRepository repo,
  TravelChallengeKind kind, [
  String? tripId,
]) => repo.growthChallenges.firstWhere(
  (TravelChallenge c) =>
      c.kind == kind && (tripId == null || c.tripId == tripId),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final DateTime now = DateTime(2026, 10, 2, 10);
  String? copiedSummary;

  setUp(() {
    AuthService.instance.reset();
    AuthService.forceLocalBackend = true;
    copiedSummary = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (
          MethodCall call,
        ) async {
          if (call.method == 'Clipboard.setData') {
            copiedSummary =
                (call.arguments as Map<dynamic, dynamic>)['text'] as String;
          }
          return null;
        });
    for (final String channel in ['tripwise/storage', 'tripwise/agent']) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            MethodChannel(channel),
            (MethodCall call) async => null,
          );
    }
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
    for (final String channel in ['tripwise/storage', 'tripwise/agent']) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(channel), null);
    }
    AuthService.instance.reset();
  });

  testWidgets('Passport entry lives only on Profile, guest and signed-in', (
    WidgetTester tester,
  ) async {
    final AppRepository repo = AppRepository(clock: () => now);
    // R4: Home no longer carries the passport card or its route entry.
    await mount(
      tester,
      repo,
      Scaffold(
        body: HomePage(
          onOpenDiscover: () {},
          onOpenTrips: () {},
          onAction: (_) {},
        ),
      ),
    );
    expect(find.byType(PassportCard), findsNothing);
    expect(find.byType(TravelPassportPage), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    // The reusable Profile card keeps passport access, including for guests.
    await mount(tester, repo, const ProfilePage());
    await tapVisible(tester, find.byType(PassportCard));
    expect(find.byType(TravelPassportPage), findsOneWidget);
    final TravelGrowthState untouched = repo.travelGrowth;
    expect(untouched.xp, 0);
    expect(untouched.awards, isEmpty);
    expect(untouched.kits, isEmpty);
    expect(repo.travelGrowth.selectedCover, untouched.selectedCover);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    await AuthService.instance.register(
      account: '13800138000',
      nickname: 'Traveler',
      password: '123456',
    );
    await mount(tester, repo, const ProfilePage());
    expect(find.text('Traveler'), findsOneWidget);
    await tapVisible(tester, find.byType(PassportCard));
    expect(find.byType(TravelPassportPage), findsOneWidget);
    expect(repo.travelGrowth.xp, 0);
    expect(repo.travelGrowth.awards, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'empty guest accepts weekly kit, saves, edits and applies fresh items',
    (WidgetTester tester) async {
      final AppRepository repo = AppRepository(clock: () => now);
      await mount(tester, repo, const TravelPassportPage());
      final TravelChallenge weekly = offer(repo, TravelChallengeKind.weeklyKit);
      await tapVisible(
        tester,
        find.byKey(ValueKey<String>('accept-${weekly.id}')),
      );
      await tapVisible(tester, find.text('Create kit'));
      expect(find.byType(TravelKitEditorPage), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey<String>('kit-name')),
        'Rainy weekends',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('kit-todos')),
        'Check train times',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('kit-packing')),
        'Raincoat',
      );
      await tapVisible(tester, find.byKey(const ValueKey<String>('kit-save')));
      expect(repo.travelGrowth.xp, 15);
      expect(repo.travelGrowth.kits.single.name, 'Rainy weekends');
      await selectSection(tester, 'kits');
      await tapVisible(tester, find.text('Edit kit'));
      await tester.enterText(
        find.byKey(const ValueKey<String>('kit-packing')),
        'Raincoat\nDry bag',
      );
      await tapVisible(tester, find.byKey(const ValueKey<String>('kit-save')));
      expect(repo.travelGrowth.xp, 15);
      final Trip target = repo.createTrip(
        title: 'Next weekend',
        destination: 'Coast',
        startDate: DateTime(2026, 10, 10),
        endDate: DateTime(2026, 10, 12),
      );
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Apply to a trip'));
      expect(find.textContaining('fresh, unfinished'), findsOneWidget);
      await tester.tap(find.text('Next weekend'));
      await tester.pumpAndSettle();
      expect(target.todos.single.done, isFalse);
      expect(target.packing.map((PackItem item) => item.done), [false, false]);
      expect(target.expenses, isEmpty);
      expect(target.journal, isEmpty);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'accepted preparation opens actual packing tab and rewards actual completion',
    (WidgetTester tester) async {
      final AppRepository repo = AppRepository(clock: () => now);
      final Trip trip = repo.createTrip(
        title: 'October trip',
        destination: 'Hills',
        startDate: DateTime(2026, 10, 8),
        endDate: DateTime(2026, 10, 9),
      );
      repo.addPackingItem(trip.id, 'Raincoat');
      await mount(tester, repo, const TravelPassportPage());
      final TravelChallenge prep = offer(
        repo,
        TravelChallengeKind.preparation,
        trip.id,
      );
      await tapVisible(
        tester,
        find.byKey(ValueKey<String>('accept-${prep.id}')),
      );
      expect(find.textContaining('Base 30 XP'), findsOneWidget);
      await tapVisible(tester, find.widgetWithText(FilledButton, 'Packing'));
      final TabController controller = DefaultTabController.of(
        tester.element(find.byType(TabBar)),
      );
      expect(controller.index, TripDetailSection.packing.index);
      expect(controller.length, 11);
      await tester.tap(find.widgetWithText(CheckboxListTile, 'Raincoat'));
      await tester.pumpAndSettle();
      expect(repo.travelGrowth.xp, 40);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await selectSection(tester, 'history');
      await tester.scrollUntilVisible(
        find.text('Completed · Earned 40 XP'),
        150,
      );
      expect(find.text('Completed · Earned 40 XP'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'daily record links preserve correct journal and budget tab indexes',
    (WidgetTester tester) async {
      final AppRepository repo = AppRepository(clock: () => now);
      final Trip trip = repo.createTrip(
        title: 'Today',
        destination: 'City',
        startDate: DateTime(2026, 10, 1),
        endDate: DateTime(2026, 10, 3),
      );
      repo.acceptGrowthChallenge(
        offer(repo, TravelChallengeKind.dailyRecord, trip.id).id,
      );
      await mount(tester, repo, const TravelPassportPage());
      for (final (String, TripDetailSection) target in [
        ('Journal', TripDetailSection.journal),
        ('Budget', TripDetailSection.budget),
      ]) {
        await tapVisible(tester, find.widgetWithText(FilledButton, target.$1));
        expect(
          DefaultTabController.of(tester.element(find.byType(TabBar))).index,
          target.$2.index,
        );
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await mount(tester, repo, TripDetailPage(tripId: trip.id));
      expect(
        DefaultTabController.of(tester.element(find.byType(TabBar))).index,
        0,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'day two journal defaults to today and actual save earns the daily reward',
    (WidgetTester tester) async {
      final AppRepository repo = AppRepository(clock: () => now);
      final Trip trip = repo.createTrip(
        title: 'Second day away',
        destination: 'City',
        startDate: DateTime(2026, 10, 1),
        endDate: DateTime(2026, 10, 3),
      );
      final TravelChallenge daily = offer(
        repo,
        TravelChallengeKind.dailyRecord,
        trip.id,
      );
      await mount(tester, repo, const TravelPassportPage());
      await tapVisible(
        tester,
        find.byKey(ValueKey<String>('accept-${daily.id}')),
      );
      expect(find.textContaining('today’s trip day'), findsOneWidget);
      await tapVisible(tester, find.widgetWithText(FilledButton, 'Journal'));
      await tester.tap(find.text('Write an entry'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Day 2'))
            .selected,
        isTrue,
      );
      await tester.enterText(
        find.byType(TextField).last,
        'Visited the riverside market today.',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(trip.journal.single.dayIndex, 1);
      expect(repo.travelGrowth.xp, 15);
      expect(
        offer(repo, TravelChallengeKind.dailyRecord, trip.id).status,
        TravelChallengeStatus.completed,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'reflection has no deadline and saves actual trip preparation with lesson',
    (WidgetTester tester) async {
      final AppRepository repo = AppRepository(clock: () => now);
      final Trip trip = repo.createTrip(
        title: 'Finished trip',
        destination: 'City',
        startDate: DateTime(2026, 9, 1),
        endDate: DateTime(2026, 9, 2),
      );
      repo.addTodo(trip.id, 'Reserve a seat');
      repo.addPackingItem(trip.id, 'Light jacket');
      final TravelChallenge reflection = offer(
        repo,
        TravelChallengeKind.reflection,
        trip.id,
      );
      await mount(tester, repo, const TravelPassportPage());
      await tapVisible(
        tester,
        find.byKey(ValueKey<String>('accept-${reflection.id}')),
      );
      expect(find.textContaining('Reflection has no deadline'), findsOneWidget);
      await tapVisible(tester, find.text('Save a reflection kit'));
      final TextFormField todo = tester.widget(
        find.byKey(const ValueKey<String>('kit-todos')),
      );
      final TextFormField packing = tester.widget(
        find.byKey(const ValueKey<String>('kit-packing')),
      );
      expect(todo.initialValue, 'Reserve a seat');
      expect(packing.initialValue, 'Light jacket');
      await tester.enterText(
        find.byKey(const ValueKey<String>('kit-lesson')),
        'Reserve early for weekends.',
      );
      await tapVisible(tester, find.byKey(const ValueKey<String>('kit-save')));
      expect(repo.travelGrowth.xp, 30);
      expect(repo.travelGrowth.kits.single.sourceTripId, trip.id);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'cover previews distinguish locked, selectable and used, summary is localized',
    (WidgetTester tester) async {
      final AppRepository repo = AppRepository(clock: () => now);
      for (int i = 0; i < 2; i++) {
        final Trip trip = repo.createTrip(
          title: 'Trip $i',
          destination: 'City',
          startDate: DateTime(2026, 10, 8),
          endDate: DateTime(2026, 10, 9),
        );
        repo.addTodo(trip.id, 'Prepare');
        repo.acceptGrowthChallenge(
          offer(repo, TravelChallengeKind.preparation, trip.id).id,
        );
        repo.toggleTodo(trip.id, trip.todos.single.id);
      }
      await mount(
        tester,
        repo,
        const TravelPassportPage(),
        locale: const Locale('zh'),
      );
      await selectSection(tester, 'covers');
      await tapVisible(
        tester,
        find.byKey(const ValueKey<String>('cover-forest')),
      );
      expect(repo.travelGrowth.selectedCover, PassportCover.forest);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey<String>('cover-sunset')),
        200,
      );
      final FilledButton sunset = tester.widget(
        find.byKey(const ValueKey<String>('cover-sunset')),
      );
      expect(sunset.onPressed, isNull);
      expect(repo.travelGrowth.xp, 80);
      await tester.tap(find.byTooltip('复制护照分享摘要'));
      await tester.pumpAndSettle();
      expect(copiedSummary, contains('我的 Tripwise 旅行护照'));
      expect(copiedSummary, contains('森林'));
      expect(copiedSummary, contains('80 XP'));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'passport and editor fit narrow enlarged text and dispose refresh timer',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      DateTime clock = DateTime(2026, 10, 4, 23, 59, 59);
      final AppRepository repo = AppRepository(clock: () => clock);
      repo.saveTravelKit(
        name: 'Long weekend preparation',
        todos: ['Reserve accessible seats'],
        packing: ['Waterproof layers'],
        lesson: 'Check the forecast before packing.',
      );
      await mount(tester, repo, const TravelPassportPage(), textScale: 2);
      repo.acceptGrowthChallenge(offer(repo, TravelChallengeKind.weeklyKit).id);
      clock = DateTime(2026, 10, 5);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      for (final String section in [
        'challenges',
        'kits',
        'covers',
        'history',
      ]) {
        await selectSection(tester, section);
        await tester.drag(find.byType(ListView), const Offset(0, -500));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: section);
      }
      await selectSection(tester, 'kits');
      await tapVisible(tester, find.text('Edit kit'));
      await tapVisible(tester, find.byKey(const ValueKey<String>('kit-save')));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(days: 2));
      expect(tester.takeException(), isNull);
    },
  );
}
