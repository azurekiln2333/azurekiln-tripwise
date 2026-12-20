import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tripwise/l10n/app_localizations.dart';
import 'package:tripwise/models/models.dart';
import 'package:tripwise/pages/agent_page.dart';
import 'package:tripwise/services/ai_service.dart';
import 'package:tripwise/services/agent_service.dart';
import 'package:tripwise/widgets/app_scope.dart';

void main() {
  setUp(() {
    final TestWidgetsFlutterBinding binding =
        TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.localesTestValue = <Locale>[
      const Locale('en', 'US'),
    ];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('tripwise/storage'),
          (MethodCall call) async => null,
        );
  });

  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearLocalesTestValue();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('tripwise/storage'),
          null,
        );
  });

  testWidgets(
    'configured model itinerary is labeled and saved only on action',
    (WidgetTester tester) async {
      final AppRepository repository = AppRepository();
      await repository.load();
      final _FakeAiService ai = _FakeAiService(
        statusResult: const AiStatus(configured: true, model: 'test-model'),
        itinerary: GeneratedItinerary(
          destination: 'Reykjavik',
          title: 'Reykjavik weekend',
          overview: 'A relaxed route through the eastern neighborhoods.',
          model: 'test-model',
          days: <GeneratedItineraryDay>[
            GeneratedItineraryDay(
              dayIndex: 0,
              activities: <GeneratedActivity>[
                const GeneratedActivity(
                  title: 'Hallgrimskirkja',
                  type: ActivityType.sightseeing,
                ),
              ],
            ),
          ],
        ),
      );

      await tester.pumpWidget(_app(repository, ai));
      await tester.pumpAndSettle();
      // The top status strip was removed; AI status detection still runs for
      // sending, so the configured model path must not leak into the chrome.
      expect(find.text('Model service: test-model'), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);

      await tester.enterText(
        find.byType(TextField),
        'Plan a weekend in Reykjavik',
      );
      await tester.tap(find.byIcon(Icons.arrow_upward));
      await tester.pumpAndSettle();

      expect(ai.itineraryPrompt, 'Plan a weekend in Reykjavik');
      expect(find.text('Model: test-model'), findsOneWidget);
      expect(
        find.textContaining(
          'Model-generated itinerary for Reykjavik: Reykjavik weekend',
        ),
        findsOneWidget,
      );
      expect(repository.trips, isEmpty);
      final BuildContext context = tester.element(find.byType(AgentPage));
      final String createLabel = AppLocalizations.of(
        context,
      ).agentActionSaveGeneratedTrip('Reykjavik');
      await tester.tap(find.text(createLabel));
      await tester.pumpAndSettle();

      expect(repository.trips, hasLength(1));
      expect(
        repository.trips.single.activities.single.title,
        'Hallgrimskirkja',
      );
    },
  );

  testWidgets('configured model failure does not show the local answer', (
    WidgetTester tester,
  ) async {
    final AppRepository repository = AppRepository();
    await repository.load();
    final _FakeAiService ai = _FakeAiService(
      statusResult: const AiStatus(configured: true, model: 'test-model'),
      failure: const AiServiceException('provider_error'),
    );

    await tester.pumpWidget(_app(repository, ai));
    await tester.pumpAndSettle();
    expect(find.text('Model service: test-model'), findsNothing);
    final BuildContext context = tester.element(find.byType(AgentPage));
    final AppLocalizations l10n = AppLocalizations.of(context);
    const String prompt = 'What makes slow travel enjoyable?';
    final String localAnswer = AgentBrain(
      repository,
      l10n: l10n,
    ).think(prompt).text;

    await tester.enterText(find.byType(TextField), prompt);
    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pumpAndSettle();

    expect(ai.chatMessage, prompt);
    expect(find.text(l10n.agentAiRequestFailed), findsOneWidget);
    expect(find.text(l10n.agentSourceRequestError), findsOneWidget);
    expect(find.text(localAnswer), findsNothing);
    expect(repository.trips, isEmpty);
  });
}

Widget _app(AppRepository repository, AiService ai) => AppScope(
  repository: repository,
  child: MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: AgentPage(aiService: ai),
  ),
);

class _FakeAiService extends AiService {
  _FakeAiService({required this.statusResult, this.itinerary, this.failure});

  final AiStatus statusResult;
  final GeneratedItinerary? itinerary;
  final Object? failure;
  String? itineraryPrompt;
  String? chatMessage;

  @override
  Future<AiStatus?> status({String? bearer}) async => statusResult;

  @override
  Future<GeneratedItinerary> generateItinerary({
    required String prompt,
    required String locale,
    String? bearer,
  }) async {
    itineraryPrompt = prompt;
    if (failure != null) throw failure!;
    return itinerary!;
  }

  @override
  Future<AiChatResult> chat({
    required String message,
    required String locale,
    String? bearer,
  }) async {
    chatMessage = message;
    if (failure != null) throw failure!;
    return const AiChatResult(reply: 'Remote answer', model: 'test-model');
  }
}
