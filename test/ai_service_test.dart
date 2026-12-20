import 'package:flutter_test/flutter_test.dart';

import 'package:tripwise/services/ai_service.dart';
import 'package:tripwise/services/api_client.dart';

void main() {
  test(
    'status exposes configured model without exposing the provider key',
    () async {
      final AiService service = AiService(
        get: (String path, {String? bearer, Duration? timeout}) async {
          expect(path, '/api/ai/status');
          expect(bearer, 'tripwise-token');
          return const ApiResponse(
            status: 200,
            body: <String, dynamic>{
              'configured': true,
              'model': 'example-model',
              'apiKey': 'must-not-be-read',
            },
          );
        },
        post: (_, _, {String? bearer, Duration? timeout}) async => null,
      );

      final AiStatus? status = await service.status(bearer: 'tripwise-token');
      expect(status?.configured, isTrue);
      expect(status?.model, 'example-model');
    },
  );

  test(
    'chat sends only the explicit prompt and locale with a long timeout',
    () async {
      late Map<String, dynamic> sentBody;
      late Duration sentTimeout;
      final AiService service = AiService(
        get: (_, {String? bearer, Duration? timeout}) async => null,
        post:
            (
              String path,
              Map<String, dynamic> body, {
              String? bearer,
              Duration? timeout,
            }) async {
              expect(path, '/api/ai/chat');
              expect(bearer, 'tripwise-token');
              sentBody = body;
              sentTimeout = timeout!;
              return const ApiResponse(
                status: 200,
                body: <String, dynamic>{
                  'reply': 'A real model reply',
                  'model': 'example-model',
                },
              );
            },
      );

      final AiChatResult result = await service.chat(
        message: 'Suggest a quiet weekend route',
        locale: 'en',
        bearer: 'tripwise-token',
      );

      expect(result.reply, 'A real model reply');
      expect(sentBody, <String, dynamic>{
        'message': 'Suggest a quiet weekend route',
        'locale': 'en',
      });
      expect(sentTimeout, kAiRequestTimeout);
    },
  );

  test(
    'itinerary decoder validates the full structure and supported types',
    () async {
      final AiService service = AiService(
        get: (_, {String? bearer, Duration? timeout}) async => null,
        post: (_, _, {String? bearer, Duration? timeout}) async =>
            const ApiResponse(
              status: 200,
              body: <String, dynamic>{
                'model': 'example-model',
                'itinerary': <String, dynamic>{
                  'destination': 'Kyoto',
                  'title': 'Kyoto in a day',
                  'overview': 'A relaxed day near the city center.',
                  'days': <Object>[
                    <String, Object>{
                      'dayIndex': 0,
                      'activities': <Object>[
                        <String, String>{
                          'title': 'Nishiki Market',
                          'time': '10:00',
                          'type': 'sightseeing',
                        },
                      ],
                    },
                  ],
                },
              },
            ),
      );

      final GeneratedItinerary itinerary = await service.generateItinerary(
        prompt: 'Plan a day in Kyoto',
        locale: 'en',
        bearer: 'tripwise-token',
      );
      expect(itinerary.isValid, isTrue);
      expect(itinerary.days.single.activities.single.title, 'Nishiki Market');
      expect(itinerary.days.single.activities.single.time, '10:00');
    },
  );

  test(
    'itinerary decoder rejects unsupported activity type and bad day index',
    () async {
      final AiService service = AiService(
        get: (_, {String? bearer, Duration? timeout}) async => null,
        post: (_, _, {String? bearer, Duration? timeout}) async =>
            const ApiResponse(
              status: 200,
              body: <String, dynamic>{
                'model': 'example-model',
                'itinerary': <String, dynamic>{
                  'destination': 'Kyoto',
                  'title': 'Kyoto',
                  'overview': 'A city visit.',
                  'days': <Object>[
                    <String, Object>{
                      'dayIndex': 0,
                      'activities': <Object>[
                        <String, String>{'title': 'Visit', 'type': 'location'},
                      ],
                    },
                  ],
                },
              },
            ),
      );

      await expectLater(
        service.generateItinerary(
          prompt: 'Plan a route',
          locale: 'en',
          bearer: 'tripwise-token',
        ),
        throwsA(isA<AiServiceException>()),
      );
    },
  );
}
